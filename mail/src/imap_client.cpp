#include "imap_client.h"

#include <QRegularExpression>
#include <QSslConfiguration>
#include <QUrl>

#include <algorithm>
#include <cstring>
#include <strings.h>

namespace ambrosia::mail {

namespace {
constexpr qint64 kMaxLineBytes = 4 * 1024 * 1024;
constexpr qint64 kMaxLiteralBytes = 32 * 1024 * 1024;
constexpr qint64 kMaxReadChunk = 256 * 1024;
} // namespace

QList<QSslCertificate> ImapReadOnlySession::s_testCaCerts;

void ImapReadOnlySession::setTestCaCertificates(const QList<QSslCertificate> &certs)
{
    s_testCaCerts = certs;
}

ImapTarget parseImapTarget(const QString &rawHost)
{
    ImapTarget out;
    QString s = rawHost.trimmed();
    if (s.contains(QLatin1Char('\r')) || s.contains(QLatin1Char('\n'))) {
        out.error = QStringLiteral("Invalid IMAP host.");
        return out;
    }
    while (s.endsWith(QLatin1Char('/')))
        s.chop(1);
    if (s.isEmpty()) {
        out.error = QStringLiteral("IMAP host is required.");
        return out;
    }

    QString urlStr;
    if (s.contains(QStringLiteral("://"))) {
        if (s.startsWith(QLatin1String("imaps://"), Qt::CaseInsensitive)) {
            out.implicitTls = true;
            urlStr = s;
        } else if (s.startsWith(QLatin1String("imap://"), Qt::CaseInsensitive)) {
            out.implicitTls = false;
            urlStr = s;
        } else {
            out.error = QStringLiteral("Unsupported IMAP URL scheme");
            return out;
        }
    } else {
        out.implicitTls = true;
        urlStr = QStringLiteral("imaps://") + s;
    }

    const QUrl u(urlStr);
    if (!u.isValid() || u.host().trimmed().isEmpty()) {
        out.error = QStringLiteral("Invalid IMAP host.");
        return out;
    }
    const int port = u.port(out.implicitTls ? 993 : 143);
    if (port < 1 || port > 65535) {
        out.error = QStringLiteral("Invalid IMAP port.");
        return out;
    }
    out.host = u.host().trimmed();
    out.port = quint16(port);
    out.ok = true;
    return out;
}

ImapReadOnlySession::ImapReadOnlySession(QObject *parent)
    : QObject(parent)
{
    m_timer.setSingleShot(true);
    connect(&m_timer, &QTimer::timeout, this, &ImapReadOnlySession::onTimeout);
    connect(&m_socket, &QTcpSocket::connected, this, &ImapReadOnlySession::onConnected);
    connect(&m_socket, &QSslSocket::encrypted, this, &ImapReadOnlySession::onEncrypted);
    connect(&m_socket, &QIODevice::readyRead, this, &ImapReadOnlySession::onReadyRead);
    connect(&m_socket, &QAbstractSocket::errorOccurred, this, &ImapReadOnlySession::onSocketError);
    connect(&m_socket, &QSslSocket::sslErrors, this, &ImapReadOnlySession::onSslErrors);
    connect(&m_socket, &QAbstractSocket::disconnected, this, &ImapReadOnlySession::onDisconnected);
}

ImapReadOnlySession::~ImapReadOnlySession()
{
    wipeSecrets();
}

void ImapReadOnlySession::wipeSecrets()
{
    if (!m_passUtf8.isEmpty()) {
        ::explicit_bzero(m_passUtf8.data(), size_t(m_passUtf8.size()));
        m_passUtf8.clear();
    }
    if (!m_emailUtf8.isEmpty()) {
        ::explicit_bzero(m_emailUtf8.data(), size_t(m_emailUtf8.size()));
        m_emailUtf8.clear();
    }
}

QByteArray ImapReadOnlySession::imapQuote(const QByteArray &raw)
{
    QByteArray out;
    out.reserve(raw.size() + 8);
    out.append('"');
    for (char ch : raw) {
        if (ch == '\\' || ch == '"')
            out.append('\\');
        out.append(ch);
    }
    out.append('"');
    return out;
}

QString ImapReadOnlySession::sanitizeError(QString raw) const
{
    QString s = raw.trimmed();
    if (!m_passUtf8.isEmpty()) {
        const QString pass = QString::fromUtf8(m_passUtf8);
        s.replace(pass, QStringLiteral("[redacted]"));
        const QString quoted = QString::fromUtf8(imapQuote(m_passUtf8));
        if (quoted.size() > 2)
            s.replace(quoted.mid(1, quoted.size() - 2), QStringLiteral("[redacted]"));
        const QString pct = QString::fromLatin1(QUrl::toPercentEncoding(pass));
        if (!pct.isEmpty() && pct != pass)
            s.replace(pct, QStringLiteral("[redacted]"));
    }
    const QStringList lines = s.split(QLatin1Char('\n'), Qt::SkipEmptyParts);
    return lines.isEmpty() ? QStringLiteral("Connection failed") : lines.first().trimmed().left(200);
}

void ImapReadOnlySession::parseFetchFlags(const QString &meta, bool &seen, bool &flagged)
{
    seen = false;
    flagged = false;
    static const QRegularExpression flagsRe(QStringLiteral("FLAGS\\s*\\(([^)]*)\\)"),
                                            QRegularExpression::CaseInsensitiveOption);
    auto it = flagsRe.globalMatch(meta);
    while (it.hasNext()) {
        const QStringList toks = it.next().captured(1).split(QRegularExpression(QStringLiteral("\\s+")), Qt::SkipEmptyParts);
        for (const QString &tok : toks) {
            if (tok.compare(QLatin1String("\\Seen"), Qt::CaseInsensitive) == 0)
                seen = true;
            else if (tok.compare(QLatin1String("\\Flagged"), Qt::CaseInsensitive) == 0)
                flagged = true;
        }
    }
}

void ImapReadOnlySession::start(const ImapTarget &target,
                                const QString &email,
                                const QString &password,
                                SelectUidsFn selectUids,
                                MessageFn onMessage,
                                FinishFn onFinished,
                                int timeoutMs)
{
    m_target = target;
    m_emailUtf8 = email.trimmed().toUtf8();
    m_passUtf8 = password.toUtf8();
    m_selectUids = std::move(selectUids);
    m_onMessage = std::move(onMessage);
    m_onFinished = std::move(onFinished);
    m_timeoutMs = std::max(1000, timeoutMs);

    if (!m_target.ok) {
        finish(false, m_target.error.isEmpty() ? QStringLiteral("Invalid IMAP target") : m_target.error);
        return;
    }
    if (m_emailUtf8.contains('\r') || m_emailUtf8.contains('\n') || m_passUtf8.contains('\r') || m_passUtf8.contains('\n')) {
        finish(false, QStringLiteral("Invalid IMAP credentials"));
        return;
    }

    QSslConfiguration sslCfg = QSslConfiguration::defaultConfiguration();
    sslCfg.setProtocol(QSsl::TlsV1_2OrLater);
    if (!s_testCaCerts.isEmpty()
        && (m_target.host == QLatin1String("127.0.0.1") || m_target.host == QLatin1String("localhost") || m_target.host == QLatin1String("::1"))) {
        sslCfg.addCaCertificates(s_testCaCerts);
    }
    m_socket.setSslConfiguration(sslCfg);
    m_socket.setPeerVerifyMode(QSslSocket::VerifyPeer);

    m_state = State::WaitGreeting;
    m_timer.start(m_timeoutMs);
    if (m_target.implicitTls)
        m_socket.connectToHostEncrypted(m_target.host, m_target.port);
    else
        m_socket.connectToHost(m_target.host, m_target.port);
}

void ImapReadOnlySession::onConnected()
{
    if (m_state == State::Done)
        return;
    m_timer.start(m_timeoutMs);
}

void ImapReadOnlySession::onEncrypted()
{
    if (m_state == State::Done)
        return;
    m_timer.start(m_timeoutMs);
    if (m_state == State::WaitEncrypted)
        sendLogin();
}

void ImapReadOnlySession::onSocketError(QAbstractSocket::SocketError)
{
    if (m_state == State::Done || m_state == State::WaitLogout)
        return;
    finish(false, m_socket.errorString());
}

void ImapReadOnlySession::onSslErrors(const QList<QSslError> &errors)
{
    if (m_state == State::Done)
        return;
    QStringList msgs;
    for (const QSslError &e : errors)
        msgs.append(e.errorString());
    finish(false, QStringLiteral("TLS error: ") + msgs.join(QStringLiteral("; ")));
}

void ImapReadOnlySession::onDisconnected()
{
    if (m_state == State::Done)
        return;
    if (m_state == State::WaitLogout) {
        finish(true, {});
        return;
    }
    finish(false, QStringLiteral("IMAP server closed connection unexpectedly"));
}

void ImapReadOnlySession::onTimeout()
{
    if (m_state == State::Done)
        return;
    finish(false, QStringLiteral("Timed out contacting server"));
}

void ImapReadOnlySession::sendCommand(const QByteArray &cmd, State nextState)
{
    ++m_tagSeq;
    m_currentTag = QStringLiteral("A%1").arg(m_tagSeq, 4, 10, QLatin1Char('0')).toLatin1();
    m_state = nextState;
    m_timer.start(m_timeoutMs);
    QByteArray wire = m_currentTag + ' ' + cmd + "\r\n";
    m_socket.write(wire);
    ::explicit_bzero(wire.data(), size_t(wire.size()));
}

void ImapReadOnlySession::sendLogin()
{
    if (!m_socket.isEncrypted()) {
        finish(false, QStringLiteral("Refusing cleartext IMAP login without TLS"));
        return;
    }
    QByteArray cmd = "LOGIN " + imapQuote(m_emailUtf8) + ' ' + imapQuote(m_passUtf8);
    sendCommand(cmd, State::WaitLogin);
    ::explicit_bzero(cmd.data(), size_t(cmd.size()));
}

void ImapReadOnlySession::onReadyRead()
{
    if (m_state == State::Done)
        return;
    m_timer.start(m_timeoutMs);
    while (m_socket.bytesAvailable() > 0 && m_state != State::Done) {
        const QByteArray chunk = m_socket.read(kMaxReadChunk);
        if (chunk.isEmpty())
            break;
        m_buf.append(chunk);
        if (m_literalRemaining < 0 && m_buf.size() > kMaxLineBytes) {
            finish(false, QStringLiteral("IMAP response exceeded line buffer limit"));
            return;
        }
        processBuffer();
    }
}

void ImapReadOnlySession::processBuffer()
{
    while (m_state != State::Done && !m_buf.isEmpty()) {
        if (m_literalRemaining >= 0) {
            if (m_literalRemaining == 0) {
                if (m_state == State::WaitFetch && m_expectingBodyLiteral)
                    m_fetchBody = m_currentLiteral;
                m_currentLiteral.clear();
                m_literalRemaining = -1;
                m_expectingBodyLiteral = false;
                continue;
            }
            const qint64 take = std::min<qint64>(m_literalRemaining, m_buf.size());
            if (m_state == State::WaitFetch && m_expectingBodyLiteral)
                m_currentLiteral.append(m_buf.constData(), int(take));
            m_buf.remove(0, int(take));
            m_literalRemaining -= take;
            if (m_literalRemaining == 0) {
                if (m_state == State::WaitFetch && m_expectingBodyLiteral)
                    m_fetchBody = m_currentLiteral;
                m_currentLiteral.clear();
                m_literalRemaining = -1;
                m_expectingBodyLiteral = false;
            }
            continue;
        }

        const qsizetype nl = m_buf.indexOf('\n');
        if (nl < 0)
            break;
        QByteArray line = m_buf.left(nl);
        m_buf.remove(0, int(nl + 1));
        if (line.endsWith('\r'))
            line.chop(1);

        // Check for IMAP literal introducer "{<digits>}" at end of line.
        if (line.endsWith('}')) {
            const qsizetype open = line.lastIndexOf('{');
            if (open >= 0) {
                const QByteArray numPart = line.mid(open + 1, line.size() - open - 2);
                bool okNum = false;
                const qint64 litLen = numPart.toLongLong(&okNum);
                if (okNum && litLen >= 0) {
                    if (litLen > kMaxLiteralBytes) {
                        finish(false, QStringLiteral("IMAP message exceeded 32 MB limit"));
                        return;
                    }
                    if (m_state == State::WaitFetch) {
                        const QString lineStr = QString::fromLatin1(line);
                        m_fetchMeta += lineStr + QLatin1Char(' ');
                        m_expectingBodyLiteral = lineStr.contains(QLatin1String("BODY[]"), Qt::CaseInsensitive)
                            || lineStr.contains(QLatin1String("BODY.PEEK[]"), Qt::CaseInsensitive);
                    }
                    m_currentLiteral.clear();
                    if (m_expectingBodyLiteral && litLen > 0)
                        m_currentLiteral.reserve(int(litLen));
                    m_literalRemaining = litLen;
                    continue;
                }
            }
        }

        handleLine(line);
    }
}

void ImapReadOnlySession::handleLine(const QByteArray &lineBytes)
{
    const QString line = QString::fromUtf8(lineBytes);
    if (m_state == State::WaitGreeting) {
        if (line.startsWith(QLatin1String("* OK"), Qt::CaseInsensitive)
            || line.startsWith(QLatin1String("* PREAUTH"), Qt::CaseInsensitive)) {
            if (m_target.implicitTls)
                sendLogin();
            else
                sendCommand("CAPABILITY", State::WaitCapability);
        } else if (line.startsWith(QLatin1String("* BYE"), Qt::CaseInsensitive)
                   || line.startsWith(QLatin1String("* NO"), Qt::CaseInsensitive)) {
            finish(false, line);
        }
        return;
    }

    if (!m_currentTag.isEmpty() && lineBytes.startsWith(m_currentTag + ' ')) {
        const QString tail = line.mid(m_currentTag.size() + 1);
        const qsizetype sp = tail.indexOf(QLatin1Char(' '));
        const QString status = (sp > 0 ? tail.left(sp) : tail).toUpper();
        const QString rest = sp > 0 ? tail.mid(sp + 1) : QString();
        handleTaggedResponse(status, rest);
        return;
    }

    // Untagged server lines.
    if (m_state == State::WaitCapability) {
        if (line.contains(QLatin1String("STARTTLS"), Qt::CaseInsensitive))
            m_serverHasStartTls = true;
    } else if (m_state == State::WaitExamine || m_state == State::WaitStatus) {
        static const QRegularExpression uvRe(QStringLiteral("UIDVALIDITY\\s+(\\d+)"),
                                             QRegularExpression::CaseInsensitiveOption);
        const auto m = uvRe.match(line);
        if (m.hasMatch())
            m_uidValidity = m.captured(1);
    } else if (m_state == State::WaitSearch) {
        if (line.startsWith(QLatin1String("* SEARCH"), Qt::CaseInsensitive)) {
            const QString tail = line.mid(8).trimmed();
            const QStringList parts = tail.split(QLatin1Char(' '), Qt::SkipEmptyParts);
            for (const QString &uid : parts) {
                if (!uid.isEmpty() && std::all_of(uid.cbegin(), uid.cend(), [](QChar c) { return c.isDigit(); }))
                    m_foundUids.append(uid);
            }
        }
    } else if (m_state == State::WaitFetch) {
        m_fetchMeta += line + QLatin1Char(' ');
    }
}

void ImapReadOnlySession::handleTaggedResponse(const QString &status, const QString &rest)
{
    if (status != QLatin1String("OK")) {
        if (m_state == State::WaitLogout) {
            finish(true, {});
            return;
        }
        finish(false, rest.isEmpty() ? QStringLiteral("IMAP command rejected (%1)").arg(status) : rest);
        return;
    }

    switch (m_state) {
    case State::WaitCapability:
        if (!m_serverHasStartTls) {
            finish(false, QStringLiteral("IMAP server does not support STARTTLS"));
            return;
        }
        sendCommand("STARTTLS", State::WaitStartTls);
        break;
    case State::WaitStartTls:
        m_state = State::WaitEncrypted;
        m_timer.start(m_timeoutMs);
        m_socket.startClientEncryption();
        break;
    case State::WaitLogin:
        // Strictly read-only EXAMINE (never SELECT) so the server never mutates \Seen!
        sendCommand("EXAMINE INBOX", State::WaitExamine);
        break;
    case State::WaitExamine:
        if (m_uidValidity.isEmpty())
            sendCommand("STATUS INBOX (UIDVALIDITY)", State::WaitStatus);
        else
            sendCommand("UID SEARCH ALL", State::WaitSearch);
        break;
    case State::WaitStatus:
        sendCommand("UID SEARCH ALL", State::WaitSearch);
        break;
    case State::WaitSearch:
        if (m_selectUids)
            m_fetchQueue = m_selectUids(m_uidValidity, m_foundUids);
        fetchNextUid();
        break;
    case State::WaitFetch: {
        bool seen = false;
        bool flagged = false;
        parseFetchFlags(m_fetchMeta, seen, flagged);
        if (m_onMessage && !m_fetchBody.isEmpty())
            m_onMessage(m_currentUid, m_fetchBody, seen, flagged);
        m_fetchMeta.clear();
        m_fetchBody.clear();
        fetchNextUid();
        break;
    }
    case State::WaitLogout:
        finish(true, {});
        break;
    default:
        break;
    }
}

void ImapReadOnlySession::fetchNextUid()
{
    if (m_fetchQueue.isEmpty()) {
        sendCommand("LOGOUT", State::WaitLogout);
        return;
    }
    m_currentUid = m_fetchQueue.takeFirst();
    m_fetchMeta.clear();
    m_fetchBody.clear();
    // Double protection: EXAMINE is read-only AND BODY.PEEK[] explicitly avoids setting \Seen!
    const QByteArray cmd = "UID FETCH " + m_currentUid.toLatin1() + " (FLAGS BODY.PEEK[])";
    sendCommand(cmd, State::WaitFetch);
}

void ImapReadOnlySession::finish(bool ok, const QString &error)
{
    if (m_state == State::Done)
        return;
    m_state = State::Done;
    m_timer.stop();
    const QString cleanErr = ok ? QString() : sanitizeError(error);
    wipeSecrets();
    m_socket.disconnectFromHost();
    auto cb = std::move(m_onFinished);
    m_onFinished = nullptr;
    if (cb)
        cb(ok, cleanErr);
    deleteLater();
}

} // namespace ambrosia::mail
