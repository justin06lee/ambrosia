#pragma once

#include <QObject>
#include <QtQml/qqmlregistration.h>

// Sharing: Remote Login (sshd, through systemd), Printer Sharing (CUPS),
// Screen Sharing (krdpserver user unit when installed), and the computer's
// local hostname (hostnamed). Privileged changes ask through polkit.
class Sharing : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool remoteLoginAvailable READ remoteLoginAvailable NOTIFY changed)
    Q_PROPERTY(bool remoteLogin READ remoteLogin NOTIFY changed)
    Q_PROPERTY(bool printerSharingAvailable READ printerSharingAvailable NOTIFY changed)
    Q_PROPERTY(bool printerSharing READ printerSharing NOTIFY changed)
    Q_PROPERTY(bool screenSharingAvailable READ screenSharingAvailable NOTIFY changed)
    Q_PROPERTY(bool screenSharing READ screenSharing NOTIFY changed)
    Q_PROPERTY(QString hostname READ hostname NOTIFY changed)
    Q_PROPERTY(QString user READ user CONSTANT)

public:
    explicit Sharing(QObject *parent = nullptr);

    bool remoteLoginAvailable() const { return m_available; }
    bool remoteLogin() const { return m_remoteLogin; }
    bool printerSharingAvailable() const { return m_printerAvailable; }
    bool printerSharing() const { return m_printerSharing; }
    bool screenSharingAvailable() const { return m_screenAvailable; }
    bool screenSharing() const { return m_screenSharing; }
    QString hostname() const { return m_hostname; }
    QString user() const;

    Q_INVOKABLE void read();
    Q_INVOKABLE void setRemoteLogin(bool on);
    Q_INVOKABLE void setPrinterSharing(bool on);
    Q_INVOKABLE void setScreenSharing(bool on);
    Q_INVOKABLE void setHostname(const QString &name);
    Q_INVOKABLE void copyAddress(const QString &text) const;

Q_SIGNALS:
    void changed();

private:
    bool m_available = false;
    bool m_remoteLogin = false;
    bool m_printerAvailable = false;
    bool m_printerSharing = false;
    bool m_screenAvailable = false;
    bool m_screenSharing = false;
    QString m_hostname;
};
