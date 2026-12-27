#pragma once

#include <QByteArray>
#include <QHash>
#include <QList>
#include <QObject>
#include <QSslCertificate>
#include <QSslSocket>
#include <QString>
#include <QStringList>
#include <QTimer>

#include <functional>

namespace ambrosia::mail {

struct ImapTarget {
    bool ok = false;
    QString host;
    quint16 port = 993;
    bool implicitTls = true;
    QString error;
};

// Parse an IMAP host/URL string ("imap.example.com", "imaps://host:993", "imap://host:143").
// Rejects unknown schemes, CR/LF, missing host, or invalid ports.
ImapTarget parseImapTarget(const QString &rawHost);

// Read-only asynchronous IMAP4rev1 session over a single TLS socket (Qt6::Network).
// Uses EXAMINE INBOX + UID FETCH <uid> (FLAGS BODY.PEEK[]) so unread messages on
// the server are NEVER marked \Seen, and fetches sequentially on one connection.
class ImapReadOnlySession : public QObject {
    Q_OBJECT

public:
    using SelectUidsFn = std::function<QStringList(const QString &uidValidity, const QStringList &allUids)>;
    using MessageFn = std::function<void(const QString &uid, const QByteArray &rawMessage, bool seen, bool flagged)>;
    using SkippedFn = std::function<void(const QString &uid, qint64 bytes, const QByteArray &headerBytes)>;
    using RefusedFn = std::function<void(const QString &uid, const QString &reason)>;
    using FinishFn = std::function<void(bool ok, const QString &error)>;

    explicit ImapReadOnlySession(QObject *parent = nullptr);
    ~ImapReadOnlySession() override;

    // Test-only hooks for compiled unit tests against local fake IMAP servers.
    static void setTestCaCertificates(const QList<QSslCertificate> &certs);
    static void setTestMaxMessageBytes(qint64 maxBytes);

    void start(const ImapTarget &target,
               const QString &email,
               const QString &password,
               SelectUidsFn selectUids,
               MessageFn onMessage,
               FinishFn onFinished,
               int timeoutMs = 20000,
               SkippedFn onSkipped = {},
               RefusedFn onRefused = {});

private:
    enum class State {
        Idle,
        WaitGreeting,
        WaitCapability,
        WaitStartTls,
        WaitEncrypted,
        WaitLogin,
        WaitExamine,
        WaitStatus,
        WaitSearch,
        WaitSizes,
        WaitFetch,
        WaitSkipHeaders,
        WaitLogout,
        Done,
    };

    void onConnected();
    void onEncrypted();
    void onReadyRead();
    void onSocketError(QAbstractSocket::SocketError err);
    void onSslErrors(const QList<QSslError> &errors);
    void onDisconnected();
    void onTimeout();

    void processBuffer();
    void handleLine(const QByteArray &lineBytes);
    void handleTaggedResponse(const QString &status, const QString &rest);
    void sendCommand(const QByteArray &cmd, State nextState);
    void sendLogin();
    void fetchNextSizeChunk();
    void fetchSkipHeaders(qint64 bytes);
    void fetchNextUid();
    void finish(bool ok, const QString &error);
    void wipeSecrets();
    QString sanitizeError(QString raw) const;

    static QByteArray imapQuote(const QByteArray &raw);
    static void parseFetchFlags(const QString &meta, bool &seen, bool &flagged);

    static QList<QSslCertificate> s_testCaCerts;
    static qint64 s_testMaxMessageBytes;

    QSslSocket m_socket;
    QTimer m_timer;
    State m_state = State::Idle;
    ImapTarget m_target;
    QByteArray m_emailUtf8;
    QByteArray m_passUtf8;
    int m_timeoutMs = 20000;
    qint64 m_maxMessageBytes = 32 * 1024 * 1024;
    int m_tagSeq = 0;
    QByteArray m_currentTag;

    QByteArray m_buf;
    qint64 m_literalRemaining = -1;
    QByteArray m_currentLiteral;
    bool m_expectingBodyLiteral = false;
    bool m_discardingOversizedLiteral = false;
    qint64 m_oversizedLiteralSize = 0;
    bool m_serverHasStartTls = false;

    QString m_uidValidity;
    QStringList m_foundUids;
    QStringList m_fetchQueue;
    QStringList m_sizeQueue;
    QHash<QString, qint64> m_uidSizes;
    QString m_currentUid;
    QString m_fetchMeta;
    QByteArray m_fetchBody;

    SelectUidsFn m_selectUids;
    MessageFn m_onMessage;
    SkippedFn m_onSkipped;
    RefusedFn m_onRefused;
    FinishFn m_onFinished;
};

} // namespace ambrosia::mail
