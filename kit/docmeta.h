#pragma once

#include <QByteArray>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QList>
#include <QPair>
#include <QString>
#include <QStringList>
#include <QUrl>

#include <cerrno>
#include <fcntl.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

// Shared document metadata helpers (user.xdg.tags xattr + filesystem write lock)
// used by kit/saving.cpp (Places) for TextEdit & Preview's DocumentTitlebarPopover.
namespace DocMeta {

inline bool writeTags(const QString &path, const QStringList &tags)
{
    if (!QFileInfo::exists(path))
        return false;
    const QByteArray encoded = QFile::encodeName(path);
    QStringList clean;
    for (const QString &raw : tags) {
        const QString t = raw.trimmed();
        if (!t.isEmpty() && !clean.contains(t))
            clean.append(t);
    }
    if (clean.isEmpty()) {
#ifdef Q_OS_MAC
        const int rc = ::removexattr(encoded.constData(), "user.xdg.tags", XATTR_NOFOLLOW);
        return rc == 0 || errno == ENOATTR;
#else
        const int rc = ::lremovexattr(encoded.constData(), "user.xdg.tags");
        return rc == 0 || errno == ENODATA;
#endif
    }
    const QByteArray value = clean.join(QLatin1Char(',')).toUtf8();
#ifdef Q_OS_MAC
    return ::setxattr(encoded.constData(), "user.xdg.tags", value.constData(), size_t(value.size()), 0, XATTR_NOFOLLOW) == 0;
#else
    return ::lsetxattr(encoded.constData(), "user.xdg.tags", value.constData(), size_t(value.size()), 0) == 0;
#endif
}

inline QStringList readTags(const QString &path)
{
    if (path.isEmpty() || !QFileInfo::exists(path))
        return {};
    const QByteArray encoded = QFile::encodeName(path);
#ifdef Q_OS_MAC
    const ssize_t sz = ::getxattr(encoded.constData(), "user.xdg.tags", nullptr, 0, 0, XATTR_NOFOLLOW);
#else
    const ssize_t sz = ::lgetxattr(encoded.constData(), "user.xdg.tags", nullptr, 0);
#endif
    if (sz <= 0 || sz > 65536)
        return {};
    QByteArray buf(int(sz), '\0');
#ifdef Q_OS_MAC
    const ssize_t got = ::getxattr(encoded.constData(), "user.xdg.tags", buf.data(), size_t(buf.size()), 0, XATTR_NOFOLLOW);
#else
    const ssize_t got = ::lgetxattr(encoded.constData(), "user.xdg.tags", buf.data(), size_t(buf.size()));
#endif
    if (got <= 0)
        return {};
    QStringList out;
    const QString text = QString::fromUtf8(buf.constData(), int(got));
    for (const QString &raw : text.split(QLatin1Char(','), Qt::SkipEmptyParts)) {
        const QString t = raw.trimmed();
        if (!t.isEmpty() && !out.contains(t))
            out.append(t);
    }
    return out;
}

inline bool isLocked(const QString &path)
{
    if (path.isEmpty())
        return false;
    const QFileInfo fi(path);
    return fi.exists() && !fi.isWritable();
}

inline bool setLocked(const QString &path, bool locked)
{
    if (path.isEmpty() || !QFileInfo::exists(path))
        return false;
    const QByteArray encoded = QFile::encodeName(path);
    struct stat st;
    if (::lstat(encoded.constData(), &st) != 0 || S_ISLNK(st.st_mode))
        return false;
    static constexpr const char kPreLockAttr[] = "user.ambrosia.prelock_mode";
    const mode_t cur = st.st_mode & 07777;
    if (locked) {
        // Save the original POSIX mode before removing write bits so Unlock restores
        // group/other write bits (e.g. 0664 -> 0444 -> 0664 instead of degrading to 0644).
        if ((cur & (S_IWUSR | S_IWGRP | S_IWOTH)) != 0) {
            const QByteArray oct = QByteArray::number(int(cur & 0777), 8);
#ifdef Q_OS_MAC
            ::setxattr(encoded.constData(), kPreLockAttr, oct.constData(), size_t(oct.size()), 0, XATTR_NOFOLLOW);
#else
            ::lsetxattr(encoded.constData(), kPreLockAttr, oct.constData(), size_t(oct.size()), 0);
#endif
        }
        const mode_t next = cur & ~mode_t(S_IWUSR | S_IWGRP | S_IWOTH);
        return ::chmod(encoded.constData(), next) == 0;
    }
    mode_t restoreWrite = S_IWUSR;
    char buf[16] = {};
#ifdef Q_OS_MAC
    const ssize_t got = ::getxattr(encoded.constData(), kPreLockAttr, buf, sizeof(buf) - 1, 0, XATTR_NOFOLLOW);
#else
    const ssize_t got = ::lgetxattr(encoded.constData(), kPreLockAttr, buf, sizeof(buf) - 1);
#endif
    if (got > 0) {
        bool ok = false;
        const uint saved = QByteArray(buf, int(got)).trimmed().toUInt(&ok, 8);
        if (ok && (saved & (S_IWUSR | S_IWGRP | S_IWOTH)) != 0)
            restoreWrite = mode_t(saved & (S_IWUSR | S_IWGRP | S_IWOTH));
    }
    const mode_t next = cur | restoreWrite;
    if (::chmod(encoded.constData(), next) != 0)
        return false;
#ifdef Q_OS_MAC
    ::removexattr(encoded.constData(), kPreLockAttr, XATTR_NOFOLLOW);
#else
    ::lremovexattr(encoded.constData(), kPreLockAttr);
#endif
    return true;
}

using XattrList = QList<QPair<QByteArray, QByteArray>>;

// Snapshot extended attributes (Finder tags, comments, custom user.* attrs)
// from a file so atomic staged-file replacements can carry them onto the
// new inode. Returns empty on filesystems without xattr support.
inline XattrList snapshotXattrs(const QString &path)
{
    if (path.isEmpty() || !QFileInfo::exists(path))
        return {};
    const QByteArray encoded = QFile::encodeName(path);
#ifdef Q_OS_MAC
    const ssize_t listSz = ::listxattr(encoded.constData(), nullptr, 0, XATTR_NOFOLLOW);
#else
    const ssize_t listSz = ::llistxattr(encoded.constData(), nullptr, 0);
#endif
    if (listSz <= 0 || listSz > (1 << 20))
        return {};
    QByteArray names(int(listSz), '\0');
#ifdef Q_OS_MAC
    const ssize_t gotNames = ::listxattr(encoded.constData(), names.data(), size_t(names.size()), XATTR_NOFOLLOW);
#else
    const ssize_t gotNames = ::llistxattr(encoded.constData(), names.data(), size_t(names.size()));
#endif
    if (gotNames <= 0)
        return {};
    XattrList out;
    int pos = 0;
    while (pos < int(gotNames) && out.size() < 128) {
        const int nul = names.indexOf('\0', pos);
        const int end = (nul < 0 || nul > int(gotNames)) ? int(gotNames) : nul;
        const QByteArray name = names.mid(pos, end - pos);
        pos = end + 1;
        if (name.isEmpty())
            continue;
#ifndef Q_OS_MAC
        // On Linux only user.* extended attributes are writable by regular users;
        // skip security.*/system.*/trusted.* labels.
        if (!name.startsWith("user."))
            continue;
#endif
#ifdef Q_OS_MAC
        const ssize_t valSz = ::getxattr(encoded.constData(), name.constData(), nullptr, 0, 0, XATTR_NOFOLLOW);
#else
        const ssize_t valSz = ::lgetxattr(encoded.constData(), name.constData(), nullptr, 0);
#endif
        if (valSz < 0 || valSz > (256 << 10))
            continue;
        QByteArray val(int(valSz), '\0');
        if (valSz > 0) {
#ifdef Q_OS_MAC
            const ssize_t gotVal = ::getxattr(encoded.constData(), name.constData(), val.data(), size_t(val.size()), 0, XATTR_NOFOLLOW);
#else
            const ssize_t gotVal = ::lgetxattr(encoded.constData(), name.constData(), val.data(), size_t(val.size()));
#endif
            if (gotVal < 0)
                continue;
            val.truncate(int(gotVal));
        }
        out.append({name, val});
    }
    return out;
}

// Best-effort copy of snapshotted xattrs onto a path (never fails a save on
// filesystems without xattr support or read-only/restricted namespaces).
inline void applyXattrs(const QString &path, const XattrList &attrs)
{
    if (path.isEmpty() || attrs.isEmpty())
        return;
    const QByteArray encoded = QFile::encodeName(path);
    for (const auto &entry : attrs) {
        const QByteArray &name = entry.first;
        const QByteArray &val = entry.second;
#ifdef Q_OS_MAC
        ::setxattr(encoded.constData(), name.constData(), val.constData(), size_t(val.size()), 0, XATTR_NOFOLLOW);
#else
        ::lsetxattr(encoded.constData(), name.constData(), val.constData(), size_t(val.size()), 0);
#endif
    }
}

// Best-effort copy of snapshotted xattrs onto an open file descriptor (e.g. a
// staged save handle before commit). Never fails a save.
inline void applyXattrsFd(int fd, const XattrList &attrs)
{
    if (fd < 0 || attrs.isEmpty())
        return;
    for (const auto &entry : attrs) {
        const QByteArray &name = entry.first;
        const QByteArray &val = entry.second;
#ifdef Q_OS_MAC
        ::fsetxattr(fd, name.constData(), val.constData(), size_t(val.size()), 0, 0);
#else
        ::fsetxattr(fd, name.constData(), val.constData(), size_t(val.size()), 0);
#endif
    }
}

inline void copyXattrs(const QString &fromPath, const QString &toPath)
{
    const XattrList attrs = snapshotXattrs(fromPath);
    if (!attrs.isEmpty())
        applyXattrs(toPath, attrs);
}

// Resolve a symlink save target to its real file so atomic rename updates the
// target instead of replacing the symlink with a regular file.
inline QString resolveSaveTarget(const QString &path)
{
    if (path.isEmpty())
        return path;
    const QFileInfo fi(path);
    if (fi.isSymLink()) {
        const QString canon = fi.canonicalFilePath();
        if (!canon.isEmpty())
            return canon;
    }
    return path;
}

// Best-effort fsync of the parent directory containing `filePath` so an atomic
// rename/commit survives power loss.
inline void fsyncParentDir(const QString &filePath)
{
    const QString parent = QFileInfo(filePath).absolutePath();
    if (parent.isEmpty())
        return;
    const int dfd = ::open(QFile::encodeName(parent).constData(), O_RDONLY | O_DIRECTORY | O_CLOEXEC);
    if (dfd >= 0) {
        ::fsync(dfd);
        ::close(dfd);
    }
}

// Canonical identity string for deduplicating open windows across symlinks and
// relative/uncleaned paths.
inline QString canonicalFileKey(const QUrl &url)
{
    if (!url.isValid() || url.isEmpty())
        return {};
    if (!url.isLocalFile())
        return url.toString();
    const QString local = url.toLocalFile();
    if (local.isEmpty())
        return {};
    const QFileInfo fi(local);
    const QString canon = fi.canonicalFilePath();
    const QString clean = canon.isEmpty() ? QDir::cleanPath(fi.absoluteFilePath()) : canon;
    return QUrl::fromLocalFile(clean).toString();
}

} // namespace DocMeta
