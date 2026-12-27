#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

// Bridges System Settings' Apple Account & iCloud pane with /usr/bin/ambrosia-icloud.
class AppleAccount : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool signedIn READ signedIn NOTIFY changed)
    Q_PROPERTY(QString appleId READ appleId NOTIFY changed)
    Q_PROPERTY(QString displayName READ displayName NOTIFY changed)
    Q_PROPERTY(QString initials READ initials NOTIFY changed)
    Q_PROPERTY(QString avatarPath READ avatarPath NOTIFY changed)
    Q_PROPERTY(bool hasAppPassword READ hasAppPassword NOTIFY changed)
    Q_PROPERTY(bool hasWebSession READ hasWebSession NOTIFY changed)
    Q_PROPERTY(bool twoFactorRequired READ twoFactorRequired NOTIFY changed)
    Q_PROPERTY(bool adpBlocked READ adpBlocked NOTIFY changed)
    Q_PROPERTY(QString webAuthStatus READ webAuthStatus NOTIFY changed)
    Q_PROPERTY(QString lastError READ lastError NOTIFY changed)
    Q_PROPERTY(bool stateCorrupt READ stateCorrupt NOTIFY changed)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(QVariantMap services READ services NOTIFY changed)
    Q_PROPERTY(QVariantMap counts READ counts NOTIFY changed)
    Q_PROPERTY(QVariantMap lastSync READ lastSync NOTIFY changed)
    Q_PROPERTY(QVariantMap partial READ partial NOTIFY changed)
    Q_PROPERTY(QString driveDir READ driveDir NOTIFY changed)
    Q_PROPERTY(QString photosDir READ photosDir NOTIFY changed)

public:
    explicit AppleAccount(QObject *parent = nullptr);

    bool signedIn() const { return m_signedIn; }
    QString appleId() const { return m_appleId; }
    QString displayName() const { return m_displayName; }
    QString initials() const;
    QString avatarPath() const { return m_avatarPath; }
    bool hasAppPassword() const { return m_hasAppPassword; }
    bool hasWebSession() const { return m_hasWebSession; }
    bool twoFactorRequired() const { return m_twoFactorRequired; }
    bool adpBlocked() const { return m_adpBlocked; }
    QString webAuthStatus() const { return m_webAuthStatus; }
    QString lastError() const { return m_lastError; }
    bool stateCorrupt() const { return m_stateCorrupt; }
    bool busy() const { return m_busy; }
    QVariantMap services() const { return m_services; }
    QVariantMap counts() const { return m_counts; }
    QVariantMap lastSync() const { return m_lastSync; }
    QVariantMap partial() const { return m_partial; }
    QString driveDir() const { return m_driveDir; }
    QString photosDir() const { return m_photosDir; }

    Q_INVOKABLE void refresh();
    Q_INVOKABLE void loginApp(const QString &appleId, const QString &name, const QString &appPassword);
    Q_INVOKABLE void loginWeb(const QString &appleId, const QString &password);
    Q_INVOKABLE void verifyTwoFactor(const QString &code);
    Q_INVOKABLE void setService(const QString &service, bool enabled);
    Q_INVOKABLE void syncNow(const QString &service = QString());
    Q_INVOKABLE void signOut();
    Q_INVOKABLE void openUrl(const QString &url) const;

Q_SIGNALS:
    void changed();
    void busyChanged();
    void twoFactorNeeded();
    void authFinished(bool ok, const QString &message);

private:
    QString executable() const;
    QString configPath() const;
    void loadFromDisk();
    void runHelper(const QStringList &args, const QByteArray &stdinData, const QString &tag);

    QFileSystemWatcher m_watcher;
    bool m_signedIn = false;
    bool m_stateCorrupt = false;
    QString m_appleId;
    QString m_displayName;
    QString m_avatarPath;
    bool m_hasAppPassword = false;
    bool m_hasWebSession = false;
    bool m_twoFactorRequired = false;
    bool m_adpBlocked = false;
    QString m_webAuthStatus;
    QString m_lastError;
    bool m_busy = false;
    QVariantMap m_services;
    QVariantMap m_counts;
    QVariantMap m_lastSync;
    QVariantMap m_partial;
    QString m_driveDir;
    QString m_photosDir;
};
