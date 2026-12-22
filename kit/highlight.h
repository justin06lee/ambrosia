// Reads the user's chosen Text highlight color (System Settings -> Appearance)
// from ~/.config/kdeglobals [Ambrosia] HighlightColor, written by shell/Appearance.qml.
// Returns "auto" (follow accent) or one of Ambrosia's accent names.
#pragma once

#include <QDir>
#include <QSettings>
#include <QStandardPaths>
#include <QString>

inline QString kitHighlightColor()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        return QStringLiteral("auto");
    QSettings ini(cfg + QStringLiteral("/kdeglobals"), QSettings::IniFormat);
    ini.beginGroup(QStringLiteral("Ambrosia"));
    const QString v = ini.value(QStringLiteral("HighlightColor"), QStringLiteral("auto")).toString().trimmed();
    ini.endGroup();
    return v.isEmpty() ? QStringLiteral("auto") : v;
}
