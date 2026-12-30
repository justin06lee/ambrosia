// Reads and live-watches the user's chosen Text highlight color
// (System Settings -> Appearance) from ~/.config/kdeglobals [Ambrosia] HighlightColor,
// written by shell/Appearance.qml. Returns "auto" (follow accent) or an accent name.
#pragma once

#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QEvent>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QGuiApplication>
#include <QHash>
#include <QImage>
#include <QImageReader>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QMutex>
#include <QMutexLocker>
#include <QObject>
#include <QPalette>
#include <QSettings>
#include <QStandardPaths>
#include <QString>
#include <QStringList>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
#include <QWindow>

#include <algorithm>
#include <atomic>
#include <cmath>
#include <cstdint>
#include <functional>
#include <memory>

inline QString kitConfigDir()
{
    const QString xdg = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (!xdg.isEmpty())
        return xdg;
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

inline QString kitSidebarIconSize(const QJsonObject &obj)
{
    const QString s = obj.value(QStringLiteral("sidebarIconSize")).toString().trimmed().toLower();
    if (s == QLatin1String("small") || s == QLatin1String("large"))
        return s;
    return QStringLiteral("medium");
}

inline QString kitSidebarIconSize()
{
    return kitSidebarIconSize(kitAmbrosiaSettings());
}

inline QString kitFolderColor(const QJsonObject &obj)
{
    const QString s = obj.value(QStringLiteral("folderColor")).toString().trimmed().toLower();
    if (s == QLatin1String("honey"))
        return QStringLiteral("yellow");
    static const QStringList valid = {
        QStringLiteral("auto"), QStringLiteral("blue"), QStringLiteral("purple"),
        QStringLiteral("pink"), QStringLiteral("red"), QStringLiteral("orange"),
        QStringLiteral("yellow"), QStringLiteral("green"), QStringLiteral("graphite"),
    };
    return valid.contains(s) ? s : QStringLiteral("auto");
}

inline QString kitFolderColor()
{
    return kitFolderColor(kitAmbrosiaSettings());
}

inline QString kitAccentName(const QJsonObject &obj)
{
    const QString s = obj.value(QStringLiteral("accent")).toString().trimmed().toLower();
    static const QStringList valid = {
        QStringLiteral("blue"), QStringLiteral("purple"), QStringLiteral("pink"),
        QStringLiteral("red"), QStringLiteral("orange"), QStringLiteral("honey"),
        QStringLiteral("green"), QStringLiteral("graphite"),
    };
    return valid.contains(s) ? s : QString();
}

// Canonical accent QColor matching Theme.lightColors.accents[name].bg so every
// native app's nearest-accent Binding resolves all 8 accents (blue, purple,
// pink, red, orange, honey, green, graphite) with zero distance, avoiding
// Plasma's lightened [Colors:Selection] BackgroundNormal washout (which maps
// red->pink, orange->honey, green->graphite). Falls back to QPalette::Highlight
// when settings.json has no accent (e.g. non-Ambrosia desktop or palette tests).
inline QColor kitAccentColor(const QJsonObject &obj)
{
    const QString name = kitAccentName(obj);
    if (name == QLatin1String("blue"))     return QColor(0x00, 0x7a, 0xff);
    if (name == QLatin1String("purple"))   return QColor(0x89, 0x4e, 0xd6);
    if (name == QLatin1String("pink"))     return QColor(0xdf, 0x3c, 0x8c);
    if (name == QLatin1String("red"))      return QColor(0xe2, 0x34, 0x39);
    if (name == QLatin1String("orange"))   return QColor(0xf3, 0x75, 0x13);
    if (name == QLatin1String("honey"))    return QColor(0xf0, 0xb1, 0x35);
    if (name == QLatin1String("green"))    return QColor(0x27, 0xa7, 0x4b);
    if (name == QLatin1String("graphite")) return QColor(0x74, 0x71, 0x6b);
    return QGuiApplication::palette().color(QPalette::Active, QPalette::Highlight);
}

inline QColor kitAccentColor()
{
    return kitAccentColor(kitAmbrosiaSettings());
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

inline QJsonArray kitParseCustomFocusArray(const QJsonObject &obj)
{
    const QJsonValue raw = obj.value(QStringLiteral("focusCustomList"));
    if (raw.isArray())
        return raw.toArray();
    if (raw.isString()) {
        QJsonParseError err;
        const QJsonDocument doc = QJsonDocument::fromJson(raw.toString().toUtf8(), &err);
        if (err.error == QJsonParseError::NoError && doc.isArray())
            return doc.array();
    }
    return {};
}

// Returns the user's custom Focus display names from shell/Settings.qml's focusCustomList.
inline QStringList kitCustomFocusModes(const QJsonObject &obj)
{
    QStringList out;
    const QJsonArray arr = kitParseCustomFocusArray(obj);
    for (const QJsonValue &v : arr) {
        if (!v.isObject())
            continue;
        const QJsonObject item = v.toObject();
        const QString id = item.value(QStringLiteral("id")).toString().trimmed();
        const QString name = item.value(QStringLiteral("name")).toString().trimmed();
        if (!id.isEmpty() && !name.isEmpty() && !out.contains(name))
            out.append(name);
    }
    return out;
}

inline QStringList kitCustomFocusModes()
{
    return kitCustomFocusModes(kitAmbrosiaSettings());
}

// Reads the active Focus label from shell/Settings.qml's actual keys
// (doNotDisturb, focusMode, focusCustomList), matching shell/focus_schedule.mjs.
inline QString kitFocusMode(const QJsonObject &obj)
{
    if (!obj.value(QStringLiteral("doNotDisturb")).toBool(false))
        return {};
    const QString mode = obj.value(QStringLiteral("focusMode")).toString().trimmed();
    if (mode.isEmpty() || mode == QLatin1String("dnd"))
        return QStringLiteral("Do Not Disturb");
    if (mode == QLatin1String("work"))
        return QStringLiteral("Work");
    if (mode == QLatin1String("personal"))
        return QStringLiteral("Personal");
    if (mode == QLatin1String("sleep"))
        return QStringLiteral("Sleep");
    if (mode == QLatin1String("reduce"))
        return QStringLiteral("Reduce Interruptions");
    const QJsonArray customs = kitParseCustomFocusArray(obj);
    for (const QJsonValue &v : customs) {
        if (!v.isObject())
            continue;
        const QJsonObject item = v.toObject();
        const QString id = item.value(QStringLiteral("id")).toString().trimmed();
        const QString name = item.value(QStringLiteral("name")).toString().trimmed();
        if (!id.isEmpty() && !name.isEmpty()
            && (mode == QStringLiteral("custom:") + id || mode == id))
            return name;
    }
    return mode;
}

inline QString kitFocusMode()
{
    return kitFocusMode(kitAmbrosiaSettings());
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

inline bool kitIsSixHexColor(const QString &s)
{
    if (s.size() != 7 || s[0] != QLatin1Char('#'))
        return false;
    for (int i = 1; i < 7; ++i) {
        const QChar c = s[i];
        const bool ok = (c >= QLatin1Char('0') && c <= QLatin1Char('9'))
            || (c >= QLatin1Char('a') && c <= QLatin1Char('f'))
            || (c >= QLatin1Char('A') && c <= QLatin1Char('F'));
        if (!ok)
            return false;
    }
    return true;
}

inline QString kitWallpaperFolder()
{
    const QString env = qEnvironmentVariable("AMBROSIA_WALLPAPERS").trimmed();
    if (!env.isEmpty())
        return env;
    const QString sys = QStringLiteral("/usr/share/ambrosia/wallpapers");
    if (QFileInfo::exists(sys))
        return sys;
    const QString data = QStandardPaths::locate(QStandardPaths::GenericDataLocation,
                                                QStringLiteral("ambrosia/wallpapers"),
                                                QStandardPaths::LocateDirectory);
    return data.isEmpty() ? sys : data;
}

inline QString kitResolveWallpaperPath(const QString &spec, bool dark, const QString &folder = QString())
{
    const QString s = spec.trimmed();
    if (kitIsSixHexColor(s))
        return {};
    if (s.startsWith(QStringLiteral("file://")))
        return QUrl(s).toLocalFile();
    if (s.startsWith(QLatin1Char('/')))
        return s;
    if (s.isEmpty() || s == QStringLiteral("nectar")) {
        const QString dir = folder.isEmpty() ? kitWallpaperFolder() : folder;
        const QString base = dark ? QStringLiteral("nectar-night") : QStringLiteral("nectar-day");
        for (const auto &ext : {QStringLiteral(".png"), QStringLiteral(".jpg"), QStringLiteral(".webp")}) {
            const QString cand = dir + QLatin1Char('/') + base + ext;
            if (QFileInfo(cand).isFile())
                return cand;
        }
    }
    return {};
}

inline QString kitAverageImageHex(const QImage &img)
{
    if (img.isNull() || img.width() <= 0 || img.height() <= 0)
        return {};
    const QImage small = (img.width() > 32 || img.height() > 32)
        ? img.scaled(32, 32, Qt::IgnoreAspectRatio, Qt::SmoothTransformation).convertToFormat(QImage::Format_ARGB32)
        : img.convertToFormat(QImage::Format_ARGB32);
    if (small.isNull())
        return {};
    std::uint64_t sumR = 0, sumG = 0, sumB = 0, sumA = 0;
    for (int y = 0; y < small.height(); ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(small.constScanLine(y));
        for (int x = 0; x < small.width(); ++x) {
            const QRgb px = line[x];
            const std::uint64_t a = qAlpha(px);
            if (a == 0)
                continue;
            sumR += static_cast<std::uint64_t>(qRed(px)) * a;
            sumG += static_cast<std::uint64_t>(qGreen(px)) * a;
            sumB += static_cast<std::uint64_t>(qBlue(px)) * a;
            sumA += a;
        }
    }
    if (sumA == 0)
        return {};
    const int r = static_cast<int>((sumR + sumA / 2) / sumA);
    const int g = static_cast<int>((sumG + sumA / 2) / sumA);
    const int b = static_cast<int>((sumB + sumA / 2) / sumA);
    return QStringLiteral("#%1%2%3")
        .arg(std::clamp(r, 0, 255), 2, 16, QLatin1Char('0'))
        .arg(std::clamp(g, 0, 255), 2, 16, QLatin1Char('0'))
        .arg(std::clamp(b, 0, 255), 2, 16, QLatin1Char('0'));
}

struct KitWallpaperColorCache {
    struct Entry {
        qint64 mtimeMs = -1;
        qint64 size = -1;
        QString hex;
    };
    QMutex mutex;
    QHash<QString, Entry> entries;
    std::atomic<int> hits{0};
    std::atomic<int> misses{0};

    static KitWallpaperColorCache &instance()
    {
        static KitWallpaperColorCache cache;
        return cache;
    }
};

// Computes the average sRGB #rrggbb color of the active wallpaper image once
// per (path, mtime, size) and caches it. Returns "" when the image cannot be
// read so callers stay on the exact neutral Dark ground.
inline QString kitWallpaperColorFor(const QString &spec, bool dark, const QString &folder = QString())
{
    const QString s = spec.trimmed();
    if (kitIsSixHexColor(s))
        return s.toLower();
    const QString path = kitResolveWallpaperPath(s, dark, folder);
    if (path.isEmpty())
        return {};
    const QFileInfo fi(path);
    if (!fi.isFile() || !fi.isReadable())
        return {};
    const qint64 mtimeMs = fi.lastModified().toMSecsSinceEpoch();
    const qint64 size = fi.size();
    auto &cache = KitWallpaperColorCache::instance();
    {
        QMutexLocker lock(&cache.mutex);
        const auto it = cache.entries.constFind(path);
        if (it != cache.entries.constEnd() && it->mtimeMs == mtimeMs && it->size == size) {
            cache.hits.fetch_add(1, std::memory_order_relaxed);
            return it->hex;
        }
    }
    cache.misses.fetch_add(1, std::memory_order_relaxed);
    QImageReader reader(path);
    reader.setAutoTransform(true);
    if (reader.supportsOption(QImageIOHandler::ScaledSize)) {
        const QSize sz = reader.size();
        if (sz.isValid() && (sz.width() > 32 || sz.height() > 32))
            reader.setScaledSize(QSize(32, 32));
    }
    const QImage img = reader.read();
    const QString hex = kitAverageImageHex(img);
    {
        QMutexLocker lock(&cache.mutex);
        if (cache.entries.size() > 64)
            cache.entries.clear();
        cache.entries.insert(path, {mtimeMs, size, hex});
    }
    return hex;
}

inline QString kitWallpaperColor(const QJsonObject &obj, bool dark, const QString &folder = QString())
{
    return kitWallpaperColorFor(kitWallpaperSpec(obj), dark, folder);
}

inline QString kitWallpaperColor(bool dark, const QString &folder = QString())
{
    return kitWallpaperColor(kitAmbrosiaSettings(), dark, folder);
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

inline void kitRefreshTopLevelWindows()
{
    if (!qobject_cast<QGuiApplication *>(QCoreApplication::instance()))
        return;
    for (QWindow *w : QGuiApplication::topLevelWindows()) {
        if (w && w->isVisible() && w->visibility() != QWindow::Minimized)
            w->requestUpdate();
    }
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
    auto lastFocusMode = std::make_shared<QString>(kitFocusMode(initial));
    auto lastCustomFocuses = std::make_shared<QStringList>(kitCustomFocusModes(initial));
    auto lastSidebarSize = std::make_shared<QString>(kitSidebarIconSize(initial));
    auto lastFolderColor = std::make_shared<QString>(kitFolderColor(initial));
    auto lastAccent = std::make_shared<QString>(kitAccentName(initial));
    auto readBytes = [](const QString &p) -> QByteArray {
        QFile f(p);
        if (!QFileInfo(p).isFile() || !f.open(QIODevice::ReadOnly))
            return {};
        return f.read(1024 * 1024);
    };
    auto lastKdeBytes = std::make_shared<QByteArray>(readBytes(file));
    auto lastAmbBytes = std::make_shared<QByteArray>(readBytes(ambFile));
    auto check = [owner, watcher, file, ambDir, ambFile, readBytes, lastKdeBytes, lastAmbBytes, last, lastDiff, lastSpring, lastSpringMs, lastTitleIcons, lastReduceMotion, lastContrast, lastBorders, lastReduceTrans, lastWallpaperTint, lastWallpaperSpec, lastFocusMode, lastCustomFocuses, lastSidebarSize, lastFolderColor, lastAccent, cb = std::move(onChanged)]() {
        if (QFileInfo::exists(file) && !watcher->files().contains(file))
            watcher->addPath(file);
        if (QFileInfo::exists(ambDir) && !watcher->directories().contains(ambDir))
            watcher->addPath(ambDir);
        if (QFileInfo::exists(ambFile) && !watcher->files().contains(ambFile))
            watcher->addPath(ambFile);
        const QByteArray kdeBytes = readBytes(file);
        const QByteArray ambBytes = readBytes(ambFile);
        if (kdeBytes == *lastKdeBytes && ambBytes == *lastAmbBytes)
            return;
        *lastKdeBytes = kdeBytes;
        *lastAmbBytes = ambBytes;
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
        const QString nowFocusMode = kitFocusMode(cur);
        const QStringList nowCustomFocuses = kitCustomFocusModes(cur);
        const QString nowSidebarSize = kitSidebarIconSize(cur);
        const QString nowFolderColor = kitFolderColor(cur);
        const QString nowAccent = kitAccentName(cur);
        if (now != *last || nowDiff != *lastDiff || nowSpring != *lastSpring
            || nowSpringMs != *lastSpringMs || nowTitleIcons != *lastTitleIcons
            || nowReduceMotion != *lastReduceMotion || nowContrast != *lastContrast
            || nowBorders != *lastBorders || nowReduceTrans != *lastReduceTrans
            || nowWallpaperTint != *lastWallpaperTint || nowWallpaperSpec != *lastWallpaperSpec
            || nowFocusMode != *lastFocusMode || nowCustomFocuses != *lastCustomFocuses
            || nowSidebarSize != *lastSidebarSize || nowFolderColor != *lastFolderColor
            || nowAccent != *lastAccent) {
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
            *lastFocusMode = nowFocusMode;
            *lastCustomFocuses = nowCustomFocuses;
            *lastSidebarSize = nowSidebarSize;
            *lastFolderColor = nowFolderColor;
            *lastAccent = nowAccent;
            cb();
            QTimer::singleShot(0, owner, []() { kitRefreshTopLevelWindows(); });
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
        QCoreApplication *app;
        std::function<void()> cb;
        QTimer coalesce;
        QTimer repaint;
        PaletteFilter(QObject *parent, QCoreApplication *application, std::function<void()> fn)
            : QObject(parent), app(application), cb(std::move(fn))
        {
            coalesce.setSingleShot(true);
            coalesce.setInterval(0);
            QObject::connect(&coalesce, &QTimer::timeout, this, [this]() {
                cb();
                repaint.start();
            });
            repaint.setSingleShot(true);
            repaint.setInterval(0);
            QObject::connect(&repaint, &QTimer::timeout, this, []() {
                kitRefreshTopLevelWindows();
            });
            if (qobject_cast<QGuiApplication *>(app)) {
                QObject::connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, [this]() {
                    repaint.start();
                });
            }
        }
        bool eventFilter(QObject *watched, QEvent *event) override
        {
            // Only react to the application-level event, never once per child widget/window
            // (which otherwise causes hundreds of redundant binding evaluations in multi-window apps).
            if (watched == app && event->type() == QEvent::ApplicationPaletteChange)
                coalesce.start();
            return QObject::eventFilter(watched, event);
        }
    };
    app->installEventFilter(new PaletteFilter(owner, app, std::move(onChanged)));
}
