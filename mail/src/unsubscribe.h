#pragma once

#include <QRegularExpression>
#include <QString>
#include <QUrl>

namespace ambrosia::mail
{
// Parses an RFC 2369 List-Unsubscribe header (comma-separated angle-bracketed
// URIs) and returns the safest actionable target: prefers https:// over http://
// over mailto:, rejects unsafe schemes (javascript:, file:, data:, etc.), and
// preserves original percent-encoding (FullyEncoded) so tokens containing %20,
// %2B, %3D, etc. are never corrupted by QUrl decoding.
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
        const QUrl u = QUrl::fromEncoded(cand.toUtf8(), QUrl::StrictMode);
        if (!u.isValid())
            continue;
        const QString scheme = u.scheme().toLower();
        if (scheme == QLatin1String("https") && !u.host().isEmpty()) {
            if (bestHttps.isEmpty())
                bestHttps = u.toString(QUrl::FullyEncoded);
        } else if (scheme == QLatin1String("http") && !u.host().isEmpty()) {
            if (bestHttp.isEmpty())
                bestHttp = u.toString(QUrl::FullyEncoded);
        } else if (scheme == QLatin1String("mailto") && !u.path().trimmed().isEmpty()) {
            if (bestMailto.isEmpty())
                bestMailto = u.toString(QUrl::FullyEncoded);
        }
    }
    if (!bestHttps.isEmpty())
        return bestHttps;
    if (!bestHttp.isEmpty())
        return bestHttp;
    return bestMailto;
}
}
