// Reads and live-watches the user's chosen Text highlight color
// (System Settings -> Appearance) from ~/.config/kdeglobals [Ambrosia] HighlightColor,
// written by shell/Appearance.qml. Returns "auto" (follow accent) or an accent name.
#pragma once

#include <QCoreApplication>
#include <QDir>
#include <QEvent>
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

inline QString kitConfigDir()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    return cfg.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : cfg;
}

inline QJsonObject kitAmbrosiaSettings()
{
    const QString path = kitConfigDir() + QStringLiteral("/ambrosia/settings.json");
    if (!QFileInfo(path).isFile())
        return {};
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return {};
    QJsonParseError err;
    const auto doc = QJsonDocument::fromJson(f.read(1024 * 1024), &err);
    return (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
}

inline bool kitSpringLoading(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("springLoading"));
    return v.isBool() ? v.toBool() : true;
}

inline bool kitSpringLoading()
{
    return kitSpringLoading(kitAmbrosiaSettings());
}

inline int kitSpringLoadingDelayMs(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("springLoadingSpeed"));
    const double raw = v.isDouble() ? v.toDouble() : 0.5;
    const double speed = std::isfinite(raw) ? std::clamp(raw, 0.0, 1.0) : 0.5;
    // Maps Accessibility slider 0.0 (Short, 350 ms) .. 0.5 (default, 750 ms) .. 1.0 (Long, 1550 ms).
    return static_cast<int>(std::lround(350.0 + speed * speed * 1200.0 + (speed * 200.0)));
}

inline int kitSpringLoadingDelayMs()
{
    return kitSpringLoadingDelayMs(kitAmbrosiaSettings());
}

inline bool kitShowWindowTitleIcons(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("showWindowTitleIcons"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitShowWindowTitleIcons()
{
    return kitShowWindowTitleIcons(kitAmbrosiaSettings());
}

inline bool kitReduceMotion(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("reduceMotion"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitReduceMotion()
{
    return kitReduceMotion(kitAmbrosiaSettings());
}

inline bool kitIncreaseContrast(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("increaseContrast"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitIncreaseContrast()
{
    return kitIncreaseContrast(kitAmbrosiaSettings());
}

inline bool kitShowBorders(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("showBorders"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitShowBorders()
{
    return kitShowBorders(kitAmbrosiaSettings());
}

inline bool kitReduceTransparency(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("reduceTransparency"));
    return v.isBool() ? v.toBool() : false;
}

inline bool kitReduceTransparency()
{
    return kitReduceTransparency(kitAmbrosiaSettings());
}

inline bool kitWallpaperTint(const QJsonObject &obj)
{
    const auto v = obj.value(QStringLiteral("wallpaperTint"));
    return v.isBool() ? v.toBool() : true;
}

inline bool kitWallpaperTint()
{
    return kitWallpaperTint(kitAmbrosiaSettings());
}

inline QString kitWallpaperSpec(const QJsonObject &obj)
{
    const QString s = obj.value(QStringLiteral("wallpaper")).toString().trimmed();
    return s.isEmpty() ? QStringLiteral("nectar") : s;
}

inline QString kitWallpaperSpec()
{
    return kitWallpaperSpec(kitAmbrosiaSettings());
}

inline QString kitHighlightColor()
{
    const QString cfg = kitConfigDir();
    QSettings ini(cfg + QStringLiteral("/kdeglobals"), QSettings::IniFormat);
    ini.beginGroup(QStringLiteral("Ambrosia"));
    const QString v = ini.value(QStringLiteral("HighlightColor"), QStringLiteral("auto")).toString().trimmed();
    ini.endGroup();
    return v.isEmpty() ? QStringLiteral("auto") : v;
}

inline bool kitDifferentiateWithoutColor()
{
    const QString cfg = kitConfigDir();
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
    const QString cfg = kitConfigDir();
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
    const QJsonObject initial = kitAmbrosiaSettings();
    auto last = std::make_shared<QString>(kitHighlightColor());
    auto lastDiff = std::make_shared<bool>(kitDifferentiateWithoutColor());
    auto lastSpring = std::make_shared<bool>(kitSpringLoading(initial));
    auto lastSpringMs = std::make_shared<int>(kitSpringLoadingDelayMs(initial));
    auto lastTitleIcons = std::make_shared<bool>(kitShowWindowTitleIcons(initial));
    auto lastReduceMotion = std::make_shared<bool>(kitReduceMotion(initial));
    auto lastContrast = std::make_shared<bool>(kitIncreaseContrast(initial));
    auto lastBorders = std::make_shared<bool>(kitShowBorders(initial));
    auto lastReduceTrans = std::make_shared<bool>(kitReduceTransparency(initial));
    auto lastWallpaperTint = std::make_shared<bool>(kitWallpaperTint(initial));
    auto lastWallpaperSpec = std::make_shared<QString>(kitWallpaperSpec(initial));
    auto statSig = [](const QString &p) -> QPair<qint64, qint64> {
        const QFileInfo fi(p);
        return fi.exists() ? QPair<qint64, qint64>{fi.lastModified().toMSecsSinceEpoch(), fi.size()} : QPair<qint64, qint64>{-1, -1};
    };
    auto lastKdeSig = std::make_shared<QPair<qint64, qint64>>(statSig(file));
    auto lastAmbSig = std::make_shared<QPair<qint64, qint64>>(statSig(ambFile));
    auto check = [watcher, file, ambDir, ambFile, statSig, lastKdeSig, lastAmbSig, last, lastDiff, lastSpring, lastSpringMs, lastTitleIcons, lastReduceMotion, lastContrast, lastBorders, lastReduceTrans, lastWallpaperTint, lastWallpaperSpec, cb = std::move(onChanged)]() {
        if (QFileInfo::exists(file) && !watcher->files().contains(file))
            watcher->addPath(file);
        if (QFileInfo::exists(ambDir) && !watcher->directories().contains(ambDir))
            watcher->addPath(ambDir);
        if (QFileInfo::exists(ambFile) && !watcher->files().contains(ambFile))
            watcher->addPath(ambFile);
        const auto kdeSig = statSig(file);
        const auto ambSig = statSig(ambFile);
        if (kdeSig == *lastKdeSig && ambSig == *lastAmbSig)
            return;
        *lastKdeSig = kdeSig;
        *lastAmbSig = ambSig;
        const QJsonObject cur = kitAmbrosiaSettings();
        const QString now = kitHighlightColor();
        const bool nowDiff = kitDifferentiateWithoutColor();
        const bool nowSpring = kitSpringLoading(cur);
        const int nowSpringMs = kitSpringLoadingDelayMs(cur);
        const bool nowTitleIcons = kitShowWindowTitleIcons(cur);
        const bool nowReduceMotion = kitReduceMotion(cur);
        const bool nowContrast = kitIncreaseContrast(cur);
        const bool nowBorders = kitShowBorders(cur);
        const bool nowReduceTrans = kitReduceTransparency(cur);
        const bool nowWallpaperTint = kitWallpaperTint(cur);
        const QString nowWallpaperSpec = kitWallpaperSpec(cur);
        if (now != *last || nowDiff != *lastDiff || nowSpring != *lastSpring
            || nowSpringMs != *lastSpringMs || nowTitleIcons != *lastTitleIcons
            || nowReduceMotion != *lastReduceMotion || nowContrast != *lastContrast
            || nowBorders != *lastBorders || nowReduceTrans != *lastReduceTrans
            || nowWallpaperTint != *lastWallpaperTint || nowWallpaperSpec != *lastWallpaperSpec) {
            *last = now;
            *lastDiff = nowDiff;
            *lastSpring = nowSpring;
            *lastSpringMs = nowSpringMs;
            *lastTitleIcons = nowTitleIcons;
            *lastReduceMotion = nowReduceMotion;
            *lastContrast = nowContrast;
            *lastBorders = nowBorders;
            *lastReduceTrans = nowReduceTrans;
            *lastWallpaperTint = nowWallpaperTint;
            *lastWallpaperSpec = nowWallpaperSpec;
            cb();
        }
    };
    QObject::connect(watcher, &QFileSystemWatcher::fileChanged, owner, [check](const QString &) { check(); });
    QObject::connect(watcher, &QFileSystemWatcher::directoryChanged, owner, [check](const QString &) { check(); });
}

inline void kitWatchPalette(QObject *owner, std::function<void()> onChanged)
{
    if (!owner || !onChanged)
        return;
    QCoreApplication *app = QCoreApplication::instance();
    if (!app)
        return;
    struct PaletteFilter : QObject {
        std::function<void()> cb;
        PaletteFilter(QObject *parent, std::function<void()> fn)
            : QObject(parent), cb(std::move(fn))
        {
        }
        bool eventFilter(QObject *watched, QEvent *event) override
        {
            if (event->type() == QEvent::ApplicationPaletteChange)
                cb();
            return QObject::eventFilter(watched, event);
        }
    };
    app->installEventFilter(new PaletteFilter(owner, std::move(onChanged)));
}
