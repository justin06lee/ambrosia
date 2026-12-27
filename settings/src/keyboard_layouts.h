#pragma once

#include <QString>
#include <QStringList>

namespace ambrosia::keyboard
{
struct LayoutListState {
    QStringList layouts;
    QStringList variants;
    bool changed = false;
};

// Computes the updated kxkbrc [Layout] LayoutList & VariantList when adding `code`.
// When kxkbrc has Use=false (or an empty LayoutList), preserves the active system
// layout and variant from systemd-localed (falling back to kxkbrc's own entries, and
// finally "us" only if nothing is configured), so adding a second layout never drops
// a user's existing German/Korean/etc. layout or variant.
inline LayoutListState mergeAddedLayout(
    bool kxkbUse,
    const QString &kxkbLayoutsRaw,
    const QString &kxkbVariantsRaw,
    const QString &localedLayoutsRaw,
    const QString &localedVariantsRaw,
    const QString &code)
{
    LayoutListState state;
    const QString clean = code.trimmed();
    if (clean.isEmpty())
        return state;

    auto splitClean = [](const QString &raw) {
        QStringList out;
        for (const QString &part : raw.split(QLatin1Char(','), Qt::SkipEmptyParts)) {
            const QString t = part.trimmed();
            if (!t.isEmpty())
                out.append(t);
        }
        return out;
    };
    auto splitAligned = [](const QString &raw, int count) {
        QStringList out;
        if (!raw.isEmpty()) {
            for (const QString &part : raw.split(QLatin1Char(',')))
                out.append(part.trimmed());
        }
        while (out.size() < count)
            out.append(QString());
        if (out.size() > count)
            out = out.mid(0, count);
        return out;
    };

    if (kxkbUse) {
        state.layouts = splitClean(kxkbLayoutsRaw);
        state.variants = splitAligned(kxkbVariantsRaw, state.layouts.size());
    }
    if (state.layouts.isEmpty()) {
        state.layouts = splitClean(localedLayoutsRaw);
        state.variants = splitAligned(localedVariantsRaw, state.layouts.size());
    }
    if (state.layouts.isEmpty()) {
        state.layouts = splitClean(kxkbLayoutsRaw);
        state.variants = splitAligned(kxkbVariantsRaw, state.layouts.size());
    }
    if (state.layouts.isEmpty()) {
        state.layouts = {QStringLiteral("us")};
        state.variants = {QString()};
    }

    if (!state.layouts.contains(clean)) {
        state.layouts.append(clean);
        state.variants.append(QString());
        state.changed = true;
    }
    return state;
}
}
