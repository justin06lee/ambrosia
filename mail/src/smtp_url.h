#pragma once

#include <QCoreApplication>
#include <QString>

namespace ambrosia::mail
{
struct SmtpUrlResult {
    bool ok = false;
    QString url;
    QString error;
};

struct SmtpHostParts {
    QString host;
    int port = 465;
    bool useTls = true;
};

// Splits a saved or typed smtpHost (which may carry an embedded scheme or :port
// like "smtp.example.com:587" or "smtps://mail.example.com:465") into clean
// host, port, and useTls fields. An explicit embedded :port always wins over an
// older savedPort so typing "host:587" while Port says 465 never drops 587.
inline SmtpHostParts splitSmtpHostPort(const QString &rawHost, int savedPort, bool savedUseTls)
{
    SmtpHostParts out;
    QString host = rawHost.trimmed();
    bool useTls = savedUseTls;
    int port = savedPort > 0 ? savedPort : 0;

    if (host.startsWith(QLatin1String("smtps://"), Qt::CaseInsensitive)) {
        useTls = true;
        host = host.mid(8);
    } else if (host.startsWith(QLatin1String("smtp://"), Qt::CaseInsensitive)) {
        host = host.mid(7);
    }
    if (const qsizetype colon = host.lastIndexOf(QLatin1Char(':')); colon > 0 && !host.contains(QLatin1Char(']'))) {
        bool parsedOk = false;
        const int embedded = host.mid(colon + 1).toInt(&parsedOk);
        if (parsedOk && embedded >= 1 && embedded <= 65535) {
            port = embedded;
            host = host.left(colon);
        }
    }
    if (port <= 0)
        port = useTls ? 465 : 587;
    if (port == 465)
        useTls = true;
    out.host = host;
    out.port = port;
    out.useTls = useTls;
    return out;
}

// Validates an SMTP host + port + TLS flag and builds a safe curl URL paired
// with `--ssl-reqd`:
//   - Port 465 (or explicit smtps://) -> ALWAYS smtps://host:465 (Implicit TLS)
//   - Port 587 / other STARTTLS ports -> smtp://host:587 (STARTTLS + --ssl-reqd)
//   - An embedded :port in rawHost (e.g. "host:587") overrides the port argument.
inline SmtpUrlResult buildSmtpUrl(const QString &rawHost, int port, bool useTls)
{
    SmtpUrlResult out;
    QString host = rawHost.trimmed();
    if (host.isEmpty()) {
        out.error = QCoreApplication::translate("Ambrosia", "Enter an SMTP host name.");
        return out;
    }

    QString explicitScheme;
    if (host.contains(QStringLiteral("://"))) {
        if (host.startsWith(QLatin1String("smtps://"), Qt::CaseInsensitive)) {
            explicitScheme = QStringLiteral("smtps");
            host = host.mid(8);
        } else if (host.startsWith(QLatin1String("smtp://"), Qt::CaseInsensitive)) {
            explicitScheme = QStringLiteral("smtp");
            host = host.mid(7);
        } else {
            out.error = QCoreApplication::translate("Ambrosia", "Unsupported SMTP server URL.");
            return out;
        }
    }

    // Strip optional trailing :port if embedded in rawHost (explicit :port wins over older port arg)
    if (const qsizetype colon = host.lastIndexOf(QLatin1Char(':')); colon > 0 && !host.contains(QLatin1Char(']'))) {
        bool parsedOk = false;
        const int embedded = host.mid(colon + 1).toInt(&parsedOk);
        if (parsedOk) {
            port = embedded;
            host = host.left(colon);
        }
    }

    for (const QChar c : host) {
        if (c.isSpace() || c.unicode() < 0x20 || c == QLatin1Char('\x7f')
            || c == QLatin1Char('/') || c == QLatin1Char('\\') || c == QLatin1Char('@')
            || c == QLatin1Char('?') || c == QLatin1Char('#')) {
            out.error = QCoreApplication::translate("Ambrosia", "SMTP host name contains invalid characters.");
            return out;
        }
    }
    if (host.isEmpty()) {
        out.error = QCoreApplication::translate("Ambrosia", "Enter an SMTP host name.");
        return out;
    }

    const int effPort = port > 0
        ? port
        : (explicitScheme == QLatin1String("smtp") ? 587 : (useTls ? 465 : 587));
    if (effPort < 1 || effPort > 65535) {
        out.error = QCoreApplication::translate("Ambrosia", "Port must be between 1 and 65535.");
        return out;
    }

    // Port 465 ALWAYS uses Implicit TLS (smtps://), even if useTls was unticked,
    // because port 465 expects TLS from byte 0 rather than STARTTLS.
    QString scheme;
    if (!explicitScheme.isEmpty())
        scheme = explicitScheme;
    else if (effPort == 465)
        scheme = QStringLiteral("smtps");
    else
        scheme = QStringLiteral("smtp");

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
