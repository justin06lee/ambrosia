#pragma once

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QObject>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QString>
#include <QTime>
#include <QTimer>

#include <functional>

// Live macOS System Settings › Date & Time (clock24) and Language & Region
// (regionFirstDay) readers cached by settings.json mtime so formatting stays
// fast and consistent across every Ambrosia app.

namespace KitClockDetail
{
struct CachedSettings {
    int clock24 = -1;     // -1 unset, 0 12-hour, 1 24-hour
    int firstWeekday = -1; // -1 unset, 0 Sunday .. 6 Saturday
    int dayFirst = -1;     // -1 unset, 0 M/d or ISO, 1 d/M
    QString shortDateFmt;  // empty when unset
};

inline QString settingsPath()
{
    const QString xdg = qEnvironmentVariable("XDG_CONFIG_HOME");
    if (!xdg.isEmpty())
        return xdg + QStringLiteral("/ambrosia/settings.json");
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    return cfgDir + QStringLiteral("/ambrosia/settings.json");
}

inline const CachedSettings &read()
{
    const QString cfg = settingsPath();
    static QString s_path;
    static qint64 s_mtime = -2;
    static qint64 s_size = -2;
    static CachedSettings s_cache;
    const QFileInfo fi(cfg);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    const qint64 sz = fi.exists() ? fi.size() : -1;
    if (cfg != s_path || mt != s_mtime || sz != s_size) {
        s_path = cfg;
        s_mtime = mt;
        s_size = sz;
        s_cache = CachedSettings{};
        if (fi.isFile() && fi.size() <= (1024 * 1024)) {
            QFile f(cfg);
            if (f.open(QIODevice::ReadOnly)) {
                QJsonParseError err;
                const QJsonDocument doc = QJsonDocument::fromJson(f.read(1024 * 1024), &err);
                const QJsonObject obj = (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
                if (obj.contains(QLatin1String("clock24")))
                    s_cache.clock24 = obj.value(QLatin1String("clock24")).toBool(false) ? 1 : 0;
                const QString fd = obj.value(QLatin1String("regionFirstDay")).toString().trimmed().toLower();
                if (fd == QLatin1String("sunday")) s_cache.firstWeekday = 0;
                else if (fd == QLatin1String("monday")) s_cache.firstWeekday = 1;
                else if (fd == QLatin1String("tuesday")) s_cache.firstWeekday = 2;
                else if (fd == QLatin1String("wednesday")) s_cache.firstWeekday = 3;
                else if (fd == QLatin1String("thursday")) s_cache.firstWeekday = 4;
                else if (fd == QLatin1String("friday")) s_cache.firstWeekday = 5;
                else if (fd == QLatin1String("saturday")) s_cache.firstWeekday = 6;
                const QString df = obj.value(QLatin1String("regionDateFormat")).toString().trimmed();
                if (df == QLatin1String("8/19/26")) {
                    s_cache.shortDateFmt = QStringLiteral("M/d/yy");
                    s_cache.dayFirst = 0;
                } else if (df == QLatin1String("19/8/26")) {
                    s_cache.shortDateFmt = QStringLiteral("d/M/yy");
                    s_cache.dayFirst = 1;
                } else if (df == QLatin1String("2026-08-19")) {
                    s_cache.shortDateFmt = QStringLiteral("yyyy-MM-dd");
                    s_cache.dayFirst = 0;
                } else if (df == QLatin1String("19.08.2026")) {
                    s_cache.shortDateFmt = QStringLiteral("dd.MM.yyyy");
                    s_cache.dayFirst = 1;
                }
            }
        }
    }
    return s_cache;
}
}

inline int kitClock24Pref()
{
    return KitClockDetail::read().clock24;
}

inline bool kitClock24()
{
    const int pref = kitClock24Pref();
    if (pref >= 0)
        return pref == 1;
    return !QLocale().timeFormat(QLocale::ShortFormat).contains(QLatin1Char('a'), Qt::CaseInsensitive);
}

inline int kitFirstWeekday()
{
    const int pref = KitClockDetail::read().firstWeekday;
    if (pref >= 0)
        return pref;
    // Qt counts Monday 1 to Sunday 7.
    return QLocale().firstDayOfWeek() % 7;
}

inline QString kitFormatTimeShort(const QTime &t, const QLocale &locale = QLocale())
{
    const int pref = kitClock24Pref();
    if (pref == 1)
        return locale.toString(t, QStringLiteral("HH:mm"));
    if (pref == 0)
        return locale.toString(t, QStringLiteral("h:mm\u202FAP"));
    QString s = locale.toString(t, QLocale::ShortFormat);
    static const QRegularExpression ampm(QStringLiteral(" (?=(?:AM|PM|am|pm)$)"));
    return s.replace(ampm, QStringLiteral("\u202F"));
}

inline QString kitFormatTimeSeconds(const QTime &t, const QLocale &locale = QLocale())
{
    const int pref = kitClock24Pref();
    if (pref == 1)
        return locale.toString(t, QStringLiteral("HH:mm:ss"));
    if (pref == 0)
        return locale.toString(t, QStringLiteral("h:mm:ss\u202FAP"));
    static const QRegularExpression zone(QStringLiteral("\\s*t+\\s*"));
    QString fmt = locale.timeFormat(QLocale::LongFormat);
    fmt.replace(zone, QStringLiteral(" "));
    QString s = locale.toString(t, fmt.trimmed());
    static const QRegularExpression ampm(QStringLiteral(" (?=(?:AM|PM|am|pm)$)"));
    return s.replace(ampm, QStringLiteral("\u202F"));
}

inline bool kitDayFirst()
{
    const int pref = KitClockDetail::read().dayFirst;
    if (pref >= 0)
        return pref == 1;
    const QString format = QLocale().dateFormat(QLocale::ShortFormat);
    const qsizetype day = format.indexOf(QLatin1Char('d')), month = format.indexOf(QLatin1Char('M'));
    return day >= 0 && month >= 0 && day < month;
}

inline QString kitFormatShortDate(const QDate &date, const QLocale &locale = QLocale())
{
    const QString &fmt = KitClockDetail::read().shortDateFmt;
    if (!fmt.isEmpty())
        return locale.toString(date, fmt);
    return locale.toString(date, QLocale::ShortFormat);
}

inline QString kitFormatMediumDate(const QDate &date, const QLocale &locale = QLocale())
{
    switch (locale.language()) {
    case QLocale::Korean:
        return locale.toString(date, QStringLiteral("yyyy년 M월 d일"));
    case QLocale::Arabic:
        return locale.toString(date, QStringLiteral("d MMM yyyy"));
    case QLocale::Japanese:
    case QLocale::Chinese:
        return locale.toString(date, QStringLiteral("yyyy年M月d日"));
    default:
        return locale.toString(date, QStringLiteral("MMM d, yyyy"));
    }
}

inline QString kitFormatLongDate(const QDate &date, const QLocale &locale = QLocale())
{
    switch (locale.language()) {
    case QLocale::Korean:
        return locale.toString(date, QStringLiteral("yyyy년 M월 d일"));
    case QLocale::Arabic:
        return locale.toString(date, QStringLiteral("d MMMM yyyy"));
    case QLocale::Japanese:
    case QLocale::Chinese:
        return locale.toString(date, QStringLiteral("yyyy年M月d日"));
    default:
        return locale.toString(date, QStringLiteral("MMMM d, yyyy"));
    }
}

inline QString kitFormatShortDateTime(const QDateTime &dt, const QLocale &locale = QLocale())
{
    return kitFormatShortDate(dt.date(), locale) + QLatin1Char(' ') + kitFormatTimeShort(dt.time(), locale);
}

// Watches settings.json (for live 12/24-hour, first weekday, date format)
// and /etc/localtime (for live system time zone changes) so open windows
// update immediately without restarting.
inline void kitWatchClock(QObject *owner, std::function<void()> onChanged)
{
    if (!owner || !onChanged)
        return;
    auto *watcher = new QFileSystemWatcher(owner);
    auto *debounce = new QTimer(owner);
    debounce->setSingleShot(true);
    debounce->setInterval(50);

    const auto arm = [watcher]() {
        const QString cfg = KitClockDetail::settingsPath();
        const QString dir = QFileInfo(cfg).absolutePath();
        if (QFileInfo::exists(dir) && !watcher->directories().contains(dir))
            watcher->addPath(dir);
        if (QFileInfo::exists(cfg) && !watcher->files().contains(cfg))
            watcher->addPath(cfg);
        const QString tz = QStringLiteral("/etc/localtime");
        if (QFileInfo::exists(tz) && !watcher->files().contains(tz))
            watcher->addPath(tz);
    };
    arm();

    QObject::connect(debounce, &QTimer::timeout, owner, [arm, cb = std::move(onChanged)]() {
        arm();
        cb();
    });
    QObject::connect(watcher, &QFileSystemWatcher::fileChanged, debounce, [debounce]() { debounce->start(); });
    QObject::connect(watcher, &QFileSystemWatcher::directoryChanged, debounce, [debounce]() { debounce->start(); });
}
