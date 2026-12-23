#pragma once

#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QString>
#include <QTime>

// Live macOS System Settings › Date & Time (clock24) and Language & Region
// (regionFirstDay) readers cached by settings.json mtime so formatting stays
// fast and consistent across every Ambrosia app.

namespace KitClockDetail
{
struct CachedSettings {
    int clock24 = -1;     // -1 unset, 0 12-hour, 1 24-hour
    int firstWeekday = -1; // -1 unset, 0 Sunday .. 6 Saturday
};

inline const CachedSettings &read()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QStringLiteral("/ambrosia/settings.json");
    static qint64 s_mtime = -2;
    static CachedSettings s_cache;
    const QFileInfo fi(cfg);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    if (mt != s_mtime) {
        s_mtime = mt;
        s_cache = CachedSettings{};
        QFile f(cfg);
        if (f.open(QIODevice::ReadOnly)) {
            const QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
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
        return locale.toString(t, QStringLiteral("h:mm AP"));
    return locale.toString(t, QLocale::ShortFormat);
}

inline QString kitFormatTimeSeconds(const QTime &t, const QLocale &locale = QLocale())
{
    const int pref = kitClock24Pref();
    if (pref == 1)
        return locale.toString(t, QStringLiteral("HH:mm:ss"));
    if (pref == 0)
        return locale.toString(t, QStringLiteral("h:mm:ss AP"));
    static const QRegularExpression zone(QStringLiteral("\\s*t+\\s*"));
    QString fmt = locale.timeFormat(QLocale::LongFormat);
    fmt.replace(zone, QStringLiteral(" "));
    return locale.toString(t, fmt.trimmed());
}
