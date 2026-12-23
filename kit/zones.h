#pragma once

#include <QDateTime>
#include <QHash>
#include <QString>
#include <QTimeZone>

#include <cmath>
#include <limits>

// The named time zones, for the models that run in a script engine
// (which knows this computer's zone and no other): how far east of UTC a
// zone stands at a moment, by Qt's zones (the system's). A name is an
// IANA one ("Europe/Berlin"), one of Windows' ("W. Europe Standard
// Time"), or either after a path some programs write before it.

inline QTimeZone kitFindZone(const QString &name)
{
    QString left = name.trimmed();
    for (;;) {
        const QByteArray id = left.toUtf8();
        QTimeZone zone(id);
        if (zone.isValid())
            return zone;
        const QByteArray iana = QTimeZone::windowsIdToDefaultIanaId(id);
        if (!iana.isEmpty() && QTimeZone(iana).isValid())
            return QTimeZone(iana);
        // ("/freeassociation.sourceforge.net/Europe/Berlin": the name is
        // its end.)
        const qsizetype cut = left.indexOf(QLatin1Char('/'));
        if (cut < 0)
            return QTimeZone(QByteArray("Ambrosia/None"));
        left = left.mid(cut + 1);
    }
}

// (Each name looked up once: a year of an event asks hundreds of times.
// Asked from one thread, the one the models run on.)
inline QTimeZone kitZone(const QString &name)
{
    static QHash<QString, QTimeZone> known;
    const auto found = known.constFind(name);
    if (found != known.constEnd())
        return *found;
    const QTimeZone zone = kitFindZone(name);
    if (known.size() < 512)
        known.insert(name, zone);
    return zone;
}

// Minutes east of UTC at a moment (milliseconds); not a number for a
// name that is no zone.
inline double kitZoneOffset(const QString &name, double at)
{
    if (!std::isfinite(at))
        return std::numeric_limits<double>::quiet_NaN();
    const QTimeZone zone = kitZone(name);
    if (!zone.isValid())
        return std::numeric_limits<double>::quiet_NaN();
    return zone.offsetFromUtc(QDateTime::fromMSecsSinceEpoch(qint64(at), QTimeZone::UTC)) / 60.0;
}

// This computer's zone by name ("" where it has none).
inline QString kitZoneHere()
{
    const QByteArray id = QTimeZone::systemTimeZoneId();
    return QTimeZone(id).isValid() ? QString::fromUtf8(id) : QString();
}
