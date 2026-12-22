// Reads and live-watches the user's chosen Text highlight color
// (System Settings -> Appearance) from ~/.config/kdeglobals [Ambrosia] HighlightColor,
// written by shell/Appearance.qml. Returns "auto" (follow accent) or an accent name.
#pragma once

#include <QDir>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QObject>
#include <QSettings>
#include <QStandardPaths>
#include <QString>

#include <functional>
#include <memory>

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

inline bool kitDifferentiateWithoutColor()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        return false;
    QSettings ini(cfg + QStringLiteral("/kdeglobals"), QSettings::IniFormat);
    ini.beginGroup(QStringLiteral("Ambrosia"));
    const bool v = ini.value(QStringLiteral("DifferentiateWithoutColor"), false).toBool();
    ini.endGroup();
    return v;
}

inline void kitWatchHighlight(QObject *owner, std::function<void()> onChanged)
{
    if (!owner || !onChanged)
        return;
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        return;
    const QString file = cfg + QStringLiteral("/kdeglobals");
    auto *watcher = new QFileSystemWatcher(owner);
    if (QFileInfo::exists(cfg))
        watcher->addPath(cfg);
    if (QFileInfo::exists(file))
        watcher->addPath(file);
    auto last = std::make_shared<QString>(kitHighlightColor());
    auto lastDiff = std::make_shared<bool>(kitDifferentiateWithoutColor());
    auto check = [watcher, file, last, lastDiff, cb = std::move(onChanged)]() {
        if (QFileInfo::exists(file) && !watcher->files().contains(file))
            watcher->addPath(file);
        const QString now = kitHighlightColor();
        const bool nowDiff = kitDifferentiateWithoutColor();
        if (now != *last || nowDiff != *lastDiff) {
            *last = now;
            *lastDiff = nowDiff;
            cb();
        }
    };
    QObject::connect(watcher, &QFileSystemWatcher::fileChanged, owner, [check](const QString &) { check(); });
    QObject::connect(watcher, &QFileSystemWatcher::directoryChanged, owner, [check](const QString &) { check(); });
}
