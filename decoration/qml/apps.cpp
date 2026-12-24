#include "apps.h"

#include <KService>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>

namespace Ambrosia
{

QString Apps::name(const QString &desktopFile) const
{
    if (desktopFile.isEmpty()) {
        return {};
    }
    const KService::Ptr service = KService::serviceByDesktopName(desktopFile);
    return service ? service->name() : QString();
}

QString Apps::icon(const QString &desktopFile) const
{
    if (desktopFile.isEmpty()) {
        return {};
    }
    const KService::Ptr service = KService::serviceByDesktopName(desktopFile);
    return service ? service->icon() : QString();
}

QVariantMap Apps::badges() const
{
    const QString runtime = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
    if (runtime.isEmpty()) {
        return {};
    }
    const QString badgePath = runtime + QStringLiteral("/ambrosia-badges.json");
    const QFileInfo fi(badgePath);
    if (!fi.isFile() || fi.isSymLink() || fi.size() > 65536) {
        return {};
    }
    QFile file(badgePath);
    // A few lines at most; anything larger isn't the shell's.
    if (!file.open(QIODevice::ReadOnly) || file.size() > 65536) {
        return {};
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(file.read(65536), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        return {};
    }
    return doc.object().toVariantMap();
}

void Apps::invokeKWin(const QString &shortcut) const
{
    if (shortcut.isEmpty() || shortcut.size() > 128) {
        return;
    }
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.isConnected()) {
        return;
    }
    QDBusMessage call = QDBusMessage::createMethodCall(
        QStringLiteral("org.kde.kglobalaccel"),
        QStringLiteral("/component/kwin"),
        QStringLiteral("org.kde.kglobalaccel.Component"),
        QStringLiteral("invokeShortcut"));
    call << shortcut;
    bus.asyncCall(call);
}

}
