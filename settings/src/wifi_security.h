#pragma once

#include <QString>

namespace ambrosia::wifi
{
// Classifies a Wi-Fi security key into its security family so benign WPA2/WPA3
// transition-mode shifts (wpa <-> wpa-wpa2 <-> sae) don't false-alarm, while
// downgrades or family changes (e.g. WPA <-> Open, WPA <-> WEP, Personal <->
// Enterprise) trigger the macOS security-mismatch confirmation sheet.
inline QString securityFamily(const QString &sec)
{
    const QString s = sec.trimmed().toLower();
    if (s.isEmpty() || s == QLatin1String("none"))
        return QStringLiteral("open");
    if (s == QLatin1String("owe"))
        return QStringLiteral("owe");
    if (s == QLatin1String("wep") || s == QLatin1String("dynamic-wep"))
        return QStringLiteral("wep");
    if (s == QLatin1String("wpa") || s == QLatin1String("wpa-wpa2") || s == QLatin1String("sae"))
        return QStringLiteral("personal");
    if (s == QLatin1String("enterprise") || s == QLatin1String("wpa-wpa2-enterprise") || s == QLatin1String("enterprise3"))
        return QStringLiteral("enterprise");
    return s;
}

inline bool isSecurityMismatch(const QString &savedSec, const QString &advertisedSec)
{
    if (savedSec.trimmed().isEmpty() || advertisedSec.trimmed().isEmpty())
        return false;
    return securityFamily(savedSec) != securityFamily(advertisedSec);
}

inline QString securityDisplayName(const QString &sec)
{
    const QString s = sec.trimmed().toLower();
    if (s.isEmpty() || s == QLatin1String("none"))
        return QStringLiteral("None (Unsecured)");
    if (s == QLatin1String("owe"))
        return QStringLiteral("Enhanced Open (OWE)");
    if (s == QLatin1String("wep"))
        return QStringLiteral("WEP");
    if (s == QLatin1String("dynamic-wep"))
        return QStringLiteral("Dynamic WEP");
    if (s == QLatin1String("wpa-wpa2"))
        return QStringLiteral("WPA/WPA2 Personal");
    if (s == QLatin1String("wpa"))
        return QStringLiteral("WPA2/WPA3 Personal");
    if (s == QLatin1String("sae"))
        return QStringLiteral("WPA3 Personal");
    if (s == QLatin1String("enterprise") || s == QLatin1String("wpa-wpa2-enterprise"))
        return QStringLiteral("WPA2 Enterprise");
    if (s == QLatin1String("enterprise3"))
        return QStringLiteral("WPA3 Enterprise");
    return sec;
}
}
