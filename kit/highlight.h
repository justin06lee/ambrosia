// Reads and live-watches the user's chosen Text highlight color
// (System Settings -> Appearance) from ~/.config/kdeglobals [Ambrosia] HighlightColor,
// written by shell/Appearance.qml. Returns "auto" (follow accent) or an accent name.
#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QJsonDocument>
#include <QJsonObject>
#include <QObject>
#include <QSettings>
#include <QStandardPaths>
#include <QString>

#include <algorithm>
#include <cmath>
#include <functional>
#include <memory>

inline QJsonObject kitAmbrosiaSettings()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        return {};
    QFile f(cfg + QStringLiteral("/ambrosia/settings.json"));
    if (!f.open(QIODevice::ReadOnly))
        return {};
    const auto doc = QJsonDocument::fromJson(f.readAll());
    return doc.isObject() ? doc.object() : QJsonObject{};
}

inline bool kitSpringLoading()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("springLoading"));
    return v.isBool() ? v.toBool() : true;
}

inline int kitSpringLoadingDelayMs()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("springLoadingSpeed"));
    const double speed = v.isDouble() ? std::clamp(v.toDouble(), 0.0, 1.0) : 0.5;
    // Maps Accessibility slider 0.0 (Short, 350 ms) .. 0.5 (default, 750 ms) .. 1.0 (Long, 1550 ms).
    return static_cast<int>(std::lround(350.0 + speed * speed * 1200.0 + (speed * 200.0)));
}

inline bool kitShowWindowTitleIcons()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("showWindowTitleIcons"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitReduceMotion()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("reduceMotion"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitIncreaseContrast()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("increaseContrast"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitShowBorders()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("showBorders"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitReduceTransparency()
{
    const auto obj = kitAmbrosiaSettings();
    const auto v = obj.value(QStringLiteral("reduceTransparency"));
    return v.isBool() ? v.toBool() : false;
}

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
    const QString ambDir = cfg + QStringLiteral("/ambrosia");
    const QString ambFile = ambDir + QStringLiteral("/settings.json");
    auto *watcher = new QFileSystemWatcher(owner);
    if (QFileInfo::exists(cfg))
        watcher->addPath(cfg);
    if (QFileInfo::exists(file))
        watcher->addPath(file);
    if (QFileInfo::exists(ambDir))
        watcher->addPath(ambDir);
    if (QFileInfo::exists(ambFile))
        watcher->addPath(ambFile);
    auto last = std::make_shared<QString>(kitHighlightColor());
    auto lastDiff = std::make_shared<bool>(kitDifferentiateWithoutColor());
    auto lastSpring = std::make_shared<bool>(kitSpringLoading());
    auto lastSpringMs = std::make_shared<int>(kitSpringLoadingDelayMs());
    auto lastTitleIcons = std::make_shared<bool>(kitShowWindowTitleIcons());
    auto lastReduceMotion = std::make_shared<bool>(kitReduceMotion());
    auto lastContrast = std::make_shared<bool>(kitIncreaseContrast());
    auto lastBorders = std::make_shared<bool>(kitShowBorders());
    auto lastReduceTrans = std::make_shared<bool>(kitReduceTransparency());
    auto check = [watcher, file, ambFile, last, lastDiff, lastSpring, lastSpringMs, lastTitleIcons, lastReduceMotion, lastContrast, lastBorders, lastReduceTrans, cb = std::move(onChanged)]() {
        if (QFileInfo::exists(file) && !watcher->files().contains(file))
            watcher->addPath(file);
        if (QFileInfo::exists(ambFile) && !watcher->files().contains(ambFile))
            watcher->addPath(ambFile);
        const QString now = kitHighlightColor();
        const bool nowDiff = kitDifferentiateWithoutColor();
        const bool nowSpring = kitSpringLoading();
        const int nowSpringMs = kitSpringLoadingDelayMs();
        const bool nowTitleIcons = kitShowWindowTitleIcons();
        const bool nowReduceMotion = kitReduceMotion();
        const bool nowContrast = kitIncreaseContrast();
        const bool nowBorders = kitShowBorders();
        const bool nowReduceTrans = kitReduceTransparency();
        if (now != *last || nowDiff != *lastDiff || nowSpring != *lastSpring
            || nowSpringMs != *lastSpringMs || nowTitleIcons != *lastTitleIcons
            || nowReduceMotion != *lastReduceMotion || nowContrast != *lastContrast
            || nowBorders != *lastBorders || nowReduceTrans != *lastReduceTrans) {
            *last = now;
            *lastDiff = nowDiff;
            *lastSpring = nowSpring;
            *lastSpringMs = nowSpringMs;
            *lastTitleIcons = nowTitleIcons;
            *lastReduceMotion = nowReduceMotion;
            *lastContrast = nowContrast;
            *lastBorders = nowBorders;
            *lastReduceTrans = nowReduceTrans;
            cb();
        }
    };
    QObject::connect(watcher, &QFileSystemWatcher::fileChanged, owner, [check](const QString &) { check(); });
    QObject::connect(watcher, &QFileSystemWatcher::directoryChanged, owner, [check](const QString &) { check(); });
}
