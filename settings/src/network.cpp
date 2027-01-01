#include "network.h"

#include "connectiondetails.h"
#include "dryrun.h"
#include "network_order.h"

#include <NetworkManagerQt/ActiveConnection>
#include <NetworkManagerQt/BluetoothDevice>
#include <NetworkManagerQt/Connection>
#include <NetworkManagerQt/ConnectionSettings>
#include <NetworkManagerQt/Device>
#include <NetworkManagerQt/Ipv4Setting>
#include <NetworkManagerQt/Ipv6Setting>
#include <NetworkManagerQt/Manager>
#include <NetworkManagerQt/Settings>

#include <QCoreApplication>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QProcess>
#include <QStandardPaths>
#include <algorithm>
#include <memory>

using namespace NetworkManager;

namespace
{
// A Mac's services in its order: wired, Wi-Fi, the rest; -1 for an
// interface that isn't one.
int kindOrder(Device::Type type)
{
    switch (type) {
    case Device::Ethernet:
        return 0;
    case Device::Wifi:
        return 1;
    case Device::Bluetooth:
        return 2;
    case Device::Modem:
        return 3;
    default:
        return -1;
    }
}

QString kindOf(Device::Type type)
{
    switch (type) {
    case Device::Ethernet:
        return QStringLiteral("ethernet");
    case Device::Wifi:
        return QStringLiteral("wifi");
    case Device::Bluetooth:
        return QStringLiteral("bluetooth");
    default:
        return QStringLiteral("modem");
    }
}

// What System Settings would call it: a port by what it is ("Ethernet",
// "USB Ethernet"; numbered when there are more), a phone by its name.
QString baseName(const Device::Ptr &device)
{
    switch (device->type()) {
    case Device::Ethernet:
        // Udi is the interface's place in sysfs.
        if (device->udi().contains(QLatin1String("/usb")))
            return QCoreApplication::translate("Ambrosia", "USB Ethernet");
        if (device->udi().contains(QLatin1String("/thunderbolt")))
            return QCoreApplication::translate("Ambrosia", "Thunderbolt Ethernet");
        return QCoreApplication::translate("Ambrosia", "Ethernet");
    case Device::Wifi:
        return QCoreApplication::translate("Ambrosia", "Wi‑Fi");
    case Device::Bluetooth: {
        const auto bt = device.objectCast<BluetoothDevice>();
        const QString name = bt ? bt->name() : QString();
        return name.isEmpty() ? QCoreApplication::translate("Ambrosia", "Bluetooth PAN") : name;
    }
    default:
        return QCoreApplication::translate("Ambrosia", "Cellular");
    }
}

// What's saved for a service: in use, or one it could use. An Ethernet port
// with no cable has none NetworkManager calls available, so its own are
// looked for: wired, for this port or any.
Connection::Ptr connectionOf(const Device::Ptr &device)
{
    if (const ActiveConnection::Ptr active = device->activeConnection(); active && active->connection())
        return active->connection();
    if (const Connection::List available = device->availableConnections(); !available.isEmpty())
        return available.first();
    if (device->type() == Device::Ethernet) {
        for (const Connection::Ptr &connection : listConnections()) {
            const ConnectionSettings::Ptr settings = connection ? connection->settings() : ConnectionSettings::Ptr();
            if (settings && settings->connectionType() == ConnectionSettings::Wired
                && (settings->interfaceName().isEmpty() || settings->interfaceName() == device->interfaceName()))
                return connection;
        }
    }
    return {};
}

Device::Ptr deviceOf(const QString &uuid)
{
    for (const Device::Ptr &device : networkInterfaces()) {
        if (const Connection::Ptr connection = connectionOf(device); connection && connection->uuid() == uuid)
            return device;
    }
    return {};
}

QString stateOf(const Device::Ptr &device)
{
    if (device->type() == Device::Wifi && !isWirelessEnabled())
        return QStringLiteral("off");
    const Connection::Ptr saved = connectionOf(device);
    const auto idle = [&saved] {
        return (!saved || !saved->settings()) ? QStringLiteral("unconfigured") : saved->settings()->autoconnect() ? QStringLiteral("disconnected") : QStringLiteral("inactive");
    };
    switch (device->state()) {
    case Device::Activated:
        return QStringLiteral("connected");
    case Device::Preparing:
    case Device::ConfiguringHardware:
    case Device::NeedAuth:
    case Device::ConfiguringIp:
    case Device::CheckingIp:
    case Device::WaitingForSecondaries:
        return QStringLiteral("connecting");
    default:
        return device->type() == Device::Wifi ? QStringLiteral("disconnected") : idle();
    }
}

bool isVpn(ConnectionSettings::ConnectionType type)
{
    return type == ConnectionSettings::Vpn || type == ConnectionSettings::WireGuard;
}
}

Network::Network(QObject *parent)
    : QObject(parent)
{
    // Changes come in bursts (a connection activating steps through its
    // states); one look after them.
    m_refresh.setSingleShot(true);
    m_refresh.setInterval(100);
    connect(&m_refresh, &QTimer::timeout, this, &Network::refresh);

    const auto later = qOverload<>(&QTimer::start);
    if (auto *n = notifier()) {
        connect(n, &Notifier::deviceAdded, &m_refresh, later);
        connect(n, &Notifier::deviceRemoved, &m_refresh, later);
        connect(n, &Notifier::wirelessEnabledChanged, &m_refresh, later);
        connect(n, &Notifier::activeConnectionsChanged, &m_refresh, later);
    }
    if (auto *sn = settingsNotifier()) {
        connect(sn, &SettingsNotifier::connectionAdded, &m_refresh, later);
        connect(sn, &SettingsNotifier::connectionRemoved, &m_refresh, later);
    }
    refresh();
}

// Each device's and active VPN's state, once each.
void Network::watch()
{
    const auto later = qOverload<>(&QTimer::start);
    for (const Device::Ptr &device : networkInterfaces()) {
        if (device)
            connect(device.data(), &Device::stateChanged, &m_refresh, later, Qt::UniqueConnection);
    }
    for (const ActiveConnection::Ptr &active : activeConnections()) {
        if (active && isVpn(active->type()))
            connect(active.data(), &ActiveConnection::stateChanged, &m_refresh, later, Qt::UniqueConnection);
    }
}

void Network::refresh()
{
    watch();

    Device::List devices;
    for (const Device::Ptr &device : networkInterfaces()) {
        if (device->managed() && kindOrder(device->type()) >= 0)
            devices.append(device);
    }
    std::sort(devices.begin(), devices.end(), [](const Device::Ptr &a, const Device::Ptr &b) {
        if (kindOrder(a->type()) != kindOrder(b->type()))
            return kindOrder(a->type()) < kindOrder(b->type());
        return a->interfaceName() < b->interfaceName();
    });

    QVariantList connected, others;
    QHash<QString, int> named;
    for (const Device::Ptr &device : devices) {
        QString name = baseName(device);
        if (const int n = ++named[name]; n > 1)
            name += QLatin1Char(' ') + QString::number(n);
        // One the user has named goes by that (Details…'s Name).
        const Connection::Ptr saved = connectionOf(device);
        if (saved && device->type() != Device::Wifi && !saved->name().startsWith(QLatin1String("Wired connection")))
            name = saved->name();
        int routeMetric = -1;
        auto readMetric = [](const Connection::Ptr &c) -> int {
            if (!c || !c->settings())
                return -1;
            const auto ipv4 = c->settings()->setting(Setting::Ipv4).dynamicCast<Ipv4Setting>();
            return (ipv4 && ipv4->routeMetric() >= 0) ? ipv4->routeMetric() : -1;
        };
        if (device->type() == Device::Wifi) {
            for (const Connection::Ptr &c : listConnections()) {
                if (!c || !c->settings() || c->settings()->connectionType() != ConnectionSettings::Wireless)
                    continue;
                const QString iface = c->settings()->interfaceName();
                if (!iface.isEmpty() && iface != device->interfaceName())
                    continue;
                const int m = readMetric(c);
                if (m >= 0 && (routeMetric < 0 || m < routeMetric))
                    routeMetric = m;
            }
        } else {
            routeMetric = readMetric(saved);
        }
        const QVariantMap service{
            {QStringLiteral("id"), device->uni()},
            {QStringLiteral("name"), name},
            {QStringLiteral("kind"), kindOf(device->type())},
            {QStringLiteral("state"), stateOf(device)},
            {QStringLiteral("uuid"), saved ? saved->uuid() : QString()},
            {QStringLiteral("routeMetric"), routeMetric},
        };
        (service.value(QStringLiteral("state")) == QLatin1String("connected") ? connected : others).append(service);
    }

    QVariantMap vpn;
    QVariantList vpns;
    for (const Connection::Ptr &connection : listConnections()) {
        if (!connection || !connection->settings() || !isVpn(connection->settings()->connectionType()))
            continue;
        vpn.insert(QStringLiteral("state"), QStringLiteral("disconnected"));
        QString state = QStringLiteral("disconnected");
        for (const ActiveConnection::Ptr &active : activeConnections()) {
            if (active && active->uuid() == connection->uuid())
                state = active->state() == ActiveConnection::Activated ? QStringLiteral("connected") : QStringLiteral("connecting");
        }
        vpns << QVariantMap{
            {QStringLiteral("uuid"), connection->uuid()},
            {QStringLiteral("name"), connection->name()},
            {QStringLiteral("state"), state},
        };
    }
    std::sort(vpns.begin(), vpns.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(b.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    if (!vpn.isEmpty()) {
        for (const ActiveConnection::Ptr &active : activeConnections()) {
            if (!active || !isVpn(active->type()))
                continue;
            if (active->state() == ActiveConnection::Activated) {
                vpn.insert(QStringLiteral("state"), QStringLiteral("connected"));
                break;
            }
            if (active->state() == ActiveConnection::Activating)
                vpn.insert(QStringLiteral("state"), QStringLiteral("connecting"));
        }
    }

    if (connected == m_connected && others == m_others && vpn == m_vpn && vpns == m_vpns)
        return;
    m_connected = connected;
    m_others = others;
    m_vpn = vpn;
    m_vpns = vpns;
    Q_EMIT servicesChanged();
    Q_EMIT detailsChanged();
}

void Network::setActive(const QString &id, bool on)
{
    const Device::Ptr device = findNetworkInterface(id);
    if (!device || device->type() == Device::Wifi)
        return;
    const Connection::Ptr saved = connectionOf(device);
    if (!saved)
        return;
    ConnectionDetails::apply(saved, device, {{QStringLiteral("autoJoin"), on}}, this, [this] { m_refresh.start(); });
    if (on)
        activateConnection(saved->path(), device->uni(), QStringLiteral("/"));
    else
        device->disconnectInterface();
}

void Network::deleteService(const QString &uuid)
{
    if (const Connection::Ptr connection = findConnectionByUuid(uuid))
        connection->remove();
}

void Network::setVpnActive(const QString &uuid, bool on)
{
    const Connection::Ptr connection = findConnectionByUuid(uuid);
    if (!connection)
        return;
    if (on) {
        activateConnection(connection->path(), QStringLiteral("/"), QStringLiteral("/"));
        return;
    }
    for (const ActiveConnection::Ptr &active : activeConnections()) {
        if (active && active->uuid() == uuid)
            deactivateConnection(active->path());
    }
}

QVariantMap Network::details(const QString &uuid) const
{
    return ConnectionDetails::read(findConnectionByUuid(uuid), deviceOf(uuid));
}

void Network::applyDetails(const QString &uuid, const QVariantMap &changes)
{
    ConnectionDetails::apply(findConnectionByUuid(uuid), deviceOf(uuid), changes, this, [this] {
        m_refresh.start();
        Q_EMIT detailsChanged();
    });
}

QVariantList Network::orderedServices() const
{
    QVector<ambrosia::network::ServiceOrderEntry> entries;
    int rank = 0;
    auto collect = [&](const QVariantList &list) {
        for (const QVariant &v : list) {
            const QVariantMap m = v.toMap();
            const QString id = m.value(QStringLiteral("id")).toString();
            if (id.isEmpty())
                continue;
            entries.append({
                id,
                m.value(QStringLiteral("name")).toString(),
                m.value(QStringLiteral("kind")).toString(),
                m.value(QStringLiteral("routeMetric"), -1).toInt(),
                rank++,
            });
        }
    };
    collect(m_connected);
    collect(m_others);
    const auto sorted = ambrosia::network::sortServicesByMetric(entries);
    QVariantList out;
    for (const auto &e : sorted) {
        out.append(QVariantMap{
            {QStringLiteral("id"), e.id},
            {QStringLiteral("name"), e.name},
            {QStringLiteral("kind"), e.kind},
            {QStringLiteral("routeMetric"), e.metric},
        });
    }
    return out;
}

void Network::setServiceOrder(const QStringList &orderedIds)
{
    const auto plan = ambrosia::network::buildServiceOrderMetrics(orderedIds);
    if (plan.isEmpty()) {
        Q_EMIT serviceOrderDone(true, {});
        return;
    }
    if (dryRun("set network service order (route metrics)")) {
        Q_EMIT serviceOrderDone(true, {});
        return;
    }

    struct PendingUpdate {
        QString uuid;
        int prevV4 = -1;
        int prevV6 = -1;
        int targetMetric = 100;
        Device::Ptr activeDev;
    };
    QVector<PendingUpdate> updates;
    QSet<QString> seenConns;

    for (const auto &[id, metric] : plan) {
        const Device::Ptr dev = findNetworkInterface(id);
        QVector<Connection::Ptr> targets;
        if (dev && dev->type() == Device::Wifi) {
            // Apply Wi-Fi priority across ALL saved wireless profiles for this
            // interface (and unbound profiles) so switching SSIDs keeps the order.
            for (const Connection::Ptr &c : listConnections()) {
                if (!c || !c->settings() || c->settings()->connectionType() != ConnectionSettings::Wireless)
                    continue;
                const QString iface = c->settings()->interfaceName();
                if (iface.isEmpty() || iface == dev->interfaceName())
                    targets.append(c);
            }
        } else if (dev) {
            if (const Connection::Ptr c = connectionOf(dev))
                targets.append(c);
        } else if (const Connection::Ptr byUuid = findConnectionByUuid(id)) {
            targets.append(byUuid);
        }

        for (const Connection::Ptr &conn : targets) {
            if (!conn || !conn->settings() || seenConns.contains(conn->uuid()))
                continue;
            seenConns.insert(conn->uuid());
            const auto settings = conn->settings();
            const auto ipv4 = settings->setting(Setting::Ipv4).dynamicCast<Ipv4Setting>();
            const auto ipv6 = settings->setting(Setting::Ipv6).dynamicCast<Ipv6Setting>();
            const int prevV4 = (ipv4 && ipv4->routeMetric() >= 0) ? ipv4->routeMetric() : -1;
            const int prevV6 = (ipv6 && ipv6->routeMetric() >= 0) ? ipv6->routeMetric() : -1;
            Device::Ptr liveDev;
            if (dev && dev->activeConnection() && dev->activeConnection()->uuid() == conn->uuid())
                liveDev = dev;
            updates.append({conn->uuid(), prevV4, prevV6, metric, liveDev});
        }
    }

    if (updates.isEmpty()) {
        Q_EMIT serviceOrderDone(false, tr("No saved network profiles could be updated."));
        return;
    }

    const QString nmcli = QStandardPaths::findExecutable(QStringLiteral("nmcli"));
    if (nmcli.isEmpty()) {
        Q_EMIT serviceOrderDone(false, tr("nmcli is not available to update network service order."));
        return;
    }

    struct BatchState {
        QString nmcliPath;
        QVector<PendingUpdate> updates;
        QVector<PendingUpdate> succeeded;
        int remainingUpdates = 0;
        int remainingRollbacks = 0;
        int failedRollbacks = 0;
        int remainingReapplies = 0;
        int failedReapplies = 0;
        QString firstError;
    };
    auto state = std::make_shared<BatchState>();
    state->nmcliPath = nmcli;
    state->updates = updates;
    state->remainingUpdates = updates.size();

    auto finishBatch = [this, state]() {
        const auto outcome = ambrosia::network::formatServiceOrderOutcome(
            state->firstError,
            state->succeeded.size(),
            state->failedRollbacks,
            state->failedReapplies);
        m_refresh.start();
        Q_EMIT serviceOrderDone(outcome.ok, outcome.message);
    };

    auto startRollbacks = [this, state, finishBatch]() {
        if (state->succeeded.isEmpty()) {
            finishBatch();
            return;
        }
        state->remainingRollbacks = state->succeeded.size();
        for (const PendingUpdate &s : state->succeeded) {
            const QStringList args = ambrosia::network::buildNmcliMetricArgs(s.uuid, s.prevV4, s.prevV6);
            auto *proc = new QProcess(this);
            auto doneOne = [state, finishBatch](bool ok) {
                if (!ok)
                    state->failedRollbacks++;
                if (--state->remainingRollbacks == 0)
                    finishBatch();
            };
            connect(proc, &QProcess::errorOccurred, this, [proc, doneOne](QProcess::ProcessError err) {
                if (err == QProcess::FailedToStart) {
                    proc->deleteLater();
                    doneOne(false);
                }
            });
            connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [proc, doneOne](int code, QProcess::ExitStatus st) {
                proc->deleteLater();
                doneOne(st == QProcess::NormalExit && code == 0);
            });
            proc->start(state->nmcliPath, args);
        }
    };

    auto startReapplies = [this, state, finishBatch]() {
        QVector<Device::Ptr> liveDevs;
        for (const PendingUpdate &s : state->succeeded) {
            if (s.activeDev && !liveDevs.contains(s.activeDev))
                liveDevs.append(s.activeDev);
        }
        if (liveDevs.isEmpty()) {
            finishBatch();
            return;
        }
        state->remainingReapplies = liveDevs.size();
        for (const Device::Ptr &dev : liveDevs) {
            // Empty map tells NetworkManager to reapply the saved connection
            // already on disk without touching or stripping secrets.
            QDBusPendingReply<> reply = dev->reapplyConnection(NMVariantMapMap(), 0, 0);
            auto *watcher = new QDBusPendingCallWatcher(reply, this);
            connect(watcher, &QDBusPendingCallWatcher::finished, this, [watcher, state, finishBatch] {
                watcher->deleteLater();
                if (watcher->isError())
                    state->failedReapplies++;
                if (--state->remainingReapplies == 0)
                    finishBatch();
            });
        }
    };

    // Update each profile incrementally via `nmcli connection modify` so
    // saved Wi-Fi/VPN passwords & secrets are preserved untouched.
    for (const PendingUpdate &u : updates) {
        const QStringList args = ambrosia::network::buildNmcliMetricArgs(u.uuid, u.targetMetric, u.targetMetric);
        auto *proc = new QProcess(this);
        auto onUpdateDone = [state, u, startRollbacks, startReapplies](bool ok, const QString &errMsg) {
            if (ok) {
                state->succeeded.append(u);
            } else if (state->firstError.isEmpty()) {
                state->firstError = errMsg.isEmpty() ? tr("Couldn't update network service order.") : errMsg;
            }
            if (--state->remainingUpdates == 0) {
                if (!state->firstError.isEmpty())
                    startRollbacks();
                else
                    startReapplies();
            }
        };
        connect(proc, &QProcess::errorOccurred, this, [proc, onUpdateDone](QProcess::ProcessError err) {
            if (err == QProcess::FailedToStart) {
                proc->deleteLater();
                onUpdateDone(false, tr("Couldn't start nmcli."));
            }
        });
        connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [proc, onUpdateDone](int code, QProcess::ExitStatus st) {
            proc->setReadChannel(QProcess::StandardError);
            const QString msg = QString::fromLocal8Bit(proc->read(4096)).trimmed();
            proc->deleteLater();
            onUpdateDone(st == QProcess::NormalExit && code == 0, msg);
        });
        proc->start(state->nmcliPath, args);
    }
}

void Network::readFirewall()
{
    static const QStringList units = {QStringLiteral("firewalld"), QStringLiteral("ufw"), QStringLiteral("nftables")};
    QString backend;
    bool active = false;
    QProcess probe;
    probe.start(QStringLiteral("systemctl"),
                {QStringLiteral("is-active"), QStringLiteral("firewalld.service"),
                 QStringLiteral("ufw.service"), QStringLiteral("nftables.service")});
    if (probe.waitForFinished(1000)) {
        const QStringList states = QString::fromUtf8(probe.read(8192)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
        for (int i = 0; i < units.size() && i < states.size(); ++i) {
            if (states.at(i).trimmed() == QLatin1String("active")) {
                backend = units.at(i);
                active = true;
                break;
            }
        }
    } else {
        probe.kill();
        probe.waitForFinished(200);
    }
    if (backend.isEmpty()) {
        if (!QStandardPaths::findExecutable(QStringLiteral("firewall-cmd")).isEmpty())
            backend = QStringLiteral("firewalld");
        else if (!QStandardPaths::findExecutable(QStringLiteral("ufw")).isEmpty())
            backend = QStringLiteral("ufw");
        else if (!QStandardPaths::findExecutable(QStringLiteral("nft")).isEmpty())
            backend = QStringLiteral("nftables");
    }
    if (m_firewallBackend != backend || m_firewallActive != active) {
        m_firewallBackend = backend;
        m_firewallActive = active;
        Q_EMIT firewallChanged();
    }
}

void Network::clearFirewallError()
{
    if (!m_firewallError.isEmpty()) {
        m_firewallError.clear();
        Q_EMIT firewallChanged();
    }
}

void Network::setFirewallActive(bool on)
{
    if (!m_firewallError.isEmpty()) {
        m_firewallError.clear();
        Q_EMIT firewallChanged();
    }
    if (m_firewallBackend.isEmpty())
        readFirewall();
    if (m_firewallBackend.isEmpty()) {
        m_firewallActive = false;
        m_firewallError = tr("No supported firewall service is installed.");
        Q_EMIT firewallChanged();
        return;
    }
    static const QStringList allowed = {QStringLiteral("firewalld"), QStringLiteral("ufw"), QStringLiteral("nftables")};
    if (!allowed.contains(m_firewallBackend))
        return;
    if (dryRun(qPrintable(QStringLiteral("set %1 firewall %2").arg(m_firewallBackend, on ? QStringLiteral("on") : QStringLiteral("off"))))) {
        m_firewallActive = on;
        Q_EMIT firewallChanged();
        return;
    }
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            proc->deleteLater();
            m_firewallError = tr("Couldn’t start pkexec to change firewall settings.");
            readFirewall();
            Q_EMIT firewallChanged();
        }
    });
    connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [this, proc](int code, QProcess::ExitStatus st) {
        proc->setReadChannel(QProcess::StandardError);
        const QString errOut = QString::fromLocal8Bit(proc->read(4096)).trimmed();
        proc->deleteLater();
        if (st != QProcess::NormalExit || code != 0) {
            if (code == 126 || code == 127)
                m_firewallError = tr("Authentication was cancelled or denied.");
            else
                m_firewallError = errOut.isEmpty()
                    ? tr("Couldn’t change firewall state (exit code %1).").arg(code)
                    : errOut;
        } else {
            m_firewallError.clear();
        }
        readFirewall();
        Q_EMIT firewallChanged();
    });
    const QString unit = m_firewallBackend + QStringLiteral(".service");
    proc->start(QStringLiteral("pkexec"),
                {QStringLiteral("systemctl"), on ? QStringLiteral("enable") : QStringLiteral("disable"), QStringLiteral("--now"), unit});
}
