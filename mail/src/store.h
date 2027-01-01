#pragma once

#include <QFileSystemWatcher>
#include <QHash>
#include <QObject>
#include <QQmlEngine>
#include <QSet>
#include <QVariantList>
#include <QVariantMap>

class MailStore : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QVariantList messages READ messages NOTIFY changed)
    Q_PROPERTY(QVariantList accounts READ accounts NOTIFY accountsChanged)
    Q_PROPERTY(QStringList vips READ vips NOTIFY changed)
    Q_PROPERTY(bool syncing READ syncing NOTIFY syncingChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY syncingChanged)
    Q_PROPERTY(QString olderMailNotice READ olderMailNotice NOTIFY syncingChanged)
    Q_PROPERTY(QString skippedLargeNotice READ skippedLargeNotice NOTIFY syncingChanged)
    Q_PROPERTY(QVariantList skippedLargeMessages READ skippedLargeMessages NOTIFY syncingChanged)
    Q_PROPERTY(QString lastImportError READ lastImportError NOTIFY lastImportErrorChanged)

public:
    explicit MailStore(const QString &dataDir, QObject *parent = nullptr);
    static MailStore *create(QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }

    QVariantList messages() const { return m_messages; }
    QVariantList accounts() const { return m_accounts; }
    QStringList vips() const { return m_vips; }
    bool syncing() const { return m_syncing; }
    QString statusText() const { return m_statusText; }
    QString olderMailNotice() const { return m_olderMailNotice; }
    QString skippedLargeNotice() const { return m_skippedLargeNotice; }
    QVariantList skippedLargeMessages() const { return m_skippedLargeMessages; }
    QString lastImportError() const { return m_lastImportError; }

    Q_INVOKABLE QVariantList filtered(const QString &mailbox, const QString &category, const QString &query, bool unreadOnly) const;
    Q_INVOKABLE int countFor(const QString &mailbox, bool unreadOnly) const;
    Q_INVOKABLE QVariantMap messageById(const QString &id) const;
    Q_INVOKABLE QString displayAccountName(const QString &name) const;

    Q_INVOKABLE void markRead(const QString &id, bool read);
    Q_INVOKABLE void markAllRead(const QString &mailbox);
    Q_INVOKABLE void toggleFlag(const QString &id);
    Q_INVOKABLE bool isVip(const QString &sender) const;
    Q_INVOKABLE void toggleVip(const QString &sender);
    Q_INVOKABLE void moveMessage(const QString &id, const QString &mailbox);
    Q_INVOKABLE void deleteMessage(const QString &id);
    Q_INVOKABLE void emptyTrash();
    Q_INVOKABLE QString saveDraft(const QString &draftId, const QString &to, const QString &cc, const QString &subject, const QString &body, const QString &bcc = QString(), const QStringList &attachments = QStringList(), const QString &accountId = QString());
    Q_INVOKABLE QString sendMessage(const QString &draftId, const QString &to, const QString &cc, const QString &subject, const QString &body, const QString &bcc = QString(), const QStringList &attachments = QStringList(), const QString &accountId = QString());

    Q_INVOKABLE void addAccount(const QString &name, const QString &email, const QString &imapHost, const QString &smtpHost, const QString &password);
    Q_INVOKABLE QVariantMap splitSmtpHostPort(const QString &rawHost, int savedPort, bool savedUseTls) const;
    Q_INVOKABLE QVariantMap updateAccountSmtp(const QString &id, const QString &smtpHost, int smtpPort, bool useTls);
    Q_INVOKABLE void removeAccount(const QString &id);
    Q_INVOKABLE void syncAll();
    Q_INVOKABLE void loadOlderMessages();
    Q_INVOKABLE QVariantList searchContacts(const QString &query) const;
    Q_INVOKABLE bool addContact(const QString &name, const QString &email);
    Q_INVOKABLE QString importEmlFile(const QString &path, const QString &mailbox = QStringLiteral("inbox"));
    Q_INVOKABLE int importMboxFile(const QString &path, const QString &mailbox = QStringLiteral("inbox"));
    Q_INVOKABLE QString exportMailboxMbox(const QString &mailbox) const;
    Q_INVOKABLE void publishDockBadge(const QString &mode = QString()) const;
    Q_INVOKABLE void setTestNowSecs(qint64 secs) { m_testNowSecs = secs; }

    struct RefusedUidState {
        int attempts = 0;
        qint64 nextRetryAt = 0;
        QString reason;
        bool operator==(const RefusedUidState &other) const = default;
    };

Q_SIGNALS:
    void changed();
    void accountsChanged();
    void syncingChanged();
    void saveError(const QString &message);
    void syncError(const QString &message);
    void lastImportErrorChanged();
    void messageMigrated(const QString &oldId, const QString &newId);

private:
    void load();
    bool save();
    void invalidateIndex() const;
    void ensureIndex() const;
    void ensureSearchIndex() const;
    void loadAccounts();
    bool saveAccounts();
    void loadContacts();
    void loadVips();
    bool saveVips();
    void loadSyncState();
    bool saveSyncState();
    void rebuildOlderMailNotice();
    void rebuildSkippedLargeNotice();
    qint64 currentEpochSecs() const;
    void runSync(bool loadOlder);
    bool recordErasedMessage(const QVariantMap &m);
    static QString normalizeVipKey(const QString &sender);
    void seedWelcomeIfEmpty();
    QString classifyCategory(const QString &from, const QString &subject) const;

    static MailStore *s_instance;
    QString m_dir;
    QString m_msgFile;
    QString m_accFile;
    QString m_contactsFile;
    QString m_vipsFile;
    QString m_syncStateFile;
    QFileSystemWatcher m_watcher;
    mutable QByteArray m_lastMsgBytes;
    QVariantList m_messages;
    QVariantList m_accounts;
    QVariantList m_contacts;
    QStringList m_vips;
    QHash<QString, quint64> m_highestUid;
    QHash<QString, quint64> m_lowestUid;
    QHash<QString, QSet<quint64>> m_erasedUids;
    QHash<QString, int> m_omittedOlder;
    QHash<QString, QHash<quint64, RefusedUidState>> m_refusedUids;
    QHash<QString, QVariantList> m_skippedLargeByKey;
    QHash<QString, QString> m_migratedIds;
    qint64 m_testNowSecs = 0;
    bool m_messagesCorrupt = false;
    bool m_accountsCorrupt = false;
    bool m_vipsCorrupt = false;
    bool m_syncStateCorrupt = false;
    bool m_syncing = false;
    QString m_statusText;
    QString m_olderMailNotice;
    QString m_skippedLargeNotice;
    QVariantList m_skippedLargeMessages;
    QString m_lastImportError;

    struct IndexEntry {
        QString id;
        QString mailbox;
        QString category;
        QString account;
        qint64 timestamp = 0;
        bool read = false;
        bool flagged = false;
        bool vip = false;
    };
    struct SearchEntry {
        QString sender;
        QString from;
        QString to;
        QString cc;
        QString subject;
        QString body;
        QStringList attachmentNames;
        bool hasAttachments = false;
    };
    mutable bool m_indexBuilt = false;
    mutable bool m_searchIndexBuilt = false;
    mutable QList<IndexEntry> m_index;
    mutable QList<SearchEntry> m_searchIndex;
    mutable QHash<QString, int> m_idToRow;
    mutable QHash<QString, int> m_countCache;
    mutable QHash<QString, int> m_unreadCountCache;
};
