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

#include <QProcess>
#include <QStandardPaths>
#include <algorithm>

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
            return QStringLiteral("USB Ethernet");
        if (device->udi().contains(QLatin1String("/thunderbolt")))
            return QStringLiteral("Thunderbolt Ethernet");
        return QStringLiteral("Ethernet");
    case Device::Wifi:
        return QStringLiteral("Wi‑Fi");
    case Device::Bluetooth: {
        const auto bt = device.objectCast<BluetoothDevice>();
        const QString name = bt ? bt->name() : QString();
        return name.isEmpty() ? QStringLiteral("Bluetooth PAN") : name;
    }
    default:
        return QStringLiteral("Cellular");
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
        if (const Connection::Ptr saved = connectionOf(device);
            saved && device->type() != Device::Wifi && !saved->name().startsWith(QLatin1String("Wired connection")))
            name = saved->name();
        const QVariantMap service{
            {QStringLiteral("id"), device->uni()},
            {QStringLiteral("name"), name},
            {QStringLiteral("kind"), kindOf(device->type())},
            {QStringLiteral("state"), stateOf(device)},
            {QStringLiteral("uuid"), connectionOf(device) ? connectionOf(device)->uuid() : QString()},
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

void Network::setServiceOrder(const QStringList &orderedUuids)
{
    const auto plan = ambrosia::network::buildServiceOrderMetrics(orderedUuids);
    if (plan.isEmpty() || dryRun("set network service order (route metrics)"))
        return;
    for (const auto &[uuid, metric] : plan) {
        const Connection::Ptr connection = findConnectionByUuid(uuid);
        if (!connection || !connection->settings())
            continue;
        auto settings = connection->settings();
        if (auto ipv4 = settings->setting(Setting::Ipv4).dynamicCast<Ipv4Setting>()) {
            ipv4->setInitialized(true);
            ipv4->setRouteMetric(metric);
        }
        if (auto ipv6 = settings->setting(Setting::Ipv6).dynamicCast<Ipv6Setting>()) {
            ipv6->setInitialized(true);
            ipv6->setRouteMetric(metric);
        }
        connection->update(settings->toMap());
    }
    m_refresh.start();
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

void Network::setFirewallActive(bool on)
{
    if (m_firewallBackend.isEmpty())
        readFirewall();
    if (m_firewallBackend.isEmpty()) {
        m_firewallActive = false;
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
            readFirewall();
        }
    });
    connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        readFirewall();
    });
    const QString unit = m_firewallBackend + QStringLiteral(".service");
    proc->start(QStringLiteral("pkexec"),
                {QStringLiteral("systemctl"), on ? QStringLiteral("enable") : QStringLiteral("disable"), QStringLiteral("--now"), unit});
}
