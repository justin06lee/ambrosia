#pragma once

#include <QFile>
#include <QFileInfo>
#include <QString>

#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>

namespace RestorePlan {

struct BlockInfo {
    QString path;
    QString drive;
    QString partTable;
    QString backing;
    QString backingPartTable;
    QString backingFile;
    bool partition = false;
    qint64 offset = 0;
    qint64 size = 0;
};

struct Result {
    bool ok = false;
    qint64 sourceBytes = 0;
    QString error;
};

inline bool isRealPath(const QString &p)
{
    return !p.isEmpty() && p != QLatin1String("/");
}

// True when restoring `src` onto `dst` would overwrite bytes being read from
// `src` (same block, whole disk <-> partition, LUKS backing <-> cleartext,
// overlapping byte range on the same partition table, or same loop image).
inline bool blocksOverlap(const BlockInfo &src, const BlockInfo &dst)
{
    if (isRealPath(src.path) && src.path == dst.path)
        return true;
    // Direct parent/child partition relationship (whole disk <-> partition)
    if (isRealPath(src.partTable) && src.partTable == dst.path)
        return true;
    if (isRealPath(dst.partTable) && dst.partTable == src.path)
        return true;
    // Transitive LUKS cleartext <-> encrypted partition <-> whole disk
    if (isRealPath(src.backing) && (src.backing == dst.path || src.backing == dst.backing))
        return true;
    if (isRealPath(dst.backing) && dst.backing == src.path)
        return true;
    if (isRealPath(src.backingPartTable) && src.backingPartTable == dst.path)
        return true;
    if (isRealPath(dst.backingPartTable) && dst.backingPartTable == src.path)
        return true;
    // Same loop backing file
    if (!src.backingFile.isEmpty() && !dst.backingFile.isEmpty()) {
        const QString sc = QFileInfo(src.backingFile).canonicalFilePath();
        const QString dc = QFileInfo(dst.backingFile).canonicalFilePath();
        if ((!sc.isEmpty() && sc == dc) || src.backingFile == dst.backingFile)
            return true;
    }
    // Same physical drive when either side is a whole disk (not a partition)
    if (isRealPath(src.drive) && src.drive == dst.drive && (!src.partition || !dst.partition))
        return true;
    // Overlapping byte ranges on the same partition table
    if (isRealPath(src.partTable) && src.partTable == dst.partTable && src.size > 0 && dst.size > 0) {
        const qint64 srcEnd = src.offset + src.size;
        const qint64 dstEnd = dst.offset + dst.size;
        if (src.offset < dstEnd && dst.offset < srcEnd)
            return true;
    }
    return false;
}

// Pre-flight validation run BEFORE unmounting, unlocking, or opening the target
// volume writable in Disks::restore(). Refuses overlapping source/target blocks,
// unknown target size (<= 0), non-regular files (FIFOs/dirs/devices via
// O_NONBLOCK + fstat(S_ISREG)), empty images, self-backing loop images, and any
// source larger than the target.
inline Result validateSource(const QString &sourcePath, const BlockInfo &target, const BlockInfo &source)
{
    if (target.path.isEmpty() || sourcePath.isEmpty())
        return {false, 0, QStringLiteral("Both source and target must be specified.")};
    if (sourcePath == target.path)
        return {false, 0, QStringLiteral("Source and target volumes cannot be the same.")};
    if (target.size <= 0)
        return {false, 0, QStringLiteral("Could not determine target volume size.")};

    if (sourcePath.startsWith(QLatin1String("/org/freedesktop/UDisks2/"))) {
        if (blocksOverlap(source, target))
            return {false, 0, QStringLiteral("Source and target overlap on the same disk.")};
        if (source.size <= 0)
            return {false, 0, QStringLiteral("Could not determine source volume size.")};
        if (source.size > target.size) {
            return {false, source.size,
                    QStringLiteral("Source volume (%1 bytes) is larger than target volume (%2 bytes).")
                        .arg(source.size)
                        .arg(target.size)};
        }
        return {true, source.size, {}};
    }

    if (!target.backingFile.isEmpty()) {
        const QString sc = QFileInfo(sourcePath).canonicalFilePath();
        const QString dc = QFileInfo(target.backingFile).canonicalFilePath();
        if ((!sc.isEmpty() && sc == dc) || sourcePath == target.backingFile)
            return {false, 0, QStringLiteral("Cannot restore a disk image onto itself.")};
    }

    const QByteArray raw = QFile::encodeName(sourcePath);
    const int fd = ::open(raw.constData(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0)
        return {false, 0, QStringLiteral("Could not open restore image: %1").arg(QString::fromLocal8Bit(std::strerror(errno)))};

    struct stat st {};
    const int sr = ::fstat(fd, &st);
    const int savedErr = errno;
    ::close(fd);
    if (sr != 0)
        return {false, 0, QStringLiteral("Could not inspect restore image: %1").arg(QString::fromLocal8Bit(std::strerror(savedErr)))};
    if (!S_ISREG(st.st_mode))
        return {false, 0, QStringLiteral("Restore image must be a regular file.")};
    const qint64 sz = qint64(st.st_size);
    if (sz <= 0)
        return {false, 0, QStringLiteral("Restore image is empty.")};
    if (sz > target.size) {
        return {false, sz,
                QStringLiteral("Restore image (%1 bytes) is larger than target volume (%2 bytes).")
                    .arg(sz)
                    .arg(target.size)};
    }
    return {true, sz, {}};
}

} // namespace RestorePlan
