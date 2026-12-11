#include "apps.h"

#include <KService>

#include <QFile>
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
    QFile file(QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation) + QStringLiteral("/ambrosia-badges.json"));
    // A few lines at most; anything larger isn't the shell's.
    if (!file.open(QIODevice::ReadOnly) || file.size() > 65536) {
        return {};
    }
    return QJsonDocument::fromJson(file.readAll()).object().toVariantMap();
}

}
