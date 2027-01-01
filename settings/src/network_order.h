#pragma once

#include <QCoreApplication>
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
    int metric = -1; // -1 = unset (uses NetworkManager per-device-type default)
    int fallbackRank = 0;
};

// NetworkManager's built-in default route metrics by device type
// (src/core/devices/nm-device.c: Ethernet 100, Bond 300, Bridge 425,
// Wi-Fi 600, WWAN/Modem 700, Bluetooth PAN 750, VPN 50).
inline int defaultMetricForKind(const QString &kind)
{
    const QString k = kind.trimmed().toLower();
    if (k == QLatin1String("vpn"))
        return 50;
    if (k == QLatin1String("ethernet") || k == QLatin1String("wired"))
        return 100;
    if (k == QLatin1String("bond"))
        return 300;
    if (k == QLatin1String("bridge"))
        return 425;
    if (k == QLatin1String("wifi") || k == QLatin1String("wireless"))
        return 600;
    if (k == QLatin1String("modem") || k == QLatin1String("cellular") || k == QLatin1String("wwan"))
        return 700;
    if (k == QLatin1String("bluetooth"))
        return 750;
    return 1000;
}

// Sorts network services strictly by their effective route metric (ascending;
// saved metric when >= 0, otherwise NetworkManager's real per-kind default;
// ties broken by fallbackRank) — NEVER by connected-first.
inline QVector<ServiceOrderEntry> sortServicesByMetric(QVector<ServiceOrderEntry> items)
{
    auto effMetric = [](const ServiceOrderEntry &e) {
        return e.metric >= 0 ? e.metric : defaultMetricForKind(e.kind);
    };
    std::stable_sort(items.begin(), items.end(), [&](const ServiceOrderEntry &a, const ServiceOrderEntry &b) {
        const int ma = effMetric(a);
        const int mb = effMetric(b);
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

// Builds incremental `nmcli connection modify uuid <uuid>` arguments that touch
// ONLY ipv4.route-metric and ipv6.route-metric so existing Wi-Fi/VPN secrets
// are never overwritten or stripped. Note: after `modify`, nmcli treats `--` as
// a connection name; `uuid <uuid>` is the documented nmcli(1) selector.
// Metric -1 restores NetworkManager's default.
inline QStringList buildNmcliMetricArgs(const QString &uuid, int ipv4Metric, int ipv6Metric)
{
    const QString clean = uuid.trimmed();
    if (clean.isEmpty() || clean.startsWith(QLatin1Char('-')))
        return {};
    return {
        QStringLiteral("connection"),
        QStringLiteral("modify"),
        QStringLiteral("uuid"),
        clean,
        QStringLiteral("ipv4.route-metric"),
        QString::number(ipv4Metric < 0 ? -1 : ipv4Metric),
        QStringLiteral("ipv6.route-metric"),
        QString::number(ipv6Metric < 0 ? -1 : ipv6Metric),
    };
}

struct ServiceOrderOutcome {
    bool ok = true;
    QString message;
};

// Formats the final user-facing outcome for a batch of profile updates,
// optional rollbacks, and live device reapply calls.
inline ServiceOrderOutcome formatServiceOrderOutcome(
    const QString &firstError,
    int succeededBeforeError,
    int failedRollbacks,
    int failedReapplies)
{
    if (!firstError.isEmpty()) {
        if (succeededBeforeError <= 0)
            return {false, firstError};
        if (failedRollbacks <= 0)
            return {false, firstError + QLatin1Char(' ') + QCoreApplication::translate("Ambrosia", "Previous order was restored.")};
        return {false,
                firstError + QLatin1Char(' ')
                    + QCoreApplication::translate("Ambrosia", "%1 of %2 updated profiles could not be restored.")
                          .arg(failedRollbacks)
                          .arg(succeededBeforeError)};
    }
    if (failedReapplies > 0)
        return {true, QCoreApplication::translate("Ambrosia", "Order saved; changes will take effect on reconnect.")};
    return {true, {}};
}
}
