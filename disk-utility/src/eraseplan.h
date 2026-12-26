#pragma once

#include <QSet>
#include <QString>
#include <QVariantMap>

namespace DiskErasePlan {

struct Plan {
    bool wholeDisk = false;
    bool zerosWholeTarget = false;
    QVariantMap tableOptions;           // Block.Format(scheme, tableOptions) when wholeDisk
    QVariantMap formatOptions;          // Block.Format(format, formatOptions) when !wholeDisk
    QVariantMap partitionFormatOptions; // Table.CreatePartitionAndFormat(..., format, partitionFormatOptions) when wholeDisk
};

// Builds the exact UDisks2 option maps for Disks::make().
// When securityLevel > 0:
// - Whole-disk erase (!scheme.isEmpty()): pass {"erase": "zero"} to Block.Format(scheme, ...)
//   so UDisks2 zeroes the ENTIRE block device before writing the partition table, and omit
//   "erase" from CreatePartitionAndFormat so the disk is not zeroed twice.
// - Single-volume erase (scheme.isEmpty()): pass {"erase": "zero"} to Block.Format(format, ...)
//   so UDisks2 zeroes the entire target volume before formatting.
inline Plan build(const QString &format,
                  const QString &name,
                  const QString &scheme,
                  int securityLevel,
                  const QString &passphrase,
                  const QSet<QString> &ownedFormats)
{
    Plan plan;
    plan.wholeDisk = !scheme.isEmpty();
    plan.zerosWholeTarget = securityLevel > 0;

    QVariantMap fsOpts;
    if (!name.isEmpty())
        fsOpts[QStringLiteral("label")] = name;
    if (ownedFormats.contains(format))
        fsOpts[QStringLiteral("take-ownership")] = true;
    if (!passphrase.isEmpty()) {
        fsOpts[QStringLiteral("encrypt.passphrase")] = passphrase;
        fsOpts[QStringLiteral("encrypt.type")] = QStringLiteral("luks2");
    }

    if (plan.wholeDisk) {
        if (securityLevel > 0)
            plan.tableOptions[QStringLiteral("erase")] = QStringLiteral("zero");
        plan.partitionFormatOptions = fsOpts;
    } else {
        plan.formatOptions = fsOpts;
        plan.formatOptions[QStringLiteral("update-partition-type")] = true;
        if (securityLevel > 0)
            plan.formatOptions[QStringLiteral("erase")] = QStringLiteral("zero");
    }
    return plan;
}

} // namespace DiskErasePlan
