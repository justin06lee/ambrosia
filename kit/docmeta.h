#pragma once

#include <QByteArray>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QString>
#include <QStringList>

#include <cerrno>
#include <sys/stat.h>
#include <sys/xattr.h>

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

} // namespace DocMeta
