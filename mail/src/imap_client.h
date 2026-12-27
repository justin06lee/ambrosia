#pragma once

#include <QByteArray>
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
    using FinishFn = std::function<void(bool ok, const QString &error)>;

    explicit ImapReadOnlySession(QObject *parent = nullptr);
    ~ImapReadOnlySession() override;

    // Test-only hook: allow a compiled unit test's local self-signed CA certificate
    // when connecting to a fake local TLS IMAP server on 127.0.0.1. Production code
    // never calls this; system trust store is always enforced.
    static void setTestCaCertificates(const QList<QSslCertificate> &certs);

    void start(const ImapTarget &target,
               const QString &email,
               const QString &password,
               SelectUidsFn selectUids,
               MessageFn onMessage,
               FinishFn onFinished,
               int timeoutMs = 20000);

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
        WaitFetch,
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
    void fetchNextUid();
    void finish(bool ok, const QString &error);
    void wipeSecrets();
    QString sanitizeError(QString raw) const;

    static QByteArray imapQuote(const QByteArray &raw);
    static void parseFetchFlags(const QString &meta, bool &seen, bool &flagged);

    static QList<QSslCertificate> s_testCaCerts;

    QSslSocket m_socket;
    QTimer m_timer;
    State m_state = State::Idle;
    ImapTarget m_target;
    QByteArray m_emailUtf8;
    QByteArray m_passUtf8;
    int m_timeoutMs = 20000;
    int m_tagSeq = 0;
    QByteArray m_currentTag;

    QByteArray m_buf;
    qint64 m_literalRemaining = -1;
    QByteArray m_currentLiteral;
    bool m_expectingBodyLiteral = false;
    bool m_serverHasStartTls = false;

    QString m_uidValidity;
    QStringList m_foundUids;
    QStringList m_fetchQueue;
    QString m_currentUid;
    QString m_fetchMeta;
    QByteArray m_fetchBody;

    SelectUidsFn m_selectUids;
    MessageFn m_onMessage;
    FinishFn m_onFinished;
};

} // namespace ambrosia::mail
