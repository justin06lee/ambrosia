#include "sharing.h"

#include "dryrun.h"

#include <QClipboard>
#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusReply>
#include <QGuiApplication>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>

using namespace Qt::StringLiterals;

namespace
{
const auto systemd = u"org.freedesktop.systemd1"_s;
const auto managerPath = u"/org/freedesktop/systemd1"_s;
const auto manager = u"org.freedesktop.systemd1.Manager"_s;
const auto sshd = u"sshd.service"_s;
const auto hostnamed = u"org.freedesktop.hostname1"_s;
}

Sharing::Sharing(QObject *parent)
    : QObject(parent)
{
    read();
}

QString Sharing::user() const
{
    return qEnvironmentVariable("USER");
}

void Sharing::read()
{
    QDBusInterface host(hostnamed, u"/org/freedesktop/hostname1"_s, hostnamed, QDBusConnection::systemBus());
    m_hostname = host.property("Hostname").toString();

    QDBusInterface systemdManager(systemd, managerPath, manager, QDBusConnection::systemBus());
    const QDBusReply<QDBusObjectPath> path = systemdManager.call(u"LoadUnit"_s, sshd);
    if (path.isValid() && !path.value().path().isEmpty()) {
        QDBusInterface unit(systemd, path.value().path(), u"org.freedesktop.systemd1.Unit"_s, QDBusConnection::systemBus());
        m_available = unit.property("LoadState").toString() == "loaded"_L1;
        m_remoteLogin = unit.property("ActiveState").toString() == "active"_L1;
    } else {
        m_available = false;
        m_remoteLogin = false;
    }

    // Printer Sharing via CUPS (`cupsctl`).
    const QString cupsctl = QStandardPaths::findExecutable(u"cupsctl"_s);
    m_printerAvailable = !cupsctl.isEmpty();
    m_printerSharing = false;
    if (m_printerAvailable) {
        QProcess p;
        p.start(cupsctl, {});
        if (p.waitForFinished(1200)) {
            if (p.exitStatus() == QProcess::NormalExit && p.exitCode() == 0) {
                const QStringList lines = QString::fromUtf8(p.read(256 * 1024)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
                for (const QString &line : lines) {
                    if (line.trimmed() == u"_share_printers=1"_s) {
                        m_printerSharing = true;
                        break;
                    }
                }
            }
        } else {
            p.kill();
            p.waitForFinished(200);
        }
    }

    // Screen Sharing via KDE's krdpserver user unit when installed.
    QDBusInterface userSystemd(systemd, managerPath, manager, QDBusConnection::sessionBus());
    const QDBusReply<QDBusObjectPath> rdpPath = userSystemd.call(u"LoadUnit"_s, u"app-org.kde.krdpserver.service"_s);
    if (rdpPath.isValid() && !rdpPath.value().path().isEmpty()) {
        QDBusInterface unit(systemd, rdpPath.value().path(), u"org.freedesktop.systemd1.Unit"_s, QDBusConnection::sessionBus());
        m_screenAvailable = unit.property("LoadState").toString() == "loaded"_L1;
        m_screenSharing = unit.property("ActiveState").toString() == "active"_L1;
    } else {
        m_screenAvailable = false;
        m_screenSharing = false;
    }

    Q_EMIT changed();
}

void Sharing::setRemoteLogin(bool on)
{
    if (dryRun(on ? "enable and start sshd.service" : "stop and disable sshd.service"))
        return;
    // Enabled or disabled first, so a refusal changes nothing; then started or stopped.
    QDBusMessage message = on
        ? QDBusMessage::createMethodCall(systemd, managerPath, manager, u"EnableUnitFiles"_s)
        : QDBusMessage::createMethodCall(systemd, managerPath, manager, u"DisableUnitFiles"_s);
    if (on)
        message.setArguments({QStringList{sshd}, false, false});
    else
        message.setArguments({QStringList{sshd}, false});
    message.setInteractiveAuthorizationAllowed(true);
    auto *first = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(first, &QDBusPendingCallWatcher::finished, this, [this, first, on] {
        first->deleteLater();
        if (first->isError()) {
            qWarning("Settings: systemd: %s", qPrintable(first->error().message()));
            read();
            return;
        }
        QDBusMessage now = QDBusMessage::createMethodCall(systemd, managerPath, manager, on ? u"StartUnit"_s : u"StopUnit"_s);
        now.setArguments({sshd, u"replace"_s});
        now.setInteractiveAuthorizationAllowed(true);
        auto *second = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(now, 120000), this);
        connect(second, &QDBusPendingCallWatcher::finished, this, [this, second] {
            second->deleteLater();
            if (second->isError())
                qWarning("Settings: systemd: %s", qPrintable(second->error().message()));
            read();
        });
    });
}

void Sharing::setPrinterSharing(bool on)
{
    if (!m_printerAvailable)
        return;
    if (dryRun(on ? "enable CUPS printer sharing (cupsctl --share-printers)" : "disable CUPS printer sharing (cupsctl --no-share-printers)"))
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        read();
    });
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err != QProcess::FailedToStart)
            return;
        proc->deleteLater();
        read();
    });
    proc->start(u"pkexec"_s, {u"cupsctl"_s, on ? u"--share-printers"_s : u"--no-share-printers"_s});
}

void Sharing::setScreenSharing(bool on)
{
    if (!m_screenAvailable)
        return;
    if (dryRun(on ? "start krdpserver screen sharing" : "stop krdpserver screen sharing"))
        return;
    QDBusMessage msg = QDBusMessage::createMethodCall(systemd, managerPath, manager, on ? u"StartUnit"_s : u"StopUnit"_s);
    msg.setArguments({u"app-org.kde.krdpserver.service"_s, u"replace"_s});
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(msg, 30000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        read();
    });
}

void Sharing::copyAddress(const QString &text) const
{
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
}

void Sharing::setHostname(const QString &name)
{
    const QString wanted = name.trimmed();
    static const QRegularExpression validHost(u"^[A-Za-z0-9](?:[A-Za-z0-9-]{0,61}[A-Za-z0-9])?$"_s);
    if (wanted.isEmpty() || wanted == m_hostname || !validHost.match(wanted).hasMatch())
        return;
    if (dryRun(qPrintable(u"set the static hostname to "_s + wanted + u" (hostnamed)"_s)))
        return;
    QDBusMessage message = QDBusMessage::createMethodCall(hostnamed, u"/org/freedesktop/hostname1"_s, hostnamed, u"SetStaticHostname"_s);
    message.setArguments({wanted, true});
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        if (watcher->isError())
            qWarning("Settings: hostnamed: %s", qPrintable(watcher->error().message()));
        read();
    });
}
