#pragma once

#include <QCoreApplication>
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

inline int securityStrength(const QString &sec)
{
    const QString fam = securityFamily(sec);
    if (fam == QLatin1String("open"))
        return 0;
    if (fam == QLatin1String("wep"))
        return 1;
    if (fam == QLatin1String("owe"))
        return 2;
    if (fam == QLatin1String("personal"))
        return 3;
    if (fam == QLatin1String("enterprise"))
        return 4;
    return 2;
}

// True when the advertised security is weaker than the saved profile (e.g.
// WPA2/WPA3 -> Open or WEP, which is what a spoofed/evil-twin hotspot looks like).
inline bool isSecurityDowngrade(const QString &savedSec, const QString &advertisedSec)
{
    return isSecurityMismatch(savedSec, advertisedSec)
        && securityStrength(advertisedSec) < securityStrength(savedSec);
}

inline QString securityDisplayName(const QString &sec)
{
    const QString s = sec.trimmed().toLower();
    if (s.isEmpty() || s == QLatin1String("none"))
        return QCoreApplication::translate("Ambrosia", "None (Unsecured)");
    if (s == QLatin1String("owe"))
        return QCoreApplication::translate("Ambrosia", "Enhanced Open (OWE)");
    if (s == QLatin1String("wep"))
        return QCoreApplication::translate("Ambrosia", "WEP");
    if (s == QLatin1String("dynamic-wep"))
        return QCoreApplication::translate("Ambrosia", "Dynamic WEP");
    if (s == QLatin1String("wpa-wpa2"))
        return QCoreApplication::translate("Ambrosia", "WPA/WPA2 Personal");
    if (s == QLatin1String("wpa"))
        return QCoreApplication::translate("Ambrosia", "WPA2/WPA3 Personal");
    if (s == QLatin1String("sae"))
        return QCoreApplication::translate("Ambrosia", "WPA3 Personal");
    if (s == QLatin1String("enterprise") || s == QLatin1String("wpa-wpa2-enterprise"))
        return QCoreApplication::translate("Ambrosia", "WPA2 Enterprise");
    if (s == QLatin1String("enterprise3"))
        return QCoreApplication::translate("Ambrosia", "WPA3 Enterprise");
    return sec;
}
}
