#pragma once

#include <QCoreApplication>
#include <QString>
#include <cmath>

namespace ambrosia::textedit
{

struct RulerMarkerParseResult {
    bool ok = false;
    double points = 0.0;
    QString error;
};

// Parses a numeric ruler marker value entered by the user (with optional unit
// suffix "cm", "in", or "pt"; defaults to cm when isMetric else inches).
// Rejects empty, non-numeric, negative, or wider-than-maxPoints values.
inline RulerMarkerParseResult parseRulerMarkerPosition(const QString &raw, bool isMetric, double maxPoints)
{
    RulerMarkerParseResult out;
    QString s = raw.trimmed().toLower();
    if (s.isEmpty()) {
        out.error = QCoreApplication::translate("Ambrosia", "Enter a marker position.");
        return out;
    }

    double unitScale = isMetric ? (72.0 / 2.54) : 72.0;
    if (s.endsWith(QLatin1String("cm"))) {
        unitScale = 72.0 / 2.54;
        s.chop(2);
    } else if (s.endsWith(QLatin1String("in"))) {
        unitScale = 72.0;
        s.chop(2);
    } else if (s.endsWith(QLatin1String("pt"))) {
        unitScale = 1.0;
        s.chop(2);
    }

    bool ok = false;
    const double val = s.trimmed().toDouble(&ok);
    if (!ok || !std::isfinite(val)) {
        out.error = QCoreApplication::translate("Ambrosia", "Enter a valid number.");
        return out;
    }
    if (val < 0.0) {
        out.error = QCoreApplication::translate("Ambrosia", "Position cannot be negative.");
        return out;
    }
    const double pts = val * unitScale;
    if (maxPoints > 0.0 && pts > maxPoints + 0.01) {
        out.error = QCoreApplication::translate("Ambrosia", "Position exceeds the text margin.");
        return out;
    }
    out.ok = true;
    out.points = pts;
    return out;
}

} // namespace ambrosia::textedit
