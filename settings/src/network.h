#pragma once

#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Network, on NetworkManager (NetworkManagerQt): the computer's network
// services as System Settings lists them — its Ethernet ports, Wi-Fi,
// phones that share their connection over Bluetooth and mobile broadband
// modems, each with whether it's connected — and the VPNs NetworkManager
// holds. Interfaces run outside NetworkManager (a VPN's own tunnel,
// containers' bridges) aren't services here, as on a Mac.
class Network : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // [{id, name, kind, state, uuid}]: kind "ethernet", "wifi", "bluetooth"
    // or "modem"; state "connected", "connecting", "off" (Wi-Fi's radio),
    // "inactive" (never joined on its own), "unconfigured" (nothing saved
    // for it) or "disconnected"; uuid its saved connection, if any. Those
    // connected first (System Settings' top box),
    // the rest after (Other Services); each in the order a Mac keeps its
    // services: wired, Wi-Fi, the rest.
    Q_PROPERTY(QVariantList connected READ connected NOTIFY servicesChanged)
    Q_PROPERTY(QVariantList others READ others NOTIFY servicesChanged)
    // {state} of the VPNs together, as System Settings' one VPN row: any
    // connected, connecting, or none; {} when there are none.
    Q_PROPERTY(QVariantMap vpn READ vpn NOTIFY servicesChanged)
    // [{uuid, name, state}] of each VPN, by name.
    Q_PROPERTY(QVariantList vpns READ vpns NOTIFY servicesChanged)
    Q_PROPERTY(bool firewallActive READ firewallActive NOTIFY firewallChanged)
    Q_PROPERTY(QString firewallBackend READ firewallBackend NOTIFY firewallChanged)
    Q_PROPERTY(QString firewallError READ firewallError NOTIFY firewallChanged)

public:
    explicit Network(QObject *parent = nullptr);

    QVariantList connected() const { return m_connected; }
    QVariantList others() const { return m_others; }
    QVariantMap vpn() const { return m_vpn; }
    QVariantList vpns() const { return m_vpns; }
    bool firewallActive() const { return m_firewallActive; }
    QString firewallBackend() const { return m_firewallBackend; }
    QString firewallError() const { return m_firewallError; }

    Q_INVOKABLE void readFirewall();
    Q_INVOKABLE void setFirewallActive(bool on);
    Q_INVOKABLE void clearFirewallError();

    // Make Inactive leaves it and stops it joining on its own, kept in its
    // saved connection; Make Active undoes both.
    Q_INVOKABLE void setActive(const QString &id, bool on);
    // Delete Service…: what's saved for it. The port stays, not configured.
    Q_INVOKABLE void deleteService(const QString &uuid);
    Q_INVOKABLE void setVpnActive(const QString &uuid, bool on);
    // A service's settings (connectiondetails.h).
    Q_INVOKABLE QVariantMap details(const QString &uuid) const;
    Q_INVOKABLE void applyDetails(const QString &uuid, const QVariantMap &changes);
    // All services sorted by saved route-metric (never connected-first).
    Q_INVOKABLE QVariantList orderedServices() const;
    // Reorders NetworkManager service priorities per device (all Wi-Fi profiles
    // for a wireless device) via ascending ipv4/ipv6 route-metric, reapplying
    // live active devices and emitting serviceOrderDone(ok, message) from replies.
    Q_INVOKABLE void setServiceOrder(const QStringList &orderedIds);

Q_SIGNALS:
    void servicesChanged();
    void detailsChanged();
    void firewallChanged();
    void serviceOrderDone(bool ok, const QString &message);

private:
    void watch();
    void refresh();

    QTimer m_refresh;
    QVariantList m_connected;
    QVariantList m_others;
    QVariantMap m_vpn;
    QVariantList m_vpns;
    bool m_firewallActive = false;
    QString m_firewallBackend;
    QString m_firewallError;
};
