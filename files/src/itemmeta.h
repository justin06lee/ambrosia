#pragma once

#include "metadata.h"

#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <QImageReader>
#include <QMetaObject>
#include <QSet>
#include <QSize>
#include <QString>
#include <QThreadPool>

#include <atomic>
#include <dirent.h>
#include <functional>
#include <memory>
#include <sys/stat.h>
#ifdef __linux__
#include <sys/vfs.h>
#elif defined(__APPLE__)
#include <sys/mount.h>
#include <sys/param.h>
#endif

// Off-GUI-thread probe for Finder Icon View "Show item info" and empty-folder
// artwork. Every file open (images, audio, video) checks S_ISREG first so a
// FIFO or device node named x.png can never stall Files; unreadable folders
// (opendir == nullptr) leave itemInfo blank and emptyDir false.
// Local files and network/FUSE mounts use separate 2-thread pools so two hung
// probes on a dead network mount can never stall local folders or starve
// QThreadPool::globalInstance(). Results hop back to the GUI thread via
// QCoreApplication::instance() guarded by a shared atomic alive flag (never
// dereferencing a QObject/QPointer from a worker).
namespace FolderItemMeta {

struct Result {
    bool emptyDir = false;
    bool readable = true;
    QString itemInfo;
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

inline bool isNetworkFsMagic(quint64 magic)
{
    switch (magic) {
    case 0x6969ULL:     // NFS_SUPER_MAGIC
    case 0x517BULL:     // SMB_SUPER_MAGIC
    case 0xFE534D42ULL: // SMB2_SUPER_MAGIC
    case 0xFF534D42ULL: // CIFS_SUPER_MAGIC
    case 0x65735546ULL: // FUSE_SUPER_MAGIC (sshfs, gvfs, rclone, etc.)
    case 0x65735543ULL: // FUSE_CTL_SUPER_MAGIC
    case 0x01021997ULL: // V9FS_MAGIC
    case 0x6B414653ULL: // AFS_FS_MAGIC
    case 0x564CULL:     // NCP_SUPER_MAGIC
    case 0x00C36400ULL: // CEPH_SUPER_MAGIC
    case 0x2011BAB0ULL: // OCFS2_SUPER_MAGIC
        return true;
    default:
        return false;
    }
}

inline bool isNetworkFsName(const QString &fsName)
{
    const QString lower = fsName.toLower();
    return lower == QLatin1String("smbfs") || lower == QLatin1String("cifs")
        || lower == QLatin1String("nfs") || lower == QLatin1String("nfs4")
        || lower == QLatin1String("afpfs") || lower == QLatin1String("webdav")
        || lower == QLatin1String("ftp") || lower == QLatin1String("autofs")
        || lower.contains(QLatin1String("fuse")) || lower.contains(QLatin1String("sshfs"));
}

inline bool isNetworkPath(const QString &path)
{
    if (path.contains(QLatin1String("/gvfs/")) || path.startsWith(QLatin1String("/net/")))
        return true;
    const QByteArray native = QFile::encodeName(path);
#ifdef __linux__
    struct statfs st{};
    if (::statfs(native.constData(), &st) == 0)
        return isNetworkFsMagic(static_cast<quint64>(st.f_type));
#elif defined(__APPLE__)
    struct statfs st{};
    if (::statfs(native.constData(), &st) == 0) {
        if (!(st.f_flags & MNT_LOCAL))
            return true;
        return isNetworkFsName(QString::fromLocal8Bit(st.f_fstypename));
    }
#endif
    return false;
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
            out.itemInfo = QStringLiteral("No items");
        else if (count == 1)
            out.itemInfo = QStringLiteral("1 item");
        else
            out.itemInfo = QStringLiteral("%1 items").arg(count);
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
