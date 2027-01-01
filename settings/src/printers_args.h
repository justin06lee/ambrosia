#pragma once

#include <QCoreApplication>
#include <QString>
#include <QStringList>
#include <QUrl>

namespace ambrosia::printers
{
inline bool isLoopbackHost(const QString &host)
{
    const QString h = host.trimmed().toLower();
    return h.isEmpty() || h == QLatin1String("localhost") || h == QLatin1String("127.0.0.1")
        || h == QLatin1String("::1") || h.endsWith(QLatin1String(".localhost"));
}

// Returns the printer's own Embedded Web Server URL (matching macOS "Show Printer Web Page…"):
// prefers CUPS IPP printer-more-info when it's an http(s) URL on a non-loopback host,
// otherwise derives http://<host>/ from deviceUri when it points to a network host.
// Returns "" for USB / local-only queues that have no web page.
inline QString printerWebUrl(const QString &moreInfo, const QString &deviceUri)
{
    const QUrl infoUrl(moreInfo.trimmed());
    if (infoUrl.isValid()) {
        const QString scheme = infoUrl.scheme().toLower();
        if ((scheme == QLatin1String("http") || scheme == QLatin1String("https")) && !isLoopbackHost(infoUrl.host()))
            return infoUrl.toString();
    }
    const QUrl devUrl(deviceUri.trimmed());
    if (!devUrl.isValid())
        return {};
    const QString scheme = devUrl.scheme().toLower();
    static const QStringList netSchemes = {
        QStringLiteral("ipp"), QStringLiteral("ipps"), QStringLiteral("http"),
        QStringLiteral("https"), QStringLiteral("lpd"), QStringLiteral("socket"),
    };
    if (!netSchemes.contains(scheme))
        return {};
    const QString host = devUrl.host().trimmed();
    if (isLoopbackHost(host))
        return {};
    QUrl web;
    web.setScheme(scheme == QLatin1String("ipps") || scheme == QLatin1String("https") ? QStringLiteral("https") : QStringLiteral("http"));
    web.setHost(host);
    web.setPath(QStringLiteral("/"));
    return web.toString();
}

struct LpadminPlan {
    bool ok = false;
    QString error;
    QString queueName;
    QString uri;
    QStringList args;
};

inline QString sanitizeQueueName(const QString &title)
{
    QString name;
    for (const QChar c : title.trimmed()) {
        if (c.isLetterOrNumber() || c == QLatin1Char('-') || c == QLatin1Char('.'))
            name += c;
        else if (!name.endsWith(QLatin1Char('_')))
            name += QLatin1Char('_');
    }
    while (name.endsWith(QLatin1Char('_')))
        name.chop(1);
    while (name.startsWith(QLatin1Char('-')) || name.startsWith(QLatin1Char('.')) || name.startsWith(QLatin1Char('_')))
        name.remove(0, 1);
    return name.left(100);
}

// Builds lpadmin arguments for adding a driverless IPP Everywhere queue.
// Rejects non-IPP protocols (such as lpd:// or socket://) up front instead of
// invoking lpadmin -m everywhere against a protocol that cannot speak IPP.
inline LpadminPlan buildLpadminAddArgs(const QString &address, const QString &title, const QString &location)
{
    LpadminPlan plan;
    QString uri = address.trimmed();
    if (uri.isEmpty()) {
        plan.error = QCoreApplication::translate("Ambrosia", "Enter a printer address.");
        return plan;
    }
    if (!uri.contains(QLatin1String("://")))
        uri = QStringLiteral("ipp://") + uri + QStringLiteral("/ipp/print");
    const QUrl parsedUri(uri);
    static const QStringList ippSchemes = {
        QStringLiteral("ipp"), QStringLiteral("ipps"), QStringLiteral("http"),
        QStringLiteral("https"), QStringLiteral("dnssd"),
    };
    if (!parsedUri.isValid() || !ippSchemes.contains(parsedUri.scheme().toLower())) {
        plan.error = QCoreApplication::translate("Ambrosia", "Only AirPrint and IPP Everywhere (ipp://, ipps://, dnssd://) printers are supported without a PPD driver.");
        return plan;
    }
    QString name = sanitizeQueueName(title);
    if (name.isEmpty())
        name = sanitizeQueueName(parsedUri.host());
    if (name.isEmpty()) {
        plan.error = QCoreApplication::translate("Ambrosia", "That isn't a printer's address.");
        return plan;
    }
    plan.ok = true;
    plan.queueName = name;
    plan.uri = uri;
    plan.args = {QStringLiteral("-p"), name, QStringLiteral("-E"), QStringLiteral("-v"), uri, QStringLiteral("-m"), QStringLiteral("everywhere")};
    if (!title.trimmed().isEmpty())
        plan.args << QStringLiteral("-D") << title.trimmed();
    if (!location.trimmed().isEmpty())
        plan.args << QStringLiteral("-L") << location.trimmed();
    return plan;
}

// Returns true when an added CUPS queue with `queueName` already exists.
inline bool hasExistingQueue(const QString &queueName, const QStringList &existingQueueNames)
{
    if (queueName.isEmpty())
        return false;
    for (const QString &name : existingQueueNames) {
        if (name.compare(queueName, Qt::CaseInsensitive) == 0)
            return true;
    }
    return false;
}

// Only clean up a queue after a cancelled add if this add operation created it
// (never remove a queue that already existed before add() started).
inline bool shouldCleanupCancelledQueue(const QString &queueName, bool existedBefore)
{
    return !queueName.isEmpty() && !existedBefore;
}

// Builds lpadmin arguments for updating an existing CUPS queue's description (-D)
// and location (-L) from PrinterInfoGeneralPane.
inline QStringList buildLpadminModifyArgs(const QString &queueName, const QString &description, const QString &location)
{
    const QString clean = queueName.trimmed();
    if (clean.isEmpty() || clean.startsWith(QLatin1Char('-')) || clean.size() > 128)
        return {};
    for (const QChar c : clean) {
        if (c.isSpace() || c == QLatin1Char('/') || c == QLatin1Char('\\') || c == QChar(0))
            return {};
    }
    QStringList args{QStringLiteral("-p"), clean};
    args << QStringLiteral("-D") << description.trimmed();
    args << QStringLiteral("-L") << location.trimmed();
    return args;
}

// Formats a user-facing error from any CUPS CLI command invoked by Printers::run()
// (lpadmin, lp, cupsenable, cupsdisable, cancel). Returns "" on clean exit 0.
inline QString formatPrinterCommandError(
    const QString &program,
    const QString &what,
    int exitCode,
    bool normalExit,
    const QString &stderrText)
{
    if (normalExit && exitCode == 0)
        return {};
    QString msg = stderrText.trimmed();
    const QString prefix = program.trimmed() + QStringLiteral(": ");
    if (!program.trimmed().isEmpty() && msg.startsWith(prefix))
        msg.remove(0, prefix.size());
    msg = msg.trimmed();
    if (!msg.isEmpty())
        return msg;
    if (!what.trimmed().isEmpty())
        return QCoreApplication::translate("Ambrosia", "Couldn't %1.").arg(what.trimmed());
    return QCoreApplication::translate("Ambrosia", "The printer command failed.");
}
}
