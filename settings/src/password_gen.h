#pragma once

#include "password_words.h"

#include <QRandomGenerator>
#include <QString>
#include <algorithm>
#include <cmath>

namespace ambrosia::password
{
struct Generated {
    QString password;
    double entropyBits = 0.0;
};

// Cryptographically secure password generator backed by QRandomGenerator::system().
// Computes the generator's true Shannon entropy in bits directly from the
// uniform draw sizes (never inflating memorable passphrases via character-class
// heuristics, and never chopping words in Memorable mode).
inline Generated generateWithEntropy(const QString &kind, int length)
{
    const int n = std::clamp(length, 8, 31);
    auto *rng = QRandomGenerator::system();
    const QString k = kind.trimmed().toLower();

    if (k.startsWith(QLatin1String("number"))) {
        QString out;
        out.reserve(n);
        for (int i = 0; i < n; ++i)
            out.append(QLatin1Char('0' + static_cast<char>(rng->bounded(10))));
        return {out, static_cast<double>(n) * std::log2(10.0)};
    }

    if (k.startsWith(QLatin1String("memorable"))) {
        static constexpr char kSeps[] = {'-', '_', '+', '=', ':', '.'};
        constexpr int kSepCount = static_cast<int>(sizeof(kSeps) / sizeof(kSeps[0]));
        // Pick whole words uniformly from all 7,776 EFF curated passphrase words
        // (log2(7776) ≈ 12.925 bits/word) without truncating any word. Map slider
        // length 8..31 to 2..5 whole words plus one digit and uniform separators.
        const int wordGoal = std::clamp((n + 3) / 6, 2, 5);
        QString out;
        out.reserve(wordGoal * 7 + 2);
        int sepDraws = 0;
        for (int i = 0; i < wordGoal; ++i) {
            if (i > 0) {
                out.append(QLatin1Char(kSeps[rng->bounded(kSepCount)]));
                ++sepDraws;
            }
            out.append(QLatin1String(kWords[rng->bounded(kWordCount)]));
            if (i == 0)
                out.append(QLatin1Char('0' + static_cast<char>(rng->bounded(10))));
        }
        const double bits = static_cast<double>(wordGoal) * std::log2(static_cast<double>(kWordCount))
            + static_cast<double>(sepDraws) * std::log2(static_cast<double>(kSepCount))
            + std::log2(10.0);
        return {out, bits};
    }

    static const QString alnum = QStringLiteral("ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789");
    static const QString symbols = QStringLiteral("!@#$%^&*-_=+?");
    const QString pool = k.startsWith(QLatin1String("letters")) ? alnum : (alnum + symbols);

    QString out;
    out.reserve(n);
    for (int i = 0; i < n; ++i)
        out.append(pool.at(static_cast<int>(rng->bounded(pool.size()))));
    return {out, static_cast<double>(n) * std::log2(static_cast<double>(pool.size()))};
}

inline QString generate(const QString &kind, int length)
{
    return generateWithEntropy(kind, length).password;
}
}
