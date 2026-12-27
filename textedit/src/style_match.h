#pragma once

#include <QString>
#include <QVariantMap>

namespace ambrosia::textedit
{

// Compares candidate character style + paragraph ruler against a target style/ruler
// according to the four AppKit "Select Similar Styles" criteria.
// Returns false when no criterion is enabled.
inline bool styleMatchesCriteria(
    const QVariantMap &candStyle,
    const QVariantMap &targetStyle,
    const QVariantMap &candRuler,
    const QVariantMap &targetRuler,
    bool byFontFamily,
    bool byFont,
    bool byStyle,
    bool byRuler)
{
    if (!byFontFamily && !byFont && !byStyle && !byRuler)
        return false;

    auto str = [](const QVariantMap &m, const QString &k) {
        return m.value(k).toString();
    };
    auto num = [](const QVariantMap &m, const QString &k, double fallback = 0.0) {
        bool ok = false;
        const double v = m.value(k).toDouble(&ok);
        return ok ? v : fallback;
    };
    auto flag = [](const QVariantMap &m, const QString &k) {
        return m.value(k).toBool();
    };

    if (byFontFamily || byFont) {
        if (str(candStyle, QStringLiteral("family")) != str(targetStyle, QStringLiteral("family")))
            return false;
    }
    if (byFont) {
        if (qAbs(num(candStyle, QStringLiteral("size"), 12.0) - num(targetStyle, QStringLiteral("size"), 12.0)) > 0.05)
            return false;
        if (flag(candStyle, QStringLiteral("bold")) != flag(targetStyle, QStringLiteral("bold")))
            return false;
        if (flag(candStyle, QStringLiteral("italic")) != flag(targetStyle, QStringLiteral("italic")))
            return false;
    }
    if (byStyle) {
        if (flag(candStyle, QStringLiteral("underline")) != flag(targetStyle, QStringLiteral("underline")))
            return false;
        if (flag(candStyle, QStringLiteral("strike")) != flag(targetStyle, QStringLiteral("strike")))
            return false;
        if (str(candStyle, QStringLiteral("color")) != str(targetStyle, QStringLiteral("color")))
            return false;
        if (str(candStyle, QStringLiteral("background")) != str(targetStyle, QStringLiteral("background")))
            return false;
        if (str(candStyle, QStringLiteral("script")) != str(targetStyle, QStringLiteral("script")))
            return false;
    }
    if (byRuler && !targetRuler.isEmpty()) {
        if (candRuler.value(QStringLiteral("props")).toMap() != targetRuler.value(QStringLiteral("props")).toMap())
            return false;
        if (candRuler.value(QStringLiteral("tabs")).toList() != targetRuler.value(QStringLiteral("tabs")).toList())
            return false;
    }
    return true;
}

} // namespace ambrosia::textedit
