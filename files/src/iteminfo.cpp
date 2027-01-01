#include "iteminfo.h"
#include "app.h"
#include "applyprivs.h"
#include "metadata.h"
#include "format.h"
#include "prefs.h"
#include "tags.h"
#include "thumbnailer.h"

#include <KApplicationTrader>
#include <KDesktopFile>

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImageReader>
#include <QLocale>
#include <QMimeDatabase>
#include <QPointer>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QSysInfo>
#include <QThreadPool>

#include <cerrno>
#include <cstring>
#include <string>
#include <vector>

#include <dirent.h>
#include <fcntl.h>
#include <grp.h>
#include <pwd.h>
#include <sys/stat.h>
#include <sys/sysmacros.h>
#include <sys/xattr.h>
#include <unistd.h>

namespace {

const char commentKey[] = "user.xdg.comment";
const char stationeryKey[] = "user.ambrosia.stationery";
const char hideExtensionKey[] = "user.ambrosia.hide_extension";

// Where a URL's item is on this computer: its own path, or for the home
// Trash (trash:/0-name/...), the file KIO keeps it in.
QString localPath(const QUrl &url)
{
    if (url.isLocalFile())
        return url.toLocalFile();
    if (url.scheme() == QLatin1String("trash") && url.path().startsWith(QLatin1String("/0-"))) {
        QString data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
        if (data.isEmpty())
            data = QDir::homePath() + QLatin1String("/.local/share");
        const QString trashDir = QDir::cleanPath(data + QLatin1String("/Trash/files"));
        const QString rel = url.path().mid(3);
        if (rel.isEmpty() || rel.contains(QChar(0)))
            return {};
        const QString joined = QDir::cleanPath(trashDir + QLatin1Char('/') + rel);
        if (!joined.startsWith(trashDir + QLatin1Char('/')))
            return {};
        return joined;
    }
    return {};
}

// Opens a regular file to read without marking it read: what a preview reads
// mustn't change when it was last opened (O_NOATIME, for one's own files).
// O_NONBLOCK guarantees a FIFO/device raced between statx and open never hangs the UI thread.
bool openQuietly(QFile &file, const QByteArray &native)
{
    int fd = ::open(native.constData(), O_RDONLY | O_CLOEXEC | O_NONBLOCK | O_NOATIME);
    if (fd < 0 && errno == EPERM)
        fd = ::open(native.constData(), O_RDONLY | O_CLOEXEC | O_NONBLOCK);
    if (fd < 0)
        return false;
    struct stat st;
    if (::fstat(fd, &st) != 0 || !S_ISREG(st.st_mode)) {
        ::close(fd);
        return false;
    }
    if (!file.open(fd, QIODevice::ReadOnly, QFileDevice::AutoCloseHandle)) {
        ::close(fd);
        return false;
    }
    return true;
}

QString privilege(bool read, bool write)
{
    if (read && write)
        return QStringLiteral("Read & Write");
    if (read)
        return QStringLiteral("Read only");
    if (write)
        return QStringLiteral("Write only (Drop Box)");
    return QStringLiteral("No Access");
}

QString privilegeLabel(bool read, bool write)
{
    if (read && write)
        return QCoreApplication::translate("Ambrosia", "Read & Write");
    if (read)
        return QCoreApplication::translate("Ambrosia", "Read only");
    if (write)
        return QCoreApplication::translate("Ambrosia", "Write only (Drop Box)");
    return QCoreApplication::translate("Ambrosia", "No Access");
}

QString items(qint64 count)
{
    return count == 1
        ? QCoreApplication::translate("Ambrosia", "1 item")
        : QCoreApplication::translate("Ambrosia", "%1 items").arg(QLocale().toString(count));
}

}

// A folder's count, made on a worker thread and read by the timer.
struct ItemInfo::Count {
    std::atomic<qint64> bytes{0}, disk{0}, items{0};
    std::atomic<bool> cancel{false}, done{false};
};

// Recursive privilege application, run off the GUI thread and polled safely.
struct ItemInfo::ApplyState {
    std::atomic<int> done{0}, total{0}, updated{0}, failed{0};
    std::atomic<bool> cancel{false}, finished{false};
};

ItemInfo::ItemInfo(QObject *parent)
    : QObject(parent)
{
    m_settle.setSingleShot(true);
    m_settle.setInterval(100);
    connect(&m_settle, &QTimer::timeout, this, &ItemInfo::follow);
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, &m_settle, qOverload<>(&QTimer::start));
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, &m_settle, qOverload<>(&QTimer::start));
    connect(Tags::instance(), &Tags::changed, this, [this](const QList<QUrl> &urls) {
        if (urls.contains(m_url)) {
            m_tags = Tags::read(localPath(m_url));
            Q_EMIT changed();
        }
    });
    connect(Prefs::instance(), &Prefs::showAllExtensionsChanged, this, &ItemInfo::changed);
    connect(Prefs::instance(), &Prefs::hideExtensionChanged, this, [this](const QUrl &url) {
        if (url == m_url) {
            m_hideExtension = Format::hasHiddenExtensionAttr(localPath(m_url));
            Q_EMIT changed();
        }
    });
    m_progress.setInterval(150);
    connect(&m_progress, &QTimer::timeout, this, [this] {
        if (!m_count)
            return;
        m_bytes = m_count->bytes;
        m_disk = m_count->disk;
        m_items = m_count->items;
        if (m_count->done)
            m_progress.stop();
        Q_EMIT sizeChanged();
    });
    m_applyPoll.setInterval(50);
    connect(&m_applyPoll, &QTimer::timeout, this, [this] {
        if (!m_apply)
            return;
        const int total = m_apply->total.load();
        const int done = m_apply->done.load();
        const bool fin = m_apply->finished.load();
        m_applyProgress = total > 0 ? std::clamp(double(done) / double(total), 0.0, 1.0) : (fin ? 1.0 : 0.0);
        if (fin) {
            const int updated = m_apply->updated.load();
            const int failed = m_apply->failed.load();
            m_applyPoll.stop();
            m_apply.reset();
            m_applying = false;
            Q_EMIT applyPrivilegesChanged();
            Q_EMIT applyPrivilegesFinished(updated, failed);
            return;
        }
        Q_EMIT applyPrivilegesChanged();
    });
}

ItemInfo::~ItemInfo()
{
    stopCounting();
    // Do NOT silently cancel an in-flight Apply to enclosed items when Get Info closes:
    // detach polling and let the worker finish (and alert via App::tell if anything fails).
    m_applyPoll.stop();
    m_apply.reset();
}

void ItemInfo::setUrl(const QUrl &url)
{
    if (url == m_url)
        return;
    m_url = url;
    read(true);
    watch();
    Q_EMIT urlChanged();
}

void ItemInfo::refresh()
{
    read(true);
}

bool ItemInfo::setDefaultApp(const QString &desktopId)
{
    if (desktopId.isEmpty() || m_mimeType.isEmpty()
        || desktopId.startsWith(QLatin1Char('-')) || desktopId.contains(QLatin1Char('/'))
        || desktopId.contains(QLatin1Char('\\')) || desktopId.contains(QChar(0))
        || m_mimeType.startsWith(QLatin1Char('-')) || m_mimeType.contains(QChar(0)))
        return false;
    QProcess proc;
    proc.start(QStringLiteral("xdg-mime"), {QStringLiteral("default"), desktopId, m_mimeType});
    if (!proc.waitForStarted(3000))
        return false;
    if (!proc.waitForFinished(10000)) {
        proc.kill();
        proc.waitForFinished(1000);
        return false;
    }
    if (proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0)
        return false;
    read(false);
    return true;
}

bool ItemInfo::setPrivilege(int who, const QString &priv)
{
    if (!m_url.isLocalFile() || who < 0 || who > 2)
        return false;
    const QString path = m_url.toLocalFile();
    const QByteArray native = QFile::encodeName(path);
    if (native.isEmpty())
        return false;
    struct stat st;
    if (::stat(native.constData(), &st) != 0)
        return false;

    const bool wantRead = priv == QLatin1String("Read & Write") || priv == QLatin1String("Read only");
    const bool wantWrite = priv == QLatin1String("Read & Write") || priv == QLatin1String("Write only (Drop Box)");
    mode_t mode = st.st_mode & 07777;
    const mode_t rBit = who == 0 ? S_IRUSR : who == 1 ? S_IRGRP : S_IROTH;
    const mode_t wBit = who == 0 ? S_IWUSR : who == 1 ? S_IWGRP : S_IWOTH;
    const mode_t xBit = who == 0 ? S_IXUSR : who == 1 ? S_IXGRP : S_IXOTH;

    mode = wantRead ? (mode | rBit) : (mode & ~rBit);
    mode = wantWrite ? (mode | wBit) : (mode & ~wBit);
    if (S_ISDIR(st.st_mode))
        mode = (wantRead || wantWrite) ? (mode | xBit) : (mode & ~xBit);

    if (::chmod(native.constData(), mode) != 0)
        return false;
    read(false);
    return true;
}

void ItemInfo::applyToEnclosed()
{
    if (m_applying || !m_isDir || !m_canChmod || !m_url.isLocalFile())
        return;
    const QByteArray native = QFile::encodeName(m_url.toLocalFile());
    if (native.isEmpty())
        return;
    auto state = std::make_shared<ApplyState>();
    m_apply = state;
    m_applying = true;
    m_applyProgress = 0.0;
    Q_EMIT applyPrivilegesChanged();
    m_applyPoll.start();
    const std::string root = native.toStdString();
    const QString folderName = m_name;
    QPointer<ItemInfo> self(this);
    QThreadPool::globalInstance()->start([state, root, folderName, self] {
        const auto res = ambrosia::files::applyPermissionsToEnclosed(
            root,
            &state->cancel,
            [&](int done, int total) {
                state->total.store(total);
                state->done.store(done);
            });
        state->updated.store(res.updated);
        state->failed.store(res.failed);
        state->finished.store(true);
        // If Get Info closed before completion and any item failed, still alert the user.
        if (!res.cancelled && res.failed > 0 && !self) {
            const int failedCount = res.failed;
            QMetaObject::invokeMethod(QCoreApplication::instance(), [folderName, failedCount] {
                const QString msg = failedCount == 1
                    ? QCoreApplication::translate("Ambrosia", "1 enclosed item in “%1” couldn’t be changed.").arg(folderName)
                    : QCoreApplication::translate("Ambrosia", "%1 enclosed items in “%2” couldn’t be changed.").arg(failedCount).arg(folderName);
                App::tell({{QStringLiteral("heading"), QCoreApplication::translate("Ambrosia", "Some permissions couldn’t be applied.")},
                           {QStringLiteral("detail"), msg}});
            }, Qt::QueuedConnection);
        }
    });
}

void ItemInfo::cancelApplyToEnclosed()
{
    stopApplying();
}

void ItemInfo::stopApplying()
{
    if (m_apply)
        m_apply->cancel.store(true);
    m_apply.reset();
    m_applyPoll.stop();
    if (m_applying) {
        m_applying = false;
        m_applyProgress = 0.0;
        Q_EMIT applyPrivilegesChanged();
    }
}

void ItemInfo::read(bool recount)
{
    if (recount) {
        stopCounting();
        m_bytes = m_disk = m_items = -1;
    }
    m_exists = false;
    m_isDir = false;
    m_dev = m_ino = 0;
    m_where.clear();
    m_created = m_modified = m_modifiedShort = m_modifiedSeconds = m_opened = QStringLiteral("--");
    m_appName.clear();
    m_appIcon.clear();
    m_appId.clear();
    m_mimeType.clear();
    m_openWithApps.clear();
    m_canChmod = false;
    m_entryName.clear();
    m_entryIcon.clear();
    m_comment.clear();
    m_locked = false;
    m_stationery = false;
    m_hideExtension = false;
    m_tags.clear();
    m_access.clear();
    m_permissions.clear();
    m_preview = QStringLiteral("generic");
    m_text.clear();
    m_pictureSize = QSize();
    m_details.clear();

    const QString path = localPath(m_url);
    m_fileUrl = path.isEmpty() ? QUrl() : QUrl::fromLocalFile(path);
    const QByteArray native = QFile::encodeName(path);
    m_name = m_url.path() == QLatin1String("/") && m_url.isLocalFile() ? QSysInfo::machineHostName() : m_url.fileName();
    // An item at the Trash's top is trash:/0-name (the trash's number, then
    // the name): Quick Look and Get Info show the name alone, as Finder does.
    if (m_url.scheme() == QLatin1String("trash") && m_url.path().count(QLatin1Char('/')) == 1) {
        static const QRegularExpression trashNumber(QStringLiteral("^\\d+-"));
        m_name.remove(trashNumber);
    }
    struct statx sx;
    if (path.isEmpty() || statx(AT_FDCWD, native.constData(), 0, STATX_BASIC_STATS | STATX_BTIME, &sx) != 0) {
        m_kind = Format::kind(m_name, false);
        m_badge = Format::badge(m_name, false);
        Q_EMIT changed();
        Q_EMIT sizeChanged();
        return;
    }
    m_exists = true;
    m_dev = makedev(sx.stx_dev_major, sx.stx_dev_minor);
    m_ino = sx.stx_ino;
    m_mtime = sx.stx_mtime.tv_sec * 1000000000LL + sx.stx_mtime.tv_nsec;
    m_package = S_ISDIR(sx.stx_mode) && Format::isPackage(m_name);
    m_isDir = S_ISDIR(sx.stx_mode) && !m_package;
    m_kind = Format::kind(m_name, m_isDir);
    m_badge = Format::badge(m_name, m_isDir);
    if (sx.stx_mask & STATX_BTIME)
        m_created = Format::longDate(sx.stx_btime.tv_sec);
    m_modified = Format::longDate(sx.stx_mtime.tv_sec);
    m_modifiedShort = Format::date(sx.stx_mtime.tv_sec, 1);
    m_modifiedSeconds = Format::secondsDate(sx.stx_mtime.tv_sec);
    m_opened = Format::longDate(sx.stx_atime.tv_sec);

    // From the computer down to the folder it is in: the path bar's names.
    if (m_url.scheme() == QLatin1String("trash")) {
        m_where = tr("Trash");
    } else if (path != QLatin1String("/")) {
        QStringList parts{QSysInfo::machineHostName()};
        parts += QFileInfo(path).absolutePath().split(QLatin1Char('/'), Qt::SkipEmptyParts);
        m_where = parts.join(QStringLiteral(" ▸ "));
    }

    if (m_isDir || m_package) {
        if (recount)
            countFolder();
        // (A package opens in TextEdit: App::openFile.)
        const KService::Ptr app = m_package ? KService::serviceByDesktopName(QStringLiteral("org.ambrosia.textedit")) : KService::Ptr();
        if (app) {
            m_appName = app->name();
            m_appIcon = app->icon();
        }
        if (m_package && Thumbnailer::isDocument(m_name))
            m_preview = QStringLiteral("page");
    } else {
        m_bytes = qint64(sx.stx_size);
        m_disk = qint64(sx.stx_blocks) * 512;
        QFile file;
        const bool readable = S_ISREG(sx.stx_mode) && openQuietly(file, native);
        static const QMimeDatabase mimes;
        const QMimeType mime = readable ? mimes.mimeTypeForFileNameAndData(path, &file)
                                        : mimes.mimeTypeForFile(path, QMimeDatabase::MatchExtension);
        const bool isPdf = mime.name() == u"application/pdf";
        static const QList<QByteArray> pictures = QImageReader::supportedMimeTypes();
        constexpr qint64 kMaxImageProbeBytes = 200LL << 20;
        if (readable && !isPdf && m_bytes > 0 && m_bytes <= kMaxImageProbeBytes
            && pictures.contains(mime.name().toLatin1())) {
            file.seek(0);
            QImageReader reader(&file);
            reader.setAutoTransform(true);
            m_pictureSize = reader.size();
            if (reader.transformation() & QImageIOHandler::TransformationRotate90)
                m_pictureSize.transpose();
            if (m_pictureSize.isValid())
                m_preview = QStringLiteral("image");
        }
        // An application's desktop entry stands for the application: its
        // name and icon, not the entry's text.
        if (KDesktopFile::isDesktopFile(path)) {
            const KDesktopFile entry(path);
            if (entry.hasApplicationType()) {
                m_entryName = entry.readName();
                m_entryIcon = entry.readIcon();
            }
        }
        const bool isAudio = mime.name().startsWith(u"audio/");
        const bool isVideo = mime.name().startsWith(u"video/");
        if (readable && (m_pictureSize.isValid() || isPdf || isAudio || isVideo)) {
            for (const Metadata::Row &row : Metadata::read(file, m_name, m_pictureSize))
                m_details.append(QVariantMap{{QStringLiteral("label"), row.label}, {QStringLiteral("value"), row.value},
                                             {QStringLiteral("more"), row.more}});
        }
        if (readable && !m_pictureSize.isValid() && !isPdf) {
            if (Thumbnailer::isDocument(m_name)) {
                // (Before text: rich text is text of a kind, shown as its page.)
                m_preview = QStringLiteral("page");
            } else if (isVideo) {
                m_preview = QStringLiteral("video");
            } else if (isAudio) {
                m_preview = QStringLiteral("audio");
            } else if (m_entryName.isEmpty() && mime.inherits(QStringLiteral("text/plain"))) {
                m_preview = QStringLiteral("text");
                file.seek(0);
                const QByteArray raw = file.read(128 * 1024);
                if (const auto enc = QStringConverter::encodingForData(raw)) {
                    QStringDecoder dec(*enc);
                    m_text = dec(raw);
                } else {
                    QStringDecoder utf8(QStringConverter::Utf8);
                    QString decoded = utf8(raw);
                    m_text = utf8.hasError() ? QString::fromLatin1(raw) : decoded;
                }
            }
        }
        m_mimeType = mime.name();
        if (const KService::Ptr app = KApplicationTrader::preferredService(mime.name())) {
            m_appName = app->name();
            m_appIcon = app->icon();
            m_appId = app->storageId();
        }
        QSet<QString> seenApps;
        const KService::List offered = KApplicationTrader::queryByMimeType(mime.name());
        for (const KService::Ptr &svc : offered) {
            if (!svc || svc->storageId().isEmpty() || seenApps.contains(svc->storageId()))
                continue;
            seenApps.insert(svc->storageId());
            m_openWithApps.append(QVariantMap{
                {QStringLiteral("id"), svc->storageId()},
                {QStringLiteral("name"), svc->name()},
                {QStringLiteral("icon"), svc->icon()},
            });
        }
    }

    char value[4096];
    const ssize_t got = getxattr(native.constData(), commentKey, value, sizeof value);
    if (got > 0) {
        m_comment = QString::fromUtf8(value, got);
    } else if (got < 0 && errno == ERANGE) {
        const ssize_t need = getxattr(native.constData(), commentKey, nullptr, 0);
        if (need > 0 && need <= 1024 * 1024) {
            QByteArray big(need, Qt::Uninitialized);
            const ssize_t again = getxattr(native.constData(), commentKey, big.data(), big.size());
            if (again > 0)
                m_comment = QString::fromUtf8(big.constData(), again);
        }
    }
    char statVal[8];
    const ssize_t statGot = getxattr(native.constData(), stationeryKey, statVal, sizeof statVal);
    m_stationery = statGot > 0 && statVal[0] == '1';
    m_hideExtension = Format::hasHiddenExtensionAttr(path);
    m_tags = Tags::read(path);

    const passwd *owner = getpwuid(sx.stx_uid);
    const group *grp = getgrgid(sx.stx_gid);
    const uint mode = sx.stx_mode;
    m_locked = (mode & S_IWUSR) == 0;
    m_canChmod = m_url.isLocalFile() && sx.stx_uid == getuid();
    QString ownerName = owner ? QString::fromLocal8Bit(owner->pw_name) : QString::number(sx.stx_uid);
    if (sx.stx_uid == getuid())
        ownerName = tr("%1 (Me)").arg(ownerName);
    m_permissions = {
        QVariantMap{{QStringLiteral("who"), 0}, {QStringLiteral("name"), ownerName},
                    {QStringLiteral("privilege"), privilege(mode & S_IRUSR, mode & S_IWUSR)},
                    {QStringLiteral("privilegeLabel"), privilegeLabel(mode & S_IRUSR, mode & S_IWUSR)}},
        QVariantMap{{QStringLiteral("who"), 1}, {QStringLiteral("name"), grp ? QString::fromLocal8Bit(grp->gr_name) : QString::number(sx.stx_gid)},
                    {QStringLiteral("privilege"), privilege(mode & S_IRGRP, mode & S_IWGRP)},
                    {QStringLiteral("privilegeLabel"), privilegeLabel(mode & S_IRGRP, mode & S_IWGRP)}},
        QVariantMap{{QStringLiteral("who"), 2}, {QStringLiteral("name"), tr("everyone")},
                    {QStringLiteral("privilege"), privilege(mode & S_IROTH, mode & S_IWOTH)},
                    {QStringLiteral("privilegeLabel"), privilegeLabel(mode & S_IROTH, mode & S_IWOTH)}},
    };
    const bool canRead = ::access(native.constData(), R_OK) == 0;
    const bool canWrite = ::access(native.constData(), W_OK) == 0;
    m_access = canRead && canWrite ? tr("You can read and write")
        : canRead                  ? tr("You can only read")
        : canWrite                 ? tr("You can only write")
                                   : tr("You have no access");
    Q_EMIT changed();
    Q_EMIT sizeChanged();
}

void ItemInfo::watch()
{
    if (const QStringList old = m_watcher.files() + m_watcher.directories(); !old.isEmpty())
        m_watcher.removePaths(old);
    const QString path = localPath(m_url);
    if (path.isEmpty() || !m_exists)
        return;
    QStringList paths{path};
    if (path != QLatin1String("/"))
        paths << QFileInfo(path).absolutePath();
    m_watcher.addPaths(paths);
}

// Something changed where the item is: read it again, or find it under its
// new name in the same folder (a rename, an undo); if it has gone, say so.
void ItemInfo::follow()
{
    const QString path = localPath(m_url);
    if (path.isEmpty())
        return;
    struct stat st;
    if (stat(QFile::encodeName(path).constData(), &st) == 0 && st.st_dev == m_dev && st.st_ino == m_ino) {
        // A folder is counted again only when its own items changed, not
        // when the folder around it did.
        const qint64 mtime = st.st_mtim.tv_sec * 1000000000LL + st.st_mtim.tv_nsec;
        read(!(m_isDir || m_package) || mtime != m_mtime);
        watch();
        return;
    }
    const QString dir = QFileInfo(path).absolutePath();
    if (DIR *d = opendir(QFile::encodeName(dir).constData())) {
        const int fd = dirfd(d);
        while (const dirent *e = readdir(d)) {
            if (e->d_ino != m_ino)
                continue;
            if (fstatat(fd, e->d_name, &st, 0) == 0 && st.st_dev == m_dev && st.st_ino == m_ino) {
                const QString name = QFile::decodeName(e->d_name);
                closedir(d);
                QUrl next = m_url.adjusted(QUrl::RemoveFilename);
                next.setPath(next.path() + name);
                setUrl(next);
                return;
            }
        }
        closedir(d);
    }
    if (m_exists) {
        m_exists = false;
        Q_EMIT changed();
    }
}

void ItemInfo::countFolder()
{
    const QByteArray root = QFile::encodeName(localPath(m_url));
    if (root.isEmpty())
        return;
    const dev_t dev = dev_t(m_dev);
    auto count = std::make_shared<Count>();
    m_count = count;
    QThreadPool::globalInstance()->start([count, root, dev] {
        std::vector<std::string> folders{root.toStdString()};
        QSet<quint64> seenDirs;
        while (!folders.empty() && !count->cancel) {
            const std::string folder = std::move(folders.back());
            folders.pop_back();
            // Counting isn't opening: the folders keep their access times.
            int fd = ::open(folder.c_str(), O_RDONLY | O_DIRECTORY | O_CLOEXEC | O_NOATIME);
            if (fd < 0 && errno == EPERM)
                fd = ::open(folder.c_str(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
            if (fd < 0)
                continue;
            struct stat dirSt;
            if (::fstat(fd, &dirSt) != 0 || seenDirs.contains(quint64(dirSt.st_ino))) {
                ::close(fd);
                continue;
            }
            seenDirs.insert(quint64(dirSt.st_ino));
            DIR *d = fdopendir(fd);
            if (!d) {
                ::close(fd);
                continue;
            }
            while (const dirent *e = readdir(d)) {
                if (count->cancel)
                    break;
                if (e->d_name[0] == '.' && (e->d_name[1] == 0 || (e->d_name[1] == '.' && e->d_name[2] == 0)))
                    continue;
                struct stat st;
                if (fstatat(fd, e->d_name, &st, AT_SYMLINK_NOFOLLOW) != 0)
                    continue;
                count->items += 1;
                count->disk += qint64(st.st_blocks) * 512;
                if (S_ISDIR(st.st_mode)) {
                    if (st.st_dev == dev) { // other disks mounted inside aren't counted
                        const std::string child = folder == "/" ? ('/' + std::string(e->d_name)) : (folder + '/' + e->d_name);
                        folders.push_back(child);
                    }
                } else {
                    count->bytes += st.st_size;
                }
            }
            closedir(d);
        }
        count->done = true;
    });
    m_progress.start();
}

void ItemInfo::stopCounting()
{
    if (m_count)
        m_count->cancel = true;
    m_count.reset();
    m_progress.stop();
}

QString ItemInfo::size() const
{
    return m_bytes < 0 ? QStringLiteral("--") : Format::size(m_bytes);
}

QString ItemInfo::sizeDetail() const
{
    if (m_bytes < 0)
        return QStringLiteral("--");
    QString text = Format::bytes(m_bytes);
    if (m_disk >= 0)
        text = tr("%1 (%2 on disk)").arg(text, Format::size(m_disk));
    if (m_isDir)
        text = tr("%1 for %2").arg(text, items(m_items));
    return text;
}

QString ItemInfo::sizeSummary() const
{
    if (m_bytes < 0)
        return QString();
    return m_isDir ? Format::size(m_bytes) + QStringLiteral(", ") + items(m_items) : Format::size(m_bytes);
}

void ItemInfo::setComment(const QString &comment)
{
    if (comment == m_comment || !m_exists)
        return;
    const QByteArray native = QFile::encodeName(localPath(m_url));
    if (native.isEmpty())
        return;
    const QByteArray value = comment.toUtf8();
    const int result = value.isEmpty() ? removexattr(native.constData(), commentKey)
                                       : setxattr(native.constData(), commentKey, value.constData(), value.size(), 0);
    if (result != 0 && !(value.isEmpty() && errno == ENODATA)) {
        qWarning("Files: couldn't keep the comment on %s: %s", native.constData(), strerror(errno));
        return;
    }
    m_comment = comment;
    Q_EMIT changed();
}

void ItemInfo::setLocked(bool locked)
{
    if (locked == m_locked || !m_exists)
        return;
    const QByteArray native = QFile::encodeName(localPath(m_url));
    if (native.isEmpty())
        return;
    struct stat st;
    if (stat(native.constData(), &st) != 0)
        return;
    const mode_t next = locked ? (st.st_mode & ~mode_t(S_IWUSR)) : (st.st_mode | mode_t(S_IWUSR));
    if (::chmod(native.constData(), next & 07777) != 0) {
        qWarning("Files: couldn't change lock on %s: %s", native.constData(), strerror(errno));
        return;
    }
    read(false);
}

void ItemInfo::setStationery(bool stationery)
{
    if (stationery == m_stationery || !m_exists)
        return;
    const QByteArray native = QFile::encodeName(localPath(m_url));
    if (native.isEmpty())
        return;
    const int result = stationery ? setxattr(native.constData(), stationeryKey, "1", 1, 0)
                                  : removexattr(native.constData(), stationeryKey);
    if (result != 0 && !(!stationery && errno == ENODATA)) {
        qWarning("Files: couldn't keep stationery flag on %s: %s", native.constData(), strerror(errno));
        return;
    }
    m_stationery = stationery;
    Q_EMIT changed();
}

QString ItemInfo::displayName() const
{
    return Format::displayName(title(), m_isDir && !m_package, m_hideExtension, Prefs::instance()->showAllExtensions());
}

void ItemInfo::setHideExtension(bool hide)
{
    if (hide == m_hideExtension || !m_exists)
        return;
    const QByteArray native = QFile::encodeName(localPath(m_url));
    if (native.isEmpty())
        return;
    const int result = hide ? setxattr(native.constData(), hideExtensionKey, "1", 1, 0)
                            : removexattr(native.constData(), hideExtensionKey);
    if (result != 0 && !(!hide && errno == ENODATA)) {
        qWarning("Files: couldn't keep hide_extension flag on %s: %s", native.constData(), strerror(errno));
        return;
    }
    m_hideExtension = hide;
    Prefs::instance()->notifyHideExtension(m_url);
    Q_EMIT changed();
}

QString ItemInfo::thumb() const
{
    if (!m_entryIcon.isEmpty())
        return QStringLiteral("image://icon/") + QString::fromLatin1(QUrl::toPercentEncoding(m_entryIcon, "/"));
    return m_fileUrl.isEmpty() ? QString() : Thumbnailer::source(m_fileUrl, m_name, m_isDir, m_mtime / 1000000000);
}
