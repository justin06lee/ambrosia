#include "client.h"
#include "../../kit/clock.h"
#include "../../kit/reveal.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QHttpMultiPart>
#include <QHttpPart>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QLocale>
#include <QMimeDatabase>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QPointer>
#include <QProcess>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <QUrlQuery>
#include <QUuid>
#include <QWindow>

#include <algorithm>

MessagesClient *MessagesClient::s_instance = nullptr;

namespace {
QString normalizeHandle(const QString &raw) {
    const QString s = raw.trimmed().toLower();
    if (s.contains(QLatin1Char('@')))
        return s;
    QString digits;
    for (const QChar ch : s) {
        if (ch.isDigit())
            digits.append(ch);
    }
    return digits.size() > 10 ? digits.right(10) : digits;
}

QString tapbackEmoji(int assocType) {
    switch (assocType) {
    case 2000: return QStringLiteral("❤️");
    case 2001: return QStringLiteral("👍");
    case 2002: return QStringLiteral("👎");
    case 2003: return QStringLiteral("😂");
    case 2004: return QStringLiteral("‼️");
    case 2005: return QStringLiteral("❓");
    default: return {};
    }
}

QString attachmentSummary(const QJsonArray &attachments) {
    if (attachments.isEmpty())
        return {};
    if (attachments.size() > 1)
        return QCoreApplication::translate("Ambrosia", "📎 %1 Attachments").arg(attachments.size());
    const QJsonObject first = attachments.first().toObject();
    const QString mime = first.value(QStringLiteral("mimeType")).toString().toLower();
    const QString name = first.value(QStringLiteral("transferName")).toString().trimmed();
    if (mime.startsWith(QLatin1String("image/")))
        return name.isEmpty() ? QCoreApplication::translate("Ambrosia", "📷 Photo") : QStringLiteral("📷 ") + name;
    if (mime.startsWith(QLatin1String("video/")))
        return name.isEmpty() ? QCoreApplication::translate("Ambrosia", "🎬 Video") : QStringLiteral("🎬 ") + name;
    if (mime.startsWith(QLatin1String("audio/")))
        return name.isEmpty() ? QCoreApplication::translate("Ambrosia", "🎵 Audio") : QStringLiteral("🎵 ") + name;
    return name.isEmpty() ? QCoreApplication::translate("Ambrosia", "📎 Attachment") : QStringLiteral("📎 ") + name;
}

QNetworkRequest makeApiRequest(const QUrl &endpoint, bool json = false, int timeoutMs = 10000) {
    QNetworkRequest req(endpoint);
    req.setTransferTimeout(timeoutMs);
    // BlueBubbles authenticates via the password query param; never follow
    // redirects that could forward credentials to another host or scheme.
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::ManualRedirectPolicy);
    if (json)
        req.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/json"));
    return req;
}
}

MessagesClient::MessagesClient(QObject *parent)
    : QObject(parent)
{
    s_instance = this;
    QString cfgBase = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (cfgBase.isEmpty())
        cfgBase = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgBase.isEmpty())
        cfgBase = QDir::homePath() + QStringLiteral("/.config");
    const QString cfgDir = cfgBase + QStringLiteral("/ambrosia");
    QDir().mkpath(cfgDir);
    m_cfgFile = cfgDir + QStringLiteral("/messages.json");

    loadContacts();
    loadConfig();

    m_poll.setInterval(4000);
    connect(&m_poll, &QTimer::timeout, this, [this] {
        if (m_connected) {
            refreshChats();
            if (!m_activeChatGuid.isEmpty())
                fetchMessages(m_activeChatGuid);
        }
    });

    if (!m_serverUrl.isEmpty() && !m_password.isEmpty()) {
        connectServer(m_serverUrl, m_password);
    } else {
        seedWelcome();
    }

    connect(this, &MessagesClient::chatsChanged, this, &MessagesClient::publishBadge);
    publishBadge();
    QTimer::singleShot(3000, this, [this] { publishBadge(); });
}

void MessagesClient::publishBadge() const
{
    int count = 0;
    for (const QVariant &v : m_chats) {
        const QVariantMap c = v.toMap();
        const QString guid = c.value(QStringLiteral("guid")).toString();
        if (c.value(QStringLiteral("unread"), false).toBool() && !m_mutedGuids.contains(guid))
            ++count;
    }
    QDBusMessage signal = QDBusMessage::createSignal(
        QStringLiteral("/org/ambrosia/messages/badge"),
        QStringLiteral("com.canonical.Unity.LauncherEntry"),
        QStringLiteral("Update"));
    const QVariantMap props{
        {QStringLiteral("count"), qlonglong(count)},
        {QStringLiteral("count-visible"), count > 0},
    };
    signal << QStringLiteral("application://org.ambrosia.messages.desktop") << props;
    QDBusConnection::sessionBus().send(signal);
}

void MessagesClient::loadConfig()
{
    if (!QFileInfo::exists(m_cfgFile)) {
        m_configCorrupt = false;
        return;
    }
    constexpr qint64 kMaxCfg = 4 << 20;
    QFile f(m_cfgFile);
    if (!QFileInfo(m_cfgFile).isFile() || QFileInfo(m_cfgFile).size() > kMaxCfg || !f.open(QIODevice::ReadOnly)) {
        m_configCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxCfg + 1);
    if (raw.size() > kMaxCfg) {
        m_configCorrupt = true;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        m_configCorrupt = true;
        return;
    }
    m_configCorrupt = false;
    const QJsonObject obj = doc.object();
    m_serverUrl = obj.value(QStringLiteral("serverUrl")).toString().trimmed();
    m_password = obj.value(QStringLiteral("password")).toString();
    m_pinnedGuids.clear();
    for (const QJsonValue &v : obj.value(QStringLiteral("pinnedGuids")).toArray()) {
        const QString s = v.toString();
        if (!s.isEmpty() && !m_pinnedGuids.contains(s))
            m_pinnedGuids.append(s);
    }
    m_mutedGuids.clear();
    for (const QJsonValue &v : obj.value(QStringLiteral("mutedGuids")).toArray()) {
        const QString s = v.toString();
        if (!s.isEmpty() && !m_mutedGuids.contains(s))
            m_mutedGuids.append(s);
    }
}

bool MessagesClient::saveConfig()
{
    if (m_configCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save Messages settings: config file is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonObject obj;
    obj[QStringLiteral("serverUrl")] = m_serverUrl;
    obj[QStringLiteral("password")] = m_password;
    QJsonArray pins;
    for (const QString &g : m_pinnedGuids)
        pins.append(g);
    obj[QStringLiteral("pinnedGuids")] = pins;
    QJsonArray muted;
    for (const QString &g : m_mutedGuids)
        muted.append(g);
    obj[QStringLiteral("mutedGuids")] = muted;
    QSaveFile f(m_cfgFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save Messages settings (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray payload = QJsonDocument(obj).toJson(QJsonDocument::Indented);
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save Messages settings (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    return true;
}

void MessagesClient::loadContacts()
{
    QString dataBase = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataBase.isEmpty())
        dataBase = QDir::homePath() + QStringLiteral("/.local/share");
    const QString path = dataBase + QStringLiteral("/ambrosia/contacts/index.json");
    QFile f(path);
    if (!QFileInfo(path).isFile() || !f.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(16 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return;
    m_contacts.clear();
    m_addrToName.clear();
    for (const QJsonValue &v : doc.array()) {
        if (!v.isObject())
            continue;
        const QJsonObject obj = v.toObject();
        const QString name = obj.value(QStringLiteral("name")).toString().trimmed();
        for (const QJsonValue &pv : obj.value(QStringLiteral("phones")).toArray()) {
            const QString phone = pv.toString().trimmed();
            if (!phone.isEmpty()) {
                m_addrToName[normalizeHandle(phone)] = name;
                m_contacts.append(QVariantMap{{QStringLiteral("name"), name}, {QStringLiteral("address"), phone}});
            }
        }
        for (const QJsonValue &ev : obj.value(QStringLiteral("emails")).toArray()) {
            const QString email = ev.toString().trimmed();
            if (!email.isEmpty()) {
                m_addrToName[normalizeHandle(email)] = name;
                m_contacts.append(QVariantMap{{QStringLiteral("name"), name}, {QStringLiteral("address"), email}});
            }
        }
    }
}

QString MessagesClient::resolveName(const QString &address, const QString &fallback) const
{
    if (!fallback.trimmed().isEmpty())
        return fallback.trimmed();
    const QString norm = normalizeHandle(address);
    if (!norm.isEmpty() && m_addrToName.contains(norm))
        return m_addrToName.value(norm);
    return address.isEmpty() ? QCoreApplication::translate("Ambrosia", "Conversation") : address;
}

QString MessagesClient::initialsOf(const QString &name) const
{
    const QStringList parts = name.trimmed().split(QLatin1Char(' '), Qt::SkipEmptyParts);
    if (parts.size() >= 2)
        return (parts.first().left(1) + parts.last().left(1)).toUpper();
    return name.trimmed().left(2).toUpper();
}

QString MessagesClient::formatTimestamp(qint64 ms) const
{
    if (ms <= 0)
        return {};
    const QDateTime dt = QDateTime::fromMSecsSinceEpoch(ms);
    const QDate today = QDate::currentDate();
    if (dt.date() == today)
        return kitFormatTimeShort(dt.time());
    if (dt.date().daysTo(today) == 1)
        return QCoreApplication::translate("Ambrosia", "Yesterday");
    if (dt.date().daysTo(today) < 7)
        return QLocale().toString(dt.date(), QStringLiteral("dddd"));
    return kitFormatShortDate(dt.date());
}

void MessagesClient::seedWelcome()
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    const QString guid = QStringLiteral("iMessage;-;welcome@ambrosia");
    m_chats = {
        QVariantMap{
            {QStringLiteral("guid"), guid},
            {QStringLiteral("name"), QStringLiteral("Ambrosia iMessage")},
            {QStringLiteral("initials"), QStringLiteral("AM")},
            {QStringLiteral("address"), QStringLiteral("relay.local")},
            {QStringLiteral("service"), QStringLiteral("iMessage")},
            {QStringLiteral("preview"), QCoreApplication::translate("Ambrosia", "Connect a BlueBubbles server to send & receive blue-bubble iMessages.")},
            {QStringLiteral("timeLabel"), QCoreApplication::translate("Ambrosia", "Now")},
            {QStringLiteral("unread"), true},
            {QStringLiteral("tint"), QStringLiteral("#007AFF")},
        },
    };
    m_localMessages[guid] = {
        QVariantMap{
            {QStringLiteral("guid"), QStringLiteral("w-1")},
            {QStringLiteral("text"), QCoreApplication::translate("Ambrosia", "Welcome to Ambrosia Messages! 👋")},
            {QStringLiteral("isFromMe"), false},
            {QStringLiteral("service"), QStringLiteral("iMessage")},
            {QStringLiteral("timeLabel"), formatTimestamp(now - 120000)},
            {QStringLiteral("timestamp"), now - 120000},
            {QStringLiteral("delivered"), false},
            {QStringLiteral("reactions"), QStringList{}},
        },
        QVariantMap{
            {QStringLiteral("guid"), QStringLiteral("w-2")},
            {QStringLiteral("text"), QCoreApplication::translate("Ambrosia", "Run BlueBubbles Server on a relay host, then click the connection status in the sidebar to enter its address & password.")},
            {QStringLiteral("isFromMe"), false},
            {QStringLiteral("service"), QStringLiteral("iMessage")},
            {QStringLiteral("timeLabel"), formatTimestamp(now - 60000)},
            {QStringLiteral("timestamp"), now - 60000},
            {QStringLiteral("delivered"), false},
            {QStringLiteral("reactions"), QStringList{}},
        },
        QVariantMap{
            {QStringLiteral("guid"), QStringLiteral("w-3")},
            {QStringLiteral("text"), QCoreApplication::translate("Ambrosia", "Looks clean! Blue bubbles, tapbacks, and iCloud Contacts autocomplete are ready to go.")},
            {QStringLiteral("isFromMe"), true},
            {QStringLiteral("service"), QStringLiteral("iMessage")},
            {QStringLiteral("timeLabel"), formatTimestamp(now)},
            {QStringLiteral("timestamp"), now},
            {QStringLiteral("delivered"), true},
            {QStringLiteral("reactions"), QStringList{QStringLiteral("❤️")}},
        },
    };
    m_activeChatGuid = guid;
    m_activeMessages = m_localMessages[guid];
    m_statusText = QCoreApplication::translate("Ambrosia", "Not connected to relay");
    Q_EMIT chatsChanged();
    Q_EMIT activeChatChanged();
    Q_EMIT messagesChanged();
    Q_EMIT connectionChanged();
}

QUrl MessagesClient::apiUrl(const QString &path, const QList<QPair<QString, QString>> &extra) const
{
    QString base = m_serverUrl.trimmed();
    while (base.endsWith(QLatin1Char('/')))
        base.chop(1);
    if (base.contains(QStringLiteral("://"))) {
        if (!base.startsWith(QLatin1String("http://"), Qt::CaseInsensitive)
            && !base.startsWith(QLatin1String("https://"), Qt::CaseInsensitive))
            return {};
    } else if (!base.isEmpty()) {
        base.prepend(QStringLiteral("http://"));
    }
    QUrl url(base + path);
    if (!url.isValid() || url.host().isEmpty())
        return {};
    QUrlQuery q;
    q.addQueryItem(QStringLiteral("password"), m_password);
    for (const auto &kv : extra)
        q.addQueryItem(kv.first, kv.second);
    url.setQuery(q);
    return url;
}

void MessagesClient::connectServer(const QString &url, const QString &password)
{
    const quint64 seq = ++m_connectSeq;
    const QString prevUrl = m_serverUrl;
    const QString prevPass = m_password;
    const QString prevInfo = m_serverInfo;
    const bool prevConnected = m_connected;
    m_serverUrl = url.trimmed();
    m_password = password;
    if (m_serverUrl.isEmpty())
        return;

    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/server/info"));
    if (!endpoint.isValid()) {
        m_connected = false;
        m_busy = false;
        m_statusText = QCoreApplication::translate("Ambrosia", "Invalid server URL (use http:// or https://).");
        Q_EMIT busyChanged();
        Q_EMIT connectionChanged();
        Q_EMIT connectFinished(false, m_statusText);
        return;
    }

    m_busy = true;
    m_statusText = QCoreApplication::translate("Ambrosia", "Connecting to relay…");
    Q_EMIT busyChanged();
    Q_EMIT connectionChanged();

    QNetworkReply *reply = m_net.get(makeApiRequest(endpoint, false, 8000));
    connect(reply, &QNetworkReply::finished, this, [this, reply, seq, prevUrl, prevPass, prevInfo, prevConnected] {
        reply->deleteLater();
        if (seq != m_connectSeq)
            return;
        m_busy = false;
        Q_EMIT busyChanged();

        if (reply->error() != QNetworkReply::NoError) {
            m_connected = false;
            QString err = reply->errorString();
            err.replace(QRegularExpression(QStringLiteral("password=[^&\\s\"']+")), QStringLiteral("password=***"));
            if (!m_password.isEmpty())
                err.replace(m_password, QStringLiteral("***"));
            m_statusText = QCoreApplication::translate("Ambrosia", "Connection failed: %1").arg(err);
            Q_EMIT connectionChanged();
            Q_EMIT connectFinished(false, m_statusText);
            return;
        }
        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->read(1 << 20), &parseErr);
        if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
            m_statusText = QCoreApplication::translate("Ambrosia", "Connection failed: invalid server response");
            Q_EMIT connectionChanged();
            Q_EMIT connectFinished(false, m_statusText);
            return;
        }
        const QJsonObject root = doc.object();
        const QJsonObject data = root.value(QStringLiteral("data")).toObject();
        const QString osVer = data.value(QStringLiteral("os_version")).toString();
        const QString srvVer = data.value(QStringLiteral("server_version")).toString();
        m_serverInfo = osVer.isEmpty() ? QCoreApplication::translate("Ambrosia", "BlueBubbles Connected")
                                       : QStringLiteral("macOS %1 · BlueBubbles %2").arg(osVer, srvVer);
        if (!saveConfig()) {
            m_serverUrl = prevUrl;
            m_password = prevPass;
            m_serverInfo = prevInfo;
            m_connected = prevConnected;
            m_statusText = QCoreApplication::translate("Ambrosia", "Couldn’t save server settings. Check disk space and permissions.");
            Q_EMIT connectionChanged();
            Q_EMIT connectFinished(false, m_statusText);
            return;
        }
        m_connected = true;
        m_chatsSyncFailed = false;
        m_messagesSyncFailed = false;
        m_statusText = m_serverInfo;
        Q_EMIT connectionChanged();
        Q_EMIT connectFinished(true, m_serverInfo);
        refreshChats();
        m_poll.start();
    });
}

void MessagesClient::disconnectServer()
{
    const QString prevUrl = m_serverUrl;
    const QString prevPass = m_password;
    const QString prevInfo = m_serverInfo;
    const bool prevConnected = m_connected;
    m_serverUrl.clear();
    m_password.clear();
    m_serverInfo.clear();
    if (!saveConfig()) {
        m_serverUrl = prevUrl;
        m_password = prevPass;
        m_serverInfo = prevInfo;
        m_connected = prevConnected;
        m_statusText = QCoreApplication::translate("Ambrosia", "Couldn’t disconnect: saved credentials remain on disk (check permissions).");
        Q_EMIT connectionChanged();
        Q_EMIT saveError(m_statusText);
        return;
    }
    ++m_connectSeq;
    m_poll.stop();
    m_connected = false;
    m_chatsSyncFailed = false;
    m_messagesSyncFailed = false;
    if (m_busy) {
        m_busy = false;
        Q_EMIT busyChanged();
    }
    seedWelcome();
}

void MessagesClient::refreshChats()
{
    if (!m_connected)
        return;
    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/chat/query"));
    if (!endpoint.isValid())
        return;
    const QNetworkRequest req = makeApiRequest(endpoint, true, 10000);
    QJsonObject body;
    body[QStringLiteral("limit")] = 50;
    body[QStringLiteral("offset")] = 0;
    body[QStringLiteral("sort")] = QStringLiteral("lastmessage");
    body[QStringLiteral("with")] = QJsonArray{QStringLiteral("lastMessage"), QStringLiteral("participants")};

    QNetworkReply *reply = m_net.post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (!m_connected)
            return;
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (reply->error() != QNetworkReply::NoError || httpStatus >= 400) {
            const QString err = sanitizeNetworkError(reply->errorString());
            const QString msg = QCoreApplication::translate("Ambrosia", "Couldn’t refresh conversations: %1")
                .arg(err.isEmpty() ? QStringLiteral("HTTP %1").arg(httpStatus) : err);
            m_statusText = msg;
            Q_EMIT connectionChanged();
            if (!m_chatsSyncFailed) {
                m_chatsSyncFailed = true;
                Q_EMIT saveError(msg);
            }
            return;
        }
        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->read(8 << 20), &parseErr);
        if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
            const QString msg = QCoreApplication::translate("Ambrosia", "Couldn’t refresh conversations: invalid server response.");
            m_statusText = msg;
            Q_EMIT connectionChanged();
            if (!m_chatsSyncFailed) {
                m_chatsSyncFailed = true;
                Q_EMIT saveError(msg);
            }
            return;
        }
        if (m_chatsSyncFailed) {
            m_chatsSyncFailed = false;
            if (!m_messagesSyncFailed) {
                m_statusText = m_serverInfo;
                Q_EMIT connectionChanged();
            }
        }
        const QJsonArray arr = doc.object().value(QStringLiteral("data")).toArray();
        static const QStringList palette = {
            QStringLiteral("#5aa9ff"), QStringLiteral("#34c759"), QStringLiteral("#af52de"),
            QStringLiteral("#ff9500"), QStringLiteral("#ff2d55"), QStringLiteral("#5856d6"),
        };
        QVariantList list;
        int idx = 0;
        for (const QJsonValue &v : arr) {
            const QJsonObject c = v.toObject();
            const QString guid = c.value(QStringLiteral("guid")).toString();
            const QString display = c.value(QStringLiteral("displayName")).toString();
            const QJsonArray parts = c.value(QStringLiteral("participants")).toArray();
            QString addr;
            if (!parts.isEmpty())
                addr = parts.first().toObject().value(QStringLiteral("address")).toString();
            QString name = display.trimmed();
            if (name.isEmpty() && parts.size() > 1) {
                QStringList members;
                for (const QJsonValue &pv : parts) {
                    const QString pAddr = pv.toObject().value(QStringLiteral("address")).toString();
                    const QString resolved = resolveName(pAddr, {});
                    const QString shortName = resolved.contains(QLatin1Char(' ')) ? resolved.section(QLatin1Char(' '), 0, 0) : resolved;
                    if (!shortName.isEmpty() && !members.contains(shortName))
                        members.append(shortName);
                }
                if (members.size() == 2)
                    name = members.at(0) + QStringLiteral(" & ") + members.at(1);
                else if (members.size() == 3)
                    name = members.at(0) + QStringLiteral(", ") + members.at(1) + QStringLiteral(" & ") + members.at(2);
                else if (members.size() > 3)
                    name = QCoreApplication::translate("Ambrosia", "%1, %2 & %3 others")
                        .arg(members.at(0), members.at(1))
                        .arg(members.size() - 2);
            }
            if (name.isEmpty())
                name = resolveName(addr, display);
            const QJsonObject last = c.value(QStringLiteral("lastMessage")).toObject();
            QString text = last.value(QStringLiteral("text")).toString();
            text.remove(QChar(0xFFFC));
            text = text.simplified();
            const qint64 ts = last.value(QStringLiteral("dateCreated")).toVariant().toLongLong();
            const bool isImessage = guid.startsWith(QLatin1String("iMessage"), Qt::CaseInsensitive);
            const QString attPreview = attachmentSummary(last.value(QStringLiteral("attachments")).toArray());
            list.append(QVariantMap{
                {QStringLiteral("guid"), guid},
                {QStringLiteral("name"), name},
                {QStringLiteral("initials"), initialsOf(name)},
                {QStringLiteral("address"), addr},
                {QStringLiteral("service"), isImessage ? QStringLiteral("iMessage") : QStringLiteral("SMS")},
                {QStringLiteral("preview"), text.isEmpty() ? (attPreview.isEmpty() ? QCoreApplication::translate("Ambrosia", "Attachment") : attPreview) : text},
                {QStringLiteral("timeLabel"), formatTimestamp(ts)},
                {QStringLiteral("unread"), c.value(QStringLiteral("hasUnread")).toBool(false)},
                {QStringLiteral("tint"), palette.at(idx % palette.size())},
            });
            ++idx;
        }
        m_chats = list;
        Q_EMIT chatsChanged();
        bool activeExists = false;
        for (const QVariant &cv : std::as_const(m_chats)) {
            if (cv.toMap().value(QStringLiteral("guid")).toString() == m_activeChatGuid) {
                activeExists = true;
                break;
            }
        }
        if ((m_activeChatGuid.isEmpty() || !activeExists) && !m_chats.isEmpty()) {
            selectChat(m_chats.first().toMap().value(QStringLiteral("guid")).toString());
        }
    });
}

void MessagesClient::selectChat(const QString &guid)
{
    if (guid.isEmpty())
        return;
    m_activeChatGuid = guid;
    Q_EMIT activeChatChanged();
    if (m_connected) {
        fetchMessages(guid);
    } else {
        m_activeMessages = m_localMessages.value(guid);
        Q_EMIT messagesChanged();
    }
}

void MessagesClient::fetchMessages(const QString &chatGuid)
{
    if (!m_connected || chatGuid.isEmpty())
        return;
    const QString encoded = QString::fromLatin1(QUrl::toPercentEncoding(chatGuid));
    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/chat/%1/message").arg(encoded),
                                 {{QStringLiteral("limit"), QStringLiteral("60")},
                                  {QStringLiteral("sort"), QStringLiteral("DESC")},
                                  {QStringLiteral("with"), QStringLiteral("attachment")}});
    if (!endpoint.isValid())
        return;
    QNetworkReply *reply = m_net.get(makeApiRequest(endpoint, false, 10000));
    connect(reply, &QNetworkReply::finished, this, [this, reply, chatGuid] {
        reply->deleteLater();
        if (!m_connected || chatGuid != m_activeChatGuid)
            return;
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (reply->error() != QNetworkReply::NoError || httpStatus >= 400) {
            const QString err = sanitizeNetworkError(reply->errorString());
            const QString msg = QCoreApplication::translate("Ambrosia", "Couldn’t load messages: %1")
                .arg(err.isEmpty() ? QStringLiteral("HTTP %1").arg(httpStatus) : err);
            m_statusText = msg;
            Q_EMIT connectionChanged();
            if (!m_messagesSyncFailed) {
                m_messagesSyncFailed = true;
                Q_EMIT saveError(msg);
            }
            return;
        }
        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->read(16 << 20), &parseErr);
        if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
            const QString msg = QCoreApplication::translate("Ambrosia", "Couldn’t load messages: invalid server response.");
            m_statusText = msg;
            Q_EMIT connectionChanged();
            if (!m_messagesSyncFailed) {
                m_messagesSyncFailed = true;
                Q_EMIT saveError(msg);
            }
            return;
        }
        if (m_messagesSyncFailed) {
            m_messagesSyncFailed = false;
            if (!m_chatsSyncFailed) {
                m_statusText = m_serverInfo;
                Q_EMIT connectionChanged();
            }
        }
        const QJsonArray arr = doc.object().value(QStringLiteral("data")).toArray();

        // Fold tapback additions (2000–2005) and removals (3000–3005) in chronological
        // order (arr is DESC) so un-reacted tapbacks are removed cleanly.
        QHash<QString, QStringList> reactionsByGuid;
        QList<QJsonObject> normal;
        for (int i = int(arr.size()) - 1; i >= 0; --i) {
            const QJsonObject m = arr.at(i).toObject();
            const int assocType = m.value(QStringLiteral("associatedMessageType")).toInt(0);
            const QString assocGuid = m.value(QStringLiteral("associatedMessageGuid")).toString();
            if (assocType >= 2000 && assocType <= 2005 && !assocGuid.isEmpty()) {
                const QString target = assocGuid.section(QLatin1Char('/'), -1);
                const QString em = tapbackEmoji(assocType);
                if (!em.isEmpty())
                    reactionsByGuid[target].append(em);
                continue;
            }
            if (assocType >= 3000 && assocType <= 3005 && !assocGuid.isEmpty()) {
                const QString target = assocGuid.section(QLatin1Char('/'), -1);
                const QString em = tapbackEmoji(assocType - 1000);
                if (!em.isEmpty())
                    reactionsByGuid[target].removeOne(em);
                continue;
            }
            if (assocType >= 3000)
                continue;
            normal.append(m);
        }

        const bool isImessage = chatGuid.startsWith(QLatin1String("iMessage"), Qt::CaseInsensitive);
        QVariantList out;
        for (const QJsonObject &m : normal) {
            const QString guid = m.value(QStringLiteral("guid")).toString();
            const QJsonArray rawAtts = m.value(QStringLiteral("attachments")).toArray();
            QVariantList attList;
            for (const QJsonValue &av : rawAtts) {
                if (attList.size() >= 16)
                    break;
                const QJsonObject ao = av.toObject();
                const QString aguid = ao.value(QStringLiteral("guid")).toString().trimmed();
                QString aname = ao.value(QStringLiteral("transferName")).toString().trimmed();
                if (aname.isEmpty())
                    aname = QFileInfo(ao.value(QStringLiteral("originalROWID")).toString()).fileName();
                aname.replace(QLatin1Char('\\'), QLatin1Char('/'));
                aname = QFileInfo(aname).fileName();
                aname.remove(QChar(0)).remove(QLatin1Char('\r')).remove(QLatin1Char('\n'));
                if (aname.isEmpty() || aname == QLatin1String(".") || aname == QLatin1String(".."))
                    aname = QStringLiteral("Attachment");
                const QString amime = ao.value(QStringLiteral("mimeType")).toString().trimmed();
                const qint64 asize = ao.value(QStringLiteral("totalBytes")).toVariant().toLongLong();
                if (!aguid.isEmpty()) {
                    attList.append(QVariantMap{
                        {QStringLiteral("guid"), aguid},
                        {QStringLiteral("name"), aname.left(160)},
                        {QStringLiteral("mimeType"), amime},
                        {QStringLiteral("size"), qMax<qint64>(0, asize)},
                        {QStringLiteral("path"), QString()},
                    });
                }
            }
            QString text = m.value(QStringLiteral("text")).toString();
            text.remove(QChar(0xFFFC));
            text = text.trimmed();
            if (text.isEmpty())
                text = attachmentSummary(rawAtts);
            if (text.isEmpty())
                continue;
            const bool fromMe = m.value(QStringLiteral("isFromMe")).toBool(false);
            const qint64 ts = m.value(QStringLiteral("dateCreated")).toVariant().toLongLong();
            const bool delivered = m.value(QStringLiteral("dateDelivered")).toVariant().toLongLong() > 0;
            QVariantMap entry{
                {QStringLiteral("guid"), guid},
                {QStringLiteral("text"), text},
                {QStringLiteral("isFromMe"), fromMe},
                {QStringLiteral("service"), isImessage ? QStringLiteral("iMessage") : QStringLiteral("SMS")},
                {QStringLiteral("timeLabel"), formatTimestamp(ts)},
                {QStringLiteral("timestamp"), ts},
                {QStringLiteral("delivered"), delivered},
                {QStringLiteral("reactions"), reactionsByGuid.value(guid)},
            };
            if (!attList.isEmpty())
                entry.insert(QStringLiteral("attachments"), attList);
            out.append(entry);
        }
        const QVariantList failed = m_failedMessages.value(chatGuid);
        for (const QVariant &fv : failed)
            out.append(fv);
        const QVariantList pending = m_pendingMessages.value(chatGuid);
        for (const QVariant &pv : pending)
            out.append(pv);
        std::stable_sort(out.begin(), out.end(), [](const QVariant &a, const QVariant &b) {
            return a.toMap().value(QStringLiteral("timestamp")).toLongLong()
                 < b.toMap().value(QStringLiteral("timestamp")).toLongLong();
        });
        m_activeMessages = out;
        Q_EMIT messagesChanged();
    });
}

QString MessagesClient::sanitizeNetworkError(const QString &raw) const
{
    QString err = raw.trimmed();
    err.replace(QRegularExpression(QStringLiteral("password=[^&\\s\"']+")), QStringLiteral("password=***"));
    if (!m_password.isEmpty())
        err.replace(m_password, QStringLiteral("***"));
    return err.isEmpty() ? QCoreApplication::translate("Ambrosia", "Server refused the message.") : err;
}

int MessagesClient::sendTimeoutMs() const
{
    const QByteArray env = qgetenv("AMBROSIA_MESSAGES_SEND_TIMEOUT_MS");
    if (!env.isEmpty()) {
        bool ok = false;
        const int v = env.toInt(&ok);
        if (ok && v >= 50 && v <= 60000)
            return v;
    }
    return 10000;
}

void MessagesClient::clearPendingMessage(const QString &chatGuid, const QString &tempGuid)
{
    if (m_pendingMessages.contains(chatGuid)) {
        QVariantList &pl = m_pendingMessages[chatGuid];
        for (int i = pl.size() - 1; i >= 0; --i) {
            if (pl[i].toMap().value(QStringLiteral("guid")).toString() == tempGuid)
                pl.removeAt(i);
        }
        if (pl.isEmpty())
            m_pendingMessages.remove(chatGuid);
    }
}

void MessagesClient::clearFailedMessage(const QString &chatGuid, const QString &tempGuid)
{
    if (m_failedMessages.contains(chatGuid)) {
        QVariantList &fl = m_failedMessages[chatGuid];
        for (int i = fl.size() - 1; i >= 0; --i) {
            if (fl[i].toMap().value(QStringLiteral("guid")).toString() == tempGuid)
                fl.removeAt(i);
        }
        if (fl.isEmpty())
            m_failedMessages.remove(chatGuid);
    }
}

void MessagesClient::markSendFailed(const QString &chatGuid, const QString &tempGuid, const QString &scheduleId,
                                    bool timedOut, const QString &errorText)
{
    const QString msg = errorText.isEmpty()
        ? (timedOut ? QCoreApplication::translate("Ambrosia", "Request timed out — message may have been sent.") : QCoreApplication::translate("Ambrosia", "Not Delivered"))
        : errorText;
    QVariantMap failedEntry;
    if (m_pendingMessages.contains(chatGuid)) {
        QVariantList &pl = m_pendingMessages[chatGuid];
        for (int i = pl.size() - 1; i >= 0; --i) {
            if (pl[i].toMap().value(QStringLiteral("guid")).toString() == tempGuid) {
                failedEntry = pl[i].toMap();
                pl.removeAt(i);
                break;
            }
        }
        if (pl.isEmpty())
            m_pendingMessages.remove(chatGuid);
    }
    if (failedEntry.isEmpty() && chatGuid == m_activeChatGuid) {
        for (int i = 0; i < m_activeMessages.size(); ++i) {
            const QVariantMap m = m_activeMessages[i].toMap();
            if (m.value(QStringLiteral("guid")).toString() == tempGuid) {
                failedEntry = m;
                break;
            }
        }
    }
    if (!failedEntry.isEmpty()) {
        failedEntry[QStringLiteral("delivered")] = false;
        failedEntry[QStringLiteral("sending")] = false;
        failedEntry[QStringLiteral("failed")] = true;
        failedEntry[QStringLiteral("timedOut")] = timedOut;
        failedEntry[QStringLiteral("errorText")] = msg;
        clearFailedMessage(chatGuid, tempGuid);
        m_failedMessages[chatGuid].append(failedEntry);
        if (chatGuid == m_activeChatGuid) {
            bool updated = false;
            for (int i = 0; i < m_activeMessages.size(); ++i) {
                if (m_activeMessages[i].toMap().value(QStringLiteral("guid")).toString() == tempGuid) {
                    m_activeMessages[i] = failedEntry;
                    updated = true;
                    break;
                }
            }
            if (!updated)
                m_activeMessages.append(failedEntry);
            Q_EMIT messagesChanged();
        }
    }
    Q_EMIT sendFinished(chatGuid, tempGuid, scheduleId, false, timedOut, msg);
}

void MessagesClient::sendText(const QString &text)
{
    sendTextTo(m_activeChatGuid, text, QString());
}

void MessagesClient::sendTextTo(const QString &chatGuid, const QString &text, const QString &scheduleId)
{
    const QString trimmed = text.trimmed();
    if (trimmed.isEmpty() || chatGuid.isEmpty())
        return;

    const QString tempGuid = QStringLiteral("temp-") + QUuid::createUuid().toString(QUuid::WithoutBraces);
    QString service = QStringLiteral("iMessage");
    for (const QVariant &v : std::as_const(m_chats)) {
        const QVariantMap c = v.toMap();
        if (c.value(QStringLiteral("guid")).toString() == chatGuid) {
            service = c.value(QStringLiteral("service"), QStringLiteral("iMessage")).toString();
            break;
        }
    }
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    const bool isActive = (chatGuid == m_activeChatGuid);
    if (!m_connected) {
        // Offline local preview mode (never used for scheduled sends; UI blocks scheduled sends when offline).
        const QVariantMap localEntry{
            {QStringLiteral("guid"), tempGuid},
            {QStringLiteral("text"), trimmed},
            {QStringLiteral("isFromMe"), true},
            {QStringLiteral("service"), service},
            {QStringLiteral("timeLabel"), formatTimestamp(nowMs)},
            {QStringLiteral("timestamp"), nowMs},
            {QStringLiteral("delivered"), false},
            {QStringLiteral("sending"), false},
            {QStringLiteral("failed"), false},
            {QStringLiteral("timedOut"), false},
            {QStringLiteral("errorText"), QString()},
            {QStringLiteral("reactions"), QStringList{}},
        };
        if (isActive) {
            m_activeMessages.append(localEntry);
            m_localMessages[chatGuid] = m_activeMessages;
        } else {
            QVariantList list = m_localMessages.value(chatGuid);
            list.append(localEntry);
            m_localMessages[chatGuid] = list;
        }
        for (int i = 0; i < m_chats.size(); ++i) {
            QVariantMap c = m_chats[i].toMap();
            if (c.value(QStringLiteral("guid")).toString() == chatGuid) {
                c[QStringLiteral("preview")] = trimmed;
                c[QStringLiteral("timeLabel")] = QCoreApplication::translate("Ambrosia", "Now");
                m_chats[i] = c;
            }
        }
        Q_EMIT chatsChanged();
        if (isActive)
            Q_EMIT messagesChanged();
        return;
    }

    const QVariantMap optimistic{
        {QStringLiteral("guid"), tempGuid},
        {QStringLiteral("text"), trimmed},
        {QStringLiteral("isFromMe"), true},
        {QStringLiteral("service"), service},
        {QStringLiteral("timeLabel"), formatTimestamp(nowMs)},
        {QStringLiteral("timestamp"), nowMs},
        {QStringLiteral("delivered"), false},
        {QStringLiteral("sending"), true},
        {QStringLiteral("failed"), false},
        {QStringLiteral("timedOut"), false},
        {QStringLiteral("errorText"), QString()},
        {QStringLiteral("scheduleId"), scheduleId},
        {QStringLiteral("reactions"), QStringList{}},
    };
    m_pendingMessages[chatGuid].append(optimistic);
    if (isActive) {
        m_activeMessages.append(optimistic);
        Q_EMIT messagesChanged();
    }

    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/message/text"));
    if (!endpoint.isValid()) {
        markSendFailed(chatGuid, tempGuid, scheduleId, false, QCoreApplication::translate("Ambrosia", "Invalid server URL."));
        return;
    }
    const QNetworkRequest req = makeApiRequest(endpoint, true, sendTimeoutMs());
    QJsonObject body;
    body[QStringLiteral("chatGuid")] = chatGuid;
    body[QStringLiteral("tempGuid")] = tempGuid;
    body[QStringLiteral("message")] = trimmed;
    body[QStringLiteral("method")] = QStringLiteral("apple-script");

    QNetworkReply *reply = m_net.post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [this, reply, chatGuid, tempGuid, scheduleId] {
        reply->deleteLater();
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const QNetworkReply::NetworkError netErr = reply->error();
        if (netErr != QNetworkReply::NoError || httpStatus >= 400) {
            const bool timedOut = (netErr == QNetworkReply::TimeoutError || netErr == QNetworkReply::OperationCanceledError);
            const QString err = timedOut
                ? QCoreApplication::translate("Ambrosia", "Request timed out — message may have been sent.")
                : sanitizeNetworkError(reply->errorString());
            markSendFailed(chatGuid, tempGuid, scheduleId, timedOut, err);
            return;
        }
        clearPendingMessage(chatGuid, tempGuid);
        clearFailedMessage(chatGuid, tempGuid);
        if (chatGuid == m_activeChatGuid) {
            for (int i = 0; i < m_activeMessages.size(); ++i) {
                QVariantMap m = m_activeMessages[i].toMap();
                if (m.value(QStringLiteral("guid")).toString() == tempGuid) {
                    m[QStringLiteral("delivered")] = true;
                    m[QStringLiteral("sending")] = false;
                    m[QStringLiteral("failed")] = false;
                    m[QStringLiteral("timedOut")] = false;
                    m[QStringLiteral("errorText")] = QString();
                    m_activeMessages[i] = m;
                    break;
                }
            }
            Q_EMIT messagesChanged();
        }
        Q_EMIT sendFinished(chatGuid, tempGuid, scheduleId, true, false, QString());
        if (!m_connected)
            return;
        refreshChats();
        if (!m_activeChatGuid.isEmpty())
            fetchMessages(m_activeChatGuid);
    });
}

void MessagesClient::retryMessage(const QString &messageGuid)
{
    if (messageGuid.isEmpty())
        return;
    QString targetChat = m_activeChatGuid;
    QVariantMap found;
    for (auto it = m_failedMessages.begin(); it != m_failedMessages.end(); ++it) {
        const QVariantList &list = it.value();
        for (int i = 0; i < list.size(); ++i) {
            const QVariantMap m = list[i].toMap();
            if (m.value(QStringLiteral("guid")).toString() == messageGuid) {
                targetChat = it.key();
                found = m;
                break;
            }
        }
        if (!found.isEmpty())
            break;
    }
    if (found.isEmpty()) {
        for (int i = 0; i < m_activeMessages.size(); ++i) {
            const QVariantMap m = m_activeMessages[i].toMap();
            if (m.value(QStringLiteral("guid")).toString() == messageGuid) {
                found = m;
                break;
            }
        }
    }
    const QString targetText = found.value(QStringLiteral("text")).toString();
    const QString targetSchedId = found.value(QStringLiteral("scheduleId")).toString();
    const QVariantList atts = found.value(QStringLiteral("attachments")).toList();
    QString attachmentPath;
    if (!atts.isEmpty())
        attachmentPath = atts.first().toMap().value(QStringLiteral("path")).toString();

    if ((targetText.isEmpty() && attachmentPath.isEmpty()) || targetChat.isEmpty())
        return;
    if (!m_connected) {
        Q_EMIT sendFinished(targetChat, messageGuid, targetSchedId, false, false,
                            QCoreApplication::translate("Ambrosia", "Connect to BlueBubbles before retrying."));
        return;
    }

    // Retrying an attachment MUST re-send the file, never send its "📎 name" summary as text!
    if (!atts.isEmpty()) {
        const QFileInfo fi(attachmentPath);
        if (attachmentPath.isEmpty() || !fi.isFile() || !fi.isReadable()) {
            const QString goneMsg = QCoreApplication::translate("Ambrosia", "Couldn’t retry attachment: original file is no longer available.");
            markSendFailed(targetChat, messageGuid, targetSchedId, false, goneMsg);
            Q_EMIT saveError(goneMsg);
            return;
        }
        clearFailedMessage(targetChat, messageGuid);
        if (targetChat == m_activeChatGuid) {
            for (int i = m_activeMessages.size() - 1; i >= 0; --i) {
                if (m_activeMessages[i].toMap().value(QStringLiteral("guid")).toString() == messageGuid)
                    m_activeMessages.removeAt(i);
            }
            Q_EMIT messagesChanged();
        }
        sendAttachmentTo(targetChat, attachmentPath);
        return;
    }

    clearFailedMessage(targetChat, messageGuid);
    if (targetChat == m_activeChatGuid) {
        for (int i = m_activeMessages.size() - 1; i >= 0; --i) {
            if (m_activeMessages[i].toMap().value(QStringLiteral("guid")).toString() == messageGuid)
                m_activeMessages.removeAt(i);
        }
        Q_EMIT messagesChanged();
    }
    sendTextTo(targetChat, targetText, targetSchedId);
}

bool MessagesClient::sendAttachment(const QString &filePath)
{
    return sendAttachmentTo(m_activeChatGuid, filePath);
}

bool MessagesClient::sendAttachmentTo(const QString &chatGuid, const QString &filePath)
{
    if (chatGuid.isEmpty() || filePath.trimmed().isEmpty())
        return false;
    const QUrl u(filePath.trimmed());
    const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? filePath.trimmed() : QString());
    if (local.isEmpty())
        return false;
    const QFileInfo fi(local);
    if (!fi.isFile() || fi.size() <= 0 || fi.size() > 50 * 1024 * 1024)
        return false;

    const QString absPath = fi.absoluteFilePath();
    QString fname = fi.fileName();
    fname.remove(QLatin1Char('\r')).remove(QLatin1Char('\n')).remove(QLatin1Char('"')).remove(QLatin1Char('\\')).remove(QChar(0));
    if (fname.isEmpty())
        fname = QStringLiteral("attachment");
    const QString mime = QMimeDatabase().mimeTypeForFile(absPath, QMimeDatabase::MatchExtension).name();
    const bool isImg = mime.startsWith(QLatin1String("image/"));
    const QString summary = (isImg ? QStringLiteral("🖼️ ") : QStringLiteral("📎 ")) + fname;
    const QString tempGuid = QStringLiteral("temp-") + QUuid::createUuid().toString(QUuid::WithoutBraces);

    QString service = QStringLiteral("iMessage");
    for (const QVariant &v : std::as_const(m_chats)) {
        const QVariantMap c = v.toMap();
        if (c.value(QStringLiteral("guid")).toString() == chatGuid) {
            service = c.value(QStringLiteral("service"), QStringLiteral("iMessage")).toString();
            break;
        }
    }
    const QVariantList attList{QVariantMap{
        {QStringLiteral("name"), fname},
        {QStringLiteral("path"), absPath},
        {QStringLiteral("mimeType"), mime},
        {QStringLiteral("size"), fi.size()},
    }};
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    const QVariantMap optimistic{
        {QStringLiteral("guid"), tempGuid},
        {QStringLiteral("text"), summary},
        {QStringLiteral("isFromMe"), true},
        {QStringLiteral("service"), service},
        {QStringLiteral("timeLabel"), formatTimestamp(nowMs)},
        {QStringLiteral("timestamp"), nowMs},
        {QStringLiteral("delivered"), false},
        {QStringLiteral("sending"), m_connected},
        {QStringLiteral("failed"), false},
        {QStringLiteral("timedOut"), false},
        {QStringLiteral("errorText"), QString()},
        {QStringLiteral("reactions"), QStringList{}},
        {QStringLiteral("attachments"), attList},
    };
    const bool isActive = (chatGuid == m_activeChatGuid);
    if (isActive)
        m_activeMessages.append(optimistic);

    if (!m_connected) {
        if (isActive) {
            m_localMessages[chatGuid] = m_activeMessages;
        } else {
            QVariantList list = m_localMessages.value(chatGuid);
            list.append(optimistic);
            m_localMessages[chatGuid] = list;
        }
        for (int i = 0; i < m_chats.size(); ++i) {
            QVariantMap c = m_chats[i].toMap();
            if (c.value(QStringLiteral("guid")).toString() == chatGuid) {
                c[QStringLiteral("preview")] = summary;
                c[QStringLiteral("timeLabel")] = QCoreApplication::translate("Ambrosia", "Now");
                m_chats[i] = c;
            }
        }
        Q_EMIT chatsChanged();
        if (isActive)
            Q_EMIT messagesChanged();
        return true;
    }
    m_pendingMessages[chatGuid].append(optimistic);
    if (isActive)
        Q_EMIT messagesChanged();

    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/message/attachment"));
    if (!endpoint.isValid()) {
        markSendFailed(chatGuid, tempGuid, QString(), false, QCoreApplication::translate("Ambrosia", "Invalid server URL."));
        return false;
    }
    auto *multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);
    auto addField = [multiPart](const QByteArray &fieldName, const QString &val) {
        QHttpPart part;
        part.setHeader(QNetworkRequest::ContentDispositionHeader, QByteArrayLiteral("form-data; name=\"") + fieldName + '"');
        part.setBody(val.toUtf8());
        multiPart->append(part);
    };
    addField("chatGuid", chatGuid);
    addField("tempGuid", tempGuid);
    addField("name", fname);
    addField("method", QStringLiteral("apple-script"));

    auto *file = new QFile(absPath, multiPart);
    if (!file->open(QIODevice::ReadOnly)) {
        const QString openErr = QCoreApplication::translate("Ambrosia", "Couldn’t open attachment: %1").arg(file->errorString());
        delete multiPart;
        clearPendingMessage(chatGuid, tempGuid);
        if (isActive) {
            for (int i = m_activeMessages.size() - 1; i >= 0; --i) {
                if (m_activeMessages[i].toMap().value(QStringLiteral("guid")).toString() == tempGuid)
                    m_activeMessages.removeAt(i);
            }
            Q_EMIT messagesChanged();
        }
        Q_EMIT saveError(openErr);
        return false;
    }
    QString safeDispName = fname;
    safeDispName.remove(QLatin1Char('\r'));
    safeDispName.remove(QLatin1Char('\n'));
    safeDispName.replace(QLatin1Char('"'), QLatin1Char('\''));
    QHttpPart filePart;
    filePart.setHeader(QNetworkRequest::ContentTypeHeader, mime.isEmpty() ? QStringLiteral("application/octet-stream") : mime);
    filePart.setHeader(QNetworkRequest::ContentDispositionHeader,
                       QStringLiteral("form-data; name=\"attachment\"; filename=\"%1\"").arg(safeDispName));
    filePart.setBodyDevice(file);
    multiPart->append(filePart);

    const QNetworkRequest req = makeApiRequest(endpoint, false, 30000);
    QNetworkReply *reply = m_net.post(req, multiPart);
    multiPart->setParent(reply);
    connect(reply, &QNetworkReply::finished, this, [this, reply, chatGuid, tempGuid] {
        reply->deleteLater();
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const QNetworkReply::NetworkError netErr = reply->error();
        if (netErr != QNetworkReply::NoError || httpStatus >= 400) {
            const bool timedOut = (netErr == QNetworkReply::TimeoutError || netErr == QNetworkReply::OperationCanceledError);
            const QString err = timedOut
                ? QCoreApplication::translate("Ambrosia", "Attachment upload timed out — it may have been sent.")
                : sanitizeNetworkError(reply->errorString());
            markSendFailed(chatGuid, tempGuid, QString(), timedOut, err);
            return;
        }
        clearPendingMessage(chatGuid, tempGuid);
        clearFailedMessage(chatGuid, tempGuid);
        if (chatGuid == m_activeChatGuid) {
            for (int i = 0; i < m_activeMessages.size(); ++i) {
                QVariantMap m = m_activeMessages[i].toMap();
                if (m.value(QStringLiteral("guid")).toString() == tempGuid) {
                    m[QStringLiteral("delivered")] = true;
                    m[QStringLiteral("sending")] = false;
                    m[QStringLiteral("failed")] = false;
                    m[QStringLiteral("timedOut")] = false;
                    m[QStringLiteral("errorText")] = QString();
                    m_activeMessages[i] = m;
                    break;
                }
            }
            Q_EMIT messagesChanged();
        }
        Q_EMIT sendFinished(chatGuid, tempGuid, QString(), true, false, QString());
        if (!m_connected)
            return;
        refreshChats();
        if (!m_activeChatGuid.isEmpty())
            fetchMessages(m_activeChatGuid);
    });
    return true;
}

void MessagesClient::resolveAttachment(const QString &guid, const QString &name, const QString &localPath,
                                       std::function<void(const QString &)> onReady)
{
    if (!onReady)
        return;
    const QString trimmedLocal = localPath.trimmed();
    if (!trimmedLocal.isEmpty()) {
        const QUrl u(trimmedLocal);
        const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? trimmedLocal : QString());
        const QFileInfo fi(local);
        if (!local.isEmpty() && fi.isFile()) {
            onReady(fi.absoluteFilePath());
            return;
        }
    }
    if (!m_connected || guid.trimmed().isEmpty())
        return;

    QString safeGuid;
    for (const QChar ch : guid) {
        if (ch.isLetterOrNumber() || ch == QLatin1Char('-') || ch == QLatin1Char('_'))
            safeGuid.append(ch);
    }
    if (safeGuid.isEmpty())
        return;
    safeGuid = safeGuid.left(96);

    QString safeName = name.trimmed();
    safeName.replace(QLatin1Char('\\'), QLatin1Char('/'));
    safeName = QFileInfo(safeName).fileName();
    safeName.remove(QChar(0)).remove(QLatin1Char('\r')).remove(QLatin1Char('\n'));
    while (safeName.startsWith(QLatin1Char('.')))
        safeName.remove(0, 1);
    if (safeName.isEmpty() || safeName == QLatin1String(".") || safeName == QLatin1String(".."))
        safeName = QStringLiteral("attachment");
    safeName = safeName.left(160);

    QString cacheBase = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation);
    if (cacheBase.isEmpty())
        cacheBase = QDir::homePath() + QStringLiteral("/.cache");
    const QString attDir = cacheBase + QStringLiteral("/ambrosia/messages/attachments/") + safeGuid;
    const QString destPath = attDir + QLatin1Char('/') + safeName;
    if (QFileInfo(destPath).isFile()) {
        onReady(destPath);
        return;
    }

    const QString encoded = QString::fromLatin1(QUrl::toPercentEncoding(guid.trimmed()));
    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/attachment/%1/download").arg(encoded));
    if (!endpoint.isValid())
        return;
    QNetworkReply *reply = m_net.get(makeApiRequest(endpoint, false, 30000));
    connect(reply, &QNetworkReply::finished, this, [this, reply, attDir, destPath, cb = std::move(onReady)] {
        reply->deleteLater();
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (reply->error() != QNetworkReply::NoError || httpStatus >= 400) {
            const QString err = sanitizeNetworkError(reply->errorString());
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t download attachment: %1")
                             .arg(err.isEmpty() ? QStringLiteral("HTTP %1").arg(httpStatus) : err));
            return;
        }
        constexpr qint64 kMaxAtt = 50 * 1024 * 1024;
        const QByteArray data = reply->read(kMaxAtt + 1);
        if (data.isEmpty()) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t download attachment: empty response from server."));
            return;
        }
        if (data.size() > kMaxAtt) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Attachment is larger than the 50 MB limit."));
            return;
        }
        if (!QDir().mkpath(attDir)) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t create attachment cache folder. Check disk space and permissions."));
            return;
        }
        QSaveFile sf(destPath);
        if (!sf.open(QIODevice::WriteOnly)) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t cache attachment (%1).").arg(sf.errorString()));
            return;
        }
        sf.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        if (sf.write(data) != data.size() || !sf.commit()) {
            sf.cancelWriting();
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t cache attachment (%1).").arg(sf.errorString()));
            return;
        }
        cb(destPath);
    });
}

void MessagesClient::openAttachment(const QString &guid, const QString &name, const QString &localPath)
{
    resolveAttachment(guid, name, localPath, [](const QString &path) {
        QDesktopServices::openUrl(QUrl::fromLocalFile(path));
    });
}

void MessagesClient::revealAttachment(const QString &guid, const QString &name, const QString &localPath)
{
    resolveAttachment(guid, name, localPath, [](const QString &path) {
        const QFileInfo fi(path);
        if (fi.isFile())
            kitRevealInFiles(fi.absoluteFilePath(), false);
    });
}

void MessagesClient::saveAttachment(QQuickWindow *parent, const QString &guid, const QString &name, const QString &localPath)
{
    QPointer<QQuickWindow> safeParent(parent);
    resolveAttachment(guid, name, localPath, [this, safeParent, name](const QString &srcPath) {
        const QFileInfo fi(srcPath);
        if (!fi.isFile() || fi.size() > 50 * 1024 * 1024)
            return;
        QString base = name.trimmed().isEmpty() ? fi.fileName() : name.trimmed();
        base.replace(QLatin1Char('\\'), QLatin1Char('/'));
        base = QFileInfo(base).fileName();
        base.remove(QChar(0)).remove(QLatin1Char('\r')).remove(QLatin1Char('\n'));
        while (base.startsWith(QLatin1Char('.')))
            base.remove(0, 1);
        if (base.isEmpty() || base == QLatin1String(".") || base == QLatin1String(".."))
            base = QStringLiteral("attachment");

        auto *dialog = new QFileDialog();
        dialog->setAttribute(Qt::WA_DeleteOnClose);
        dialog->setWindowTitle(QCoreApplication::translate("Ambrosia", "Save Attachment"));
        dialog->setAcceptMode(QFileDialog::AcceptSave);
        const QString dl = QStandardPaths::writableLocation(QStandardPaths::DownloadLocation);
        const QString dir = dl.isEmpty() ? QDir::homePath() : dl;
        dialog->selectFile(dir + QLatin1Char('/') + base.left(160));
        dialog->winId();
        if (safeParent && dialog->windowHandle())
            dialog->windowHandle()->setTransientParent(safeParent);
        connect(dialog, &QFileDialog::fileSelected, this, [this, absSrc = fi.absoluteFilePath()](const QString &destPath) {
            if (destPath.isEmpty())
                return;
            const QFileInfo si(absSrc);
            if (!si.isFile() || si.size() > 50 * 1024 * 1024) {
                Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save attachment: source file is unavailable."));
                return;
            }
            QFile in(absSrc);
            if (!in.open(QIODevice::ReadOnly)) {
                Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t read attachment (%1).").arg(in.errorString()));
                return;
            }
            const QByteArray data = in.read(50 * 1024 * 1024 + 1);
            if (data.size() > 50 * 1024 * 1024) {
                Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Attachment is larger than the 50 MB limit."));
                return;
            }
            QSaveFile out(destPath);
            if (!out.open(QIODevice::WriteOnly)) {
                Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save attachment (%1).").arg(out.errorString()));
                return;
            }
            if (out.write(data) != data.size() || !out.commit()) {
                out.cancelWriting();
                Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save attachment (%1).").arg(out.errorString()));
                return;
            }
            QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
        });
        dialog->open();
    });
}

void MessagesClient::sendTapback(const QString &messageGuid, const QString &reaction)
{
    if (messageGuid.isEmpty() || reaction.isEmpty())
        return;
    // Optimistically toggle tapback in UI (clicking an existing reaction removes it).
    bool removing = false;
    for (int i = 0; i < m_activeMessages.size(); ++i) {
        QVariantMap m = m_activeMessages[i].toMap();
        if (m.value(QStringLiteral("guid")).toString() == messageGuid) {
            QStringList rx = m.value(QStringLiteral("reactions")).toStringList();
            if (rx.contains(reaction)) {
                rx.removeOne(reaction);
                removing = true;
            } else {
                rx.append(reaction);
            }
            m[QStringLiteral("reactions")] = rx;
            m_activeMessages[i] = m;
            break;
        }
    }
    if (!m_connected)
        m_localMessages[m_activeChatGuid] = m_activeMessages;
    Q_EMIT messagesChanged();

    if (!m_connected)
        return;

    static const QHash<QString, QString> bbName = {
        {QStringLiteral("❤️"), QStringLiteral("love")},
        {QStringLiteral("👍"), QStringLiteral("like")},
        {QStringLiteral("👎"), QStringLiteral("dislike")},
        {QStringLiteral("😂"), QStringLiteral("laugh")},
        {QStringLiteral("‼️"), QStringLiteral("emphasize")},
        {QStringLiteral("❓"), QStringLiteral("question")},
    };
    const QString kind = bbName.value(reaction);
    if (kind.isEmpty())
        return;

    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/message/react"));
    if (!endpoint.isValid())
        return;
    const QNetworkRequest req = makeApiRequest(endpoint, true, 10000);
    const QString chatGuid = m_activeChatGuid;
    QJsonObject body;
    body[QStringLiteral("chatGuid")] = chatGuid;
    body[QStringLiteral("selectedMessageGuid")] = messageGuid;
    body[QStringLiteral("reaction")] = removing ? (QLatin1Char('-') + kind) : kind;
    QNetworkReply *reply = m_net.post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [this, reply, chatGuid, messageGuid, reaction, removing] {
        reply->deleteLater();
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (reply->error() == QNetworkReply::NoError && httpStatus < 400)
            return;
        // Roll back the optimistic reaction toggle if the server rejected or dropped it.
        if (chatGuid == m_activeChatGuid) {
            for (int i = 0; i < m_activeMessages.size(); ++i) {
                QVariantMap m = m_activeMessages[i].toMap();
                if (m.value(QStringLiteral("guid")).toString() == messageGuid) {
                    QStringList rx = m.value(QStringLiteral("reactions")).toStringList();
                    if (removing) {
                        if (!rx.contains(reaction))
                            rx.append(reaction);
                    } else {
                        rx.removeOne(reaction);
                    }
                    m[QStringLiteral("reactions")] = rx;
                    m_activeMessages[i] = m;
                    Q_EMIT messagesChanged();
                    break;
                }
            }
        }
        const QString err = sanitizeNetworkError(reply->errorString());
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t send reaction: %1")
                         .arg(err.isEmpty() ? QStringLiteral("HTTP %1").arg(httpStatus) : err));
    });
}

void MessagesClient::startNewChat(const QString &address, const QString &message)
{
    const QString addr = address.trimmed();
    const QString msg = message.trimmed();
    if (addr.isEmpty() || msg.isEmpty())
        return;
    if (!m_connected) {
        const QString guid = QStringLiteral("iMessage;-;") + addr;
        for (const QVariant &v : std::as_const(m_chats)) {
            if (v.toMap().value(QStringLiteral("guid")).toString() == guid) {
                selectChat(guid);
                sendTextTo(guid, msg);
                return;
            }
        }
        const QString name = resolveName(addr, {});
        m_chats.prepend(QVariantMap{
            {QStringLiteral("guid"), guid},
            {QStringLiteral("name"), name},
            {QStringLiteral("initials"), initialsOf(name)},
            {QStringLiteral("address"), addr},
            {QStringLiteral("service"), QStringLiteral("iMessage")},
            {QStringLiteral("preview"), msg},
            {QStringLiteral("timeLabel"), QCoreApplication::translate("Ambrosia", "Now")},
            {QStringLiteral("unread"), false},
            {QStringLiteral("tint"), QStringLiteral("#34c759")},
        });
        const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
        m_localMessages[guid] = {
            QVariantMap{
                {QStringLiteral("guid"), QUuid::createUuid().toString(QUuid::WithoutBraces)},
                {QStringLiteral("text"), msg},
                {QStringLiteral("isFromMe"), true},
                {QStringLiteral("service"), QStringLiteral("iMessage")},
                {QStringLiteral("timeLabel"), formatTimestamp(nowMs)},
                {QStringLiteral("timestamp"), nowMs},
                {QStringLiteral("delivered"), true},
                {QStringLiteral("reactions"), QStringList{}},
            },
        };
        Q_EMIT chatsChanged();
        selectChat(guid);
        return;
    }

    const QUrl endpoint = apiUrl(QStringLiteral("/api/v1/chat/new"));
    if (!endpoint.isValid())
        return;
    const QNetworkRequest req = makeApiRequest(endpoint, true, 10000);
    QJsonArray addrs;
    for (const QString &part : addr.split(QRegularExpression(QStringLiteral("[,;]+")), Qt::SkipEmptyParts)) {
        const QString p = part.trimmed();
        if (!p.isEmpty())
            addrs.append(p);
    }
    if (addrs.isEmpty())
        addrs.append(addr);
    QJsonObject body;
    body[QStringLiteral("addresses")] = addrs;
    body[QStringLiteral("message")] = msg;
    QNetworkReply *reply = m_net.post(req, QJsonDocument(body).toJson(QJsonDocument::Compact));
    connect(reply, &QNetworkReply::finished, this, [this, reply] {
        reply->deleteLater();
        if (!m_connected)
            return;
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (reply->error() != QNetworkReply::NoError || httpStatus >= 400) {
            const QString err = sanitizeNetworkError(reply->errorString());
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t start conversation: %1")
                             .arg(err.isEmpty() ? QStringLiteral("HTTP %1").arg(httpStatus) : err));
            return;
        }
        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(reply->read(1 << 20), &parseErr);
        const QJsonObject root = (parseErr.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
        const QString newGuid = root.value(QStringLiteral("data")).toObject().value(QStringLiteral("guid")).toString();
        if (!newGuid.isEmpty())
            m_activeChatGuid = newGuid;
        refreshChats();
        if (!m_activeChatGuid.isEmpty())
            fetchMessages(m_activeChatGuid);
    });
}

bool MessagesClient::isPinned(const QString &guid) const
{
    return !guid.isEmpty() && m_pinnedGuids.contains(guid);
}

void MessagesClient::togglePin(const QString &guid)
{
    if (guid.isEmpty())
        return;
    const QStringList prev = m_pinnedGuids;
    if (m_pinnedGuids.contains(guid)) {
        m_pinnedGuids.removeAll(guid);
    } else if (m_pinnedGuids.size() < 9) {
        m_pinnedGuids.append(guid);
    }
    if (!saveConfig()) {
        m_pinnedGuids = prev;
        return;
    }
    Q_EMIT chatsChanged();
}

bool MessagesClient::isMuted(const QString &guid) const
{
    return !guid.isEmpty() && m_mutedGuids.contains(guid);
}

void MessagesClient::toggleMute(const QString &guid)
{
    if (guid.isEmpty())
        return;
    const QStringList prev = m_mutedGuids;
    if (m_mutedGuids.contains(guid))
        m_mutedGuids.removeAll(guid);
    else
        m_mutedGuids.append(guid);
    if (!saveConfig()) {
        m_mutedGuids = prev;
        return;
    }
    Q_EMIT chatsChanged();
}

QVariantList MessagesClient::pinnedChats() const
{
    QVariantList out;
    for (const QString &guid : m_pinnedGuids) {
        for (const QVariant &v : m_chats) {
            if (v.toMap().value(QStringLiteral("guid")).toString() == guid) {
                out.append(v);
                break;
            }
        }
    }
    return out;
}

void MessagesClient::toggleUnread(const QString &guid)
{
    if (guid.isEmpty())
        return;
    for (int i = 0; i < m_chats.size(); ++i) {
        QVariantMap c = m_chats[i].toMap();
        if (c.value(QStringLiteral("guid")).toString() == guid) {
            c[QStringLiteral("unread")] = !c.value(QStringLiteral("unread")).toBool();
            m_chats[i] = c;
            Q_EMIT chatsChanged();
            return;
        }
    }
}

void MessagesClient::deleteChat(const QString &guid)
{
    if (guid.isEmpty())
        return;
    const QStringList prevPinned = m_pinnedGuids;
    const QStringList prevMuted = m_mutedGuids;
    m_pinnedGuids.removeAll(guid);
    m_mutedGuids.removeAll(guid);
    if ((m_pinnedGuids != prevPinned || m_mutedGuids != prevMuted) && !saveConfig()) {
        m_pinnedGuids = prevPinned;
        m_mutedGuids = prevMuted;
        m_statusText = QCoreApplication::translate("Ambrosia", "Couldn’t delete conversation: settings could not be saved (check permissions).");
        Q_EMIT connectionChanged();
        Q_EMIT saveError(m_statusText);
        return;
    }
    for (int i = 0; i < m_chats.size(); ++i) {
        if (m_chats[i].toMap().value(QStringLiteral("guid")).toString() == guid) {
            m_chats.removeAt(i);
            break;
        }
    }
    m_localMessages.remove(guid);
    if (m_activeChatGuid == guid) {
        m_activeChatGuid = m_chats.isEmpty() ? QString() : m_chats.first().toMap().value(QStringLiteral("guid")).toString();
        Q_EMIT activeChatChanged();
        if (!m_activeChatGuid.isEmpty())
            selectChat(m_activeChatGuid);
        else {
            m_activeMessages.clear();
            Q_EMIT messagesChanged();
        }
    }
    Q_EMIT chatsChanged();
}

void MessagesClient::deleteMessage(const QString &messageGuid)
{
    if (messageGuid.isEmpty())
        return;
    bool removed = false;
    for (int i = 0; i < m_activeMessages.size(); ++i) {
        if (m_activeMessages[i].toMap().value(QStringLiteral("guid")).toString() == messageGuid) {
            m_activeMessages.removeAt(i);
            removed = true;
            break;
        }
    }
    if (!m_activeChatGuid.isEmpty() && m_failedMessages.contains(m_activeChatGuid)) {
        clearFailedMessage(m_activeChatGuid, messageGuid);
        removed = true;
    }
    if (!m_activeChatGuid.isEmpty() && m_localMessages.contains(m_activeChatGuid)) {
        QVariantList &local = m_localMessages[m_activeChatGuid];
        for (int i = 0; i < local.size(); ++i) {
            if (local[i].toMap().value(QStringLiteral("guid")).toString() == messageGuid) {
                local.removeAt(i);
                removed = true;
                break;
            }
        }
    }
    if (!removed)
        return;
    const QString lastText = m_activeMessages.isEmpty()
        ? QString()
        : m_activeMessages.last().toMap().value(QStringLiteral("text")).toString();
    for (int i = 0; i < m_chats.size(); ++i) {
        QVariantMap c = m_chats[i].toMap();
        if (c.value(QStringLiteral("guid")).toString() == m_activeChatGuid) {
            c[QStringLiteral("preview")] = lastText;
            m_chats[i] = c;
            Q_EMIT chatsChanged();
            break;
        }
    }
    Q_EMIT messagesChanged();
}

QVariantList MessagesClient::filteredChats(const QString &query) const
{
    const QString trimmed = query.trimmed().toLower();
    if (trimmed.isEmpty()) {
        if (m_pinnedGuids.isEmpty())
            return m_chats;
        QVariantList out;
        for (const QVariant &v : m_chats) {
            if (!m_pinnedGuids.contains(v.toMap().value(QStringLiteral("guid")).toString()))
                out.append(v);
        }
        return out;
    }

    QStringList tokens;
    QString cur;
    bool inQuotes = false;
    for (qsizetype i = 0; i < trimmed.size(); ++i) {
        const QChar ch = trimmed.at(i);
        if (ch == QLatin1Char('"')) {
            inQuotes = !inQuotes;
            continue;
        }
        if (!inQuotes && ch.isSpace()) {
            if (!cur.isEmpty()) {
                tokens.append(cur);
                cur.clear();
            }
            continue;
        }
        cur.append(ch);
    }
    if (!cur.isEmpty())
        tokens.append(cur);

    QVariantList out;
    for (const QVariant &v : m_chats) {
        const QVariantMap c = v.toMap();
        const QString guid = c.value(QStringLiteral("guid")).toString();
        const QString name = c.value(QStringLiteral("name")).toString().toLower();
        const QString preview = c.value(QStringLiteral("preview")).toString().toLower();
        const QString address = c.value(QStringLiteral("address")).toString().toLower();
        const QString service = c.value(QStringLiteral("service")).toString().toLower();
        const bool isUnread = c.value(QStringLiteral("unread"), false).toBool();
        const bool isPinned = m_pinnedGuids.contains(guid);
        const bool isMuted = m_mutedGuids.contains(guid);
        const QVariantList localMsgs = m_localMessages.value(guid);
        const bool isActive = (guid == m_activeChatGuid);

        auto messageListContains = [](const QVariantList &msgs, const QString &needle) -> bool {
            for (const QVariant &mv : msgs) {
                const QVariantMap mm = mv.toMap();
                if (mm.value(QStringLiteral("text")).toString().toLower().contains(needle)
                    || mm.value(QStringLiteral("sender")).toString().toLower().contains(needle))
                    return true;
            }
            return false;
        };

        auto chatHasAttachment = [&]() -> bool {
            if (preview.contains(QStringLiteral("attachment")) || preview.contains(QStringLiteral("📎"))
                || preview.contains(QStringLiteral("photo")) || preview.contains(QStringLiteral("video")))
                return true;
            for (const QVariant &mv : localMsgs) {
                if (!mv.toMap().value(QStringLiteral("attachments")).toList().isEmpty())
                    return true;
            }
            if (isActive) {
                for (const QVariant &mv : m_activeMessages) {
                    if (!mv.toMap().value(QStringLiteral("attachments")).toList().isEmpty())
                        return true;
                }
            }
            return false;
        };

        bool allMatch = true;
        for (QString tok : tokens) {
            bool negate = false;
            if (tok.startsWith(QLatin1Char('-')) && tok.size() > 1) {
                negate = true;
                tok = tok.mid(1);
            }
            bool hit = false;
            if (tok.startsWith(QLatin1String("from:"))) {
                const QString val = tok.mid(5);
                hit = val.isEmpty() || name.contains(val) || address.contains(val);
            } else if (tok == QLatin1String("is:unread")) {
                hit = isUnread;
            } else if (tok == QLatin1String("is:read")) {
                hit = !isUnread;
            } else if (tok == QLatin1String("is:pinned")) {
                hit = isPinned;
            } else if (tok == QLatin1String("is:muted")) {
                hit = isMuted;
            } else if (tok == QLatin1String("is:imessage")) {
                hit = service.contains(QStringLiteral("imessage"));
            } else if (tok == QLatin1String("is:sms")) {
                hit = service.contains(QStringLiteral("sms"));
            } else if (tok == QLatin1String("has:attachment") || tok == QLatin1String("has:attachments")) {
                hit = chatHasAttachment();
            } else {
                hit = name.contains(tok) || preview.contains(tok) || address.contains(tok)
                    || messageListContains(localMsgs, tok)
                    || (isActive && messageListContains(m_activeMessages, tok));
            }
            if (negate)
                hit = !hit;
            if (!hit) {
                allMatch = false;
                break;
            }
        }
        if (allMatch)
            out.append(c);
    }
    return out;
}

QVariantMap MessagesClient::activeChat() const
{
    for (const QVariant &v : m_chats) {
        const QVariantMap c = v.toMap();
        if (c.value(QStringLiteral("guid")).toString() == m_activeChatGuid)
            return c;
    }
    return {};
}

QVariantList MessagesClient::searchContacts(const QString &query) const
{
    const QString q = query.trimmed().toLower();
    if (q.isEmpty())
        return {};
    QVariantList out;
    for (const QVariant &v : m_contacts) {
        const QVariantMap c = v.toMap();
        if (c.value(QStringLiteral("name")).toString().toLower().contains(q)
            || c.value(QStringLiteral("address")).toString().toLower().contains(q)) {
            out.append(c);
            if (out.size() >= 6)
                break;
        }
    }
    return out;
}
