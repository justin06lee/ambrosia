#pragma once

#include <QByteArray>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QString>
#include <QStringList>

#include <cerrno>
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
    QFile f(path);
    QFileDevice::Permissions perms = f.permissions();
    if (locked) {
        perms &= ~(QFileDevice::WriteOwner | QFileDevice::WriteUser | QFileDevice::WriteGroup | QFileDevice::WriteOther);
    } else {
        perms |= (QFileDevice::WriteOwner | QFileDevice::WriteUser);
    }
    return f.setPermissions(perms);
}

} // namespace DocMeta
