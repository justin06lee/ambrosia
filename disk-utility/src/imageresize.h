#pragma once

#include <QByteArray>
#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <QString>

#include <cmath>
#include <cstdint>

namespace ImageResize {

struct Plan {
    bool ok = false;
    qint64 oldSize = 0;
    qint64 alignedSize = 0;
    QString error;
};

// Inspect a raw disk image file before touching it. Refuses attached images,
// shrink/no-op requests, GPT/MBR partitioned images, non-ext2/3/4 filesystems,
// and environments missing e2fsck or resize2fs.
inline Plan inspect(const QString &absPath,
                    double newBytes,
                    bool isAttached,
                    const QString &e2fsckPath,
                    const QString &resize2fsPath)
{
    Plan p;
    const QFileInfo info(absPath);
    if (absPath.isEmpty() || !info.exists() || !info.isFile()) {
        p.error = QCoreApplication::translate("Ambrosia", "Selected item is not backed by a writable disk image file.");
        return p;
    }
    if (!std::isfinite(newBytes) || newBytes < 1048576.0 || newBytes > double(1LL << 50)) {
        p.error = QCoreApplication::translate("Ambrosia", "Disk image size must be between 1 MB and 1 PB.");
        return p;
    }
    p.oldSize = info.size();
    const qint64 target = qint64(newBytes);
    p.alignedSize = ((target + 511) / 512) * 512;

    if (p.alignedSize < p.oldSize) {
        p.error = QCoreApplication::translate("Ambrosia", "Shrinking disk images is not supported because truncating the file would corrupt the filesystem inside it.");
        return p;
    }
    if (p.alignedSize == p.oldSize) {
        p.error = QCoreApplication::translate("Ambrosia", "The disk image is already that size.");
        return p;
    }
    if (isAttached) {
        p.error = QCoreApplication::translate("Ambrosia", "Eject the disk image before resizing it.");
        return p;
    }

    QFile probe(absPath);
    if (!probe.open(QIODevice::ReadOnly)) {
        p.error = probe.errorString();
        return p;
    }
    const QByteArray hdr = probe.read(2048);
    probe.close();

    // Check GPT header at LBA 1 (offset 512: "EFI PART").
    if (hdr.size() >= 520 && hdr.mid(512, 8) == QByteArrayLiteral("EFI PART")) {
        p.error = QCoreApplication::translate("Ambrosia", "Partitioned disk images (GPT) cannot be resized automatically.");
        return p;
    }
    // Check MBR partition table (0x55AA at 510..511 with any non-empty partition entry).
    if (hdr.size() >= 512
        && static_cast<uint8_t>(hdr[510]) == 0x55
        && static_cast<uint8_t>(hdr[511]) == 0xAA) {
        for (int i = 0; i < 4; ++i) {
            const int off = 446 + i * 16;
            const uint8_t ptype = static_cast<uint8_t>(hdr[off + 4]);
            const uint32_t sectors = uint32_t(static_cast<uint8_t>(hdr[off + 12]))
                | (uint32_t(static_cast<uint8_t>(hdr[off + 13])) << 8)
                | (uint32_t(static_cast<uint8_t>(hdr[off + 14])) << 16)
                | (uint32_t(static_cast<uint8_t>(hdr[off + 15])) << 24);
            if (ptype != 0 && sectors > 0) {
                p.error = QCoreApplication::translate("Ambrosia", "Partitioned disk images (MBR) cannot be resized automatically.");
                return p;
            }
        }
    }
    // Check ext2/ext3/ext4 superblock magic (0xEF53 little-endian at offset 1024 + 56 = 1080).
    if (hdr.size() < 1082
        || static_cast<uint8_t>(hdr[1080]) != 0x53
        || static_cast<uint8_t>(hdr[1081]) != 0xEF) {
        p.error = QCoreApplication::translate("Ambrosia", "Only unpartitioned ext2/ext3/ext4 disk images can be resized.");
        return p;
    }
    if (e2fsckPath.isEmpty() || resize2fsPath.isEmpty()) {
        p.error = QCoreApplication::translate("Ambrosia", "Resizing requires e2fsck and resize2fs (e2fsprogs), which are not installed.");
        return p;
    }

    p.ok = true;
    return p;
}

} // namespace ImageResize
