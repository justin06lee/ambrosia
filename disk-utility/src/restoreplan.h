#pragma once

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSet>
#include <QString>
#include <QStringList>

#include <cerrno>
#include <cstring>
#include <fcntl.h>
#include <sys/stat.h>
#ifdef __linux__
#include <sys/sysmacros.h>
#elif defined(__APPLE__)
#include <sys/types.h>
#endif
#include <unistd.h>

namespace RestorePlan {

struct BlockInfo {
    QString path;
    QString device; // e.g. /dev/sdb1, /dev/dm-0, /dev/md0
    QString drive;
    QString partTable;
    QString backing;
    QString backingPartTable;
    QString backingFile;
    QStringList mounts;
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

inline QString devShortName(const QString &device)
{
    if (device.isEmpty())
        return {};
    const int slash = device.lastIndexOf(QLatin1Char('/'));
    return slash >= 0 ? device.mid(slash + 1) : device;
}

inline bool isStackedDev(const QString &shortName)
{
    return shortName.startsWith(QLatin1String("dm-"))
        || shortName.startsWith(QLatin1String("md"));
}

// Strips trailing Linux partition suffix (sdb1 -> sdb, nvme0n1p1 -> nvme0n1,
// mmcblk0p2 -> mmcblk0, loop0p1 -> loop0) to get the parent whole-disk name.
inline QString baseDiskName(const QString &shortName)
{
    if (shortName.isEmpty())
        return {};
    int pIdx = shortName.lastIndexOf(QLatin1Char('p'));
    if (pIdx > 0 && pIdx + 1 < shortName.size()) {
        bool allDigits = true;
        for (int i = pIdx + 1; i < shortName.size(); ++i)
            if (!shortName.at(i).isDigit()) { allDigits = false; break; }
        if (allDigits && shortName.at(pIdx - 1).isDigit()
            && (shortName.startsWith(QLatin1String("nvme"))
                || shortName.startsWith(QLatin1String("mmcblk"))
                || shortName.startsWith(QLatin1String("loop"))
                || shortName.startsWith(QLatin1String("md")))) {
            return shortName.left(pIdx);
        }
    }
    int end = shortName.size();
    while (end > 0 && shortName.at(end - 1).isDigit())
        --end;
    if (end > 0 && end < shortName.size()
        && (shortName.startsWith(QLatin1String("sd"))
            || shortName.startsWith(QLatin1String("vd"))
            || shortName.startsWith(QLatin1String("hd"))
            || shortName.startsWith(QLatin1String("xvd")))) {
        return shortName.left(end);
    }
    return shortName;
}

// Recursively collects underlying block device names from <sysBlockRoot>/<dev>/slaves.
// Sets *untraceable = true if a dm-*/md* stacked device has no readable slaves.
inline void collectSlaves(const QString &sysBlockRoot, const QString &shortName, QSet<QString> &out, bool *untraceable = nullptr, int depth = 0)
{
    if (shortName.isEmpty() || depth > 16 || out.contains(shortName))
        return;
    out.insert(shortName);
    if (sysBlockRoot.isEmpty()) {
        if (isStackedDev(shortName) && untraceable)
            *untraceable = true;
        return;
    }
    const QDir slavesDir(sysBlockRoot + QLatin1Char('/') + shortName + QLatin1String("/slaves"));
    const QStringList entries = slavesDir.exists() ? slavesDir.entryList(QDir::NoDotAndDotDot | QDir::AllEntries | QDir::System) : QStringList{};
    if (entries.isEmpty()) {
        if (isStackedDev(shortName) && untraceable)
            *untraceable = true;
        return;
    }
    for (const QString &slave : entries)
        collectSlaves(sysBlockRoot, slave, out, untraceable, depth + 1);
}

inline QString canonicalDirOrFile(const QString &path)
{
    if (path.isEmpty())
        return {};
    const QFileInfo fi(path);
    const QString canon = fi.canonicalFilePath();
    if (!canon.isEmpty())
        return canon;
    const QString parentCanon = QFileInfo(fi.absolutePath()).canonicalFilePath();
    if (!parentCanon.isEmpty())
        return parentCanon + QLatin1Char('/') + fi.fileName();
    return fi.absoluteFilePath();
}

inline bool pathLivesOnMount(const QString &filePath, const QString &mountPoint)
{
    if (filePath.isEmpty() || mountPoint.isEmpty())
        return false;
    const QString cf = canonicalDirOrFile(filePath);
    const QString cm = canonicalDirOrFile(mountPoint);
    if (cf.isEmpty() || cm.isEmpty())
        return false;
    if (cm == QLatin1String("/"))
        return cf.startsWith(QLatin1Char('/'));
    return cf == cm || cf.startsWith(cm + QLatin1Char('/'));
}

// True iff `topDev` sits on top of `bottomDev` in the block stack (i.e.
// `bottomDev` is a direct or transitive slave of `topDev`, or `bottomDev` is
// the whole disk owning a partition slave of `topDev`). Distinct sibling LVs
// (e.g. dm-0 -> sdb1 and dm-1 -> sdb1) do NOT sit on top of each other.
inline bool sitsOnTopOf(const QString &topDev, const QSet<QString> &topSlaves, const QString &bottomDev)
{
    if (topDev.isEmpty() || bottomDev.isEmpty())
        return false;
    if (topDev == bottomDev)
        return true;
    const bool bottomIsWholeDisk = (baseDiskName(bottomDev) == bottomDev);
    for (const QString &s : topSlaves) {
        if (s == bottomDev)
            return true;
        if (bottomIsWholeDisk && baseDiskName(s) == bottomDev)
            return true;
    }
    return false;
}

inline QString blockDevForStatDev(dev_t dev, const QString &sysDevBlockRoot = QStringLiteral("/sys/dev/block"))
{
    if (sysDevBlockRoot.isEmpty())
        return {};
    const QString linkPath = QStringLiteral("%1/%2:%3")
        .arg(sysDevBlockRoot)
        .arg(static_cast<unsigned long>(major(dev)))
        .arg(static_cast<unsigned long>(minor(dev)));
    const QFileInfo fi(linkPath);
    if (!fi.exists() && !fi.isSymLink())
        return {};
    const QString target = fi.symLinkTarget();
    return devShortName(target.isEmpty() ? fi.canonicalFilePath() : target);
}

// True when restoring `src` onto `dst` would overwrite bytes being read from
// `src` (same block, whole disk <-> partition, LUKS backing <-> cleartext,
// ancestor/descendant LVM/RAID slave lineage via /sys/class/block, overlapping
// byte range on the same partition table, or same loop image). Distinct sibling
// LVM LVs sharing a common PV/disk (dm-0 -> sdb1 vs dm-1 -> sdb1) are allowed.
inline bool blocksOverlap(const BlockInfo &src, const BlockInfo &dst, const QString &sysBlockRoot = QStringLiteral("/sys/class/block"), bool *untraceable = nullptr)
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
    const QString srcDev = devShortName(src.device);
    const QString dstDev = devShortName(dst.device);
    const bool bothStacked = isStackedDev(srcDev) && isStackedDev(dstDev);
    // Same physical drive when either side is a whole disk (not a partition and not two distinct stacked LVs)
    if (!bothStacked && isRealPath(src.drive) && src.drive == dst.drive && (!src.partition || !dst.partition))
        return true;
    // Overlapping byte ranges on the same partition table
    if (isRealPath(src.partTable) && src.partTable == dst.partTable && src.size > 0 && dst.size > 0) {
        const qint64 srcEnd = src.offset + src.size;
        const qint64 dstEnd = dst.offset + dst.size;
        if (src.offset < dstEnd && dst.offset < srcEnd)
            return true;
    }
    // Follow Linux /sys/class/block/<dev>/slaves for LVM/dm/MD RAID stacks:
    // refuse ONLY when one device sits on top of the other (ancestor/descendant),
    // not when two distinct sibling LVs merely share a common underlying PV/disk.
    if (!srcDev.isEmpty() && !dstDev.isEmpty()) {
        QSet<QString> srcLineage, dstLineage;
        bool srcUntraceable = false, dstUntraceable = false;
        collectSlaves(sysBlockRoot, srcDev, srcLineage, &srcUntraceable);
        collectSlaves(sysBlockRoot, dstDev, dstLineage, &dstUntraceable);
        if ((srcUntraceable || dstUntraceable) && untraceable)
            *untraceable = true;
        if (sitsOnTopOf(srcDev, srcLineage, dstDev) || sitsOnTopOf(dstDev, dstLineage, srcDev))
            return true;
    }
    return false;
}

// Pre-flight validation run BEFORE unmounting, unlocking, or opening the target
// volume writable in Disks::restore(). Refuses overlapping source/target blocks
// (including ancestor/descendant LVM/RAID slaves), untraceable dm/md sources,
// unknown target/source sizes (<= 0), images living on the target's mount points
// OR on an LVM/RAID volume whose slaves include the target disk, non-regular
// files (FIFOs/dirs/devices via O_NONBLOCK + fstat(S_ISREG)), empty images,
// self-backing loop images, and any source larger than the target.
inline Result validateSource(
    const QString &sourcePath,
    const BlockInfo &target,
    const BlockInfo &source,
    const QString &sysBlockRoot = QStringLiteral("/sys/class/block"),
    const QString &sysDevBlockRoot = QStringLiteral("/sys/dev/block"),
    const QString &imageDevOverride = QString())
{
    if (target.path.isEmpty() || sourcePath.isEmpty())
        return {false, 0, QCoreApplication::translate("Ambrosia", "Both source and target must be specified.")};
    if (sourcePath == target.path)
        return {false, 0, QCoreApplication::translate("Ambrosia", "Source and target volumes cannot be the same.")};
    if (target.size <= 0)
        return {false, 0, QCoreApplication::translate("Ambrosia", "Could not determine target volume size.")};

    if (sourcePath.startsWith(QLatin1String("/org/freedesktop/UDisks2/"))) {
        bool untraceable = false;
        if (blocksOverlap(source, target, sysBlockRoot, &untraceable))
            return {false, 0, QCoreApplication::translate("Ambrosia", "Source and target overlap on the same disk.")};
        if (untraceable)
            return {false, 0, QCoreApplication::translate("Ambrosia", "Cannot verify whether source device overlaps target.")};
        if (source.size <= 0)
            return {false, 0, QCoreApplication::translate("Ambrosia", "Could not determine source volume size.")};
        if (source.size > target.size) {
            return {false, source.size,
                    QCoreApplication::translate("Ambrosia", "Source volume (%1 bytes) is larger than target volume (%2 bytes).")
                        .arg(source.size)
                        .arg(target.size)};
        }
        return {true, source.size, {}};
    }

    for (const QString &mnt : target.mounts) {
        if (pathLivesOnMount(sourcePath, mnt))
            return {false, 0, QCoreApplication::translate("Ambrosia", "Restore image is located on the target volume.")};
    }

    if (!target.backingFile.isEmpty()) {
        const QString sc = QFileInfo(sourcePath).canonicalFilePath();
        const QString dc = QFileInfo(target.backingFile).canonicalFilePath();
        if ((!sc.isEmpty() && sc == dc) || sourcePath == target.backingFile)
            return {false, 0, QCoreApplication::translate("Ambrosia", "Cannot restore a disk image onto itself.")};
    }

    const QByteArray raw = QFile::encodeName(sourcePath);
    const int fd = ::open(raw.constData(), O_RDONLY | O_NONBLOCK | O_CLOEXEC);
    if (fd < 0)
        return {false, 0, QCoreApplication::translate("Ambrosia", "Could not open restore image: %1").arg(QString::fromLocal8Bit(std::strerror(errno)))};

    struct stat st {};
    const int sr = ::fstat(fd, &st);
    const int savedErr = errno;
    ::close(fd);
    if (sr != 0)
        return {false, 0, QCoreApplication::translate("Ambrosia", "Could not inspect restore image: %1").arg(QString::fromLocal8Bit(std::strerror(savedErr)))};
    if (!S_ISREG(st.st_mode))
        return {false, 0, QCoreApplication::translate("Ambrosia", "Restore image must be a regular file.")};

    // Trace the restore image's own block device down through /sys/class/block/<dev>/slaves
    // so an image stored on an LVM or MD RAID volume built on the target disk is caught
    // before unmounting or overwriting the target.
    const QString targetDev = devShortName(target.device);
    const QString imgDev = !imageDevOverride.isEmpty()
        ? devShortName(imageDevOverride)
        : blockDevForStatDev(st.st_dev, sysDevBlockRoot);
    if (!imgDev.isEmpty() && !targetDev.isEmpty()) {
        QSet<QString> imgLineage, targetLineage;
        bool imgUntraceable = false, targetUntraceable = false;
        collectSlaves(sysBlockRoot, imgDev, imgLineage, &imgUntraceable);
        collectSlaves(sysBlockRoot, targetDev, targetLineage, &targetUntraceable);
        if (sitsOnTopOf(imgDev, imgLineage, targetDev) || sitsOnTopOf(targetDev, targetLineage, imgDev))
            return {false, 0, QCoreApplication::translate("Ambrosia", "Restore image is located on the target volume.")};
        if (imgUntraceable || targetUntraceable)
            return {false, 0, QCoreApplication::translate("Ambrosia", "Cannot verify whether restore image resides on target disk.")};
    }

    const qint64 sz = qint64(st.st_size);
    if (sz <= 0)
        return {false, 0, QCoreApplication::translate("Ambrosia", "Restore image is empty.")};
    if (sz > target.size) {
        return {false, sz,
                QCoreApplication::translate("Ambrosia", "Restore image (%1 bytes) is larger than target volume (%2 bytes).")
                    .arg(sz)
                    .arg(target.size)};
    }
    return {true, sz, {}};
}

} // namespace RestorePlan
