#pragma once

#include <QPair>
#include <QSet>
#include <QString>
#include <QStringList>
#include <QVector>
#include <algorithm>

namespace ambrosia::network
{
struct ServiceOrderEntry {
    QString id;
    QString name;
    QString kind;
    int metric = -1; // -1 = unset (treated as 1000 default)
    int fallbackRank = 0;
};

// Sorts network services strictly by their saved route metric (ascending;
// unset metrics fall back to 1000, ties broken by fallbackRank) — NEVER by
// connected-first — so reopening Set Service Order always matches saved order.
inline QVector<ServiceOrderEntry> sortServicesByMetric(QVector<ServiceOrderEntry> items)
{
    auto effMetric = [](int m) { return m >= 0 ? m : 1000; };
    std::stable_sort(items.begin(), items.end(), [&](const ServiceOrderEntry &a, const ServiceOrderEntry &b) {
        const int ma = effMetric(a.metric);
        const int mb = effMetric(b.metric);
        if (ma != mb)
            return ma < mb;
        return a.fallbackRank < b.fallbackRank;
    });
    return items;
}

// Computes ascending NetworkManager route metrics (100, 200, 300, ...) for an
// ordered list of service/device IDs, deduplicating and skipping empty entries.
// Lower route metric = higher priority in Linux routing tables.
inline QVector<QPair<QString, int>> buildServiceOrderMetrics(const QStringList &orderedIds)
{
    QVector<QPair<QString, int>> out;
    QSet<QString> seen;
    int metric = 100;
    for (const QString &raw : orderedIds) {
        const QString id = raw.trimmed();
        if (id.isEmpty() || seen.contains(id))
            continue;
        seen.insert(id);
        out.append({id, metric});
        metric += 100;
    }
    return out;
}
}
