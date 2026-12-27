#pragma once

#include <QPair>
#include <QSet>
#include <QString>
#include <QStringList>
#include <QVector>

namespace ambrosia::network
{
// Computes ascending NetworkManager route metrics (100, 200, 300, ...) for an
// ordered list of connection UUIDs, deduplicating and skipping empty entries.
// Lower route metric = higher priority in Linux routing tables.
inline QVector<QPair<QString, int>> buildServiceOrderMetrics(const QStringList &orderedUuids)
{
    QVector<QPair<QString, int>> out;
    QSet<QString> seen;
    int metric = 100;
    for (const QString &raw : orderedUuids) {
        const QString uuid = raw.trimmed();
        if (uuid.isEmpty() || seen.contains(uuid))
            continue;
        seen.insert(uuid);
        out.append({uuid, metric});
        metric += 100;
    }
    return out;
}
}
