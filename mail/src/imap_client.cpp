#include "imap_client.h"

#include <QCoreApplication>
#include <QRegularExpression>
#include <QSslConfiguration>
#include <QUrl>

#include <algorithm>
#include <cstring>
#include <strings.h>

#if defined(__APPLE__) && !defined(explicit_bzero)
static inline void explicit_bzero(void *ptr, size_t len)
{
    volatile unsigned char *p = static_cast<volatile unsigned char *>(ptr);
    while (p && len--)
        *p++ = 0;
}
#endif

namespace ambrosia::mail {

namespace {
constexpr qint64 kMaxLineBytes = 4 * 1024 * 1024;
constexpr qint64 kMaxLiteralBytes = 32 * 1024 * 1024;
constexpr qint64 kMaxReadChunk = 256 * 1024;
} // namespace

QList<QSslCertificate> ImapReadOnlySession::s_testCaCerts;
qint64 ImapReadOnlySession::s_testMaxMessageBytes = 0;

void ImapReadOnlySession::setTestCaCertificates(const QList<QSslCertificate> &certs)
{
    s_testCaCerts = certs;
}

void ImapReadOnlySession::setTestMaxMessageBytes(qint64 maxBytes)
{
    s_testMaxMessageBytes = maxBytes;
}

ImapTarget parseImapTarget(const QString &rawHost)
{
    ImapTarget out;
    QString s = rawHost.trimmed();
    if (s.contains(QLatin1Char('\r')) || s.contains(QLatin1Char('\n'))) {
        out.error = QCoreApplication::translate("Ambrosia", "Invalid IMAP host.");
        return out;
    }
    while (s.endsWith(QLatin1Char('/')))
        s.chop(1);
    if (s.isEmpty()) {
        out.error = QCoreApplication::translate("Ambrosia", "IMAP host is required.");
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
            out.error = QCoreApplication::translate("Ambrosia", "Unsupported IMAP URL scheme");
            return out;
        }
    } else {
        out.implicitTls = true;
        urlStr = QStringLiteral("imaps://") + s;
    }

    const QUrl u(urlStr);
    if (!u.isValid() || u.host().trimmed().isEmpty()) {
        out.error = QCoreApplication::translate("Ambrosia", "Invalid IMAP host.");
        return out;
    }
    const int port = u.port(out.implicitTls ? 993 : 143);
    if (port < 1 || port > 65535) {
        out.error = QCoreApplication::translate("Ambrosia", "Invalid IMAP port.");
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
    return lines.isEmpty() ? QCoreApplication::translate("Ambrosia", "Connection failed") : lines.first().trimmed().left(200);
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
                                int timeoutMs,
                                SkippedFn onSkipped,
                                RefusedFn onRefused)
{
    m_target = target;
    m_emailUtf8 = email.trimmed().toUtf8();
    m_passUtf8 = password.toUtf8();
    m_selectUids = std::move(selectUids);
    m_onMessage = std::move(onMessage);
    m_onSkipped = std::move(onSkipped);
    m_onRefused = std::move(onRefused);
    m_onFinished = std::move(onFinished);
    m_timeoutMs = std::max(1000, timeoutMs);
    m_maxMessageBytes = s_testMaxMessageBytes > 0 ? s_testMaxMessageBytes : kMaxLiteralBytes;

    if (!m_target.ok) {
        finish(false, m_target.error.isEmpty() ? QCoreApplication::translate("Ambrosia", "Invalid IMAP target") : m_target.error);
        return;
    }
    if (m_emailUtf8.contains('\r') || m_emailUtf8.contains('\n') || m_passUtf8.contains('\r') || m_passUtf8.contains('\n')) {
        finish(false, QCoreApplication::translate("Ambrosia", "Invalid IMAP credentials"));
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
    finish(false, QCoreApplication::translate("Ambrosia", "TLS error: %1").arg(msgs.join(QStringLiteral("; "))));
}

void ImapReadOnlySession::onDisconnected()
{
    if (m_state == State::Done)
        return;
    if (m_state == State::WaitLogout) {
        finish(true, {});
        return;
    }
    finish(false, QCoreApplication::translate("Ambrosia", "IMAP server closed connection unexpectedly"));
}

void ImapReadOnlySession::onTimeout()
{
    if (m_state == State::Done)
        return;
    finish(false, QCoreApplication::translate("Ambrosia", "Timed out contacting server"));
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
        finish(false, QCoreApplication::translate("Ambrosia", "Refusing cleartext IMAP login without TLS"));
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
            finish(false, QCoreApplication::translate("Ambrosia", "IMAP response exceeded line buffer limit"));
            return;
        }
        processBuffer();
    }
}

void ImapReadOnlySession::processBuffer()
{
    while (m_state != State::Done && m_state != State::WaitEncrypted && !m_buf.isEmpty()) {
        if (m_literalRemaining >= 0) {
            const bool wantBody = (m_state == State::WaitFetch || m_state == State::WaitSkipHeaders)
                && m_expectingBodyLiteral && !m_discardingOversizedLiteral;
            if (m_literalRemaining == 0) {
                if (wantBody)
                    m_fetchBody = m_currentLiteral;
                m_currentLiteral.clear();
                m_literalRemaining = -1;
                m_expectingBodyLiteral = false;
                continue;
            }
            const qint64 take = std::min<qint64>(m_literalRemaining, m_buf.size());
            if (wantBody)
                m_currentLiteral.append(m_buf.constData(), int(take));
            m_buf.remove(0, int(take));
            m_literalRemaining -= take;
            if (m_literalRemaining == 0) {
                if (wantBody)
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
                    const qint64 hardDrainLimit = std::max<qint64>(m_maxMessageBytes * 8, 128 * 1024 * 1024);
                    if (litLen > hardDrainLimit) {
                        finish(false, QCoreApplication::translate("Ambrosia", "IMAP literal exceeded safe drain limit"));
                        return;
                    }
                    if (m_state == State::WaitFetch) {
                        const QString lineStr = QString::fromLatin1(line);
                        m_fetchMeta += lineStr + QLatin1Char(' ');
                        m_expectingBodyLiteral = lineStr.contains(QLatin1String("BODY[]"), Qt::CaseInsensitive)
                            || lineStr.contains(QLatin1String("BODY.PEEK[]"), Qt::CaseInsensitive);
                    } else if (m_state == State::WaitSkipHeaders) {
                        const QString lineStr = QString::fromLatin1(line);
                        m_expectingBodyLiteral = lineStr.contains(QLatin1String("BODY["), Qt::CaseInsensitive)
                            || lineStr.contains(QLatin1String("HEADER"), Qt::CaseInsensitive);
                    }
                    m_currentLiteral.clear();
                    const qint64 litCap = (m_state == State::WaitSkipHeaders) ? qint64(64 * 1024) : m_maxMessageBytes;
                    if (litLen > litCap) {
                        // Drain oversized literal without buffering or aborting the session so remaining mail still syncs.
                        m_discardingOversizedLiteral = true;
                        if (m_state != State::WaitSkipHeaders)
                            m_oversizedLiteralSize = litLen;
                        m_fetchBody.clear();
                    } else if (m_expectingBodyLiteral && litLen > 0) {
                        m_currentLiteral.reserve(int(litLen));
                    }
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
    } else if (m_state == State::WaitSizes) {
        static const QRegularExpression uidRe(QStringLiteral("\\bUID\\s+(\\d+)"),
                                              QRegularExpression::CaseInsensitiveOption);
        static const QRegularExpression sizeRe(QStringLiteral("\\bRFC822\\.SIZE\\s+(\\d+)"),
                                               QRegularExpression::CaseInsensitiveOption);
        const auto um = uidRe.match(line);
        const auto sm = sizeRe.match(line);
        if (um.hasMatch() && sm.hasMatch()) {
            bool okSz = false;
            const qint64 sz = sm.captured(1).toLongLong(&okSz);
            if (okSz && sz >= 0)
                m_uidSizes.insert(um.captured(1), sz);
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
        if (m_state == State::WaitSizes) {
            // If a server rejects RFC822.SIZE, fall back to fetching bodies directly (oversized literals are still drained safely).
            m_sizeQueue.clear();
            fetchNextUid();
            return;
        }
        if (m_state == State::WaitSkipHeaders) {
            // Header peek for an oversized message failed — still record the skipped UID with its size and carry on.
            const qint64 droppedSize = m_oversizedLiteralSize;
            m_discardingOversizedLiteral = false;
            m_oversizedLiteralSize = 0;
            m_fetchMeta.clear();
            m_fetchBody.clear();
            if (m_onSkipped)
                m_onSkipped(m_currentUid, droppedSize, {});
            fetchNextUid();
            return;
        }
        if (m_state == State::WaitFetch && status == QLatin1String("NO")) {
            // A single refused/unfetchable message (NO) must not block newer mail in the same mailbox.
            // Skip this UID, notify the store so it can retry a bounded number of times, and carry on.
            m_discardingOversizedLiteral = false;
            m_oversizedLiteralSize = 0;
            m_fetchMeta.clear();
            m_fetchBody.clear();
            if (m_onRefused)
                m_onRefused(m_currentUid, rest.isEmpty() ? QCoreApplication::translate("Ambrosia", "Message fetch refused by server") : sanitizeError(rest));
            fetchNextUid();
            return;
        }
        finish(false, rest.isEmpty() ? QCoreApplication::translate("Ambrosia", "IMAP command rejected (%1)").arg(status) : rest);
        return;
    }

    switch (m_state) {
    case State::WaitCapability:
        if (!m_serverHasStartTls) {
            finish(false, QCoreApplication::translate("Ambrosia", "IMAP server does not support STARTTLS"));
            return;
        }
        sendCommand("STARTTLS", State::WaitStartTls);
        break;
    case State::WaitStartTls:
        // CVE-2011-0411: reject any pipelined plaintext trailing bytes left after STARTTLS OK before encryption begins.
        if (!m_buf.isEmpty() || m_socket.bytesAvailable() > 0) {
            finish(false, QCoreApplication::translate("Ambrosia", "Protocol error: unexpected plaintext data after STARTTLS"));
            return;
        }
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
        m_sizeQueue = m_fetchQueue;
        m_uidSizes.clear();
        if (m_sizeQueue.isEmpty())
            fetchNextUid();
        else
            fetchNextSizeChunk();
        break;
    case State::WaitSizes:
        if (m_sizeQueue.isEmpty())
            fetchNextUid();
        else
            fetchNextSizeChunk();
        break;
    case State::WaitFetch: {
        if (m_discardingOversizedLiteral) {
            const qint64 droppedSize = m_oversizedLiteralSize;
            m_discardingOversizedLiteral = false;
            m_fetchMeta.clear();
            m_fetchBody.clear();
            fetchSkipHeaders(droppedSize);
            break;
        }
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
    case State::WaitSkipHeaders: {
        const qint64 droppedSize = m_oversizedLiteralSize;
        const QByteArray hdrs = m_fetchBody;
        m_discardingOversizedLiteral = false;
        m_oversizedLiteralSize = 0;
        m_fetchMeta.clear();
        m_fetchBody.clear();
        if (m_onSkipped)
            m_onSkipped(m_currentUid, droppedSize, hdrs);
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

void ImapReadOnlySession::fetchNextSizeChunk()
{
    if (m_sizeQueue.isEmpty()) {
        fetchNextUid();
        return;
    }
    constexpr int kSizeChunk = 200;
    const QStringList chunk = m_sizeQueue.mid(0, kSizeChunk);
    m_sizeQueue.remove(0, chunk.size());
    const QByteArray cmd = "UID FETCH " + chunk.join(QLatin1Char(',')).toLatin1() + " (UID RFC822.SIZE)";
    sendCommand(cmd, State::WaitSizes);
}

void ImapReadOnlySession::fetchSkipHeaders(qint64 bytes)
{
    m_fetchMeta.clear();
    m_fetchBody.clear();
    m_discardingOversizedLiteral = false;
    m_oversizedLiteralSize = bytes;
    // Fetch only From/Subject/Date headers via BODY.PEEK so \Seen is untouched and memory stays tiny.
    const QByteArray cmd = "UID FETCH " + m_currentUid.toLatin1() + " (BODY.PEEK[HEADER.FIELDS (FROM SUBJECT DATE)])";
    sendCommand(cmd, State::WaitSkipHeaders);
}

void ImapReadOnlySession::fetchNextUid()
{
    while (!m_fetchQueue.isEmpty()) {
        m_currentUid = m_fetchQueue.takeFirst();
        const qint64 knownSize = m_uidSizes.value(m_currentUid, -1);
        if (knownSize > m_maxMessageBytes) {
            fetchSkipHeaders(knownSize);
            return;
        }
        m_fetchMeta.clear();
        m_fetchBody.clear();
        m_discardingOversizedLiteral = false;
        m_oversizedLiteralSize = 0;
        // Double protection: EXAMINE is read-only AND BODY.PEEK[] explicitly avoids setting \Seen!
        const QByteArray cmd = "UID FETCH " + m_currentUid.toLatin1() + " (FLAGS BODY.PEEK[])";
        sendCommand(cmd, State::WaitFetch);
        return;
    }
    sendCommand("LOGOUT", State::WaitLogout);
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
