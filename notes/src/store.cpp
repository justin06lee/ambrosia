#include "store.h"
#include "crypto.h"
#include "../../kit/docmeta.h"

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
    watch();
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
        const QDir::Filters filters = rel.isEmpty()
            ? (QDir::Dirs | QDir::NoDotAndDotDot | QDir::Hidden | QDir::NoSymLinks)
            : (QDir::Dirs | QDir::NoDotAndDotDot | QDir::NoSymLinks);
        const QStringList found = QDir(base).entryList(filters, QDir::Name);
        for (const QString &seg : found) {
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
                const QString t = lockTitle.isEmpty() ? QStringLiteral("Locked Note") : lockTitle;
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
                    {QStringLiteral("snippet"), QStringLiteral("Locked")},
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
                {QStringLiteral("title"), title.isEmpty() ? QStringLiteral("New Note") : title},
                {QStringLiteral("snippet"), snippet.isEmpty() ? QStringLiteral("No additional text") : snippet},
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

QVariantList Store::stamps() const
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
            notes.append(QVariantMap{
                {QStringLiteral("folder"), folder},
                {QStringLiteral("id"), info.completeBaseName()},
                {QStringLiteral("stamp"), info.lastModified().toMSecsSinceEpoch()},
            });
        }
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
    int gone = 0;
    const QDateTime old = QDateTime::currentDateTime().addDays(-1);
    const QFileInfoList files = QDir(attachments()).entryInfoList(QDir::Files | QDir::Hidden);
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
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file could not be read.")}};
    if (info.size() > largest)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file is too large to import into Notes.")}};
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file could not be read.")}};
    const QByteArray bytes = f.read(largest + 1);
    if (bytes.size() > largest)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file is too large to import into Notes.")}};
    const auto marked = QStringConverter::encodingForData(bytes);
    const bool isWideBom = marked.has_value()
        && (*marked == QStringConverter::Utf16 || *marked == QStringConverter::Utf16LE
            || *marked == QStringConverter::Utf16BE || *marked == QStringConverter::Utf32
            || *marked == QStringConverter::Utf32LE || *marked == QStringConverter::Utf32BE);
    if (bytes.contains('\0') && !isWideBom)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that Notes can import.")}};
    QStringDecoder decoder(marked.value_or(QStringConverter::Utf8));
    QString raw = decoder.decode(bytes);
    if (decoder.hasError()) {
        if (isWideBom)
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that Notes can import.")}};
        raw = QString::fromLatin1(bytes);
    }
    if (raw.contains(QChar(0)))
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("The file isn’t in a format that Notes can import.")}};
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
