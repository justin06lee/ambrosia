#include "bluetooth.h"
#include "dryrun.h"

#include <QDBusObjectPath>
#include <QRegularExpression>

#include <BluezQt/Adapter>
#include <BluezQt/Agent>
#include <BluezQt/Battery>
#include <BluezQt/Device>
#include <BluezQt/InitManagerJob>
#include <BluezQt/Manager>
#include <BluezQt/PendingCall>
#include <BluezQt/Request>
#include <BluezQt/Rfkill>

#include <QDir>

#include <algorithm>
#include <optional>

using namespace BluezQt;

class BluetoothPairingAgent final : public Agent
{
public:
    explicit BluetoothPairingAgent(Bluetooth *owner)
        : Agent(owner)
        , m_owner(owner)
    {
    }

    QDBusObjectPath objectPath() const override
    {
        return QDBusObjectPath(QStringLiteral("/org/ambrosia/settings/bluetooth/agent"));
    }

    Capability capability() const override
    {
        // BluezQt::Agent::Capability offers DisplayOnly, DisplayYesNo,
        // KeyboardOnly, and NoInputNoOutput; DisplayYesNo supports numeric
        // comparison, confirmation, authorization, and display callbacks.
        return DisplayYesNo;
    }

    void requestPasskey(DevicePtr device, const Request<quint32> &request) override
    {
        clearPending(true);
        m_device = device;
        m_passkeyReq = request;
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("passkey")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), QString()},
            {QStringLiteral("entered"), -1},
        });
    }

    void requestPinCode(DevicePtr device, const Request<QString> &request) override
    {
        clearPending(true);
        m_device = device;
        m_pinReq = request;
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("pinCode")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), QString()},
            {QStringLiteral("entered"), -1},
        });
    }

    void displayPasskey(DevicePtr device, const QString &passkey, const QString &entered) override
    {
        clearPending(false);
        m_device = device;
        m_displayOnly = true;
        bool ok = false;
        const int nEntered = entered.toInt(&ok);
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("displayPasskey")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), passkey},
            {QStringLiteral("entered"), ok ? nEntered : 0},
        });
    }

    void displayPinCode(DevicePtr device, const QString &pinCode) override
    {
        clearPending(false);
        m_device = device;
        m_displayOnly = true;
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("displayPin")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), pinCode},
            {QStringLiteral("entered"), -1},
        });
    }

    void requestConfirmation(DevicePtr device, const QString &passkey, const Request<> &request) override
    {
        clearPending(true);
        m_device = device;
        m_emptyReq = request;
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("confirm")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), passkey},
            {QStringLiteral("entered"), -1},
        });
    }

    void requestAuthorization(DevicePtr device, const Request<> &request) override
    {
        clearPending(true);
        m_device = device;
        m_emptyReq = request;
        m_owner->setPairingRequest({
            {QStringLiteral("kind"), QStringLiteral("justWorks")},
            {QStringLiteral("address"), device ? device->address() : QString()},
            {QStringLiteral("name"), device ? device->name() : QString()},
            {QStringLiteral("passkey"), QString()},
            {QStringLiteral("entered"), -1},
        });
    }

    void cancel() override
    {
        clearPending(false);
        m_owner->setPairingRequest({});
    }

    void release() override
    {
        clearPending(false);
        m_owner->setPairingRequest({});
    }

    void submitPasskey(const QString &passkey)
    {
        if (m_pinReq.has_value()) {
            const QString pin = passkey.trimmed();
            auto req = *m_pinReq;
            m_pinReq.reset();
            m_device.clear();
            m_owner->setPairingRequest({});
            if (!pin.isEmpty() && pin.size() <= 16)
                req.accept(pin);
            else
                req.reject();
            return;
        }
        if (!m_passkeyReq.has_value())
            return;
        bool ok = false;
        const quint32 code = passkey.trimmed().toUInt(&ok);
        auto req = *m_passkeyReq;
        m_passkeyReq.reset();
        m_device.clear();
        m_owner->setPairingRequest({});
        if (ok && code <= 999999u)
            req.accept(code);
        else
            req.reject();
    }

    void confirm(bool accept, bool ignore)
    {
        if (!m_emptyReq.has_value())
            return;
        auto req = *m_emptyReq;
        auto dev = m_device;
        m_emptyReq.reset();
        m_device.clear();
        m_owner->setPairingRequest({});
        if (accept) {
            req.accept();
        } else {
            req.reject();
            if (ignore && dev)
                dev->setBlocked(true);
        }
    }

    void cancelPending()
    {
        clearPending(true);
        m_owner->setPairingRequest({});
    }

private:
    void clearPending(bool notifyBluez)
    {
        if (m_passkeyReq.has_value()) {
            if (notifyBluez)
                m_passkeyReq->cancel();
            m_passkeyReq.reset();
        }
        if (m_pinReq.has_value()) {
            if (notifyBluez)
                m_pinReq->cancel();
            m_pinReq.reset();
        }
        if (m_emptyReq.has_value()) {
            if (notifyBluez)
                m_emptyReq->cancel();
            m_emptyReq.reset();
        }
        if (m_displayOnly && notifyBluez && m_device)
            m_device->cancelPairing();
        m_displayOnly = false;
        m_device.clear();
    }

    Bluetooth *m_owner;
    DevicePtr m_device;
    std::optional<Request<quint32>> m_passkeyReq;
    std::optional<Request<QString>> m_pinReq;
    std::optional<Request<>> m_emptyReq;
    bool m_displayOnly = false;
};

namespace
{
// The glyph for a device, by its BlueZ class with name-based refinement for
// BLE / dual-mode peripherals (AirPods, Magic Mouse/Trackpad, Keychron, DualSense).
QString kindOf(Device::Type type, const QString &name)
{
    const QString low = name.toLower();
    switch (type) {
    case Device::Phone:
    case Device::Modem:
        return QStringLiteral("phone");
    case Device::Computer:
    case Device::Network:
        return QStringLiteral("computer");
    case Device::Headset:
    case Device::Headphones:
        return QStringLiteral("headphones");
    case Device::AudioVideo:
        if (low.contains(QLatin1String("airpod")) || low.contains(QLatin1String("headphone"))
            || low.contains(QLatin1String("headset")) || low.contains(QLatin1String("buds"))
            || low.contains(QLatin1String("beats")) || low.contains(QLatin1String("wh-1000"))
            || low.contains(QLatin1String("wf-1000")) || low.contains(QLatin1String("bose qc")))
            return QStringLiteral("headphones");
        return QStringLiteral("speaker");
    case Device::Keyboard:
        return QStringLiteral("keyboard");
    case Device::Mouse:
        return QStringLiteral("mouse");
    case Device::Joypad:
    case Device::Toy:
        return QStringLiteral("gamepad");
    case Device::Wearable:
        return QStringLiteral("watch");
    default:
        if (low.contains(QLatin1String("airpod")) || low.contains(QLatin1String("headphone"))
            || low.contains(QLatin1String("headset")) || low.contains(QLatin1String("earbud"))
            || low.contains(QLatin1String("buds")))
            return QStringLiteral("headphones");
        if (low.contains(QLatin1String("mouse")) || low.contains(QLatin1String("trackpad"))
            || low.contains(QLatin1String("mx master")) || low.contains(QLatin1String("mx anywhere")))
            return QStringLiteral("mouse");
        if (low.contains(QLatin1String("keyboard")) || low.contains(QLatin1String("keychron"))
            || low.contains(QLatin1String("hhkb")))
            return QStringLiteral("keyboard");
        if (low.contains(QLatin1String("speaker")) || low.contains(QLatin1String("homepod"))
            || low.contains(QLatin1String("sonos")) || low.contains(QLatin1String("jbl")))
            return QStringLiteral("speaker");
        if (low.contains(QLatin1String("dualsense")) || low.contains(QLatin1String("dualshock"))
            || low.contains(QLatin1String("xbox")) || low.contains(QLatin1String("controller"))
            || low.contains(QLatin1String("gamepad")) || low.contains(QLatin1String("pro controller")))
            return QStringLiteral("gamepad");
        if (low.contains(QLatin1String("watch")))
            return QStringLiteral("watch");
        if (low.contains(QLatin1String("iphone")) || low.contains(QLatin1String("pixel"))
            || low.contains(QLatin1String("galaxy s")))
            return QStringLiteral("phone");
        return QStringLiteral("device");
    }
}
}

Bluetooth::Bluetooth(QObject *parent)
    : QObject(parent)
    , m_manager(new Manager(this))
    , m_controller(!QDir(QStringLiteral("/sys/class/bluetooth")).entryList({QStringLiteral("hci*")}, QDir::Dirs | QDir::System).isEmpty())
{
    m_refresh.setSingleShot(true);
    m_refresh.setInterval(0);
    connect(&m_refresh, &QTimer::timeout, this, &Bluetooth::refresh);
    m_renew.setInterval(120 * 1000);
    connect(&m_renew, &QTimer::timeout, this, [this] {
        if (m_adapter)
            m_adapter->setDiscoverable(true);
    });

    InitManagerJob *job = m_manager->init();
    connect(job, &InitManagerJob::result, this, [this](InitManagerJob *job) {
        if (job->error())
            qWarning("Settings: no Bluetooth: %s", qPrintable(job->errorText()));
        else
            setUp();
        m_ready = true;
        Q_EMIT adapterChanged();
    });
    job->start();
}

Bluetooth::~Bluetooth()
{
    unregisterPairingAgent();
    stopLooking();
}

void Bluetooth::registerPairingAgent()
{
    if (m_agentRegistered || !m_ready || !m_manager || dryRun("register Bluetooth pairing agent"))
        return;
    if (!m_agent)
        m_agent = new BluetoothPairingAgent(this);
    m_manager->registerAgent(m_agent);
    m_agentRegistered = true;
}

void Bluetooth::unregisterPairingAgent()
{
    if (m_agent)
        m_agent->cancelPending();
    if (!m_agentRegistered || !m_manager || !m_agent)
        return;
    m_manager->unregisterAgent(m_agent);
    m_agentRegistered = false;
}

void Bluetooth::setPairingRequest(const QVariantMap &req)
{
    if (req == m_pairingRequest)
        return;
    m_pairingRequest = req;
    Q_EMIT pairingRequestChanged();
}

void Bluetooth::submitPairingPasskey(const QString &passkey)
{
    if (m_agent)
        m_agent->submitPasskey(passkey);
    else
        setPairingRequest({});
}

void Bluetooth::confirmPairing(bool accept, bool ignore)
{
    if (m_agent)
        m_agent->confirm(accept, ignore);
    else
        setPairingRequest({});
}

void Bluetooth::cancelPairing()
{
    if (m_agent)
        m_agent->cancelPending();
    else
        setPairingRequest({});
}

void Bluetooth::setUp()
{
    auto later = [this] { m_refresh.start(); };
    connect(m_manager, &Manager::adapterAdded, this, &Bluetooth::findAdapter);
    connect(m_manager, &Manager::adapterRemoved, this, &Bluetooth::findAdapter);
    connect(m_manager, &Manager::usableAdapterChanged, this, &Bluetooth::findAdapter);
    connect(m_manager, &Manager::bluetoothBlockedChanged, this, &Bluetooth::enabledChanged);
    if (m_manager->rfkill())
        connect(m_manager->rfkill(), &Rfkill::stateChanged, this, &Bluetooth::enabledChanged);
    connect(m_manager, &Manager::deviceAdded, this, later);
    connect(m_manager, &Manager::deviceRemoved, this, later);
    connect(m_manager, &Manager::deviceChanged, this, later);
    findAdapter();
    if (m_watching)
        registerPairingAgent();
}

// The adapter: the one in use if there are more, else the first; a test
// one by its name (AMBROSIA_BT_ADAPTER=hci1).
void Bluetooth::findAdapter()
{
    AdapterPtr found = m_manager->usableAdapter();
    const QList<AdapterPtr> adapters = m_manager->adapters();
    if (!found && !adapters.isEmpty())
        found = adapters.first();
    if (const QString name = qEnvironmentVariable("AMBROSIA_BT_ADAPTER"); !name.isEmpty()) {
        for (const AdapterPtr &adapter : adapters) {
            if (adapter->ubi().endsWith(QLatin1Char('/') + name))
                found = adapter;
        }
    }
    if (found == m_adapter)
        return;
    stopLooking();
    if (m_adapter)
        m_adapter->disconnect(this);
    m_adapter = found;
    if (m_adapter) {
        connect(m_adapter.data(), &Adapter::poweredChanged, this, [this](bool powered) {
            if (!powered)
                m_renew.stop(); // discovery ends with it
            Q_EMIT enabledChanged();
            m_refresh.start();
            look();
        });
        connect(m_adapter.data(), &Adapter::nameChanged, this, &Bluetooth::adapterChanged);
        connect(m_adapter.data(), &Adapter::discoveringChanged, this, &Bluetooth::discoveringChanged);
    }
    Q_EMIT adapterChanged();
    Q_EMIT enabledChanged();
    Q_EMIT discoveringChanged();
    look();
    m_refresh.start();
}

bool Bluetooth::enabled() const
{
    return m_adapter && m_adapter->isPowered() && !m_manager->isBluetoothBlocked();
}

bool Bluetooth::blocked() const
{
    return m_manager->rfkill() && m_manager->rfkill()->state() == Rfkill::HardBlocked;
}

QString Bluetooth::name() const
{
    return m_adapter ? m_adapter->name() : QString();
}

bool Bluetooth::discovering() const
{
    return m_adapter && m_adapter->isDiscovering();
}

// Off, as KDE does it, blocks the radio (which outlasts a restart); on
// unblocks it and powers the adapter.
void Bluetooth::setEnabled(bool on)
{
    if (dryRun(on ? "enable Bluetooth (BlueZ)" : "disable Bluetooth (BlueZ)"))
        return;
    if (on) {
        if (m_manager->isBluetoothBlocked())
            m_manager->setBluetoothBlocked(false);
        if (m_adapter)
            m_adapter->setPowered(true);
    } else {
        m_manager->setBluetoothBlocked(true);
    }
}

void Bluetooth::setWatching(bool on)
{
    if (on == m_watching)
        return;
    m_watching = on;
    if (on) {
        look();
        registerPairingAgent();
    } else {
        unregisterPairingAgent();
        stopLooking();
    }
    Q_EMIT watchingChanged();
}

// While watching and on: discovering, and discoverable.
void Bluetooth::look()
{
    if (!m_watching || !m_adapter || !m_adapter->isPowered() || m_renew.isActive())
        return;
    m_wasDiscoverable = m_adapter->isDiscoverable();
    m_adapter->setDiscoverable(true);
    m_adapter->startDiscovery();
    m_renew.start();
}

// Leaves the adapter as it found it.
void Bluetooth::stopLooking()
{
    if (!m_renew.isActive())
        return;
    m_renew.stop();
    if (m_adapter && m_adapter->isPowered()) {
        m_adapter->stopDiscovery();
        if (!m_wasDiscoverable)
            m_adapter->setDiscoverable(false);
    }
}

void Bluetooth::refresh()
{
    QVariantList devices, nearby, blockedList;
    if (m_adapter && enabled()) {
        for (const DevicePtr &device : m_adapter->devices()) {
            const bool isBlocked = device->isBlocked();
            const bool paired = device->isPaired();
            if (isBlocked) {
                blockedList << QVariantMap{
                    {QStringLiteral("address"), device->address()},
                    {QStringLiteral("name"), device->name().isEmpty() ? device->address() : device->name()},
                    {QStringLiteral("kind"), kindOf(device->type(), device->name())},
                };
                continue;
            }
            if (!paired && device->remoteName().isEmpty())
                continue; // nameless: System Settings doesn't list them either
            connect(device.data(), &Device::batteryChanged, &m_refresh, qOverload<>(&QTimer::start), Qt::UniqueConnection);
            const BatteryPtr battery = device->battery();
            if (battery)
                connect(battery.data(), &Battery::percentageChanged, &m_refresh, qOverload<>(&QTimer::start), Qt::UniqueConnection);
            const QVariantMap row{
                {QStringLiteral("address"), device->address()},
                {QStringLiteral("name"), device->name()},
                {QStringLiteral("kind"), kindOf(device->type(), device->name())},
                {QStringLiteral("connected"), device->isConnected()},
                {QStringLiteral("busy"), m_busy.contains(device->address())},
                {QStringLiteral("battery"), battery ? battery->percentage() : -1},
            };
            (paired ? devices : nearby) << row;
        }
        const auto byName = [](const QVariant &a, const QVariant &b) {
            return a.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(b.toMap().value(QStringLiteral("name")).toString()) < 0;
        };
        std::sort(devices.begin(), devices.end(), [&](const QVariant &a, const QVariant &b) {
            const bool ac = a.toMap().value(QStringLiteral("connected")).toBool();
            const bool bc = b.toMap().value(QStringLiteral("connected")).toBool();
            if (ac != bc)
                return ac;
            return byName(a, b);
        });
        std::sort(nearby.begin(), nearby.end(), byName);
        std::sort(blockedList.begin(), blockedList.end(), byName);
    }
    if (devices == m_devices && nearby == m_nearby && blockedList == m_blockedDevices)
        return;
    m_devices = devices;
    m_nearby = nearby;
    m_blockedDevices = blockedList;
    Q_EMIT devicesChanged();
}

void Bluetooth::connectDevice(const QString &address)
{
    const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr();
    if (!device || m_busy.contains(address))
        return;
    m_busy.insert(address);
    m_refresh.start();
    if (device->isPaired()) {
        connectPaired(device);
        return;
    }
    // Pairing asks the session's agent for a code, if the device wants one.
    PendingCall *call = device->pair();
    if (!call) {
        done(device->address(), false, device->name());
        return;
    }
    connect(call, &PendingCall::finished, this, [this, device](PendingCall *call) {
        const QString reqKind = m_pairingRequest.value(QStringLiteral("kind")).toString();
        if ((reqKind == QLatin1String("displayPasskey") || reqKind == QLatin1String("displayPin"))
            && m_pairingRequest.value(QStringLiteral("address")).toString() == device->address()) {
            setPairingRequest({});
        }
        if (call->error()) {
            const QString err = call->errorText().trimmed();
            qWarning("Settings: pairing with %s failed: %s", qPrintable(device->name()), qPrintable(err));
            done(device->address(), false, device->name(),
                 err.isEmpty() ? QString() : tr("Couldn’t pair with “%1”: %2").arg(device->name().isEmpty() ? device->address() : device->name(), err));
            return;
        }
        device->setTrusted(true);
        connectPaired(device);
    });
}

void Bluetooth::connectPaired(const DevicePtr &device)
{
    PendingCall *call = device->connectToDevice();
    if (!call) {
        done(device->address(), false, device->name());
        return;
    }
    connect(call, &PendingCall::finished, this, [this, device](PendingCall *call) {
        // Some (a keyboard, a mouse) are connected by pairing already.
        const bool ok = !call->error() || device->isConnected();
        QString detail;
        if (!ok) {
            const QString err = call->errorText().trimmed();
            qWarning("Settings: connecting %s failed: %s", qPrintable(device->name()), qPrintable(err));
            if (!err.isEmpty())
                detail = tr("Couldn’t connect to “%1”: %2").arg(device->name().isEmpty() ? device->address() : device->name(), err);
        }
        done(device->address(), ok, device->name(), detail);
    });
}

void Bluetooth::done(const QString &address, bool ok, const QString &name, const QString &detail)
{
    m_busy.remove(address);
    m_refresh.start();
    if (ok) {
        if (!m_lastError.isEmpty()) {
            m_lastError.clear();
            Q_EMIT lastErrorChanged();
        }
        return;
    }
    m_lastError = detail;
    Q_EMIT lastErrorChanged();
    Q_EMIT failed(address, name);
}

void Bluetooth::watchActionCall(PendingCall *call, const QString &address, const QString &name, const QString &actionVerb)
{
    const QString label = name.isEmpty() ? address : name;
    if (!call) {
        m_lastError = tr("Couldn’t %1 “%2”.").arg(actionVerb, label);
        Q_EMIT lastErrorChanged();
        Q_EMIT failed(address, name);
        return;
    }
    connect(call, &PendingCall::finished, this, [this, address, name, label, actionVerb](PendingCall *finished) {
        m_refresh.start();
        if (!finished->error())
            return;
        const QString err = finished->errorText().trimmed();
        qWarning("Settings: %s %s failed: %s", qPrintable(actionVerb), qPrintable(label), qPrintable(err));
        m_lastError = err.isEmpty()
            ? tr("Couldn’t %1 “%2”.").arg(actionVerb, label)
            : tr("Couldn’t %1 “%2”: %3").arg(actionVerb, label, err);
        Q_EMIT lastErrorChanged();
        Q_EMIT failed(address, name);
    });
}

void Bluetooth::disconnectDevice(const QString &address)
{
    if (dryRun("disconnect Bluetooth device"))
        return;
    if (const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr())
        watchActionCall(device->disconnectFromDevice(), device->address(), device->name(), tr("disconnect"));
}

void Bluetooth::rename(const QString &address, const QString &name)
{
    if (dryRun("rename Bluetooth device"))
        return;
    const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr();
    if (device && !name.trimmed().isEmpty())
        watchActionCall(device->setName(name.trimmed()), device->address(), device->name(), tr("rename"));
}

void Bluetooth::forget(const QString &address)
{
    if (dryRun("forget Bluetooth device"))
        return;
    if (const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr())
        watchActionCall(m_adapter->removeDevice(device), device->address(), device->name(), tr("forget"));
}

void Bluetooth::unblockDevice(const QString &address)
{
    if (dryRun("unblock Bluetooth device"))
        return;
    if (const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr()) {
        watchActionCall(device->setBlocked(false), device->address(), device->name(), tr("unblock"));
        m_refresh.start();
    }
}

QVariantMap Bluetooth::details(const QString &address) const
{
    const DevicePtr device = m_adapter ? m_adapter->deviceForAddress(address) : DevicePtr();
    if (!device)
        return {};
    const BatteryPtr battery = device->battery();
    // Its firmware's version, from the Device ID it gives (modalias
    // bluetooth:v…p…dVVVV): 0x0100 is 1.0.0, as System Settings writes it.
    QString version;
    if (const auto match = QRegularExpression(QStringLiteral("d([0-9A-Fa-f]{4})$")).match(device->modalias()); match.hasMatch()) {
        const uint d = match.captured(1).toUInt(nullptr, 16);
        version = QStringLiteral("%1.%2.%3").arg(d >> 8).arg((d >> 4) & 0xf).arg(d & 0xf);
    }
    return {
        {QStringLiteral("name"), device->name()},
        {QStringLiteral("version"), version},
        {QStringLiteral("address"), device->address()},
        {QStringLiteral("kind"), kindOf(device->type(), device->name())},
        {QStringLiteral("connected"), device->isConnected()},
        {QStringLiteral("paired"), device->isPaired()},
        {QStringLiteral("battery"), battery ? battery->percentage() : -1},
    };
}
