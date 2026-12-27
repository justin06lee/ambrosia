#pragma once

#include <QRandomGenerator>
#include <QString>
#include <algorithm>

namespace ambrosia::password
{
// Cryptographically secure password generator backed by QRandomGenerator::system().
// Supports PasswordAssistantPane's modes: "Random", "Memorable",
// "Letters & Numbers", and "Numbers Only".
inline QString generate(const QString &kind, int length)
{
    const int n = std::clamp(length, 8, 31);
    auto *rng = QRandomGenerator::system();

    const QString k = kind.trimmed().toLower();
    if (k.startsWith(QLatin1String("number"))) {
        QString out;
        out.reserve(n);
        for (int i = 0; i < n; ++i)
            out.append(QLatin1Char('0' + static_cast<char>(rng->bounded(10))));
        return out;
    }
    if (k.startsWith(QLatin1String("memorable"))) {
        static constexpr const char *words[] = {
            "amber", "cedar", "coral", "delta", "ember", "frost", "grove", "haven",
            "ivory", "linen", "maple", "north", "olive", "pearl", "quartz", "river",
            "sable", "stone", "tidal", "umbra", "velvet", "willow",
        };
        constexpr int wordCount = static_cast<int>(sizeof(words) / sizeof(words[0]));
        QString out;
        while (out.size() < n) {
            if (!out.isEmpty())
                out.append(QLatin1Char('-'));
            out.append(QLatin1String(words[rng->bounded(wordCount)]));
            if (out.size() + 2 <= n)
                out.append(QString::number(rng->bounded(10)));
        }
        return out.left(n);
    }

    static const QString alnum = QStringLiteral("ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789");
    static const QString symbols = QStringLiteral("!@#$%^&*-_=+?");
    const QString pool = k.startsWith(QLatin1String("letters")) ? alnum : (alnum + symbols);

    QString out;
    out.reserve(n);
    for (int i = 0; i < n; ++i)
        out.append(pool.at(static_cast<int>(rng->bounded(pool.size()))));
    return out;
}
}
