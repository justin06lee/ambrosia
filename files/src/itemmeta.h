#pragma once

#include "metadata.h"

#include <QCoreApplication>
#include <QElapsedTimer>
#include <QFile>
#include <QFileInfo>
#include <QImageReader>
#include <QList>
#include <QMetaObject>
#include <QMutex>
#include <QMutexLocker>
#include <QSet>
#include <QSize>
#include <QString>
#include <QThreadPool>

#include <algorithm>
#include <atomic>
#include <dirent.h>
#include <functional>
#include <memory>
#include <sys/stat.h>
#ifdef __APPLE__
#include <sys/mount.h>
#include <sys/param.h>
#include <sys/ucred.h>
#endif

// Off-GUI-thread probe for Finder Icon View "Show item info" and empty-folder
// artwork. Every file open (images, audio, video) checks S_ISREG first so a
// FIFO or device node named x.png can never stall Files; unreadable folders
// (opendir == nullptr) leave itemInfo blank and emptyDir false.
// Local files and network/FUSE mounts use separate 2-thread pools so two hung
// probes on a dead network mount can never stall local folders or starve
// QThreadPool::globalInstance(). Local vs network classification reads ONLY a
// cached mount table (/proc/self/mountinfo on Linux, getmntinfo(MNT_NOWAIT) on
// macOS) and matches mount-point prefixes purely in memory — the GUI thread
// NEVER calls statfs()/stat()/opendir() on the target path.
namespace FolderItemMeta {

struct Result {
    bool emptyDir = false;
    bool readable = true;
    QString itemInfo;
};

struct MountEntry {
    QString mountPoint;
    bool network = false;
};

inline QThreadPool *localPool()
{
    static QThreadPool *p = [] {
        auto *tp = new QThreadPool();
        tp->setMaxThreadCount(2);
        tp->setExpiryTimeout(15000);
        return tp;
    }();
    return p;
}

inline QThreadPool *networkPool()
{
    static QThreadPool *p = [] {
        auto *tp = new QThreadPool();
        tp->setMaxThreadCount(2);
        tp->setExpiryTimeout(15000);
        return tp;
    }();
    return p;
}

inline QThreadPool *pool()
{
    return localPool();
}

inline bool isNetworkFsName(const QString &fsName)
{
    const QString lower = fsName.toLower();
    return lower == QLatin1String("smbfs") || lower == QLatin1String("cifs")
        || lower == QLatin1String("smb") || lower == QLatin1String("smb3")
        || lower == QLatin1String("nfs") || lower == QLatin1String("nfs4")
        || lower == QLatin1String("afpfs") || lower == QLatin1String("webdav")
        || lower == QLatin1String("davfs") || lower == QLatin1String("9p")
        || lower == QLatin1String("ceph") || lower == QLatin1String("afs")
        || lower == QLatin1String("ncpfs") || lower == QLatin1String("ocfs2")
        || lower == QLatin1String("ftp") || lower == QLatin1String("autofs")
        || lower == QLatin1String("rclone")
        || lower.contains(QLatin1String("fuse")) || lower.contains(QLatin1String("sshfs"));
}

inline QString unescapeMountInfoField(const QString &raw)
{
    QString out = raw;
    out.replace(QLatin1String("\\040"), QLatin1String(" "));
    out.replace(QLatin1String("\\011"), QLatin1String("\t"));
    out.replace(QLatin1String("\\012"), QLatin1String("\n"));
    out.replace(QLatin1String("\\134"), QLatin1String("\\"));
    return out;
}

// Parses Linux /proc/self/mountinfo content into mount entries sorted longest
// mountPoint first for O(M) in-memory prefix matching.
inline QList<MountEntry> parseMountInfo(const QString &content)
{
    QList<MountEntry> entries;
    const QStringList lines = content.split(QLatin1Char('\n'), Qt::SkipEmptyParts);
    for (const QString &line : lines) {
        const int sep = line.indexOf(QLatin1String(" - "));
        if (sep < 0)
            continue;
        const QStringList pre = line.left(sep).split(QLatin1Char(' '), Qt::SkipEmptyParts);
        const QStringList post = line.mid(sep + 3).split(QLatin1Char(' '), Qt::SkipEmptyParts);
        if (pre.size() < 5 || post.isEmpty())
            continue;
        QString mp = unescapeMountInfoField(pre.at(4));
        while (mp.size() > 1 && mp.endsWith(QLatin1Char('/')))
            mp.chop(1);
        entries.push_back({mp, isNetworkFsName(post.at(0))});
    }
    std::sort(entries.begin(), entries.end(), [](const MountEntry &a, const MountEntry &b) {
        return a.mountPoint.size() > b.mountPoint.size();
    });
    return entries;
}

// Pure in-memory prefix classification against a mount list sorted longest-first.
// Never touches the filesystem or blocks on any dead mount.
inline bool classifyPathFromMounts(const QString &path, const QList<MountEntry> &mounts)
{
    if (path.contains(QLatin1String("/gvfs/")) || path.startsWith(QLatin1String("/net/")))
        return true;
    for (const MountEntry &m : mounts) {
        if (m.mountPoint == QLatin1String("/")) {
            if (path.startsWith(QLatin1Char('/')))
                return m.network;
        } else if (path == m.mountPoint || path.startsWith(m.mountPoint + QLatin1Char('/'))) {
            return m.network;
        }
    }
    return false;
}

inline QList<MountEntry> readSystemMountTable()
{
#ifdef __linux__
    QFile f(QStringLiteral("/proc/self/mountinfo"));
    if (f.open(QIODevice::ReadOnly))
        return parseMountInfo(QString::fromUtf8(f.read(2 << 20)));
    return {};
#elif defined(__APPLE__)
    QList<MountEntry> entries;
    struct statfs *mnts = nullptr;
    const int n = ::getmntinfo(&mnts, MNT_NOWAIT);
    for (int i = 0; i < n; ++i) {
        QString mp = QString::fromLocal8Bit(mnts[i].f_mntonname);
        while (mp.size() > 1 && mp.endsWith(QLatin1Char('/')))
            mp.chop(1);
        const bool net = !(mnts[i].f_flags & MNT_LOCAL)
            || isNetworkFsName(QString::fromLocal8Bit(mnts[i].f_fstypename));
        entries.push_back({mp, net});
    }
    std::sort(entries.begin(), entries.end(), [](const MountEntry &a, const MountEntry &b) {
        return a.mountPoint.size() > b.mountPoint.size();
    });
    return entries;
#else
    return {};
#endif
}

inline QList<MountEntry> cachedMounts(bool forceRefresh = false)
{
    static QMutex mu;
    static QList<MountEntry> cache;
    static QElapsedTimer age;
    static bool initialized = false;
    QMutexLocker lock(&mu);
    if (!initialized || forceRefresh || age.elapsed() >= 30000) {
        cache = readSystemMountTable();
        age.start();
        initialized = true;
    }
    return cache;
}

inline bool isNetworkPath(const QString &path)
{
    return classifyPathFromMounts(path, cachedMounts());
}

inline QThreadPool *poolForPath(const QString &path, bool forceNetwork = false)
{
    return (forceNetwork || isNetworkPath(path)) ? networkPool() : localPool();
}

inline Result probe(const QString &path, bool dir, bool showHidden)
{
    Result out;
    const QByteArray native = QFile::encodeName(path);
    if (dir) {
        DIR *d = ::opendir(native.constData());
        if (!d) {
            out.readable = false;
            out.emptyDir = false;
            out.itemInfo.clear();
            return out;
        }
        int count = 0;
        while (const dirent *ent = ::readdir(d)) {
            const char *n = ent->d_name;
            if (n[0] == '.' && (n[1] == '\0' || (n[1] == '.' && n[2] == '\0')))
                continue;
            if (!showHidden && n[0] == '.')
                continue;
            ++count;
            if (count >= 100000)
                break;
        }
        ::closedir(d);
        out.emptyDir = (count == 0);
        if (count == 0)
            out.itemInfo = QCoreApplication::translate("Ambrosia", "No items");
        else if (count == 1)
            out.itemInfo = QCoreApplication::translate("Ambrosia", "1 item");
        else
            out.itemInfo = QCoreApplication::translate("Ambrosia", "%1 items").arg(count);
        return out;
    }

    // Refuse FIFOs, sockets, and device nodes BEFORE handing the path to
    // QImageReader or QFile::open so a FIFO named x.png can never hang.
    struct stat st{};
    if (::stat(native.constData(), &st) != 0 || !S_ISREG(st.st_mode))
        return out;

    const QString name = QFileInfo(path).fileName();
    const QString ext = QFileInfo(name).suffix().toLower();
    static const QSet<QString> imageExts = {
        QStringLiteral("png"), QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("webp"),
        QStringLiteral("gif"), QStringLiteral("bmp"), QStringLiteral("tif"), QStringLiteral("tiff"),
        QStringLiteral("heic"), QStringLiteral("heif"), QStringLiteral("avif"), QStringLiteral("jxl"),
        QStringLiteral("ico"), QStringLiteral("svg"),
    };
    static const QSet<QString> mediaExts = {
        QStringLiteral("wav"), QStringLiteral("mp3"), QStringLiteral("m4a"), QStringLiteral("flac"),
        QStringLiteral("ogg"), QStringLiteral("opus"), QStringLiteral("aac"), QStringLiteral("aiff"),
        QStringLiteral("aif"), QStringLiteral("mp4"), QStringLiteral("mov"), QStringLiteral("m4v"),
        QStringLiteral("mkv"), QStringLiteral("webm"), QStringLiteral("avi"),
    };
    if (imageExts.contains(ext)) {
        QImageReader reader(path);
        reader.setAutoTransform(true);
        QSize sz = reader.size();
        if (reader.transformation() & QImageIOHandler::TransformationRotate90)
            sz.transpose();
        if (sz.isValid() && sz.width() > 0 && sz.height() > 0)
            out.itemInfo = QStringLiteral("%1\u200A×\u200A%2").arg(sz.width()).arg(sz.height());
    } else if (mediaExts.contains(ext)) {
        QFile f(path);
        if (f.open(QIODevice::ReadOnly)) {
            const QList<Metadata::Row> rows = Metadata::read(f, name, {});
            for (const Metadata::Row &row : rows) {
                if (row.label == QLatin1String("Duration") && !row.value.isEmpty()) {
                    out.itemInfo = row.value;
                    break;
                }
            }
        }
    }
    return out;
}

// Runs probe() on the dedicated local or network metadata pool (so two hung
// probes on a dead network mount never block local folders) and delivers the
// result on the GUI thread via QCoreApplication::instance() iff `alive` is
// still true. Never touches any caller QObject/QPointer from the worker thread.
inline void dispatch(std::shared_ptr<std::atomic<bool>> alive, const QString &path, bool dir, bool showHidden, std::function<void(const Result &)> deliverOnGui, bool forceNetwork = false)
{
    poolForPath(path, forceNetwork)->start([alive = std::move(alive), path, dir, showHidden, deliver = std::move(deliverOnGui)]() mutable {
        if (!alive || !alive->load(std::memory_order_acquire))
            return;
        const Result res = probe(path, dir, showHidden);
        if (!alive->load(std::memory_order_acquire))
            return;
        if (QCoreApplication *app = QCoreApplication::instance()) {
            QMetaObject::invokeMethod(app, [alive = std::move(alive), deliver = std::move(deliver), res]() {
                if (alive && alive->load(std::memory_order_acquire))
                    deliver(res);
            }, Qt::QueuedConnection);
        }
    });
}

} // namespace FolderItemMeta
