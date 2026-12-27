#pragma once

#include <QString>

namespace ambrosia::mail
{
struct SmtpUrlResult {
    bool ok = false;
    QString url;
    QString error;
};

// Validates an SMTP host + port + TLS flag and builds a safe curl URL
// (smtps://host:port when useTls, else smtp://host:port). Rejects empty hosts,
// control/whitespace characters, unsupported schemes, and ports outside 1..65535.
inline SmtpUrlResult buildSmtpUrl(const QString &rawHost, int port, bool useTls)
{
    SmtpUrlResult out;
    QString host = rawHost.trimmed();
    if (host.isEmpty()) {
        out.error = QStringLiteral("Enter an SMTP host name.");
        return out;
    }
    for (const QChar c : host) {
        if (c.isSpace() || c.unicode() < 0x20 || c == QLatin1Char('\x7f') || c == QLatin1Char('/') || c == QLatin1Char('@')) {
            // Allow scheme://host only if it's smtp:// or smtps:// without path/userinfo
            break;
        }
    }
    QString scheme = useTls ? QStringLiteral("smtps") : QStringLiteral("smtp");
    if (host.contains(QStringLiteral("://"))) {
        if (host.startsWith(QLatin1String("smtps://"), Qt::CaseInsensitive)) {
            scheme = QStringLiteral("smtps");
            host = host.mid(8);
        } else if (host.startsWith(QLatin1String("smtp://"), Qt::CaseInsensitive)) {
            scheme = QStringLiteral("smtp");
            host = host.mid(7);
        } else {
            out.error = QStringLiteral("Unsupported SMTP server URL.");
            return out;
        }
    }
    // Strip optional trailing :port if embedded in rawHost and port <= 0
    if (const qsizetype colon = host.lastIndexOf(QLatin1Char(':')); colon > 0 && !host.contains(QLatin1Char(']'))) {
        bool parsedOk = false;
        const int embedded = host.mid(colon + 1).toInt(&parsedOk);
        if (parsedOk) {
            if (port <= 0)
                port = embedded;
            host = host.left(colon);
        }
    }
    for (const QChar c : host) {
        if (c.isSpace() || c.unicode() < 0x20 || c == QLatin1Char('\x7f')
            || c == QLatin1Char('/') || c == QLatin1Char('\\') || c == QLatin1Char('@')
            || c == QLatin1Char('?') || c == QLatin1Char('#')) {
            out.error = QStringLiteral("SMTP host name contains invalid characters.");
            return out;
        }
    }
    if (host.isEmpty()) {
        out.error = QStringLiteral("Enter an SMTP host name.");
        return out;
    }
    const int effPort = port > 0 ? port : (scheme == QLatin1String("smtps") ? 465 : 587);
    if (effPort < 1 || effPort > 65535) {
        out.error = QStringLiteral("Port must be between 1 and 65535.");
        return out;
    }
    out.ok = true;
    out.url = QStringLiteral("%1://%2:%3").arg(scheme, host).arg(effPort);
    return out;
}

// Validates an RFC 5322 header field name (printable ASCII 33..126 except ':').
inline bool isValidHeaderName(const QString &name)
{
    const QString s = name.trimmed();
    if (s.isEmpty() || s.size() > 128)
        return false;
    for (const QChar c : s) {
        const ushort u = c.unicode();
        if (u < 33 || u > 126 || c == QLatin1Char(':'))
            return false;
    }
    return true;
}
}
