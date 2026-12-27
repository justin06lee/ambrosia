#pragma once

#include <QNetworkAccessManager>
#include <QObject>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QTimer>
#include <QVariantList>
#include <QVariantMap>

#include <functional>

// Native BlueBubbles iMessage/SMS bridge + local cache & iCloud Contacts lookup.
class MessagesClient : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(bool connected READ connected NOTIFY connectionChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)
    Q_PROPERTY(QString serverUrl READ serverUrl NOTIFY connectionChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY connectionChanged)
    Q_PROPERTY(QString serverInfo READ serverInfo NOTIFY connectionChanged)
    Q_PROPERTY(QVariantList chats READ chats NOTIFY chatsChanged)
    Q_PROPERTY(QStringList pinnedGuids READ pinnedGuids NOTIFY chatsChanged)
    Q_PROPERTY(QStringList mutedGuids READ mutedGuids NOTIFY chatsChanged)
    Q_PROPERTY(QString activeChatGuid READ activeChatGuid NOTIFY activeChatChanged)
    Q_PROPERTY(QVariantList activeMessages READ activeMessages NOTIFY messagesChanged)

public:
    explicit MessagesClient(QObject *parent = nullptr);
    static MessagesClient *create(QQmlEngine *, QJSEngine *) {
        QJSEngine::setObjectOwnership(s_instance, QJSEngine::CppOwnership);
        return s_instance;
    }

    bool connected() const { return m_connected; }
    bool busy() const { return m_busy; }
    QString serverUrl() const { return m_serverUrl; }
    QString statusText() const { return m_statusText; }
    QString serverInfo() const { return m_serverInfo; }
    QVariantList chats() const { return m_chats; }
    QStringList pinnedGuids() const { return m_pinnedGuids; }
    QStringList mutedGuids() const { return m_mutedGuids; }
    QString activeChatGuid() const { return m_activeChatGuid; }
    QVariantList activeMessages() const { return m_activeMessages; }

    Q_INVOKABLE void connectServer(const QString &url, const QString &password);
    Q_INVOKABLE void disconnectServer();
    Q_INVOKABLE void refreshChats();
    Q_INVOKABLE void selectChat(const QString &guid);
    Q_INVOKABLE void sendText(const QString &text);
    Q_INVOKABLE void sendTextTo(const QString &chatGuid, const QString &text, const QString &scheduleId = QString());
    Q_INVOKABLE void retryMessage(const QString &messageGuid);
    Q_INVOKABLE bool sendAttachment(const QString &filePath);
    Q_INVOKABLE bool sendAttachmentTo(const QString &chatGuid, const QString &filePath);
    Q_INVOKABLE void openAttachment(const QString &guid, const QString &name, const QString &localPath = QString());
    Q_INVOKABLE void saveAttachment(QQuickWindow *parent, const QString &guid, const QString &name, const QString &localPath = QString());
    Q_INVOKABLE void revealAttachment(const QString &guid, const QString &name, const QString &localPath = QString());
    Q_INVOKABLE void sendTapback(const QString &messageGuid, const QString &reaction);
    Q_INVOKABLE void startNewChat(const QString &address, const QString &message);
    Q_INVOKABLE bool isPinned(const QString &guid) const;
    Q_INVOKABLE void togglePin(const QString &guid);
    Q_INVOKABLE bool isMuted(const QString &guid) const;
    Q_INVOKABLE void toggleMute(const QString &guid);
    Q_INVOKABLE QVariantList pinnedChats() const;
    Q_INVOKABLE void toggleUnread(const QString &guid);
    Q_INVOKABLE void deleteChat(const QString &guid);
    Q_INVOKABLE void deleteMessage(const QString &messageGuid);
    Q_INVOKABLE QVariantList filteredChats(const QString &query) const;
    Q_INVOKABLE QVariantMap activeChat() const;
    Q_INVOKABLE QVariantList searchContacts(const QString &query) const;

Q_SIGNALS:
    void connectionChanged();
    void busyChanged();
    void chatsChanged();
    void activeChatChanged();
    void messagesChanged();
    void connectFinished(bool ok, const QString &message);
    void sendFinished(const QString &chatGuid, const QString &tempGuid, const QString &scheduleId, bool ok, bool timedOut, const QString &error);
    void saveError(const QString &message);

private:
    void loadConfig();
    bool saveConfig();
    void publishBadge() const;
    void loadContacts();
    void seedWelcome();
    void fetchMessages(const QString &chatGuid);
    void resolveAttachment(const QString &guid, const QString &name, const QString &localPath,
                           std::function<void(const QString &)> onReady);
    QString resolveName(const QString &address, const QString &fallback) const;
    QString initialsOf(const QString &name) const;
    QString formatTimestamp(qint64 ms) const;
    QUrl apiUrl(const QString &path, const QList<QPair<QString, QString>> &extra = {}) const;

    void markSendFailed(const QString &chatGuid, const QString &tempGuid, const QString &scheduleId,
                        bool timedOut, const QString &errorText);
    void clearPendingMessage(const QString &chatGuid, const QString &tempGuid);
    void clearFailedMessage(const QString &chatGuid, const QString &tempGuid);
    QString sanitizeNetworkError(const QString &raw) const;
    int sendTimeoutMs() const;

    static MessagesClient *s_instance;
    QNetworkAccessManager m_net;
    QTimer m_poll;
    QString m_cfgFile;
    QString m_serverUrl;
    QString m_password;
    quint64 m_connectSeq = 0;
    bool m_connected = false;
    bool m_busy = false;
    bool m_chatsSyncFailed = false;
    bool m_messagesSyncFailed = false;
    bool m_configCorrupt = false;
    QString m_statusText;
    QString m_serverInfo;
    QVariantList m_chats;
    QStringList m_pinnedGuids;
    QStringList m_mutedGuids;
    QString m_activeChatGuid;
    QVariantList m_activeMessages;
    QHash<QString, QVariantList> m_localMessages;
    QHash<QString, QVariantList> m_pendingMessages;
    QHash<QString, QVariantList> m_failedMessages;
    QVariantList m_contacts;
    QHash<QString, QString> m_addrToName;
};
