#pragma once

#include <QRegularExpression>
#include <QString>
#include <QUrl>

namespace ambrosia::mail
{
// Parses an RFC 2369 List-Unsubscribe header (comma-separated angle-bracketed
// URIs) and returns the safest actionable target: prefers https:// over http://
// over mailto:, and rejects unsafe schemes (javascript:, file:, data:, etc.).
inline QString parseListUnsubscribe(const QString &headerValue)
{
    const QString raw = headerValue.trimmed();
    if (raw.isEmpty())
        return {};

    static const QRegularExpression angleRe(QStringLiteral("<([^<>\\r\\n]+)>"));
    QString bestHttps;
    QString bestHttp;
    QString bestMailto;

    auto it = angleRe.globalMatch(raw);
    while (it.hasNext()) {
        const QString cand = it.next().captured(1).trimmed();
        const QUrl u(cand);
        if (!u.isValid())
            continue;
        const QString scheme = u.scheme().toLower();
        if (scheme == QLatin1String("https") && !u.host().isEmpty()) {
            if (bestHttps.isEmpty())
                bestHttps = u.toString();
        } else if (scheme == QLatin1String("http") && !u.host().isEmpty()) {
            if (bestHttp.isEmpty())
                bestHttp = u.toString();
        } else if (scheme == QLatin1String("mailto") && !u.path().trimmed().isEmpty()) {
            if (bestMailto.isEmpty())
                bestMailto = u.toString();
        }
    }
    if (!bestHttps.isEmpty())
        return bestHttps;
    if (!bestHttp.isEmpty())
        return bestHttp;
    return bestMailto;
}
}
