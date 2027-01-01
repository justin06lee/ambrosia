#include "store.h"
#include "crypto.h"
#include "../../kit/docmeta.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QJSEngine>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QSaveFile>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QTextDocument>
#include <QUrl>

#include <algorithm>
#include <dirent.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <thread>
#include <unistd.h>
#include <vector>

namespace
{
const QString home = QStringLiteral("Notes");
const QString deleted = QStringLiteral(".deleted");
const QString suffix = QStringLiteral(".md");
// A note larger than this is not one of ours.
const qint64 largest = 8 * 1024 * 1024;

// A name that stays inside the directory it is put in.
bool plain(const QString &name)
{
    return !name.isEmpty() && !name.contains(QLatin1Char('/')) && !name.contains(QLatin1Char('\\')) && !name.contains(QChar(0)) && name != QLatin1String(".") && name != QLatin1String("..");
}

bool folderName(const QString &name)
{
    if (name == deleted)
        return true;
    if (name.isEmpty() || name.startsWith(QLatin1Char('/')) || name.endsWith(QLatin1Char('/')))
        return false;
    const QStringList parts = name.split(QLatin1Char('/'));
    if (parts.isEmpty() || parts.size() > 8)
        return false;
    for (const QString &seg : parts) {
        if (!plain(seg) || seg.startsWith(QLatin1Char('.')))
            return false;
    }
    return true;
}
QString defaultDataRoot()
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.local/share");
    return base + QStringLiteral("/ambrosia/notes");
}
}

Store *Store::s_instance = nullptr;

Store::Store(const QString &root)
    : m_root(root.isEmpty() ? defaultDataRoot() : root)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    if (!QDir().mkpath(m_root + QLatin1Char('/') + home))
        qWarning("Notes: no place to keep notes at %s", qPrintable(m_root));
    // Several changes that come together (a file written by way of
    // another, a folder moved) are told of once.
    m_settled.setSingleShot(true);
    m_settled.setInterval(250);
    connect(&m_settled, &QTimer::timeout, this, &Store::changed);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        watch();
        m_settled.start();
    });
    // Defer initial directory watch past first-frame paint so kqueue/FSEvents
    // registration never stalls startup on large freshly-populated stores.
    QTimer::singleShot(1000, this, &Store::watch);
}

// The root and every folder in it are watched: a directory says when a
// file in it is made, renamed or removed, which is how programs save (a
// file changed in place is seen when the window next comes forward).
void Store::watch()
{
    QStringList wanted{m_root};
    const QStringList names = folders();
    for (const QString &name : names)
        wanted << dir(name);
    const QStringList have = m_watcher.directories();
    for (const QString &path : have) {
        if (!wanted.contains(path))
            m_watcher.removePath(path);
    }
    for (const QString &path : std::as_const(wanted)) {
        if (!have.contains(path))
            m_watcher.addPath(path);
    }
}

Store *Store::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

QString Store::dir(const QString &folder) const
{
    return folderName(folder) ? m_root + QLatin1Char('/') + folder : QString();
}

QString Store::file(const QString &folder, const QString &id) const
{
    const QString in = dir(folder);
    return in.isEmpty() || !plain(id) || id.startsWith(QLatin1Char('.')) ? QString() : in + QLatin1Char('/') + id + suffix;
}

QStringList Store::folders() const
{
    QStringList names;
    auto walk = [&](auto &&self, const QString &rel, int depth) -> void {
        if (depth > 8)
            return;
        const QString base = rel.isEmpty() ? m_root : m_root + QLatin1Char('/') + rel;
        const QByteArray basePath = QFile::encodeName(base);
        DIR *dp = ::opendir(basePath.constData());
        if (!dp)
            return;
        const int dfd = ::dirfd(dp);
        QStringList found;
        while (struct dirent *ent = ::readdir(dp)) {
            const char *dname = ent->d_name;
            if (dname[0] == '.') {
                if (dname[1] == '\0' || (dname[1] == '.' && dname[2] == '\0'))
                    continue;
                if (!rel.isEmpty())
                    continue;
            }
            bool isDir = false;
            if (ent->d_type == DT_DIR) {
                isDir = true;
            } else if (ent->d_type == DT_UNKNOWN) {
                struct stat st{};
                if (dfd >= 0 && ::fstatat(dfd, dname, &st, AT_SYMLINK_NOFOLLOW) == 0 && S_ISDIR(st.st_mode))
                    isDir = true;
            }
            if (!isDir)
                continue;
            found.append(QFile::decodeName(dname));
        }
        ::closedir(dp);
        std::sort(found.begin(), found.end());
        for (const QString &seg : std::as_const(found)) {
            const QString next = rel.isEmpty() ? seg : rel + QLatin1Char('/') + seg;
            if (!folderName(next))
                continue;
            names << next;
            if (next != deleted)
                self(self, next, depth + 1);
        }
    };
    walk(walk, QString(), 0);
    return names;
}

QVariantList Store::read() const
{
    QVariantList notes;
    const QStringList names = folders();
    const QStringList filters{QLatin1Char('*') + suffix};
    for (const QString &folder : names) {
        QDirIterator it(dir(folder), filters, QDir::Files | QDir::Readable);
        while (it.hasNext()) {
            it.next();
            const QFileInfo info = it.fileInfo();
            if (!info.isFile() || info.size() > largest || info.fileName().startsWith(QLatin1Char('.')))
                continue;
            QFile source(info.absoluteFilePath());
            if (!source.open(QIODevice::ReadOnly))
                continue;
            const QByteArray raw = source.read(largest + 1);
            if (raw.size() > largest)
                continue;
            notes.append(QVariantMap{
                {QStringLiteral("folder"), folder},
                {QStringLiteral("id"), info.completeBaseName()},
                {QStringLiteral("text"), QString::fromUtf8(raw)},
                {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
            });
        }
    }
    return notes;
}

namespace
{
bool hasComplexMarkdown(QStringView line)
{
    const qsizetype n = line.size();
    for (qsizetype i = 0; i < n; ++i) {
        const QChar c = line[i];
        switch (c.unicode()) {
        case '!':
        case '\\':
        case '|':
        case '<':
        case '*':
        case '_':
        case '~':
        case '=':
        case '`':
            return true;
        case ']':
            if (i + 1 < n && line[i + 1] == QLatin1Char('('))
                return true;
            break;
        case '[':
            if (i + 1 < n && line[i + 1] == QLatin1Char('['))
                return true;
            break;
        case 'h':
        case 'H':
            if (line.mid(i).startsWith(u"http://", Qt::CaseInsensitive)
                || line.mid(i).startsWith(u"https://", Qt::CaseInsensitive))
                return true;
            break;
        default:
            break;
        }
    }
    return false;
}

double parseIsoTimestamp(QStringView value, double fallback)
{
    const QString s = value.toString();
    QDateTime dt = QDateTime::fromString(s, Qt::ISODateWithMs);
    if (!dt.isValid())
        dt = QDateTime::fromString(s, Qt::ISODate);
    return dt.isValid() ? double(dt.toMSecsSinceEpoch()) : fallback;
}

bool isTagLead(QChar ch)
{
    const ushort u = ch.unicode();
    return (u >= 'A' && u <= 'Z') || (u >= 'a' && u <= 'z')
        || (u >= 0x00C0 && u <= 0x024F) || (u >= 0x0370 && u <= 0x1FFF)
        || (u >= 0x3040 && u <= 0x30FF) || (u >= 0x3400 && u <= 0x9FFF)
        || (u >= 0xAC00 && u <= 0xD7AF);
}

bool isTagBody(QChar ch)
{
    const ushort u = ch.unicode();
    return isTagLead(ch) || (u >= '0' && u <= '9') || u == '_' || u == '-';
}

void scanTags(QStringView line, QStringList &tags, QSet<QString> &seen)
{
    const qsizetype n = line.size();
    for (qsizetype j = 0; j < n; ++j) {
        if (line[j] != QLatin1Char('#'))
            continue;
        if (j > 0) {
            const QChar prev = line[j - 1];
            if (!prev.isSpace() && prev != QLatin1Char('(') && prev != QLatin1Char('['))
                continue;
        }
        if (j + 1 >= n || !isTagLead(line[j + 1]))
            continue;
        qsizetype end = j + 2;
        while (end < n && isTagBody(line[end]))
            ++end;
        const QString name = line.mid(j + 1, end - (j + 1)).toString();
        const QString low = name.toLower();
        if (!seen.contains(low)) {
            seen.insert(low);
            tags.append(name);
        }
        j = end - 1;
    }
}
} // namespace

QVariantList Store::readSummaries() const
{
    QVariantList out;
    const QStringList names = folders();
    const QStringList filters{QLatin1Char('*') + suffix};
    const QVariantList emptyList;
    const QString lockedNoteStr = QCoreApplication::translate("Ambrosia", "Locked Note");
    const QString lockedStr = QCoreApplication::translate("Ambrosia", "Locked");
    const QString newNoteStr = QCoreApplication::translate("Ambrosia", "New Note");
    const QString noAddTextStr = QCoreApplication::translate("Ambrosia", "No additional text");
    for (const QString &folder : names) {
        QDirIterator it(dir(folder), filters, QDir::Files | QDir::Readable);
        while (it.hasNext()) {
            it.next();
            const QFileInfo info = it.fileInfo();
            if (!info.isFile() || info.size() > largest || info.fileName().startsWith(QLatin1Char('.')))
                continue;
            QFile source(info.absoluteFilePath());
            if (!source.open(QIODevice::ReadOnly))
                continue;
            const QByteArray raw = source.read(largest + 1);
            if (raw.size() > largest)
                continue;
            const QString id = info.completeBaseName();
            const double stamp = double(info.lastModified().toMSecsSinceEpoch());
            QString text = QString::fromUtf8(raw);
            if (text.contains(QLatin1Char('\r'))) {
                text.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
                text.replace(QLatin1Char('\r'), QLatin1Char('\n'));
            }
            QList<QStringView> lines = QStringView(text).split(QLatin1Char('\n'));
            if (!lines.isEmpty() && lines.last().isEmpty())
                lines.removeLast();

            double created = stamp, modified = stamp, del = 0;
            bool pinned = false, isLocked = false;
            QString from, lockTitle, lockHint;
            qsizetype at = 0;
            if (!lines.isEmpty() && lines[0] == u"---") {
                qsizetype end = 1;
                while (end < lines.size() && lines[end] != u"---")
                    ++end;
                if (end < lines.size()) {
                    for (qsizetype k = 1; k < end; ++k) {
                        const QStringView line = lines[k];
                        const qsizetype colon = line.indexOf(QLatin1Char(':'));
                        if (colon <= 0)
                            continue;
                        const QStringView key = line.left(colon);
                        const QStringView val = line.mid(colon + 1).trimmed();
                        if (key == u"created")
                            created = parseIsoTimestamp(val, created);
                        else if (key == u"modified")
                            modified = parseIsoTimestamp(val, modified);
                        else if (key == u"deleted")
                            del = parseIsoTimestamp(val, del);
                        else if (key == u"pinned")
                            pinned = (val == u"true");
                        else if (key == u"folder")
                            from = val.toString();
                        else if (key == u"locked")
                            isLocked = (val == u"true");
                        else if (key == u"lock-title")
                            lockTitle = val.toString();
                        else if (key == u"lock-hint")
                            lockHint = val.toString();
                    }
                    at = end + 1;
                }
            }
            if (isLocked) {
                QString lockPayload;
                for (; at < lines.size(); ++at) {
                    const QStringView cand = lines[at].trimmed();
                    if (cand.startsWith(u"v1:")) {
                        lockPayload = cand.toString();
                        break;
                    }
                }
                const QString t = lockTitle.isEmpty() ? lockedNoteStr : lockTitle;
                out.append(QVariantMap{
                    {QStringLiteral("folder"), folder},
                    {QStringLiteral("id"), id},
                    {QStringLiteral("key"), folder + QLatin1Char('/') + id},
                    {QStringLiteral("stamp"), stamp},
                    {QStringLiteral("created"), created},
                    {QStringLiteral("modified"), modified},
                    {QStringLiteral("pinned"), pinned},
                    {QStringLiteral("deleted"), del},
                    {QStringLiteral("from"), from},
                    {QStringLiteral("locked"), true},
                    {QStringLiteral("lockHint"), lockHint},
                    {QStringLiteral("lockPayload"), lockPayload},
                    {QStringLiteral("title"), t},
                    {QStringLiteral("snippet"), lockedStr},
                    {QStringLiteral("plain"), lockTitle.toLower()},
                    {QStringLiteral("pictures"), emptyList},
                    {QStringLiteral("links"), emptyList},
                    {QStringLiteral("tags"), emptyList},
                    {QStringLiteral("hasChecklist"), false},
                    {QStringLiteral("hasUnchecked"), false},
                });
                continue;
            }

            bool fallback = false;
            QString title, snippet;
            bool hasChecklist = false, hasUnchecked = false;
            QStringList tags;
            QSet<QString> seenTags;
            QString plain;
            plain.reserve(text.size());

            for (qsizetype i = at; i < lines.size(); ++i) {
                QStringView line = lines[i];
                if (hasComplexMarkdown(line)) {
                    fallback = true;
                    break;
                }
                if (line == u">")
                    line = {};
                else if (line.startsWith(u"> "))
                    line = line.mid(2);

                qsizetype indent = 0;
                while (indent < line.size() && line[indent] == QLatin1Char(' '))
                    ++indent;
                const QStringView trimmedLead = indent >= 2 ? line.mid(qMin((indent / 2) * 2, qsizetype(16))) : line;

                if (trimmedLead.size() >= 6 && trimmedLead.startsWith(u"- [")
                    && (trimmedLead[3] == QLatin1Char(' ') || trimmedLead[3] == QLatin1Char('x') || trimmedLead[3] == QLatin1Char('X'))
                    && trimmedLead[4] == QLatin1Char(']') && trimmedLead[5] == QLatin1Char(' ')) {
                    hasChecklist = true;
                    if (trimmedLead[3] == QLatin1Char(' '))
                        hasUnchecked = true;
                    line = trimmedLead.mid(6);
                } else if (line.startsWith(u"# ")) {
                    line = line.mid(2);
                } else if (line.startsWith(u"## ")) {
                    line = line.mid(3);
                } else if (line.startsWith(u"### ")) {
                    line = line.mid(4);
                } else if (trimmedLead.startsWith(u"- ") || trimmedLead.startsWith(u"\u2022 ")) {
                    line = trimmedLead.mid(2);
                } else if (!trimmedLead.isEmpty() && trimmedLead[0].isDigit()) {
                    qsizetype d = 0;
                    while (d < trimmedLead.size() && trimmedLead[d].isDigit())
                        ++d;
                    if (d + 1 < trimmedLead.size() && trimmedLead[d] == QLatin1Char('.') && trimmedLead[d + 1] == QLatin1Char(' '))
                        line = trimmedLead.mid(d + 2);
                }

                if (line.contains(QLatin1Char('#')))
                    scanTags(line, tags, seenTags);

                if (i > at)
                    plain.append(QLatin1Char('\n'));
                plain.append(line);

                if (title.isEmpty() || snippet.isEmpty()) {
                    const QString cleaned = line.toString().remove(QChar(0xFFFC)).simplified();
                    if (!cleaned.isEmpty()) {
                        if (title.isEmpty())
                            title = cleaned;
                        else
                            snippet = cleaned;
                    }
                }
            }

            if (fallback) {
                out.append(QVariantMap{
                    {QStringLiteral("fallback"), true},
                    {QStringLiteral("folder"), folder},
                    {QStringLiteral("id"), id},
                    {QStringLiteral("text"), text},
                    {QStringLiteral("stamp"), stamp},
                });
                continue;
            }

            plain.remove(QChar(0xFFFC));
            out.append(QVariantMap{
                {QStringLiteral("folder"), folder},
                {QStringLiteral("id"), id},
                {QStringLiteral("key"), folder + QLatin1Char('/') + id},
                {QStringLiteral("stamp"), stamp},
                {QStringLiteral("created"), created},
                {QStringLiteral("modified"), modified},
                {QStringLiteral("pinned"), pinned},
                {QStringLiteral("deleted"), del},
                {QStringLiteral("from"), from},
                {QStringLiteral("locked"), false},
                {QStringLiteral("lockHint"), QString()},
                {QStringLiteral("lockPayload"), QString()},
                {QStringLiteral("title"), title.isEmpty() ? newNoteStr : title},
                {QStringLiteral("snippet"), snippet.isEmpty() ? noAddTextStr : snippet},
                {QStringLiteral("plain"), plain.toLower()},
                {QStringLiteral("pictures"), emptyList},
                {QStringLiteral("links"), emptyList},
                {QStringLiteral("tags"), tags},
                {QStringLiteral("hasChecklist"), hasChecklist},
                {QStringLiteral("hasUnchecked"), hasUnchecked},
            });
        }
    }
    return out;
}

namespace
{
void appendJsonEscaped(QByteArray &out, QByteArrayView bytes)
{
    out.append('"');
    const char *p = bytes.data();
    const qsizetype n = bytes.size();
    qsizetype run = 0;
    for (qsizetype i = 0; i < n; ++i) {
        const unsigned char c = static_cast<unsigned char>(p[i]);
        if (c >= 0x20 && c != '"' && c != '\\')
            continue;
        if (i > run)
            out.append(p + run, i - run);
        switch (c) {
        case '"': out.append("\\\""); break;
        case '\\': out.append("\\\\"); break;
        case '\n': out.append("\\n"); break;
        case '\r': out.append("\\r"); break;
        case '\t': out.append("\\t"); break;
        case '\b': out.append("\\b"); break;
        case '\f': out.append("\\f"); break;
        default: {
            static const char hex[] = "0123456789abcdef";
            char esc[6] = {'\\', 'u', '0', '0', hex[(c >> 4) & 0xF], hex[c & 0xF]};
            out.append(esc, 6);
            break;
        }
        }
        run = i + 1;
    }
    if (n > run)
        out.append(p + run, n - run);
    out.append('"');
}

void appendJsonString(QByteArray &out, const QString &s)
{
    appendJsonEscaped(out, s.toUtf8());
}

void appendJsonInt(QByteArray &out, qint64 v)
{
    char buf[32];
    const int len = std::snprintf(buf, sizeof(buf), "%lld", static_cast<long long>(v));
    if (len > 0)
        out.append(buf, len);
}

inline qint64 statMtimeMs(const struct stat &st)
{
#ifdef __APPLE__
    return qint64(st.st_mtimespec.tv_sec) * 1000LL + qint64(st.st_mtimespec.tv_nsec) / 1000000LL;
#else
    return qint64(st.st_mtim.tv_sec) * 1000LL + qint64(st.st_mtim.tv_nsec) / 1000000LL;
#endif
}
} // namespace

QString Store::readSummariesJson() const
{
    const QStringList names = folders();
    struct FolderInfo {
        QByteArray path;
        QByteArray utf8;
    };
    std::vector<FolderInfo> folderInfos;
    folderInfos.reserve(static_cast<size_t>(names.size()));
    struct FileJob {
        int folderIdx;
        QByteArray fileName;
    };
    std::vector<FileJob> jobs;
    jobs.reserve(512);
    for (const QString &folder : names) {
        const QByteArray folderPath = QFile::encodeName(dir(folder));
        DIR *dp = ::opendir(folderPath.constData());
        if (!dp)
            continue;
        const int fidx = static_cast<int>(folderInfos.size());
        folderInfos.push_back({folderPath, folder.toUtf8()});
        while (struct dirent *ent = ::readdir(dp)) {
            const char *fname = ent->d_name;
            if (fname[0] == '.')
                continue;
            const size_t flen = std::strlen(fname);
            if (flen <= 3 || std::memcmp(fname + flen - 3, ".md", 3) != 0)
                continue;
            jobs.push_back({fidx, QByteArray(fname, static_cast<qsizetype>(flen))});
        }
        ::closedir(dp);
    }

    if (jobs.empty())
        return QStringLiteral("[]");

    struct NoteRec {
        qint64 modified;
        QByteArray id;
        QByteArray json;
    };

    const QString lockedNoteStr = QCoreApplication::translate("Ambrosia", "Locked Note");
    const QString lockedStr = QCoreApplication::translate("Ambrosia", "Locked");
    const QString newNoteStr = QCoreApplication::translate("Ambrosia", "New Note");
    const QString noAddTextStr = QCoreApplication::translate("Ambrosia", "No additional text");

    auto processRange = [&](size_t begin, size_t end, std::vector<NoteRec> &recs) {
        recs.reserve(end - begin);
        char stackBuf[8192];
        QByteArray heapBuf;
        QByteArray keyBytes;
        QByteArray out;
        out.reserve(512);
        int curFidx = -1;
        int curDfd = -1;

        for (size_t idx = begin; idx < end; ++idx) {
            const FileJob &job = jobs[idx];
            if (job.folderIdx != curFidx) {
                if (curDfd >= 0)
                    ::close(curDfd);
                curFidx = job.folderIdx;
                curDfd = ::open(folderInfos[static_cast<size_t>(curFidx)].path.constData(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
            }
            if (curDfd < 0)
                continue;
            const char *fname = job.fileName.constData();
            const qsizetype flen = job.fileName.size();
            const int fd = ::openat(curDfd, fname, O_RDONLY | O_CLOEXEC);
            if (fd < 0)
                continue;
            struct stat st{};
            if (::fstat(fd, &st) != 0 || !S_ISREG(st.st_mode) || st.st_size > largest) {
                ::close(fd);
                continue;
            }
            const qsizetype fsize = static_cast<qsizetype>(st.st_size);
            char *buf = stackBuf;
            if (fsize > static_cast<qsizetype>(sizeof(stackBuf))) {
                heapBuf.resize(fsize);
                buf = heapBuf.data();
            }
            qsizetype got = 0;
            while (got < fsize) {
                const ssize_t n = ::read(fd, buf + got, static_cast<size_t>(fsize - got));
                if (n <= 0)
                    break;
                got += n;
            }
            ::close(fd);

            const QByteArray &folderUtf8 = folderInfos[static_cast<size_t>(curFidx)].utf8;
            const qint64 stampMs = statMtimeMs(st);
            const QByteArrayView idUtf8(fname, flen - 3);
            QString text = QString::fromUtf8(buf, got);
            if (text.contains(QLatin1Char('\r'))) {
                text.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
                text.replace(QLatin1Char('\r'), QLatin1Char('\n'));
            }
            QList<QStringView> lines = QStringView(text).split(QLatin1Char('\n'));
            if (!lines.isEmpty() && lines.last().isEmpty())
                lines.removeLast();

            qint64 created = stampMs, modified = stampMs, del = 0;
            bool pinned = false, isLocked = false;
            QString from, lockTitle, lockHint;
            qsizetype at = 0;
            if (!lines.isEmpty() && lines[0] == u"---") {
                qsizetype endHdr = 1;
                while (endHdr < lines.size() && lines[endHdr] != u"---")
                    ++endHdr;
                if (endHdr < lines.size()) {
                    for (qsizetype k = 1; k < endHdr; ++k) {
                        const QStringView line = lines[k];
                        const qsizetype colon = line.indexOf(QLatin1Char(':'));
                        if (colon <= 0)
                            continue;
                        const QStringView key = line.left(colon);
                        const QStringView val = line.mid(colon + 1).trimmed();
                        if (key == u"created")
                            created = static_cast<qint64>(parseIsoTimestamp(val, double(created)));
                        else if (key == u"modified")
                            modified = static_cast<qint64>(parseIsoTimestamp(val, double(modified)));
                        else if (key == u"deleted")
                            del = static_cast<qint64>(parseIsoTimestamp(val, double(del)));
                        else if (key == u"pinned")
                            pinned = (val == u"true");
                        else if (key == u"folder")
                            from = val.toString();
                        else if (key == u"locked")
                            isLocked = (val == u"true");
                        else if (key == u"lock-title")
                            lockTitle = val.toString();
                        else if (key == u"lock-hint")
                            lockHint = val.toString();
                    }
                    at = endHdr + 1;
                }
            }

            out.clear();
            if (isLocked) {
                QString lockPayload;
                for (; at < lines.size(); ++at) {
                    const QStringView cand = lines[at].trimmed();
                    if (cand.startsWith(u"v1:")) {
                        lockPayload = cand.toString();
                        break;
                    }
                }
                const QString t = lockTitle.isEmpty() ? lockedNoteStr : lockTitle;
                keyBytes = folderUtf8; keyBytes.append('/'); keyBytes.append(idUtf8.data(), idUtf8.size());
                out.append("{\"folder\":"); appendJsonEscaped(out, folderUtf8);
                out.append(",\"id\":"); appendJsonEscaped(out, idUtf8);
                out.append(",\"key\":"); appendJsonEscaped(out, keyBytes);
                out.append(",\"stamp\":"); appendJsonInt(out, stampMs);
                if (created != stampMs) { out.append(",\"created\":"); appendJsonInt(out, created); }
                if (modified != stampMs) { out.append(",\"modified\":"); appendJsonInt(out, modified); }
                if (pinned) out.append(",\"pinned\":true");
                if (del != 0) { out.append(",\"deleted\":"); appendJsonInt(out, del); }
                if (!from.isEmpty()) { out.append(",\"from\":"); appendJsonString(out, from); }
                out.append(",\"locked\":true,\"lockHint\":"); appendJsonString(out, lockHint);
                out.append(",\"lockPayload\":"); appendJsonString(out, lockPayload);
                out.append(",\"title\":"); appendJsonString(out, t);
                out.append(",\"snippet\":"); appendJsonString(out, lockedStr);
                out.append(",\"plain\":"); appendJsonString(out, lockTitle.toLower());
                out.append('}');
                recs.push_back({modified, QByteArray(idUtf8.data(), idUtf8.size()), out});
                continue;
            }

            bool fallback = false;
            QString title, snippet;
            bool hasChecklist = false, hasUnchecked = false;
            QStringList tags;
            QSet<QString> seenTags;
            QString plain;
            plain.reserve(text.size());

            for (qsizetype i = at; i < lines.size(); ++i) {
                QStringView line = lines[i];
                if (hasComplexMarkdown(line)) {
                    fallback = true;
                    break;
                }
                if (line == u">")
                    line = {};
                else if (line.startsWith(u"> "))
                    line = line.mid(2);

                qsizetype indent = 0;
                while (indent < line.size() && line[indent] == QLatin1Char(' '))
                    ++indent;
                const QStringView trimmedLead = indent >= 2 ? line.mid(qMin((indent / 2) * 2, qsizetype(16))) : line;

                if (trimmedLead.size() >= 6 && trimmedLead.startsWith(u"- [")
                    && (trimmedLead[3] == QLatin1Char(' ') || trimmedLead[3] == QLatin1Char('x') || trimmedLead[3] == QLatin1Char('X'))
                    && trimmedLead[4] == QLatin1Char(']') && trimmedLead[5] == QLatin1Char(' ')) {
                    hasChecklist = true;
                    if (trimmedLead[3] == QLatin1Char(' '))
                        hasUnchecked = true;
                    line = trimmedLead.mid(6);
                } else if (line.startsWith(u"# ")) {
                    line = line.mid(2);
                } else if (line.startsWith(u"## ")) {
                    line = line.mid(3);
                } else if (line.startsWith(u"### ")) {
                    line = line.mid(4);
                } else if (trimmedLead.startsWith(u"- ") || trimmedLead.startsWith(u"\u2022 ")) {
                    line = trimmedLead.mid(2);
                } else if (!trimmedLead.isEmpty() && trimmedLead[0].isDigit()) {
                    qsizetype d = 0;
                    while (d < trimmedLead.size() && trimmedLead[d].isDigit())
                        ++d;
                    if (d + 1 < trimmedLead.size() && trimmedLead[d] == QLatin1Char('.') && trimmedLead[d + 1] == QLatin1Char(' '))
                        line = trimmedLead.mid(d + 2);
                }

                if (line.contains(QLatin1Char('#')))
                    scanTags(line, tags, seenTags);

                if (i > at)
                    plain.append(QLatin1Char('\n'));
                plain.append(line);

                if (title.isEmpty() || snippet.isEmpty()) {
                    const QString cleaned = line.toString().remove(QChar(0xFFFC)).simplified();
                    if (!cleaned.isEmpty()) {
                        if (title.isEmpty())
                            title = cleaned;
                        else
                            snippet = cleaned;
                    }
                }
            }

            if (fallback) {
                out.append("{\"fallback\":true,\"folder\":"); appendJsonEscaped(out, folderUtf8);
                out.append(",\"id\":"); appendJsonEscaped(out, idUtf8);
                out.append(",\"text\":"); appendJsonString(out, text);
                out.append(",\"stamp\":"); appendJsonInt(out, stampMs);
                out.append('}');
                recs.push_back({modified, QByteArray(idUtf8.data(), idUtf8.size()), out});
                continue;
            }

            plain.remove(QChar(0xFFFC));
            keyBytes = folderUtf8; keyBytes.append('/'); keyBytes.append(idUtf8.data(), idUtf8.size());
            out.append("{\"folder\":"); appendJsonEscaped(out, folderUtf8);
            out.append(",\"id\":"); appendJsonEscaped(out, idUtf8);
            out.append(",\"key\":"); appendJsonEscaped(out, keyBytes);
            out.append(",\"stamp\":"); appendJsonInt(out, stampMs);
            if (created != stampMs) { out.append(",\"created\":"); appendJsonInt(out, created); }
            if (modified != stampMs) { out.append(",\"modified\":"); appendJsonInt(out, modified); }
            if (pinned) out.append(",\"pinned\":true");
            if (del != 0) { out.append(",\"deleted\":"); appendJsonInt(out, del); }
            if (!from.isEmpty()) { out.append(",\"from\":"); appendJsonString(out, from); }
            out.append(",\"title\":");
            appendJsonString(out, title.isEmpty() ? newNoteStr : title);
            out.append(",\"snippet\":");
            appendJsonString(out, snippet.isEmpty() ? noAddTextStr : snippet);
            out.append(",\"plain\":"); appendJsonString(out, plain.toLower());
            if (!tags.isEmpty()) {
                out.append(",\"tags\":[");
                for (qsizetype ti = 0; ti < tags.size(); ++ti) {
                    if (ti > 0) out.append(',');
                    appendJsonString(out, tags[ti]);
                }
                out.append(']');
            }
            if (hasChecklist) out.append(",\"hasChecklist\":true");
            if (hasUnchecked) out.append(",\"hasUnchecked\":true");
            out.append('}');
            recs.push_back({modified, QByteArray(idUtf8.data(), idUtf8.size()), out});
        }
        if (curDfd >= 0)
            ::close(curDfd);
    };

    const unsigned hw = std::thread::hardware_concurrency();
    const size_t workers = jobs.size() >= 64 ? std::clamp<size_t>(hw ? hw : 4, 2, 4) : 1;
    std::vector<NoteRec> all;
    all.reserve(jobs.size());
    if (workers <= 1) {
        processRange(0, jobs.size(), all);
    } else {
        std::vector<std::vector<NoteRec>> chunks(workers);
        std::vector<std::thread> threads;
        threads.reserve(workers);
        const size_t per = (jobs.size() + workers - 1) / workers;
        for (size_t t = 0; t < workers; ++t) {
            const size_t b = t * per;
            const size_t e = std::min(jobs.size(), b + per);
            if (b >= e)
                continue;
            threads.emplace_back([&, b, e, t]() { processRange(b, e, chunks[t]); });
        }
        for (auto &th : threads)
            th.join();
        for (auto &c : chunks) {
            for (auto &rec : c)
                all.push_back(std::move(rec));
        }
    }

    // Pre-sort by default Notes order (modified desc, id asc) in native C++ so
    // QML's notes.mjs sorted() hits its O(N) already-sorted fast path on startup.
    std::sort(all.begin(), all.end(), [](const NoteRec &a, const NoteRec &b) {
        if (a.modified != b.modified)
            return a.modified > b.modified;
        return a.id < b.id;
    });

    qsizetype total = 2;
    for (const NoteRec &r : all)
        total += r.json.size() + 1;
    QByteArray out;
    out.reserve(total);
    out.append('[');
    for (size_t i = 0; i < all.size(); ++i) {
        if (i > 0)
            out.append(',');
        out.append(all[i].json);
    }
    out.append(']');
    return QString::fromUtf8(out);
}

QVariantList Store::stamps() const
{
    QVariantList notes;
    const QStringList names = folders();
    for (const QString &folder : names) {
        const QByteArray folderPath = QFile::encodeName(dir(folder));
        DIR *dp = ::opendir(folderPath.constData());
        if (!dp)
            continue;
        const int dfd = ::dirfd(dp);
        while (struct dirent *ent = ::readdir(dp)) {
            const char *fname = ent->d_name;
            if (fname[0] == '.')
                continue;
            const size_t flen = std::strlen(fname);
            if (flen <= 3 || std::memcmp(fname + flen - 3, ".md", 3) != 0)
                continue;
            struct stat st{};
            if (dfd < 0 || ::fstatat(dfd, fname, &st, 0) != 0 || !S_ISREG(st.st_mode) || st.st_size > largest)
                continue;
            const QString id = QFile::decodeName(QByteArray(fname, static_cast<qsizetype>(flen - 3)));
            notes.append(QVariantMap{
                {QStringLiteral("folder"), folder},
                {QStringLiteral("id"), id},
                {QStringLiteral("stamp"), statMtimeMs(st)},
            });
        }
        ::closedir(dp);
    }
    return notes;
}

double Store::stampOf(const QString &folder, const QString &id) const
{
    const QString path = file(folder, id);
    const QFileInfo info(path);
    return path.isEmpty() || !info.exists() ? 0 : double(info.lastModified().toMSecsSinceEpoch());
}

QVariantMap Store::one(const QString &folder, const QString &id) const
{
    const QString path = file(folder, id);
    const QFileInfo info(path);
    QFile source(path);
    if (path.isEmpty() || !info.isFile() || info.size() > largest || !source.open(QIODevice::ReadOnly))
        return {};
    const QByteArray raw = source.read(largest + 1);
    if (raw.size() > largest)
        return {};
    return {
        {QStringLiteral("text"), QString::fromUtf8(raw)},
        {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
    };
}

bool Store::write(const QString &folder, const QString &id, const QString &text)
{
    const QString rawPath = file(folder, id);
    if (rawPath.isEmpty() || !QDir().mkpath(dir(folder)))
        return false;
    const QString path = DocMeta::resolveSaveTarget(rawPath);
    if (DocMeta::isLocked(path))
        return false;
    // Whole or not at all: a note is never left half written.
    QSaveFile target(path);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray bytes = text.toUtf8();
    if (target.write(bytes) != bytes.size() || !target.flush()
        || (target.handle() >= 0 && ::fsync(target.handle()) != 0)) {
        target.cancelWriting();
        return false;
    }
    if (!target.commit())
        return false;
    DocMeta::fsyncParentDir(path);
    return true;
}

bool Store::move(const QString &id, const QString &from, const QString &to)
{
    const QString source = file(from, id), target = file(to, id);
    if (source.isEmpty() || target.isEmpty() || !QFileInfo(source).isFile() || QFileInfo::exists(target) || QFileInfo(target).isSymLink() || !QDir().mkpath(dir(to)))
        return false;
    return QFile::rename(source, target);
}

bool Store::remove(const QString &folder, const QString &id)
{
    const QString path = file(folder, id);
    return !path.isEmpty() && (!QFile::exists(path) || QFile::remove(path));
}

bool Store::createFolder(const QString &name)
{
    const QString path = dir(name);
    if (path.isEmpty() || QFileInfo::exists(path))
        return false;
    const bool ok = QDir().mkpath(path);
    if (ok)
        watch();
    return ok;
}

bool Store::renameFolder(const QString &from, const QString &to)
{
    const QString source = dir(from), target = dir(to);
    if (source.isEmpty() || target.isEmpty() || from == home || from == deleted || to == deleted
        || to.startsWith(from + QLatin1Char('/')) || QFileInfo::exists(target))
        return false;
    QDir().mkpath(QFileInfo(target).absolutePath());
    const bool ok = QDir().rename(source, target);
    if (ok)
        watch();
    return ok;
}

int Store::prune(const QStringList &used)
{
    const QDir dir(attachments());
    if (!dir.exists())
        return 0;
    int gone = 0;
    const QDateTime old = QDateTime::currentDateTime().addDays(-1);
    const QFileInfoList files = dir.entryInfoList(QDir::Files | QDir::Hidden);
    for (const QFileInfo &info : files) {
        if (used.contains(info.fileName()) || info.lastModified() > old)
            continue;
        if (QFile::remove(info.absoluteFilePath()))
            ++gone;
    }
    return gone;
}

bool Store::removeFolder(const QString &name)
{
    const QString path = dir(name);
    if (path.isEmpty() || name == home || name == deleted)
        return false;
    // rmdir: it goes only if nothing is in it.
    const bool ok = QDir().rmdir(path);
    if (ok)
        watch();
    return ok;
}

QVariantList Store::smartFolders() const
{
    const QString path = m_root + QStringLiteral("/.smart-folders.json");
    QFile f(path);
    if (!QFileInfo(path).isFile() || !f.open(QIODevice::ReadOnly) || f.size() > (4 << 20))
        return {};
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(4 << 20), &err);
    return (err.error == QJsonParseError::NoError && doc.isArray()) ? doc.array().toVariantList() : QVariantList{};
}

bool Store::saveSmartFolders(const QVariantList &list)
{
    const QString path = m_root + QStringLiteral("/.smart-folders.json");
    const QFileInfo fi(path);
    if (fi.exists()) {
        constexpr qint64 kMaxBytes = 4 << 20;
        QFile in(path);
        if (!fi.isFile() || fi.size() > kMaxBytes || !in.open(QIODevice::ReadOnly))
            return false;
        const QByteArray raw = in.read(kMaxBytes + 1);
        if (raw.size() > kMaxBytes)
            return false;
        QJsonParseError err{};
        const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
        if (err.error != QJsonParseError::NoError || !doc.isArray())
            return false;
    }
    const QString targetPath = DocMeta::resolveSaveTarget(path);
    if (DocMeta::isLocked(targetPath))
        return false;
    QSaveFile target(targetPath);
    if (!target.open(QIODevice::WriteOnly))
        return false;
    target.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray bytes = QJsonDocument(QJsonArray::fromVariantList(list)).toJson(QJsonDocument::Indented);
    if (target.write(bytes) != bytes.size() || !target.flush()
        || (target.handle() >= 0 && ::fsync(target.handle()) != 0)) {
        target.cancelWriting();
        return false;
    }
    if (!target.commit())
        return false;
    DocMeta::fsyncParentDir(targetPath);
    return true;
}

QString Store::encryptNote(const QString &plaintext, const QString &password) const
{
    return NoteCrypto::encryptNote(plaintext, password);
}

QVariantMap Store::decryptNote(const QString &payload, const QString &password) const
{
    QString text;
    if (!NoteCrypto::decryptNote(payload, password, &text))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("text"), QString()}};
    return {{QStringLiteral("ok"), true}, {QStringLiteral("text"), text}};
}

bool Store::writeExternalFile(const QUrl &target, const QString &text) const
{
    const QString path = target.isLocalFile() ? target.toLocalFile()
        : (target.scheme().isEmpty() ? target.toString() : QString());
    if (path.isEmpty() || QFileInfo(path).isDir())
        return false;
    QDir().mkpath(QFileInfo(path).absolutePath());
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly))
        return false;
    const QByteArray bytes = text.toUtf8();
    if (out.write(bytes) != bytes.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

QVariantMap Store::readExternalFile(const QString &path) const
{
    const QFileInfo info(path);
    if (!info.exists() || !info.isFile())
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file could not be read.")}};
    if (info.size() > largest)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file is too large to import into Notes.")}};
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file could not be read.")}};
    const QByteArray bytes = f.read(largest + 1);
    if (bytes.size() > largest)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file is too large to import into Notes.")}};
    const auto marked = QStringConverter::encodingForData(bytes);
    const bool isWideBom = marked.has_value()
        && (*marked == QStringConverter::Utf16 || *marked == QStringConverter::Utf16LE
            || *marked == QStringConverter::Utf16BE || *marked == QStringConverter::Utf32
            || *marked == QStringConverter::Utf32LE || *marked == QStringConverter::Utf32BE);
    if (bytes.contains('\0') && !isWideBom)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file isn’t in a format that Notes can import.")}};
    QStringDecoder decoder(marked.value_or(QStringConverter::Utf8));
    QString raw = decoder.decode(bytes);
    if (decoder.hasError()) {
        if (isWideBom)
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file isn’t in a format that Notes can import.")}};
        raw = QString::fromLatin1(bytes);
    }
    if (raw.contains(QChar(0)))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), tr("The file isn’t in a format that Notes can import.")}};
    const QString ext = info.suffix().toLower();
    QString markdown = raw;
    if (ext == QLatin1String("html") || ext == QLatin1String("htm")) {
        QTextDocument doc;
        doc.setHtml(raw);
        markdown = doc.toMarkdown();
    }
    return {
        {QStringLiteral("ok"), true},
        {QStringLiteral("name"), info.completeBaseName()},
        {QStringLiteral("text"), markdown},
    };
}
