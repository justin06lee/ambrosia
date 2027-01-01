#include "store.h"
#include "imap_client.h"
#include "smtp_url.h"
#include "unsubscribe.h"
#include "../../kit/clock.h"
#include "../../kit/docmeta.h"

#include <QCoreApplication>
#include <QDateTime>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QMimeDatabase>
#include <QProcess>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSettings>
#include <QStandardPaths>
#include <QStringDecoder>
#include <QTemporaryFile>
#include <QTimer>
#include <QUrl>
#include <QUuid>

#include <algorithm>
#include <cstring>
#include <functional>

#if defined(__APPLE__) && !defined(explicit_bzero)
static inline void explicit_bzero(void *ptr, size_t len)
{
    volatile unsigned char *p = static_cast<volatile unsigned char *>(ptr);
    while (p && len--)
        *p++ = 0;
}
#endif

MailStore *MailStore::s_instance = nullptr;

MailStore::MailStore(const QString &dataDir, QObject *parent)
    : QObject(parent)
    , m_dir(dataDir)
{
    s_instance = this;
    QDir().mkpath(m_dir);
    m_msgFile = m_dir + QStringLiteral("/messages.json");
    m_vipsFile = m_dir + QStringLiteral("/vips.json");
    m_syncStateFile = m_dir + QStringLiteral("/sync-state.json");
    QString cfgBase = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (cfgBase.isEmpty())
        cfgBase = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgBase.isEmpty())
        cfgBase = QDir::homePath() + QStringLiteral("/.config");
    const QString cfgDir = cfgBase + QStringLiteral("/ambrosia");
    QDir().mkpath(cfgDir);
    m_accFile = cfgDir + QStringLiteral("/mail-accounts.json");
    QString dataBase = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (dataBase.isEmpty())
        dataBase = QDir::homePath() + QStringLiteral("/.local/share");
    const QString contactsDir = dataBase + QStringLiteral("/ambrosia/contacts");
    QDir().mkpath(contactsDir);
    m_contactsFile = contactsDir + QStringLiteral("/index.json");

    m_watcher.addPath(m_dir);
    m_watcher.addPath(cfgDir);
    m_watcher.addPath(contactsDir);
    if (QFile::exists(m_msgFile))
        m_watcher.addPath(m_msgFile);
    if (QFile::exists(m_accFile))
        m_watcher.addPath(m_accFile);
    if (QFile::exists(m_contactsFile))
        m_watcher.addPath(m_contactsFile);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [this](const QString &path) {
        if (QFile::exists(path) && !m_watcher.files().contains(path))
            m_watcher.addPath(path);
        if (path == m_msgFile) {
            const QByteArray prev = m_lastMsgBytes;
            load();
            if (m_lastMsgBytes != prev)
                Q_EMIT changed();
        } else if (path == m_accFile) {
            loadAccounts();
            Q_EMIT accountsChanged();
        } else if (path == m_contactsFile) {
            loadContacts();
        }
    });
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this](const QString &dir) {
        if (dir == m_dir && QFile::exists(m_msgFile)) {
            if (!m_watcher.files().contains(m_msgFile))
                m_watcher.addPath(m_msgFile);
            const QByteArray prev = m_lastMsgBytes;
            load();
            if (m_lastMsgBytes != prev)
                Q_EMIT changed();
        }
        if (QFile::exists(m_accFile) && !m_watcher.files().contains(m_accFile)) {
            m_watcher.addPath(m_accFile);
            loadAccounts();
            Q_EMIT accountsChanged();
        }
        if (QFile::exists(m_contactsFile) && !m_watcher.files().contains(m_contactsFile)) {
            m_watcher.addPath(m_contactsFile);
            loadContacts();
        }
    });

    loadAccounts();
    loadContacts();
    loadVips();
    loadSyncState();
    load();
    seedWelcomeIfEmpty();

    connect(this, &MailStore::changed, this, [this] { publishDockBadge(); });
    publishDockBadge();
    QTimer::singleShot(3000, this, [this] { publishDockBadge(); });
}

void MailStore::publishDockBadge(const QString &mode) const
{
    QString effective = mode.trimmed().toLower();
    if (effective.isEmpty()) {
        QString cfgBase = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        if (cfgBase.isEmpty())
            cfgBase = QDir::homePath() + QStringLiteral("/.config");
        const QString confPath = cfgBase + QStringLiteral("/ambrosia/mail.conf");
        QSettings conf(confPath, QSettings::IniFormat);
        conf.beginGroup(QStringLiteral("preferences"));
        effective = conf.value(QStringLiteral("dockBadge"), QStringLiteral("inbox")).toString().trimmed().toLower();
        conf.endGroup();
    }

    int count = 0;
    if (effective == QLatin1String("off")) {
        count = 0;
    } else if (effective == QLatin1String("vip")) {
        count = countFor(QStringLiteral("vip"), true);
    } else if (effective == QLatin1String("all")) {
        for (const QVariant &v : m_messages) {
            const QVariantMap m = v.toMap();
            const QString mb = m.value(QStringLiteral("mailbox")).toString().toLower();
            if (mb == QLatin1String("trash") || mb == QLatin1String("junk") || mb == QLatin1String("drafts"))
                continue;
            if (!m.value(QStringLiteral("read"), false).toBool())
                ++count;
        }
    } else {
        count = countFor(QStringLiteral("inbox"), true);
    }

    QDBusMessage signal = QDBusMessage::createSignal(
        QStringLiteral("/org/ambrosia/mail/badge"),
        QStringLiteral("com.canonical.Unity.LauncherEntry"),
        QStringLiteral("Update"));
    const QVariantMap props{
        {QStringLiteral("count"), qlonglong(count)},
        {QStringLiteral("count-visible"), count > 0},
    };
    signal << QStringLiteral("application://org.ambrosia.mail.desktop") << props;
    QDBusConnection::sessionBus().send(signal);
}

QString MailStore::normalizeVipKey(const QString &sender)
{
    const QString trimmed = sender.trimmed().toLower();
    static const QRegularExpression angle(QStringLiteral("<([^>]+)>"));
    const auto m = angle.match(trimmed);
    return m.hasMatch() ? m.captured(1).trimmed() : trimmed;
}

void MailStore::loadVips()
{
    m_vips.clear();
    const QFileInfo fi(m_vipsFile);
    if (!fi.exists()) {
        m_vipsCorrupt = false;
        return;
    }
    constexpr qint64 kMaxVips = 4 << 20;
    QFile f(m_vipsFile);
    if (!fi.isFile() || fi.size() > kMaxVips || !f.open(QIODevice::ReadOnly)) {
        m_vipsCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxVips + 1);
    if (raw.size() > kMaxVips) {
        m_vipsCorrupt = true;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        m_vipsCorrupt = true;
        return;
    }
    m_vipsCorrupt = false;
    const QJsonArray arr = doc.array();
    for (const QJsonValue &v : arr) {
        const QString k = normalizeVipKey(v.toString());
        if (!k.isEmpty() && !m_vips.contains(k))
            m_vips.append(k);
    }
    invalidateIndex();
}

bool MailStore::saveVips()
{
    if (m_vipsCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save VIP senders: vips.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonArray arr;
    for (const QString &k : m_vips)
        arr.append(k);
    QSaveFile f(m_vipsFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save VIP senders (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save VIP senders (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    return true;
}

bool MailStore::isVip(const QString &sender) const
{
    const QString k = normalizeVipKey(sender);
    return !k.isEmpty() && m_vips.contains(k);
}

void MailStore::toggleVip(const QString &sender)
{
    const QString k = normalizeVipKey(sender);
    if (k.isEmpty())
        return;
    const QStringList prev = m_vips;
    if (m_vips.contains(k))
        m_vips.removeAll(k);
    else
        m_vips.append(k);
    if (!saveVips()) {
        m_vips = prev;
        return;
    }
    invalidateIndex();
    Q_EMIT changed();
}

void MailStore::invalidateIndex() const
{
    m_indexBuilt = false;
    m_searchIndexBuilt = false;
    m_index.clear();
    m_searchIndex.clear();
    m_idToRow.clear();
    m_countCache.clear();
    m_unreadCountCache.clear();
}

void MailStore::ensureIndex() const
{
    if (m_indexBuilt)
        return;
    const int n = int(m_messages.size());
    m_index.clear();
    m_index.reserve(n);
    m_idToRow.clear();
    m_idToRow.reserve(n);
    m_countCache.clear();
    m_unreadCountCache.clear();

    QSet<QString> vipSet(m_vips.cbegin(), m_vips.cend());
    const bool hasVips = !vipSet.isEmpty();

    for (int i = 0; i < n; ++i) {
        const QVariantMap m = m_messages.at(i).toMap();
        IndexEntry e;
        e.id = m.value(QStringLiteral("id")).toString();
        e.mailbox = m.value(QStringLiteral("mailbox")).toString();
        e.category = m.value(QStringLiteral("category")).toString();
        e.account = m.value(QStringLiteral("account")).toString();
        e.timestamp = m.value(QStringLiteral("timestamp")).toLongLong();
        e.read = m.value(QStringLiteral("read")).toBool();
        e.flagged = m.value(QStringLiteral("flagged")).toBool();
        if (hasVips) {
            const QString fromK = normalizeVipKey(m.value(QStringLiteral("from")).toString());
            const QString senderK = normalizeVipKey(m.value(QStringLiteral("sender")).toString());
            e.vip = (!fromK.isEmpty() && vipSet.contains(fromK)) || (!senderK.isEmpty() && vipSet.contains(senderK));
        }
        if (!e.id.isEmpty() && !m_idToRow.contains(e.id))
            m_idToRow.insert(e.id, i);
        m_index.append(std::move(e));
    }
    m_indexBuilt = true;
}

void MailStore::ensureSearchIndex() const
{
    ensureIndex();
    if (m_searchIndexBuilt)
        return;
    const int n = int(m_messages.size());
    m_searchIndex.clear();
    m_searchIndex.reserve(n);
    for (int i = 0; i < n; ++i) {
        const QVariantMap m = m_messages.at(i).toMap();
        SearchEntry s;
        s.sender = m.value(QStringLiteral("sender")).toString().toLower();
        s.from = m.value(QStringLiteral("from")).toString().toLower();
        s.to = m.value(QStringLiteral("to")).toString().toLower();
        s.cc = m.value(QStringLiteral("cc")).toString().toLower();
        s.subject = m.value(QStringLiteral("subject")).toString().toLower();
        s.body = m.value(QStringLiteral("body")).toString().toLower();
        const QVariantList attachments = m.value(QStringLiteral("attachments")).toList();
        s.hasAttachments = !attachments.isEmpty();
        if (s.hasAttachments) {
            s.attachmentNames.reserve(attachments.size());
            for (const QVariant &av : attachments) {
                s.attachmentNames.append(av.typeId() == QMetaType::QVariantMap
                    ? av.toMap().value(QStringLiteral("name")).toString().toLower()
                    : av.toString().toLower());
            }
        }
        m_searchIndex.append(std::move(s));
    }
    m_searchIndexBuilt = true;
}

void MailStore::load()
{
    const QFileInfo fi(m_msgFile);
    if (!fi.exists()) {
        m_messagesCorrupt = false;
        return;
    }
    constexpr qint64 kMaxMsgs = 64ll << 20;
    QFile f(m_msgFile);
    if (!fi.isFile() || fi.size() > kMaxMsgs || !f.open(QIODevice::ReadOnly)) {
        m_messagesCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxMsgs + 1);
    if (raw.size() > kMaxMsgs) {
        m_messagesCorrupt = true;
        return;
    }
    if (raw == m_lastMsgBytes && !m_messages.isEmpty()) {
        m_messagesCorrupt = false;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        m_messagesCorrupt = true;
        return;
    }
    m_messagesCorrupt = false;
    m_lastMsgBytes = raw;
    const QJsonArray arr = doc.array();
    m_messages.clear();
    m_messages.reserve(arr.size());
    auto safeString = [](const QVariant &v) -> QString {
        if (v.isNull() || !v.isValid())
            return {};
        const int t = v.typeId();
        if (t == QMetaType::QString || t == QMetaType::QByteArray)
            return v.toString();
        return {};
    };
    auto senderFromAddress = [](const QString &from) -> QString {
        const QString trimmed = from.trimmed();
        if (trimmed.isEmpty())
            return {};
        const qsizetype lt = trimmed.indexOf(QLatin1Char('<'));
        if (lt > 0) {
            QString name = trimmed.left(lt).trimmed();
            if (name.size() >= 2 && name.startsWith(QLatin1Char('"')) && name.endsWith(QLatin1Char('"')))
                name = name.mid(1, name.size() - 2).trimmed();
            if (!name.isEmpty())
                return name;
        }
        return trimmed;
    };
    for (const QJsonValue &v : arr) {
        if (!v.isObject())
            continue;
        QVariantMap m = v.toObject().toVariantMap();
        const QString from = safeString(m.value(QStringLiteral("from"))).trimmed();
        QString sender = safeString(m.value(QStringLiteral("sender"))).trimmed();
        if (sender.isEmpty())
            sender = senderFromAddress(from);
        if (sender.isEmpty())
            sender = QCoreApplication::translate("Ambrosia", "Unknown Sender");
        m.insert(QStringLiteral("sender"), sender);
        m.insert(QStringLiteral("from"), from);

        QString subject = safeString(m.value(QStringLiteral("subject"))).trimmed();
        if (subject.isEmpty())
            subject = QCoreApplication::translate("Ambrosia", "(No Subject)");
        m.insert(QStringLiteral("subject"), subject);

        const QString body = safeString(m.value(QStringLiteral("body")));
        m.insert(QStringLiteral("body"), body);
        QString preview = safeString(m.value(QStringLiteral("preview"))).trimmed();
        if (preview.isEmpty() && !body.isEmpty())
            preview = body.simplified().left(140);
        m.insert(QStringLiteral("preview"), preview);

        m.insert(QStringLiteral("to"), safeString(m.value(QStringLiteral("to"))));
        m.insert(QStringLiteral("cc"), safeString(m.value(QStringLiteral("cc"))));
        m.insert(QStringLiteral("bcc"), safeString(m.value(QStringLiteral("bcc"))));
        m.insert(QStringLiteral("dateLabel"), safeString(m.value(QStringLiteral("dateLabel"))));
        const QString mailbox = safeString(m.value(QStringLiteral("mailbox"))).trimmed();
        m.insert(QStringLiteral("mailbox"), mailbox.isEmpty() ? QStringLiteral("inbox") : mailbox);
        const QString category = safeString(m.value(QStringLiteral("category"))).trimmed();
        m.insert(QStringLiteral("category"), category.isEmpty() ? QStringLiteral("primary") : category);
        const QString account = safeString(m.value(QStringLiteral("account"))).trimmed();
        m.insert(QStringLiteral("account"), account.isEmpty() ? QStringLiteral("On My Computer") : account);
        if (!m.contains(QStringLiteral("read")))
            m.insert(QStringLiteral("read"), false);
        if (!m.contains(QStringLiteral("flagged")))
            m.insert(QStringLiteral("flagged"), false);
        m_messages.append(m);
    }
    invalidateIndex();
}

bool MailStore::save()
{
    if (m_messagesCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail store: messages.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    const QString targetPath = DocMeta::resolveSaveTarget(m_msgFile);
    if (DocMeta::isLocked(targetPath)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail store: messages.json is locked or read-only."));
        return false;
    }
    QJsonArray arr;
    for (const QVariant &v : m_messages)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    const QByteArray raw = QJsonDocument(arr).toJson(QJsonDocument::Compact);
    QSaveFile f(targetPath);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail store (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(raw) != raw.size() || !f.flush()
        || (f.handle() >= 0 && ::fsync(f.handle()) != 0)
        || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail store (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    DocMeta::fsyncParentDir(targetPath);
    m_lastMsgBytes = raw;
    invalidateIndex();
    return true;
}

void MailStore::loadAccounts()
{
    const QFileInfo fi(m_accFile);
    if (!fi.exists()) {
        m_accountsCorrupt = false;
        return;
    }
    constexpr qint64 kMaxAcc = 4 << 20;
    QFile f(m_accFile);
    if (!fi.isFile() || fi.size() > kMaxAcc || !f.open(QIODevice::ReadOnly)) {
        m_accountsCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxAcc + 1);
    if (raw.size() > kMaxAcc) {
        m_accountsCorrupt = true;
        return;
    }
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        m_accountsCorrupt = true;
        return;
    }
    m_accountsCorrupt = false;
    m_accounts.clear();
    for (const QJsonValue &v : doc.array()) {
        if (v.isObject())
            m_accounts.append(v.toObject().toVariantMap());
    }
}

bool MailStore::saveAccounts()
{
    if (m_accountsCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail accounts: accounts.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonArray arr;
    for (const QVariant &v : m_accounts)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    QSaveFile f(m_accFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail accounts (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail accounts (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    return true;
}

void MailStore::loadContacts()
{
    QFile f(m_contactsFile);
    if (!QFileInfo(m_contactsFile).isFile() || !f.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(16 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return;
    m_contacts.clear();
    for (const QJsonValue &v : doc.array()) {
        if (!v.isObject())
            continue;
        const QJsonObject obj = v.toObject();
        const QString name = obj.value(QStringLiteral("name")).toString();
        const QString org = obj.value(QStringLiteral("org")).toString();
        for (const QJsonValue &ev : obj.value(QStringLiteral("emails")).toArray()) {
            const QString email = ev.toString().trimmed();
            if (!email.isEmpty()) {
                m_contacts.append(QVariantMap{
                    {QStringLiteral("name"), name},
                    {QStringLiteral("email"), email},
                    {QStringLiteral("org"), org},
                });
            }
        }
    }
}

QVariantList MailStore::searchContacts(const QString &query) const
{
    const QString q = query.trimmed().toLower();
    if (q.isEmpty())
        return {};
    QVariantList out;
    for (const QVariant &v : m_contacts) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("name")).toString().toLower().contains(q)
            || m.value(QStringLiteral("email")).toString().toLower().contains(q)) {
            out.append(m);
            if (out.size() >= 6)
                break;
        }
    }
    return out;
}

bool MailStore::addContact(const QString &name, const QString &email)
{
    const QString cleanEmail = email.trimmed();
    if (cleanEmail.isEmpty() || !cleanEmail.contains(QLatin1Char('@')))
        return false;
    const QString cleanName = name.trimmed();
    const QString needle = cleanEmail.toLower();

    QJsonArray arr;
    const QFileInfo cfi(m_contactsFile);
    if (cfi.exists()) {
        if (!cfi.isFile()) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact: contacts file is not a regular file."));
            return false;
        }
        constexpr qint64 kMaxContactsBytes = 16ll << 20;
        if (cfi.size() > kMaxContactsBytes) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact: contacts file exceeds 16 MB limit and was left unchanged."));
            return false;
        }
        QFile in(m_contactsFile);
        if (!in.open(QIODevice::ReadOnly)) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t read contacts (%1). Check permissions.").arg(in.errorString()));
            return false;
        }
        const QByteArray raw = in.read(kMaxContactsBytes + 1);
        if (raw.size() > kMaxContactsBytes) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact: contacts file exceeds 16 MB limit and was left unchanged."));
            return false;
        }
        QJsonParseError err{};
        const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
        if (err.error != QJsonParseError::NoError || !doc.isArray()) {
            Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact: contacts file is unreadable or corrupt and was left unchanged."));
            return false;
        }
        arr = doc.array();
    }

    bool found = false;
    for (int i = 0; i < arr.size(); ++i) {
        if (!arr.at(i).isObject())
            continue;
        QJsonObject obj = arr.at(i).toObject();
        const QJsonArray emails = obj.value(QStringLiteral("emails")).toArray();
        for (const QJsonValue &ev : emails) {
            if (ev.toString().trimmed().toLower() == needle) {
                if (obj.value(QStringLiteral("name")).toString().trimmed().isEmpty() && !cleanName.isEmpty()) {
                    obj[QStringLiteral("name")] = cleanName;
                    arr[i] = obj;
                }
                found = true;
                break;
            }
        }
        if (found)
            break;
    }

    if (!found) {
        QJsonObject entry;
        entry[QStringLiteral("name")] = cleanName.isEmpty() ? cleanEmail : cleanName;
        entry[QStringLiteral("emails")] = QJsonArray{ cleanEmail };
        arr.append(entry);
    }

    QSaveFile f(m_contactsFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray data = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    if (f.write(data) != data.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save contact (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    if (!m_watcher.files().contains(m_contactsFile))
        m_watcher.addPath(m_contactsFile);
    loadContacts();
    return true;
}

void MailStore::seedWelcomeIfEmpty()
{
    if (!m_messages.isEmpty() || m_messagesCorrupt)
        return;
    const qint64 now = QDateTime::currentSecsSinceEpoch();
    auto make = [&](const QString &sender, const QString &email, const QString &subject,
                    const QString &body, const QString &cat, qint64 ageSecs, bool read) {
        QVariantMap m;
        m[QStringLiteral("id")] = QUuid::createUuid().toString(QUuid::WithoutBraces);
        m[QStringLiteral("mailbox")] = QStringLiteral("inbox");
        m[QStringLiteral("category")] = cat;
        m[QStringLiteral("sender")] = sender;
        m[QStringLiteral("from")] = email;
        m[QStringLiteral("to")] = QStringLiteral("me@ambrosia.local");
        m[QStringLiteral("subject")] = subject;
        m[QStringLiteral("body")] = body;
        m[QStringLiteral("preview")] = body.simplified().left(140);
        m[QStringLiteral("timestamp")] = now - ageSecs;
        m[QStringLiteral("dateLabel")] = QDateTime::fromSecsSinceEpoch(now - ageSecs).toString(QStringLiteral("M/d/yy"));
        m[QStringLiteral("read")] = read;
        m[QStringLiteral("flagged")] = false;
        m[QStringLiteral("account")] = QStringLiteral("On My Computer");
        return m;
    };

    m_messages.append(make(
        QStringLiteral("Ambrosia"),
        QStringLiteral("welcome@ambrosia.local"),
        QCoreApplication::translate("Ambrosia", "Welcome to Mail"),
        QCoreApplication::translate("Ambrosia", "Add an IMAP / SMTP account from Mail ▸ Add Account… to sync your inbox and send messages directly from Ambrosia Mail.\n\nMessages are automatically sorted into Primary, Transactions, Updates, and Promotions categories."),
        QStringLiteral("primary"), 120, false));
    save();
}

QString MailStore::classifyCategory(const QString &from, const QString &subject) const
{
    const QString s = (from + QLatin1Char(' ') + subject).toLower();
    if (s.contains(QStringLiteral("receipt")) || s.contains(QStringLiteral("order")) ||
        s.contains(QStringLiteral("invoice")) || s.contains(QStringLiteral("shipped")))
        return QStringLiteral("transactions");
    if (s.contains(QStringLiteral("sale")) || s.contains(QStringLiteral("offer")) ||
        s.contains(QStringLiteral("% off")) || s.contains(QStringLiteral("promo")))
        return QStringLiteral("promotions");
    if (s.contains(QStringLiteral("newsletter")) || s.contains(QStringLiteral("digest")) ||
        s.contains(QStringLiteral("notification")) || s.contains(QStringLiteral("noreply")))
        return QStringLiteral("updates");
    return QStringLiteral("primary");
}

namespace {

bool isLocalAccountName(const QString &name)
{
    return name == QLatin1String("On My Computer") || name == QLatin1String("On My Mac");
}

bool accountNameMatches(const QString &msgAccount, const QString &targetAccount)
{
    return msgAccount == targetAccount || (isLocalAccountName(msgAccount) && isLocalAccountName(targetAccount));
}

} // namespace

QString MailStore::displayAccountName(const QString &name) const
{
    const QString trimmed = name.trimmed();
    if (trimmed.isEmpty() || isLocalAccountName(trimmed))
        return QCoreApplication::translate("Ambrosia", "On My Computer");
    return trimmed;
}

namespace {

QStringList tokenizeSearchQuery(const QString &query)
{
    QStringList tokens;
    QString cur;
    bool inQuotes = false;
    for (qsizetype i = 0; i < query.size(); ++i) {
        const QChar ch = query.at(i);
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
    return tokens;
}

} // namespace

QVariantList MailStore::filtered(const QString &mailbox, const QString &category, const QString &query, bool unreadOnly) const
{
    const QStringList tokens = tokenizeSearchQuery(query.trimmed().toLower());
    if (tokens.isEmpty())
        ensureIndex();
    else
        ensureSearchIndex();

    const bool isAccountBox = mailbox.startsWith(QLatin1String("account:"));
    const QString accountTarget = isAccountBox ? mailbox.mid(8) : QString();
    const bool checkCategory = (mailbox == QLatin1String("inbox") && !category.isEmpty() && category != QLatin1String("all"));

    QList<int> hitIndices;
    const int n = int(m_index.size());
    hitIndices.reserve(tokens.isEmpty() ? qMin(n, 1024) : qMin(n, 256));

    for (int i = 0; i < n; ++i) {
        const IndexEntry &e = m_index.at(i);
        bool matchBox = false;
        if (mailbox == QLatin1String("flagged"))
            matchBox = e.flagged && e.mailbox != QLatin1String("trash");
        else if (mailbox == QLatin1String("vip"))
            matchBox = e.vip && e.mailbox != QLatin1String("trash") && e.mailbox != QLatin1String("junk");
        else if (mailbox == QLatin1String("unread"))
            matchBox = !e.read && e.mailbox == QLatin1String("inbox");
        else if (isAccountBox)
            matchBox = accountNameMatches(e.account, accountTarget) && e.mailbox != QLatin1String("trash");
        else
            matchBox = (e.mailbox == mailbox);

        if (!matchBox)
            continue;
        if (checkCategory && e.category != category)
            continue;
        if (unreadOnly && e.read)
            continue;
        if (!tokens.isEmpty()) {
            const SearchEntry &s = m_searchIndex.at(i);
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
                    hit = val.isEmpty() || s.sender.contains(val) || s.from.contains(val);
                } else if (tok.startsWith(QLatin1String("to:"))) {
                    const QString val = tok.mid(3);
                    hit = val.isEmpty() || s.to.contains(val) || s.cc.contains(val);
                } else if (tok.startsWith(QLatin1String("cc:"))) {
                    const QString val = tok.mid(3);
                    hit = val.isEmpty() || s.cc.contains(val);
                } else if (tok.startsWith(QLatin1String("subject:"))) {
                    const QString val = tok.mid(8);
                    hit = val.isEmpty() || s.subject.contains(val);
                } else if (tok == QLatin1String("is:unread")) {
                    hit = !e.read;
                } else if (tok == QLatin1String("is:read")) {
                    hit = e.read;
                } else if (tok == QLatin1String("is:flagged")) {
                    hit = e.flagged;
                } else if (tok == QLatin1String("is:unflagged")) {
                    hit = !e.flagged;
                } else if (tok == QLatin1String("is:vip")) {
                    hit = e.vip;
                } else if (tok == QLatin1String("has:attachment") || tok == QLatin1String("has:attachments")) {
                    hit = s.hasAttachments;
                } else {
                    hit = s.sender.contains(tok) || s.from.contains(tok) || s.to.contains(tok)
                        || s.cc.contains(tok) || s.subject.contains(tok) || s.body.contains(tok);
                    if (!hit && s.hasAttachments) {
                        for (const QString &attName : s.attachmentNames) {
                            if (attName.contains(tok)) {
                                hit = true;
                                break;
                            }
                        }
                    }
                }
                if (negate)
                    hit = !hit;
                if (!hit) {
                    allMatch = false;
                    break;
                }
            }
            if (!allMatch)
                continue;
        }
        hitIndices.append(i);
    }
    std::sort(hitIndices.begin(), hitIndices.end(), [this](int a, int b) {
        return m_index.at(a).timestamp > m_index.at(b).timestamp;
    });
    QVariantList out;
    out.reserve(hitIndices.size());
    for (int idx : hitIndices)
        out.append(m_messages.at(idx));
    return out;
}

int MailStore::countFor(const QString &mailbox, bool unreadOnly) const
{
    ensureIndex();
    auto &cache = unreadOnly ? m_unreadCountCache : m_countCache;
    if (auto it = cache.constFind(mailbox); it != cache.cend())
        return it.value();

    const bool isAccountBox = mailbox.startsWith(QLatin1String("account:"));
    const QString accountTarget = isAccountBox ? mailbox.mid(8) : QString();
    int count = 0;
    for (const IndexEntry &e : std::as_const(m_index)) {
        if (unreadOnly && e.read)
            continue;
        bool match = false;
        if (mailbox == QLatin1String("flagged"))
            match = e.flagged && e.mailbox != QLatin1String("trash");
        else if (mailbox == QLatin1String("vip"))
            match = e.vip && e.mailbox != QLatin1String("trash") && e.mailbox != QLatin1String("junk");
        else if (mailbox == QLatin1String("unread"))
            match = !e.read && e.mailbox == QLatin1String("inbox");
        else if (isAccountBox)
            match = accountNameMatches(e.account, accountTarget) && e.mailbox != QLatin1String("trash");
        else
            match = (e.mailbox == mailbox);
        if (match)
            ++count;
    }
    cache.insert(mailbox, count);
    return count;
}

QVariantMap MailStore::messageById(const QString &id) const
{
    ensureIndex();
    const QString target = m_migratedIds.value(id, id);
    if (auto it = m_idToRow.constFind(target); it != m_idToRow.cend())
        return m_messages.at(it.value()).toMap();
    if (target != id) {
        if (auto it = m_idToRow.constFind(id); it != m_idToRow.cend())
            return m_messages.at(it.value()).toMap();
    }
    return {};
}

namespace {
QString formatLargeMailSize(qint64 bytes)
{
    if (bytes >= 1024LL * 1024LL * 1024LL)
        return QStringLiteral("%1 GB").arg(double(bytes) / (1024.0 * 1024.0 * 1024.0), 0, 'f', 1);
    if (bytes >= 1024LL * 1024LL)
        return QStringLiteral("%1 MB").arg(double(bytes) / (1024.0 * 1024.0), 0, 'f', 1);
    if (bytes >= 1024LL)
        return QStringLiteral("%1 KB").arg(double(bytes) / 1024.0, 0, 'f', 1);
    return QStringLiteral("%1 B").arg(std::max<qint64>(0, bytes));
}
} // namespace

void MailStore::rebuildOlderMailNotice()
{
    QSet<QString> activePrefixes;
    for (const QVariant &av : std::as_const(m_accounts)) {
        const QVariantMap acc = av.toMap();
        const QString accId = acc.value(QStringLiteral("id")).toString();
        const QString accName = acc.value(QStringLiteral("name")).toString();
        const QString accKey = accId.isEmpty() ? accName : accId;
        if (!accKey.isEmpty())
            activePrefixes.insert(accKey + QLatin1Char(':'));
    }
    int totalOmitted = 0;
    for (auto it = m_omittedOlder.cbegin(); it != m_omittedOlder.cend(); ++it) {
        if (it.value() <= 0)
            continue;
        bool active = activePrefixes.isEmpty();
        for (const QString &pref : activePrefixes) {
            if (it.key().startsWith(pref)) {
                active = true;
                break;
            }
        }
        if (active)
            totalOmitted += it.value();
    }
    if (totalOmitted > 0) {
        m_olderMailNotice = totalOmitted == 1
            ? QCoreApplication::translate("Ambrosia", "1 older message on server not shown")
            : QCoreApplication::translate("Ambrosia", "%1 older messages on server not shown").arg(totalOmitted);
    } else {
        m_olderMailNotice.clear();
    }
}

qint64 MailStore::currentEpochSecs() const
{
    return m_testNowSecs > 0 ? m_testNowSecs : QDateTime::currentSecsSinceEpoch();
}

void MailStore::rebuildSkippedLargeNotice()
{
    constexpr int kMaxRefusedRetries = 3;
    QSet<QString> activePrefixes;
    for (const QVariant &av : std::as_const(m_accounts)) {
        const QVariantMap acc = av.toMap();
        const QString accId = acc.value(QStringLiteral("id")).toString();
        const QString accName = acc.value(QStringLiteral("name")).toString();
        const QString accKey = accId.isEmpty() ? accName : accId;
        if (!accKey.isEmpty())
            activePrefixes.insert(accKey + QLatin1Char(':'));
    }
    auto isKeyActive = [&activePrefixes](const QString &k) {
        if (activePrefixes.isEmpty())
            return true;
        for (const QString &pref : activePrefixes) {
            if (k.startsWith(pref))
                return true;
        }
        return false;
    };

    QVariantList largeItems;
    for (auto it = m_skippedLargeByKey.cbegin(); it != m_skippedLargeByKey.cend(); ++it) {
        if (!isKeyActive(it.key()))
            continue;
        for (const QVariant &v : it.value()) {
            QVariantMap m = v.toMap();
            m[QStringLiteral("kind")] = QStringLiteral("large");
            largeItems.append(m);
        }
    }

    QVariantList refusedItems;
    for (auto it = m_refusedUids.cbegin(); it != m_refusedUids.cend(); ++it) {
        if (!isKeyActive(it.key()))
            continue;
        QList<quint64> uids;
        for (auto uit = it.value().cbegin(); uit != it.value().cend(); ++uit) {
            if (uit.value().attempts >= kMaxRefusedRetries)
                uids.append(uit.key());
        }
        std::sort(uids.begin(), uids.end());
        for (quint64 u : uids) {
            const RefusedUidState st = it.value().value(u);
            refusedItems.append(QVariantMap{
                {QStringLiteral("kind"), QStringLiteral("refused")},
                {QStringLiteral("uid"), QString::number(u)},
                {QStringLiteral("attempts"), st.attempts},
                {QStringLiteral("reason"), st.reason},
            });
        }
    }

    QVariantList flat;
    flat.append(largeItems);
    flat.append(refusedItems);
    m_skippedLargeMessages = flat;
    if (flat.isEmpty()) {
        m_skippedLargeNotice.clear();
        return;
    }

    QStringList parts;
    if (!largeItems.isEmpty()) {
        const QVariantMap latest = largeItems.last().toMap();
        const QString from = latest.value(QStringLiteral("from")).toString().trimmed().isEmpty()
            ? QCoreApplication::translate("Ambrosia", "Unknown sender")
            : latest.value(QStringLiteral("from")).toString().trimmed();
        const QString subj = latest.value(QStringLiteral("subject")).toString().trimmed().isEmpty()
            ? QCoreApplication::translate("Ambrosia", "(No Subject)")
            : latest.value(QStringLiteral("subject")).toString().trimmed();
        const qint64 bytes = latest.value(QStringLiteral("bytes")).toLongLong();
        const QString sz = formatLargeMailSize(bytes);
        if (largeItems.size() == 1) {
            parts.append(QCoreApplication::translate("Ambrosia", "Not downloaded (over 32 MB): “%1” from %2 (%3)").arg(subj, from, sz));
        } else {
            parts.append(QCoreApplication::translate("Ambrosia", "%1 messages over 32 MB not downloaded — latest: “%2” from %3 (%4)")
                             .arg(largeItems.size())
                             .arg(subj, from, sz));
        }
    }
    if (!refusedItems.isEmpty()) {
        if (refusedItems.size() == 1) {
            const QVariantMap one = refusedItems.first().toMap();
            const QString uidStr = one.value(QStringLiteral("uid")).toString();
            const QString reason = one.value(QStringLiteral("reason")).toString().trimmed();
            const QString base = QCoreApplication::translate("Ambrosia", "Not downloaded (refused by server after %1 attempts): message UID %2")
                                     .arg(kMaxRefusedRetries)
                                     .arg(uidStr);
            parts.append(reason.isEmpty() ? base : (base + QStringLiteral(" — ") + reason));
        } else {
            parts.append(QCoreApplication::translate("Ambrosia", "%1 messages not downloaded (refused by server after %2 attempts)")
                             .arg(refusedItems.size())
                             .arg(kMaxRefusedRetries));
        }
    }
    m_skippedLargeNotice = parts.join(QStringLiteral(" · "));
}

void MailStore::loadSyncState()
{
    m_highestUid.clear();
    m_lowestUid.clear();
    m_erasedUids.clear();
    m_omittedOlder.clear();
    m_refusedUids.clear();
    m_skippedLargeByKey.clear();
    const QFileInfo sfi(m_syncStateFile);
    if (!sfi.exists()) {
        m_syncStateCorrupt = false;
        rebuildOlderMailNotice();
        rebuildSkippedLargeNotice();
        return;
    }
    constexpr qint64 kMaxSync = 4 << 20;
    QFile f(m_syncStateFile);
    if (!sfi.isFile() || sfi.size() > kMaxSync || !f.open(QIODevice::ReadOnly)) {
        m_syncStateCorrupt = true;
        rebuildOlderMailNotice();
        rebuildSkippedLargeNotice();
        return;
    }
    const QByteArray raw = f.read(kMaxSync + 1);
    if (raw.size() > kMaxSync) {
        m_syncStateCorrupt = true;
        rebuildOlderMailNotice();
        rebuildSkippedLargeNotice();
        return;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        m_syncStateCorrupt = true;
        rebuildOlderMailNotice();
        rebuildSkippedLargeNotice();
        return;
    }
    m_syncStateCorrupt = false;
    const QJsonObject root = doc.object();
    const QJsonObject hiObj = root.value(QStringLiteral("highestUid")).toObject();
    for (auto it = hiObj.begin(); it != hiObj.end(); ++it) {
        bool ok = false;
        const quint64 v = it.value().isString()
            ? it.value().toString().toULongLong(&ok)
            : (it.value().isDouble() && it.value().toDouble() >= 0 ? quint64(it.value().toDouble()) : 0);
        if (ok || (it.value().isDouble() && v > 0))
            m_highestUid.insert(it.key(), v);
    }
    const QJsonObject loObj = root.value(QStringLiteral("lowestUid")).toObject();
    for (auto it = loObj.begin(); it != loObj.end(); ++it) {
        bool ok = false;
        const quint64 v = it.value().isString()
            ? it.value().toString().toULongLong(&ok)
            : (it.value().isDouble() && it.value().toDouble() >= 0 ? quint64(it.value().toDouble()) : 0);
        if ((ok || it.value().isDouble()) && v > 0)
            m_lowestUid.insert(it.key(), v);
    }
    const QJsonObject erObj = root.value(QStringLiteral("erasedUids")).toObject();
    for (auto it = erObj.begin(); it != erObj.end(); ++it) {
        if (!it.value().isArray())
            continue;
        QSet<quint64> set;
        for (const QJsonValue &jv : it.value().toArray()) {
            bool ok = false;
            const quint64 u = jv.isString() ? jv.toString().toULongLong(&ok)
                : (jv.isDouble() && jv.toDouble() >= 0 ? quint64(jv.toDouble()) : 0);
            if ((ok || jv.isDouble()) && u > 0)
                set.insert(u);
        }
        if (!set.isEmpty())
            m_erasedUids.insert(it.key(), set);
    }
    const QJsonObject omObj = root.value(QStringLiteral("omittedOlder")).toObject();
    for (auto it = omObj.begin(); it != omObj.end(); ++it) {
        const int n = it.value().toInt(0);
        if (n > 0)
            m_omittedOlder.insert(it.key(), n);
    }
    const QJsonObject refObj = root.value(QStringLiteral("refusedUids")).toObject();
    for (auto it = refObj.begin(); it != refObj.end(); ++it) {
        if (!it.value().isObject())
            continue;
        QHash<quint64, RefusedUidState> map;
        const QJsonObject inner = it.value().toObject();
        for (auto uit = inner.begin(); uit != inner.end(); ++uit) {
            bool ok = false;
            const quint64 u = uit.key().toULongLong(&ok);
            if (!ok || u == 0)
                continue;
            RefusedUidState st;
            if (uit.value().isObject()) {
                const QJsonObject o = uit.value().toObject();
                st.attempts = o.value(QStringLiteral("attempts")).toInt(0);
                st.nextRetryAt = o.value(QStringLiteral("nextRetryAt")).toVariant().toLongLong();
                st.reason = o.value(QStringLiteral("reason")).toString();
            } else {
                // Backward compatibility with legacy integer attempt counts.
                st.attempts = uit.value().toInt(0);
                st.nextRetryAt = 0;
            }
            if (st.attempts > 0)
                map.insert(u, st);
        }
        if (!map.isEmpty())
            m_refusedUids.insert(it.key(), map);
    }
    const QJsonObject skObj = root.value(QStringLiteral("skippedLarge")).toObject();
    for (auto it = skObj.begin(); it != skObj.end(); ++it) {
        if (!it.value().isArray())
            continue;
        QVariantList list;
        for (const QJsonValue &jv : it.value().toArray()) {
            if (!jv.isObject())
                continue;
            const QJsonObject o = jv.toObject();
            const QString uid = o.value(QStringLiteral("uid")).toString();
            const qint64 bytes = o.value(QStringLiteral("bytes")).toVariant().toLongLong();
            if (uid.isEmpty())
                continue;
            list.append(QVariantMap{
                {QStringLiteral("uid"), uid},
                {QStringLiteral("from"), o.value(QStringLiteral("from")).toString()},
                {QStringLiteral("subject"), o.value(QStringLiteral("subject")).toString()},
                {QStringLiteral("bytes"), bytes},
                {QStringLiteral("sizeText"), formatLargeMailSize(bytes)},
            });
        }
        if (!list.isEmpty())
            m_skippedLargeByKey.insert(it.key(), list);
    }
    rebuildOlderMailNotice();
    rebuildSkippedLargeNotice();
}

bool MailStore::saveSyncState()
{
    if (m_syncStateCorrupt) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail sync state: sync-state.json is unreadable or corrupt and was left unchanged."));
        return false;
    }
    QJsonObject hiObj;
    for (auto it = m_highestUid.cbegin(); it != m_highestUid.cend(); ++it)
        hiObj.insert(it.key(), QString::number(it.value()));
    QJsonObject loObj;
    for (auto it = m_lowestUid.cbegin(); it != m_lowestUid.cend(); ++it) {
        if (it.value() > 0)
            loObj.insert(it.key(), QString::number(it.value()));
    }
    QJsonObject erObj;
    for (auto it = m_erasedUids.cbegin(); it != m_erasedUids.cend(); ++it) {
        QList<quint64> sorted(it.value().cbegin(), it.value().cend());
        std::sort(sorted.begin(), sorted.end());
        // Keep up to 10,000 newest erased UIDs per mailbox key to keep state bounded.
        if (sorted.size() > 10000)
            sorted = sorted.mid(sorted.size() - 10000);
        QJsonArray arr;
        for (quint64 u : sorted)
            arr.append(QString::number(u));
        if (!arr.isEmpty())
            erObj.insert(it.key(), arr);
    }
    QJsonObject omObj;
    for (auto it = m_omittedOlder.cbegin(); it != m_omittedOlder.cend(); ++it) {
        if (it.value() > 0)
            omObj.insert(it.key(), it.value());
    }
    QJsonObject refObj;
    for (auto it = m_refusedUids.cbegin(); it != m_refusedUids.cend(); ++it) {
        QJsonObject inner;
        for (auto uit = it.value().cbegin(); uit != it.value().cend(); ++uit) {
            if (uit.value().attempts > 0) {
                QJsonObject o{
                    {QStringLiteral("attempts"), uit.value().attempts},
                    {QStringLiteral("nextRetryAt"), uit.value().nextRetryAt},
                };
                if (!uit.value().reason.isEmpty())
                    o.insert(QStringLiteral("reason"), uit.value().reason);
                inner.insert(QString::number(uit.key()), o);
            }
        }
        if (!inner.isEmpty())
            refObj.insert(it.key(), inner);
    }
    QJsonObject skObj;
    for (auto it = m_skippedLargeByKey.cbegin(); it != m_skippedLargeByKey.cend(); ++it) {
        QJsonArray arr;
        const QVariantList &list = it.value();
        const int startIdx = std::max(0, int(list.size()) - 50);
        for (int i = startIdx; i < list.size(); ++i) {
            const QVariantMap m = list[i].toMap();
            arr.append(QJsonObject{
                {QStringLiteral("uid"), m.value(QStringLiteral("uid")).toString()},
                {QStringLiteral("from"), m.value(QStringLiteral("from")).toString()},
                {QStringLiteral("subject"), m.value(QStringLiteral("subject")).toString()},
                {QStringLiteral("bytes"), m.value(QStringLiteral("bytes")).toLongLong()},
            });
        }
        if (!arr.isEmpty())
            skObj.insert(it.key(), arr);
    }
    const QJsonObject root{
        {QStringLiteral("highestUid"), hiObj},
        {QStringLiteral("lowestUid"), loObj},
        {QStringLiteral("erasedUids"), erObj},
        {QStringLiteral("omittedOlder"), omObj},
        {QStringLiteral("refusedUids"), refObj},
        {QStringLiteral("skippedLarge"), skObj},
    };
    const QByteArray payload = QJsonDocument(root).toJson(QJsonDocument::Compact);
    QSaveFile f(m_syncStateFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t save mail sync state (%1).").arg(f.errorString()));
        return false;
    }
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(payload) != payload.size()) {
        f.cancelWriting();
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t write mail sync state. Check free disk space."));
        return false;
    }
    if (!f.commit()) {
        Q_EMIT saveError(QCoreApplication::translate("Ambrosia", "Couldn’t commit mail sync state (%1).").arg(f.errorString()));
        return false;
    }
    return true;
}

bool MailStore::recordErasedMessage(const QVariantMap &m)
{
    QString uidStr = m.value(QStringLiteral("imapUid")).toString().trimmed();
    QString uv = m.value(QStringLiteral("imapUidValidity")).toString().trimmed();
    QString accKey = m.value(QStringLiteral("accountId")).toString().trimmed();
    if (accKey.isEmpty())
        accKey = m.value(QStringLiteral("account")).toString().trimmed();

    // Also parse "<accKey>:uid:<uv>:<uid>" if explicit fields weren't set.
    if (uidStr.isEmpty() || uv.isEmpty() || accKey.isEmpty()) {
        const QString id = m.value(QStringLiteral("id")).toString();
        const qsizetype marker = id.indexOf(QLatin1String(":uid:"));
        if (marker > 0) {
            if (accKey.isEmpty())
                accKey = id.left(marker);
            const QString tail = id.mid(marker + 5);
            const qsizetype colon = tail.indexOf(QLatin1Char(':'));
            if (colon > 0) {
                if (uv.isEmpty())
                    uv = tail.left(colon);
                if (uidStr.isEmpty())
                    uidStr = tail.mid(colon + 1);
            }
        }
    }
    bool ok = false;
    const quint64 uidNum = uidStr.toULongLong(&ok);
    if (!ok || uidNum == 0 || accKey.isEmpty())
        return false;
    const QString stateKey = accKey + QLatin1Char(':') + (uv.isEmpty() ? QStringLiteral("0") : uv);
    m_erasedUids[stateKey].insert(uidNum);
    return true;
}

void MailStore::markRead(const QString &id, bool read)
{
    for (int i = 0; i < m_messages.size(); ++i) {
        const QVariant prev = m_messages[i];
        QVariantMap m = prev.toMap();
        if (m.value(QStringLiteral("id")).toString() == id) {
            if (m.value(QStringLiteral("read")).toBool() == read)
                return;
            m[QStringLiteral("read")] = read;
            m_messages[i] = m;
            if (!save()) {
                m_messages[i] = prev;
                return;
            }
            Q_EMIT changed();
            return;
        }
    }
}

void MailStore::markAllRead(const QString &mailbox)
{
    const QVariantList prev = m_messages;
    bool any = false;
    for (int i = 0; i < m_messages.size(); ++i) {
        QVariantMap m = m_messages[i].toMap();
        if (m.value(QStringLiteral("read")).toBool())
            continue;
        const QString mb = m.value(QStringLiteral("mailbox")).toString();
        const bool match = mailbox.isEmpty() || mailbox == QLatin1String("unread")
            || (mailbox == QLatin1String("flagged") && m.value(QStringLiteral("flagged")).toBool() && mb != QLatin1String("trash"))
            || (mailbox == QLatin1String("vip") && (isVip(m.value(QStringLiteral("from")).toString()) || isVip(m.value(QStringLiteral("sender")).toString()))
                && mb != QLatin1String("trash") && mb != QLatin1String("junk"))
            || (mailbox.startsWith(QLatin1String("account:")) && accountNameMatches(m.value(QStringLiteral("account")).toString(), mailbox.mid(8)))
            || mb == mailbox;
        if (match) {
            m[QStringLiteral("read")] = true;
            m_messages[i] = m;
            any = true;
        }
    }
    if (any) {
        if (!save()) {
            m_messages = prev;
            return;
        }
        Q_EMIT changed();
    }
}

void MailStore::toggleFlag(const QString &id)
{
    for (int i = 0; i < m_messages.size(); ++i) {
        const QVariant prev = m_messages[i];
        QVariantMap m = prev.toMap();
        if (m.value(QStringLiteral("id")).toString() == id) {
            m[QStringLiteral("flagged")] = !m.value(QStringLiteral("flagged")).toBool();
            m_messages[i] = m;
            if (!save()) {
                m_messages[i] = prev;
                return;
            }
            Q_EMIT changed();
            return;
        }
    }
}

void MailStore::moveMessage(const QString &id, const QString &mailbox)
{
    for (int i = 0; i < m_messages.size(); ++i) {
        const QVariant prev = m_messages[i];
        QVariantMap m = prev.toMap();
        if (m.value(QStringLiteral("id")).toString() == id) {
            m[QStringLiteral("mailbox")] = mailbox;
            m_messages[i] = m;
            if (!save()) {
                m_messages[i] = prev;
                return;
            }
            Q_EMIT changed();
            return;
        }
    }
}

void MailStore::deleteMessage(const QString &id)
{
    const QString targetId = m_migratedIds.value(id, id);
    for (int i = 0; i < m_messages.size(); ++i) {
        const QVariant prev = m_messages[i];
        QVariantMap m = prev.toMap();
        const QString curId = m.value(QStringLiteral("id")).toString();
        if (curId == targetId || curId == id) {
            const bool permanent = m.value(QStringLiteral("mailbox")).toString() == QLatin1String("trash");
            const auto prevErased = m_erasedUids;
            bool erasedRecorded = false;
            if (permanent) {
                erasedRecorded = recordErasedMessage(m);
                m_messages.removeAt(i);
            } else {
                m[QStringLiteral("mailbox")] = QStringLiteral("trash");
                m_messages[i] = m;
            }
            if (erasedRecorded && !saveSyncState()) {
                m_erasedUids = prevErased;
                m_messages.insert(i, prev);
                return;
            }
            if (!save()) {
                if (permanent) {
                    m_messages.insert(i, prev);
                    if (erasedRecorded) {
                        m_erasedUids = prevErased;
                        saveSyncState();
                    }
                } else {
                    m_messages[i] = prev;
                }
                return;
            }
            if (!permanent)
                QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("trash-fill")});
            Q_EMIT changed();
            return;
        }
    }
}

void MailStore::emptyTrash()
{
    const QVariantList prev = m_messages;
    const auto prevErased = m_erasedUids;
    bool any = false;
    bool erasedRecorded = false;
    for (int i = m_messages.size() - 1; i >= 0; --i) {
        const QVariantMap m = m_messages[i].toMap();
        if (m.value(QStringLiteral("mailbox")).toString() == QLatin1String("trash")) {
            if (recordErasedMessage(m))
                erasedRecorded = true;
            m_messages.removeAt(i);
            any = true;
        }
    }
    if (any) {
        if (erasedRecorded && !saveSyncState()) {
            m_erasedUids = prevErased;
            m_messages = prev;
            return;
        }
        if (!save()) {
            m_messages = prev;
            if (erasedRecorded) {
                m_erasedUids = prevErased;
                saveSyncState();
            }
            return;
        }
        Q_EMIT changed();
        QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("trash-empty")});
    }
}

QString MailStore::saveDraft(const QString &draftId, const QString &to, const QString &cc, const QString &subject, const QString &body, const QString &bcc, const QStringList &attachments, const QString &accountId)
{
    const qint64 now = QDateTime::currentSecsSinceEpoch();
    const QString id = draftId.isEmpty() ? QUuid::createUuid().toString(QUuid::WithoutBraces) : draftId;
    const QString displayRecipient = !to.trimmed().isEmpty() ? to
        : (!cc.trimmed().isEmpty() ? cc
            : (!bcc.trimmed().isEmpty() ? bcc : QCoreApplication::translate("Ambrosia", "(No Recipient)")));

    QString effAccId = accountId.trimmed();
    if (effAccId.isEmpty() || effAccId == QLatin1String("auto")) {
        const QString prevAccId = messageById(id).value(QStringLiteral("accountId")).toString().trimmed();
        if (!prevAccId.isEmpty())
            effAccId = prevAccId;
    }
    QVariantMap acc;
    if (!effAccId.isEmpty() && effAccId != QLatin1String("auto")) {
        for (const QVariant &av : std::as_const(m_accounts)) {
            const QVariantMap cand = av.toMap();
            if (cand.value(QStringLiteral("id")).toString() == effAccId) {
                acc = cand;
                break;
            }
        }
    }
    if (acc.isEmpty() && !m_accounts.isEmpty() && (effAccId.isEmpty() || effAccId == QLatin1String("auto")))
        acc = m_accounts.first().toMap();

    QVariantMap m;
    m[QStringLiteral("id")] = id;
    m[QStringLiteral("mailbox")] = QStringLiteral("drafts");
    m[QStringLiteral("category")] = QStringLiteral("primary");
    m[QStringLiteral("sender")] = displayRecipient;
    m[QStringLiteral("from")] = acc.isEmpty() ? QStringLiteral("me@ambrosia.local") : acc.value(QStringLiteral("email")).toString();
    m[QStringLiteral("to")] = to;
    m[QStringLiteral("cc")] = cc;
    m[QStringLiteral("bcc")] = bcc;
    m[QStringLiteral("subject")] = subject.isEmpty() ? QCoreApplication::translate("Ambrosia", "(No Subject)") : subject;
    m[QStringLiteral("body")] = body;
    m[QStringLiteral("preview")] = body.simplified().left(140);
    m[QStringLiteral("timestamp")] = now;
    m[QStringLiteral("dateLabel")] = QDateTime::fromSecsSinceEpoch(now).toString(QStringLiteral("M/d/yy"));
    m[QStringLiteral("read")] = true;
    m[QStringLiteral("flagged")] = false;
    m[QStringLiteral("account")] = acc.isEmpty() ? QStringLiteral("On My Computer") : acc.value(QStringLiteral("name")).toString();
    m[QStringLiteral("accountId")] = !acc.isEmpty()
        ? acc.value(QStringLiteral("id")).toString()
        : (effAccId == QLatin1String("auto") ? QString() : effAccId);
    QVariantList attList;
    for (const QString &rawPath : attachments) {
        const QUrl u(rawPath);
        const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? rawPath.trimmed() : QString());
        if (local.isEmpty())
            continue;
        const QFileInfo fi(local);
        if (!fi.isFile())
            continue;
        attList.append(QVariantMap{
            {QStringLiteral("name"), fi.fileName()},
            {QStringLiteral("path"), fi.absoluteFilePath()},
            {QStringLiteral("size"), fi.size()},
        });
    }
    if (!attList.isEmpty())
        m[QStringLiteral("attachments")] = attList;

    for (int i = 0; i < m_messages.size(); ++i) {
        if (m_messages[i].toMap().value(QStringLiteral("id")).toString() == id) {
            const QVariant prev = m_messages[i];
            m_messages[i] = m;
            if (!save()) {
                m_messages[i] = prev;
                return {};
            }
            Q_EMIT changed();
            return id;
        }
    }
    m_messages.append(m);
    if (!save()) {
        m_messages.removeLast();
        return {};
    }
    Q_EMIT changed();
    return id;
}

QString MailStore::sendMessage(const QString &draftId, const QString &to, const QString &cc, const QString &subject, const QString &body, const QString &bcc, const QStringList &attachments, const QString &accountId)
{
    if (to.trimmed().isEmpty() && cc.trimmed().isEmpty() && bcc.trimmed().isEmpty())
        return QCoreApplication::translate("Ambrosia", "Please enter a recipient address.");

    // Determine the intended sending account: explicit accountId first, then
    // the existing draft's accountId. If a specific account was requested (e.g.
    // a scheduled message or reply) and that account has been removed, keep the
    // message as a draft and report an error rather than sending from another account.
    QString wantAccId = accountId.trimmed();
    if ((wantAccId.isEmpty() || wantAccId == QLatin1String("auto")) && !draftId.trimmed().isEmpty())
        wantAccId = messageById(draftId).value(QStringLiteral("accountId")).toString().trimmed();

    QVariantMap acc;
    if (!wantAccId.isEmpty() && wantAccId != QLatin1String("auto")) {
        for (const QVariant &av : std::as_const(m_accounts)) {
            const QVariantMap cand = av.toMap();
            if (cand.value(QStringLiteral("id")).toString() == wantAccId) {
                acc = cand;
                break;
            }
        }
        if (acc.isEmpty()) {
            saveDraft(draftId, to, cc, subject, body, bcc, attachments, wantAccId);
            return QCoreApplication::translate("Ambrosia", "The account selected for this message is no longer configured. Message kept in Drafts.");
        }
    } else if (!m_accounts.isEmpty()) {
        acc = m_accounts.first().toMap();
        wantAccId = acc.value(QStringLiteral("id")).toString();
    }

    // Stamp the draft (and thus the Sent copy) with the actual sending account.
    const QString id = saveDraft(draftId, to, cc, subject, body, bcc, attachments, wantAccId);

    if (!acc.isEmpty()) {
        const QString smtp = acc.value(QStringLiteral("smtpHost")).toString();
        const QString email = acc.value(QStringLiteral("email")).toString();
        const QString pass = acc.value(QStringLiteral("password")).toString();
        if (!smtp.isEmpty() && !email.isEmpty()) {
            auto stripCrlf = [](QString s) {
                s.remove(QLatin1Char('\r'));
                s.remove(QLatin1Char('\n'));
                return s;
            };
            auto escCurl = [&stripCrlf](QString s) {
                s = stripCrlf(s);
                s.replace(QLatin1Char('\\'), QStringLiteral("\\\\"));
                s.replace(QLatin1Char('"'), QStringLiteral("\\\""));
                return s;
            };
            const int smtpPort = acc.value(QStringLiteral("smtpPort"), 0).toInt();
            const bool smtpUseTls = acc.value(QStringLiteral("smtpUseTls"), true).toBool();
            const auto smtpPlan = ambrosia::mail::buildSmtpUrl(smtp, smtpPort, smtpUseTls);
            if (!smtpPlan.ok)
                return smtpPlan.error;
            const QString smtpUrl = smtpPlan.url;
            const QString cleanEmail = stripCrlf(email.trimmed());
            const QString cleanTo = stripCrlf(to.trimmed());
            const QString cleanCc = stripCrlf(cc.trimmed());
            const QString cleanBcc = stripCrlf(bcc.trimmed());
            const QString cleanSubj = stripCrlf(subject);
            const QString headerTo = cleanTo.isEmpty() ? QStringLiteral("undisclosed-recipients:;") : cleanTo;

            // Validate regular-file attachments (25 MiB cap per file).
            QStringList validAtts;
            for (const QString &rawPath : attachments) {
                const QUrl u(rawPath);
                const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? rawPath.trimmed() : QString());
                const QFileInfo fi(local);
                if (!local.isEmpty() && fi.isFile() && fi.size() <= 25 * 1024 * 1024)
                    validAtts.append(fi.absoluteFilePath());
            }

            // RFC 5322 / RFC 2046: Bcc recipients go into SMTP RCPT TO only, never in transmitted headers.
            QByteArray rawPayload;
            const QString baseHeaders = QStringLiteral("From: %1\r\nTo: %2\r\n%3Subject: %4\r\nDate: %5\r\nMIME-Version: 1.0\r\n")
                                            .arg(cleanEmail, headerTo,
                                                 cleanCc.isEmpty() ? QString() : QStringLiteral("Cc: %1\r\n").arg(cleanCc),
                                                 cleanSubj, QDateTime::currentDateTimeUtc().toString(Qt::RFC2822Date));
            if (validAtts.isEmpty()) {
                rawPayload = (baseHeaders + QStringLiteral("Content-Type: text/plain; charset=UTF-8\r\n\r\n%1\r\n").arg(body)).toUtf8();
            } else {
                const QByteArray boundary = "----=_Ambrosia_" + QUuid::createUuid().toString(QUuid::Id128).toLatin1();
                rawPayload += baseHeaders.toUtf8();
                rawPayload += "Content-Type: multipart/mixed; boundary=\"" + boundary + "\"\r\n\r\n";
                rawPayload += "--" + boundary + "\r\nContent-Type: text/plain; charset=UTF-8\r\nContent-Transfer-Encoding: 8bit\r\n\r\n";
                rawPayload += body.toUtf8() + "\r\n";
                QMimeDatabase mimeDb;
                for (const QString &attPath : std::as_const(validAtts)) {
                    if (!QFileInfo(attPath).isFile())
                        continue;
                    QFile af(attPath);
                    if (!af.open(QIODevice::ReadOnly))
                        continue;
                    const QByteArray data = af.read(25 * 1024 * 1024);
                    QString fname = stripCrlf(QFileInfo(attPath).fileName());
                    fname.remove(QLatin1Char('"')).remove(QLatin1Char('\\')).remove(QChar(0));
                    if (fname.isEmpty())
                        fname = QStringLiteral("attachment");
                    const QString ctype = mimeDb.mimeTypeForFile(attPath, QMimeDatabase::MatchExtension).name();
                    const QByteArray mime = ctype.isEmpty() ? QByteArrayLiteral("application/octet-stream") : ctype.toLatin1();
                    rawPayload += "--" + boundary + "\r\n";
                    rawPayload += "Content-Type: " + mime + "; name=\"" + fname.toUtf8() + "\"\r\n";
                    rawPayload += "Content-Disposition: attachment; filename=\"" + fname.toUtf8() + "\"\r\n";
                    rawPayload += "Content-Transfer-Encoding: base64\r\n\r\n";
                    const QByteArray b64 = data.toBase64();
                    for (qsizetype off = 0; off < b64.size(); off += 76) {
                        rawPayload += b64.mid(off, 76);
                        rawPayload += "\r\n";
                    }
                }
                rawPayload += "--" + boundary + "--\r\n";
            }
            QString authDir = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
            if (authDir.isEmpty())
                authDir = m_dir;
            QDir().mkpath(authDir);
            QTemporaryFile authCfg(authDir + QStringLiteral("/ambrosia-mail-auth-XXXXXX.cfg"));
            if (!authCfg.open())
                return QCoreApplication::translate("Ambrosia", "Could not create temporary authentication config.");
            authCfg.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            QByteArray authPayload = QStringLiteral("user = \"%1:%2\"\n").arg(escCurl(cleanEmail), escCurl(pass)).toUtf8();
            const bool authOk = authCfg.write(authPayload) == authPayload.size() && authCfg.flush();
            if (!authPayload.isEmpty())
                ::explicit_bzero(authPayload.data(), size_t(authPayload.size()));
            if (!authOk)
                return QCoreApplication::translate("Ambrosia", "Could not write temporary authentication config.");
            QProcess proc;
            const int connTimeoutSec = qBound(1, qEnvironmentVariableIntValue("AMBROSIA_MAIL_CONNECT_TIMEOUT_S") > 0 ? qEnvironmentVariableIntValue("AMBROSIA_MAIL_CONNECT_TIMEOUT_S") : 10, 30);
            const int maxTimeSec = qBound(2, qEnvironmentVariableIntValue("AMBROSIA_MAIL_MAX_TIME_S") > 0 ? qEnvironmentVariableIntValue("AMBROSIA_MAIL_MAX_TIME_S") : 15, 60);
            QStringList args = {QStringLiteral("--silent"), QStringLiteral("--show-error"),
                                QStringLiteral("--ssl-reqd"),
                                QStringLiteral("--proto"), QStringLiteral("=smtp,smtps"),
                                QStringLiteral("--max-redirs"), QStringLiteral("0"),
                                QStringLiteral("--connect-timeout"), QString::number(connTimeoutSec),
                                QStringLiteral("--max-time"), QString::number(maxTimeSec),
                                QStringLiteral("--config"), authCfg.fileName(),
                                QStringLiteral("--url"), smtpUrl,
                                QStringLiteral("--mail-from"), cleanEmail};
            int rcptCount = 0;
            const QString allRcpts = cleanTo + QLatin1Char(',') + cleanCc + QLatin1Char(',') + cleanBcc;
            for (const QString &rcpt : allRcpts.split(QRegularExpression(QStringLiteral("[,;]+")), Qt::SkipEmptyParts)) {
                const QString clean = normalizeVipKey(rcpt);
                if (!clean.isEmpty() && !clean.startsWith(QLatin1Char('-'))) {
                    args << QStringLiteral("--mail-rcpt") << clean;
                    ++rcptCount;
                }
            }
            if (rcptCount == 0)
                return QCoreApplication::translate("Ambrosia", "Please enter a valid recipient address.");
            args << QStringLiteral("--upload-file") << QStringLiteral("-");
            proc.start(QStringLiteral("curl"), args);
            if (!proc.waitForStarted(5000))
                return QCoreApplication::translate("Ambrosia", "Could not start curl to send message.");
            proc.write(rawPayload);
            proc.closeWriteChannel();
            if (!proc.waitForFinished((maxTimeSec + 2) * 1000)) {
                proc.kill();
                proc.waitForFinished(2000);
                return QCoreApplication::translate("Ambrosia", "The connection to the server “%1” timed out while sending. Your message has been saved in Drafts.").arg(smtp);
            }
            if (proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0) {
                proc.setReadChannel(QProcess::StandardError);
                QString err = QString::fromUtf8(proc.read(64 * 1024)).trimmed();
                if (!pass.isEmpty())
                    err.replace(pass, QStringLiteral("***"));
                const int code = proc.exitCode();
                if (proc.exitStatus() == QProcess::CrashExit) {
                    return QCoreApplication::translate("Ambrosia", "The connection to the server “%1” was interrupted while sending. Your message has been saved in Drafts.").arg(smtp);
                }
                if (code == 6 || code == 7) {
                    return QCoreApplication::translate("Ambrosia", "Cannot connect to the server “%1”. Check your network connection; your message has been saved in Drafts.").arg(smtp);
                }
                if (code == 28) {
                    return QCoreApplication::translate("Ambrosia", "The connection to the server “%1” timed out while sending. Your message has been saved in Drafts.").arg(smtp);
                }
                if (code == 35 || code == 52 || code == 55 || code == 56) {
                    return QCoreApplication::translate("Ambrosia", "The connection to the server “%1” was lost while sending. Your message has been saved in Drafts.").arg(smtp);
                }
                if (err.isEmpty())
                    err = QCoreApplication::translate("Ambrosia", "Couldn’t send message via “%1” (error %2). Your message has been saved in Drafts.").arg(smtp).arg(code);
                return err;
            }
        }
    }

    moveMessage(id, QStringLiteral("sent"));
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("message-sent-email")});
    return {};
}

void MailStore::addAccount(const QString &name, const QString &email, const QString &imapHost, const QString &smtpHost, const QString &password)
{
    QVariantMap acc;
    acc[QStringLiteral("id")] = QUuid::createUuid().toString(QUuid::WithoutBraces);
    acc[QStringLiteral("name")] = name.trimmed().isEmpty() ? email.section(QLatin1Char('@'), 1) : name.trimmed();
    acc[QStringLiteral("email")] = email.trimmed();
    acc[QStringLiteral("imapHost")] = imapHost.trimmed();
    acc[QStringLiteral("smtpHost")] = smtpHost.trimmed();
    acc[QStringLiteral("password")] = password;
    m_accounts.append(acc);
    if (!saveAccounts()) {
        m_accounts.removeLast();
        return;
    }
    Q_EMIT accountsChanged();
    syncAll();
}

void MailStore::removeAccount(const QString &id)
{
    for (int i = 0; i < m_accounts.size(); ++i) {
        if (m_accounts[i].toMap().value(QStringLiteral("id")).toString() == id) {
            const QVariant prev = m_accounts[i];
            m_accounts.removeAt(i);
            if (!saveAccounts()) {
                m_accounts.insert(i, prev);
                return;
            }
            rebuildOlderMailNotice();
            rebuildSkippedLargeNotice();
            Q_EMIT accountsChanged();
            Q_EMIT syncingChanged();
            return;
        }
    }
}

QVariantMap MailStore::splitSmtpHostPort(const QString &rawHost, int savedPort, bool savedUseTls) const
{
    const auto parts = ambrosia::mail::splitSmtpHostPort(rawHost, savedPort, savedUseTls);
    return {
        {QStringLiteral("host"), parts.host},
        {QStringLiteral("port"), parts.port},
        {QStringLiteral("useTls"), parts.useTls},
    };
}

QVariantMap MailStore::updateAccountSmtp(const QString &id, const QString &smtpHost, int smtpPort, bool useTls)
{
    const auto plan = ambrosia::mail::buildSmtpUrl(smtpHost, smtpPort, useTls);
    if (!plan.ok)
        return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), plan.error}};
    for (int i = 0; i < m_accounts.size(); ++i) {
        const QVariant prev = m_accounts[i];
        QVariantMap acc = prev.toMap();
        if (acc.value(QStringLiteral("id")).toString() != id)
            continue;
        const auto split = ambrosia::mail::splitSmtpHostPort(smtpHost, smtpPort, useTls);
        acc[QStringLiteral("smtpHost")] = split.host;
        acc[QStringLiteral("smtpPort")] = split.port;
        acc[QStringLiteral("smtpUseTls")] = split.useTls;
        m_accounts[i] = acc;
        if (!saveAccounts()) {
            m_accounts[i] = prev;
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QCoreApplication::translate("Ambrosia", "Couldn’t save mail accounts. Check disk space and permissions.")}};
        }
        Q_EMIT accountsChanged();
        return {{QStringLiteral("ok"), true}, {QStringLiteral("error"), QString()}};
    }
    return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QCoreApplication::translate("Ambrosia", "Account not found.")}};
}

namespace {
QVariantMap parseRfc5322Message(const QByteArray &rawBytes, const QString &mailbox, const QString &accountName, const QString &attachmentsRoot, const QString &accountId = QString());
}

void MailStore::syncAll()
{
    runSync(false);
}

void MailStore::loadOlderMessages()
{
    runSync(true);
}

void MailStore::runSync(bool loadOlder)
{
    if (m_syncing || m_accounts.isEmpty())
        return;
    m_syncing = true;
    m_statusText = loadOlder ? QCoreApplication::translate("Ambrosia", "Loading older mail…") : QCoreApplication::translate("Ambrosia", "Checking for Mail…");
    Q_EMIT syncingChanged();

    constexpr int kInitialSyncCap = 50;

    // Count how many accounts share each display name so legacy messages stored
    // without accountId are never misattributed across two same-named accounts.
    QHash<QString, int> nameCounts;
    for (const QVariant &av : std::as_const(m_accounts))
        nameCounts[av.toMap().value(QStringLiteral("name")).toString()] += 1;

    auto findDuplicateIndex = [this, nameCounts](const QString &accId, const QString &accName, const QString &email,
                                                  const QString &msgId, const QVariantMap &candidate) -> int {
        const QString candMessageId = candidate.value(QStringLiteral("messageId")).toString().trimmed();
        const QString candFrom = candidate.value(QStringLiteral("from")).toString().trimmed();
        const QString candSubj = candidate.value(QStringLiteral("subject")).toString().trimmed();
        const qint64 candTs = candidate.value(QStringLiteral("timestamp")).toLongLong();
        const bool uniqueName = nameCounts.value(accName) <= 1;

        for (int i = 0; i < m_messages.size(); ++i) {
            const QVariantMap ex = m_messages[i].toMap();
            if (ex.value(QStringLiteral("id")).toString() == msgId)
                return i;
            // Never deduplicate an incoming INBOX copy against a Sent or Drafts copy (e.g. mail sent to yourself or a list).
            const QString exMb = ex.value(QStringLiteral("mailbox")).toString().trimmed().toLower();
            if (exMb == QLatin1String("sent") || exMb == QLatin1String("drafts"))
                continue;
            const QString exAccId = ex.value(QStringLiteral("accountId")).toString().trimmed();
            bool sameAccount = false;
            if (!exAccId.isEmpty() && !accId.isEmpty()) {
                sameAccount = (exAccId == accId);
            } else if (exAccId.isEmpty() && ex.value(QStringLiteral("account")).toString() == accName) {
                if (uniqueName) {
                    sameAccount = true;
                } else if (!email.isEmpty()) {
                    sameAccount = ex.value(QStringLiteral("to")).toString().contains(email, Qt::CaseInsensitive);
                }
            }
            if (!sameAccount)
                continue;
            const QString exMessageId = ex.value(QStringLiteral("messageId")).toString().trimmed();
            const QString exHdrMessageId = ex.value(QStringLiteral("headers")).toMap().value(QStringLiteral("message-id")).toString().trimmed();
            const QString effExMsgId = !exMessageId.isEmpty() ? exMessageId : exHdrMessageId;
            if (!candMessageId.isEmpty() && !effExMsgId.isEmpty() && candMessageId == effExMsgId)
                return i;
            if (candMessageId.isEmpty() && effExMsgId.isEmpty()
                && !candFrom.isEmpty() && ex.value(QStringLiteral("from")).toString().trimmed() == candFrom
                && ex.value(QStringLiteral("subject")).toString().trimmed() == candSubj
                && ex.value(QStringLiteral("timestamp")).toLongLong() == candTs) {
                return i;
            }
        }
        return -1;
    };

    struct StagedFetch {
        QString accId;
        QString accName;
        QString email;
        QString effUv;
        QString uid;
        QString msgId;
        QVariantMap message;
    };

    auto remaining = std::make_shared<int>(0);
    auto staged = std::make_shared<QList<StagedFetch>>();
    auto pendingHighest = std::make_shared<QHash<QString, quint64>>();
    auto pendingLowest = std::make_shared<QHash<QString, quint64>>();
    auto pendingOmitted = std::make_shared<QHash<QString, int>>();
    auto pendingRefused = std::make_shared<QHash<QString, QHash<quint64, RefusedUidState>>>();
    auto pendingSkippedLarge = std::make_shared<QHash<QString, QVariantList>>();
    auto pendingUidValidity = std::make_shared<QHash<QString, QString>>();
    auto pendingActiveStateKey = std::make_shared<QHash<QString, QString>>();
    auto errors = std::make_shared<QStringList>();
    auto addError = [errors](const QString &accLabel, const QString &reason) {
        const QString entry = accLabel + QStringLiteral(": ") + reason;
        if (!errors->contains(entry))
            errors->append(entry);
    };

    auto finishOne = [this, remaining, staged, pendingHighest, pendingLowest, pendingOmitted, pendingRefused, pendingSkippedLarge, pendingUidValidity, pendingActiveStateKey, errors, findDuplicateIndex]() {
        if (*remaining > 0)
            --(*remaining);
        if (*remaining == 0) {
            // Apply staged messages & sync-state atomically; roll back cleanly if save() fails!
            const QVariantList prevMessages = m_messages;
            const QHash<QString, quint64> prevHighest = m_highestUid;
            const QHash<QString, quint64> prevLowest = m_lowestUid;
            const QHash<QString, QSet<quint64>> prevErased = m_erasedUids;
            const QHash<QString, int> prevOmitted = m_omittedOlder;
            const QHash<QString, QHash<quint64, RefusedUidState>> prevRefused = m_refusedUids;
            const QHash<QString, QVariantList> prevSkippedLarge = m_skippedLargeByKey;
            const QHash<QString, QString> prevMigrated = m_migratedIds;
            bool msgChanged = false;
            bool stateDirty = false;
            QList<QPair<QString, QString>> migrations;

            for (const StagedFetch &sf : std::as_const(*staged)) {
                const int dupIdx = findDuplicateIndex(sf.accId, sf.accName, sf.email, sf.msgId, sf.message);
                if (dupIdx >= 0) {
                    QVariantMap existing = m_messages[dupIdx].toMap();
                    const QString oldId = existing.value(QStringLiteral("id")).toString();
                    if (oldId != sf.msgId || existing.value(QStringLiteral("imapUid")).toString() != sf.uid) {
                        existing[QStringLiteral("id")] = sf.msgId;
                        existing[QStringLiteral("imapUid")] = sf.uid;
                        existing[QStringLiteral("imapUidValidity")] = sf.effUv;
                        if (!sf.accId.isEmpty())
                            existing[QStringLiteral("accountId")] = sf.accId;
                        if (!sf.message.value(QStringLiteral("messageId")).toString().isEmpty())
                            existing[QStringLiteral("messageId")] = sf.message.value(QStringLiteral("messageId"));
                        m_messages[dupIdx] = existing;
                        msgChanged = true;
                        if (!oldId.isEmpty() && oldId != sf.msgId) {
                            m_migratedIds.insert(oldId, sf.msgId);
                            migrations.append({oldId, sf.msgId});
                        }
                    }
                } else {
                    m_messages.append(sf.message);
                    msgChanged = true;
                }
            }

            for (auto it = pendingHighest->cbegin(); it != pendingHighest->cend(); ++it) {
                if (it.value() > m_highestUid.value(it.key(), 0)) {
                    m_highestUid.insert(it.key(), it.value());
                    stateDirty = true;
                }
            }
            for (auto it = pendingLowest->cbegin(); it != pendingLowest->cend(); ++it) {
                const quint64 curLow = m_lowestUid.value(it.key(), 0);
                if (it.value() > 0 && (curLow == 0 || it.value() < curLow)) {
                    m_lowestUid.insert(it.key(), it.value());
                    stateDirty = true;
                }
            }
            for (auto it = pendingOmitted->cbegin(); it != pendingOmitted->cend(); ++it) {
                if (it.value() > 0) {
                    if (m_omittedOlder.value(it.key(), 0) != it.value()) {
                        m_omittedOlder.insert(it.key(), it.value());
                        stateDirty = true;
                    }
                } else if (m_omittedOlder.contains(it.key())) {
                    m_omittedOlder.remove(it.key());
                    stateDirty = true;
                }
            }
            for (auto it = pendingRefused->cbegin(); it != pendingRefused->cend(); ++it) {
                if (it.value().isEmpty()) {
                    if (m_refusedUids.contains(it.key())) {
                        m_refusedUids.remove(it.key());
                        stateDirty = true;
                    }
                } else if (m_refusedUids.value(it.key()) != it.value()) {
                    m_refusedUids.insert(it.key(), it.value());
                    stateDirty = true;
                }
            }
            for (auto it = pendingSkippedLarge->cbegin(); it != pendingSkippedLarge->cend(); ++it) {
                QVariantList merged = m_skippedLargeByKey.value(it.key());
                QSet<QString> existingUids;
                for (const QVariant &v : std::as_const(merged))
                    existingUids.insert(v.toMap().value(QStringLiteral("uid")).toString());
                bool added = false;
                for (const QVariant &v : it.value()) {
                    const QString u = v.toMap().value(QStringLiteral("uid")).toString();
                    if (!u.isEmpty() && !existingUids.contains(u)) {
                        merged.append(v);
                        existingUids.insert(u);
                        added = true;
                    }
                }
                if (added) {
                    if (merged.size() > 50)
                        merged = merged.mid(merged.size() - 50);
                    m_skippedLargeByKey.insert(it.key(), merged);
                    stateDirty = true;
                }
            }

            // Once a new UIDVALIDITY completes sync for an account, prune stale <accKey>:<oldUv>
            // entries from all per-UIDVALIDITY maps so old notices/state never stick around forever.
            auto pruneStaleUv = [&stateDirty](auto &map, const QString &pref, const QString &activeKey) {
                for (auto it = map.begin(); it != map.end();) {
                    if (it.key().startsWith(pref) && it.key() != activeKey) {
                        it = map.erase(it);
                        stateDirty = true;
                    } else {
                        ++it;
                    }
                }
            };
            for (auto it = pendingActiveStateKey->cbegin(); it != pendingActiveStateKey->cend(); ++it) {
                const QString pref = it.key() + QLatin1Char(':');
                const QString &activeKey = it.value();
                pruneStaleUv(m_highestUid, pref, activeKey);
                pruneStaleUv(m_lowestUid, pref, activeKey);
                pruneStaleUv(m_erasedUids, pref, activeKey);
                pruneStaleUv(m_omittedOlder, pref, activeKey);
                pruneStaleUv(m_refusedUids, pref, activeKey);
                pruneStaleUv(m_skippedLargeByKey, pref, activeKey);
            }

            bool committed = true;
            if (msgChanged) {
                if (!save()) {
                    // Roll back in-memory messages, highestUid, lowestUid, erasedUids, omittedOlder, refusedUids, skippedLarge & migration map so next sync retries cleanly!
                    m_messages = prevMessages;
                    m_highestUid = prevHighest;
                    m_lowestUid = prevLowest;
                    m_erasedUids = prevErased;
                    m_omittedOlder = prevOmitted;
                    m_refusedUids = prevRefused;
                    m_skippedLargeByKey = prevSkippedLarge;
                    m_migratedIds = prevMigrated;
                    committed = false;
                }
            }
            if (committed && stateDirty) {
                if (!saveSyncState()) {
                    m_highestUid = prevHighest;
                    m_lowestUid = prevLowest;
                    m_erasedUids = prevErased;
                    m_omittedOlder = prevOmitted;
                    m_refusedUids = prevRefused;
                    m_skippedLargeByKey = prevSkippedLarge;
                }
            }

            if (committed && !pendingUidValidity->isEmpty()) {
                const QVariantList prevAccounts = m_accounts;
                bool accDirty = false;
                for (int i = 0; i < m_accounts.size(); ++i) {
                    QVariantMap cur = m_accounts[i].toMap();
                    const QString aid = cur.value(QStringLiteral("id")).toString();
                    if (pendingUidValidity->contains(aid) && cur.value(QStringLiteral("uidValidity")).toString() != pendingUidValidity->value(aid)) {
                        cur[QStringLiteral("uidValidity")] = pendingUidValidity->value(aid);
                        m_accounts[i] = cur;
                        accDirty = true;
                    }
                }
                if (accDirty) {
                    if (saveAccounts())
                        Q_EMIT accountsChanged();
                    else
                        m_accounts = prevAccounts;
                }
            }

            if (committed && msgChanged) {
                for (const auto &[oldId, newId] : migrations)
                    Q_EMIT messageMigrated(oldId, newId);
                Q_EMIT changed();
            }

            if (committed) {
                rebuildOlderMailNotice();
                rebuildSkippedLargeNotice();
            }

            m_syncing = false;
            m_statusText = errors->isEmpty() ? QString() : errors->first();
            Q_EMIT syncingChanged();
            if (!errors->isEmpty())
                Q_EMIT syncError(errors->join(QStringLiteral(" · ")));
        }
    };

    // Fetch via read-only TLS IMAP (EXAMINE INBOX + BODY.PEEK[]) across EVERY configured
    // account asynchronously on one TLS connection per account (sequential ascending UID fetch).
    const QVariantList accountsSnapshot = m_accounts;
    for (const QVariant &v : accountsSnapshot) {
        const QVariantMap acc = v.toMap();
        const QString imap = acc.value(QStringLiteral("imapHost")).toString();
        const QString email = acc.value(QStringLiteral("email")).toString();
        const QString pass = acc.value(QStringLiteral("password")).toString();
        const QString accName = acc.value(QStringLiteral("name")).toString();
        const QString accLabel = accName.isEmpty() ? email : accName;
        const QString accId = acc.value(QStringLiteral("id")).toString();
        const QString storedUv = acc.value(QStringLiteral("uidValidity")).toString();
        if (imap.isEmpty() || email.isEmpty())
            continue;

        const ambrosia::mail::ImapTarget target = ambrosia::mail::parseImapTarget(imap);
        if (!target.ok) {
            addError(accLabel, target.error);
            continue;
        }

        const QString accKey = accId.isEmpty() ? accName : accId;
        if (loadOlder) {
            bool hasOmittedForAcc = false;
            const QString pref = accKey + QLatin1Char(':');
            for (auto it = m_omittedOlder.cbegin(); it != m_omittedOlder.cend(); ++it) {
                if (it.key().startsWith(pref) && it.value() > 0) {
                    hasOmittedForAcc = true;
                    break;
                }
            }
            if (!hasOmittedForAcc)
                continue;
        }

        constexpr int kMaxRefusedRetries = 3;
        ++(*remaining);
        auto effUv = std::make_shared<QString>(storedUv.isEmpty() ? QStringLiteral("0") : storedUv);
        auto accStateKey = std::make_shared<QString>();
        auto accMaxUid = std::make_shared<quint64>(0);
        auto accLastProcessedUid = std::make_shared<quint64>(0);
        auto accTargetLowestUid = std::make_shared<quint64>(0);
        auto accLowestProcessedUid = std::make_shared<quint64>(0);
        auto accBatchProcessedCount = std::make_shared<int>(0);
        auto accPrevOmitted = std::make_shared<int>(0);
        auto accUpdateOmitted = std::make_shared<bool>(false);
        auto accOmittedCount = std::make_shared<int>(0);
        auto accSkippedCount = std::make_shared<int>(0);
        auto accSkippedEntries = std::make_shared<QVariantList>();
        auto accRefusedCount = std::make_shared<int>(0);
        auto accRefusedExhaustedCount = std::make_shared<int>(0);
        auto accRefusedMap = std::make_shared<QHash<quint64, RefusedUidState>>();
        auto accUvObserved = std::make_shared<QString>();
        auto accFetched = std::make_shared<QList<StagedFetch>>();

        auto *session = new ambrosia::mail::ImapReadOnlySession(this);
        session->start(
            target,
            email,
            pass,
            [this, loadOlder, accKey, storedUv, effUv, accStateKey, accMaxUid, accLastProcessedUid,
             accTargetLowestUid, accPrevOmitted, accUpdateOmitted, accOmittedCount, accRefusedMap, accUvObserved](
                const QString &uv, const QStringList &allUids) -> QStringList {
                *effUv = uv.isEmpty() ? (storedUv.isEmpty() ? QStringLiteral("0") : storedUv) : uv;
                *accUvObserved = uv;
                *accStateKey = accKey + QLatin1Char(':') + *effUv;

                QList<quint64> sortedUids;
                sortedUids.reserve(allUids.size());
                for (const QString &uid : allUids) {
                    if (uid.isEmpty() || !std::all_of(uid.cbegin(), uid.cend(), [](QChar c) { return c.isDigit(); }))
                        continue;
                    bool ok = false;
                    const quint64 n = uid.toULongLong(&ok);
                    if (ok && n > 0)
                        sortedUids.append(n);
                }
                std::sort(sortedUids.begin(), sortedUids.end());
                sortedUids.erase(std::unique(sortedUids.begin(), sortedUids.end()), sortedUids.end());

                if (!sortedUids.isEmpty())
                    *accMaxUid = sortedUids.last();

                const QSet<quint64> serverSet(sortedUids.cbegin(), sortedUids.cend());
                *accRefusedMap = m_refusedUids.value(*accStateKey);
                for (auto it = accRefusedMap->begin(); it != accRefusedMap->end();) {
                    if (!serverSet.contains(it.key()))
                        it = accRefusedMap->erase(it);
                    else
                        ++it;
                }

                const QSet<quint64> erased = m_erasedUids.value(*accStateKey);
                if (loadOlder) {
                    *accPrevOmitted = m_omittedOlder.value(*accStateKey, 0);
                    quint64 curLow = m_lowestUid.value(*accStateKey, 0);
                    if (curLow == 0) {
                        const QString prefix = accKey + QStringLiteral(":uid:") + *effUv + QLatin1Char(':');
                        for (const QVariant &mv : std::as_const(m_messages)) {
                            const QString mid = mv.toMap().value(QStringLiteral("id")).toString();
                            if (mid.startsWith(prefix)) {
                                bool ok = false;
                                const quint64 n = mid.mid(prefix.size()).toULongLong(&ok);
                                if (ok && n > 0 && (curLow == 0 || n < curLow))
                                    curLow = n;
                            }
                        }
                    }
                    QList<quint64> older;
                    for (quint64 u : sortedUids) {
                        if (curLow > 0 && u >= curLow)
                            continue;
                        if (erased.contains(u))
                            continue;
                        const QString msgId = accKey + QStringLiteral(":uid:") + *effUv + QLatin1Char(':') + QString::number(u);
                        if (!messageById(msgId).isEmpty())
                            continue;
                        older.append(u);
                    }
                    *accUpdateOmitted = true;
                    QList<quint64> batch;
                    if (older.size() > kInitialSyncCap) {
                        *accOmittedCount = int(older.size() - kInitialSyncCap);
                        batch = older.mid(older.size() - kInitialSyncCap);
                    } else {
                        *accOmittedCount = 0;
                        batch = older;
                    }
                    if (!batch.isEmpty())
                        *accTargetLowestUid = batch.first();
                    // Fetch older batch in descending UID order so a mid-batch drop moves lowestUid down contiguously.
                    QStringList toFetch;
                    for (int i = int(batch.size()) - 1; i >= 0; --i)
                        toFetch.append(QString::number(batch[i]));
                    return toFetch;
                }

                quint64 seenHigh = m_highestUid.value(*accStateKey, 0);
                quint64 derivedLow = m_lowestUid.value(*accStateKey, 0);
                if (seenHigh == 0 || derivedLow == 0) {
                    const QString prefix = accKey + QStringLiteral(":uid:") + *effUv + QLatin1Char(':');
                    for (const QVariant &mv : std::as_const(m_messages)) {
                        const QString mid = mv.toMap().value(QStringLiteral("id")).toString();
                        if (mid.startsWith(prefix)) {
                            bool ok = false;
                            const quint64 n = mid.mid(prefix.size()).toULongLong(&ok);
                            if (ok && n > 0) {
                                if (seenHigh == 0 || n > seenHigh)
                                    seenHigh = std::max(seenHigh, n);
                                if (derivedLow == 0 || n < derivedLow)
                                    derivedLow = n;
                            }
                        }
                    }
                    if (m_highestUid.value(*accStateKey, 0) == 0) {
                        for (quint64 eu : erased) {
                            if (eu > seenHigh)
                                seenHigh = eu;
                        }
                    }
                }
                *accLastProcessedUid = seenHigh;

                QList<quint64> candidates;
                // Re-queue previously refused UIDs ONLY when backoff window has elapsed (1h after attempt 1, 24h after attempt 2) and attempts < 3.
                const qint64 nowSecs = currentEpochSecs();
                for (auto it = accRefusedMap->cbegin(); it != accRefusedMap->cend(); ++it) {
                    const RefusedUidState &st = it.value();
                    if (st.attempts > 0 && st.attempts < kMaxRefusedRetries
                        && (st.nextRetryAt <= 0 || nowSecs >= st.nextRetryAt)) {
                        candidates.append(it.key());
                    }
                }
                if (seenHigh > 0) {
                    // Incremental sync: fetch EVERY UID newer than highestUid seen, oldest first (ascending).
                    if (derivedLow > 0 && m_lowestUid.value(*accStateKey, 0) == 0)
                        *accTargetLowestUid = derivedLow;
                    for (quint64 u : sortedUids) {
                        if (u > seenHigh)
                            candidates.append(u);
                    }
                } else {
                    // First sync for this account+UIDVALIDITY: cap at newest kInitialSyncCap and persist omitted count + lowestUid.
                    *accUpdateOmitted = true;
                    if (sortedUids.size() > kInitialSyncCap) {
                        *accOmittedCount = int(sortedUids.size() - kInitialSyncCap);
                        const QList<quint64> initSlice = sortedUids.mid(sortedUids.size() - kInitialSyncCap);
                        if (!initSlice.isEmpty())
                            *accTargetLowestUid = initSlice.first();
                        candidates.append(initSlice);
                    } else {
                        *accOmittedCount = 0;
                        if (!sortedUids.isEmpty())
                            *accTargetLowestUid = sortedUids.first();
                        candidates.append(sortedUids);
                    }
                }
                std::sort(candidates.begin(), candidates.end());
                candidates.erase(std::unique(candidates.begin(), candidates.end()), candidates.end());

                // Ascending UID order (oldest first) so partial progress on disconnect/timeout is contiguous!
                QStringList toFetch;
                for (quint64 u : candidates) {
                    if (erased.contains(u))
                        continue;
                    const QString uidStr = QString::number(u);
                    const QString msgId = accKey + QStringLiteral(":uid:") + *effUv + QLatin1Char(':') + uidStr;
                    if (!messageById(msgId).isEmpty())
                        continue;
                    toFetch.append(uidStr);
                }
                return toFetch;
            },
            [this, loadOlder, email, accName, accId, accKey, effUv, accFetched, accLastProcessedUid,
             accLowestProcessedUid, accBatchProcessedCount, accRefusedMap](
                const QString &uid, const QByteArray &rawBytes, bool seen, bool flagged) {
                bool okNum = false;
                const quint64 uNum = uid.toULongLong(&okNum);
                if (okNum) {
                    accRefusedMap->remove(uNum);
                    if (loadOlder) {
                        ++(*accBatchProcessedCount);
                        if (*accLowestProcessedUid == 0 || uNum < *accLowestProcessedUid)
                            *accLowestProcessedUid = uNum;
                    } else if (uNum > *accLastProcessedUid) {
                        *accLastProcessedUid = uNum;
                    }
                }
                if (rawBytes.trimmed().isEmpty())
                    return;
                const QString msgId = accKey + QStringLiteral(":uid:") + *effUv + QLatin1Char(':') + uid;
                QVariantMap m = parseRfc5322Message(rawBytes, QStringLiteral("inbox"), accName, m_dir + QStringLiteral("/attachments"), accId);
                m[QStringLiteral("id")] = msgId;
                m[QStringLiteral("imapUid")] = uid;
                m[QStringLiteral("imapUidValidity")] = *effUv;
                m[QStringLiteral("read")] = seen;
                m[QStringLiteral("flagged")] = flagged;
                if (m.value(QStringLiteral("to")).toString().isEmpty())
                    m[QStringLiteral("to")] = email;
                m[QStringLiteral("category")] = classifyCategory(
                    m.value(QStringLiteral("from")).toString(),
                    m.value(QStringLiteral("subject")).toString());
                accFetched->append(StagedFetch{accId, accName, email, *effUv, uid, msgId, m});
            },
            [loadOlder, accId, accKey, accLabel, accStateKey, accMaxUid, accLastProcessedUid, accTargetLowestUid,
             accLowestProcessedUid, accBatchProcessedCount, accPrevOmitted, accUpdateOmitted, accOmittedCount,
             accSkippedCount, accSkippedEntries, accRefusedCount, accRefusedExhaustedCount, accRefusedMap,
             accUvObserved, accFetched,
             staged, pendingHighest, pendingLowest, pendingOmitted, pendingRefused, pendingSkippedLarge,
             pendingUidValidity, pendingActiveStateKey, addError, finishOne](bool ok, const QString &err) {
                // Always keep messages that arrived whole, even if the session dropped/timed out partway!
                for (const StagedFetch &sf : std::as_const(*accFetched))
                    staged->append(sf);
                if (!accStateKey->isEmpty()) {
                    if (loadOlder) {
                        if (ok) {
                            if (*accTargetLowestUid > 0)
                                pendingLowest->insert(*accStateKey, *accTargetLowestUid);
                            pendingOmitted->insert(*accStateKey, *accOmittedCount);
                        } else if (*accBatchProcessedCount > 0) {
                            if (*accLowestProcessedUid > 0)
                                pendingLowest->insert(*accStateKey, *accLowestProcessedUid);
                            pendingOmitted->insert(*accStateKey, std::max(0, *accPrevOmitted - *accBatchProcessedCount));
                        }
                    } else {
                        // Only advance highestUid to accMaxUid on full completion; on partial failure advance only to last contiguous UID processed.
                        const quint64 advanceTo = ok ? *accMaxUid : *accLastProcessedUid;
                        if (advanceTo > 0)
                            pendingHighest->insert(*accStateKey, advanceTo);
                        if (*accTargetLowestUid > 0 && (ok || *accLastProcessedUid > 0))
                            pendingLowest->insert(*accStateKey, *accTargetLowestUid);
                        if (*accUpdateOmitted && (ok || *accLastProcessedUid > 0))
                            pendingOmitted->insert(*accStateKey, *accOmittedCount);
                    }
                    pendingRefused->insert(*accStateKey, *accRefusedMap);
                    if (!accSkippedEntries->isEmpty())
                        pendingSkippedLarge->insert(*accStateKey, *accSkippedEntries);
                }
                if (!accId.isEmpty() && !accUvObserved->isEmpty() && (ok || !accFetched->isEmpty()))
                    pendingUidValidity->insert(accId, *accUvObserved);
                if (ok && !accKey.isEmpty() && !accStateKey->isEmpty() && !accUvObserved->isEmpty())
                    pendingActiveStateKey->insert(accKey, *accStateKey);
                if (*accSkippedCount > 0) {
                    const QString msg = *accSkippedCount == 1
                        ? QCoreApplication::translate("Ambrosia", "Skipped 1 message over 32 MB")
                        : QCoreApplication::translate("Ambrosia", "Skipped %1 messages over 32 MB").arg(*accSkippedCount);
                    addError(accLabel, msg);
                }
                if (*accRefusedCount > 0) {
                    const QString msg = *accRefusedExhaustedCount > 0
                        ? (*accRefusedCount == 1
                            ? QCoreApplication::translate("Ambrosia", "Skipped 1 message refused by server after %1 attempts").arg(kMaxRefusedRetries)
                            : QCoreApplication::translate("Ambrosia", "Skipped %1 messages refused by server").arg(*accRefusedCount))
                        : (*accRefusedCount == 1
                            ? QCoreApplication::translate("Ambrosia", "Skipped 1 message refused by server (will retry)")
                            : QCoreApplication::translate("Ambrosia", "Skipped %1 messages refused by server (will retry)").arg(*accRefusedCount));
                    addError(accLabel, msg);
                }
                if (!ok && !err.isEmpty())
                    addError(accLabel, err);
                finishOne();
            },
            20000,
            [this, loadOlder, accName, accId, accLastProcessedUid, accLowestProcessedUid, accBatchProcessedCount,
             accSkippedCount, accSkippedEntries](const QString &uid, qint64 bytes, const QByteArray &headerBytes) {
                ++(*accSkippedCount);
                bool okNum = false;
                const quint64 uNum = uid.toULongLong(&okNum);
                if (okNum) {
                    if (loadOlder) {
                        ++(*accBatchProcessedCount);
                        if (*accLowestProcessedUid == 0 || uNum < *accLowestProcessedUid)
                            *accLowestProcessedUid = uNum;
                    } else if (uNum > *accLastProcessedUid) {
                        *accLastProcessedUid = uNum;
                    }
                }
                QString from;
                QString subject;
                if (!headerBytes.trimmed().isEmpty()) {
                    const QVariantMap parsed = parseRfc5322Message(headerBytes + QByteArray("\r\n\r\n"), QStringLiteral("inbox"), accName, QString(), accId);
                    const QString displaySender = parsed.value(QStringLiteral("sender")).toString().trimmed();
                    const QString addrFrom = parsed.value(QStringLiteral("from")).toString().trimmed();
                    from = !displaySender.isEmpty() ? displaySender : addrFrom;
                    subject = parsed.value(QStringLiteral("subject")).toString().trimmed();
                }
                accSkippedEntries->append(QVariantMap{
                    {QStringLiteral("uid"), uid},
                    {QStringLiteral("from"), from.isEmpty() ? QCoreApplication::translate("Ambrosia", "Unknown sender") : from},
                    {QStringLiteral("subject"), subject.isEmpty() ? QCoreApplication::translate("Ambrosia", "(No Subject)") : subject},
                    {QStringLiteral("bytes"), bytes},
                    {QStringLiteral("sizeText"), formatLargeMailSize(bytes)},
                });
            },
            [this, loadOlder, accLastProcessedUid, accLowestProcessedUid, accBatchProcessedCount,
             accRefusedCount, accRefusedExhaustedCount, accRefusedMap](const QString &uid, const QString &reason) {
                ++(*accRefusedCount);
                bool okNum = false;
                const quint64 uNum = uid.toULongLong(&okNum);
                if (okNum) {
                    constexpr qint64 kBackoff1Secs = 3600;   // 1 hour after attempt 1
                    constexpr qint64 kBackoff2Secs = 86400;  // 24 hours after attempt 2
                    const qint64 nowSecs = currentEpochSecs();
                    RefusedUidState st = accRefusedMap->value(uNum);
                    st.attempts += 1;
                    st.reason = reason.trimmed();
                    if (st.attempts == 1)
                        st.nextRetryAt = nowSecs + kBackoff1Secs;
                    else if (st.attempts == 2)
                        st.nextRetryAt = nowSecs + kBackoff2Secs;
                    else
                        st.nextRetryAt = 0;
                    accRefusedMap->insert(uNum, st);
                    if (st.attempts >= kMaxRefusedRetries)
                        ++(*accRefusedExhaustedCount);
                    if (loadOlder) {
                        ++(*accBatchProcessedCount);
                        if (*accLowestProcessedUid == 0 || uNum < *accLowestProcessedUid)
                            *accLowestProcessedUid = uNum;
                    } else if (uNum > *accLastProcessedUid) {
                        *accLastProcessedUid = uNum;
                    }
                }
            });
    }

    if (*remaining == 0) {
        m_syncing = false;
        m_statusText = errors->isEmpty() ? QString() : errors->first();
        Q_EMIT syncingChanged();
        if (!errors->isEmpty())
            Q_EMIT syncError(errors->join(QStringLiteral(" · ")));
    }
}

namespace {

QByteArray decodeQuotedPrintableBytes(const QByteArray &in, bool headerMode)
{
    QByteArray out;
    out.reserve(in.size());
    for (qsizetype i = 0; i < in.size(); ++i) {
        const char ch = in.at(i);
        if (headerMode && ch == '_') {
            out.append(' ');
            continue;
        }
        if (ch == '=') {
            if (!headerMode && i + 1 < in.size() && in.at(i + 1) == '\n') {
                ++i;
                continue;
            }
            if (!headerMode && i + 2 < in.size() && in.at(i + 1) == '\r' && in.at(i + 2) == '\n') {
                i += 2;
                continue;
            }
            if (i + 2 < in.size()) {
                bool ok = false;
                const int val = in.mid(i + 1, 2).toInt(&ok, 16);
                if (ok) {
                    out.append(char(val));
                    i += 2;
                    continue;
                }
            }
        }
        out.append(ch);
    }
    return out;
}

QString decodeCharsetBytes(const QByteArray &bytes, const QString &charsetRaw)
{
    if (bytes.isEmpty())
        return {};
    QString cs = charsetRaw.trimmed().toLower();
    if (cs.startsWith(QLatin1Char('"')) && cs.endsWith(QLatin1Char('"')) && cs.size() >= 2)
        cs = cs.mid(1, cs.size() - 2).trimmed();
    const qsizetype star = cs.indexOf(QLatin1Char('*'));
    if (star > 0)
        cs = cs.left(star).trimmed();

    if (cs.isEmpty()) {
        QStringDecoder utf8(QStringDecoder::Utf8);
        const QString u = utf8.decode(bytes);
        if (!utf8.hasError())
            return u;
        QStringDecoder w1252("Windows-1252");
        return w1252.isValid() ? w1252.decode(bytes) : QString::fromLatin1(bytes);
    }

    if (cs == QLatin1String("utf-8") || cs == QLatin1String("utf8"))
        return QString::fromUtf8(bytes);

    if (cs == QLatin1String("euc-kr") || cs == QLatin1String("ks_c_5601-1987")
        || cs == QLatin1String("ks_c_5601-1989") || cs == QLatin1String("ksc5601")
        || cs == QLatin1String("ksc_5601") || cs == QLatin1String("korean")
        || cs == QLatin1String("iso-ir-149") || cs == QLatin1String("csksc56011987")
        || cs == QLatin1String("cp949") || cs == QLatin1String("ms949")
        || cs == QLatin1String("x-windows-949")) {
        // windows-949 (UHC) is the WHATWG superset of EUC-KR / KS C 5601-1987 (note: ICU "CP949" is IBM-949, not UHC!).
        QStringDecoder uhc("windows-949");
        if (uhc.isValid())
            return uhc.decode(bytes);
        QStringDecoder ks("ks_c_5601-1987");
        if (ks.isValid())
            return ks.decode(bytes);
        QStringDecoder euckr("EUC-KR");
        if (euckr.isValid())
            return euckr.decode(bytes);
    }

    if (cs == QLatin1String("iso-8859-1") || cs == QLatin1String("latin1")
        || cs == QLatin1String("latin-1") || cs == QLatin1String("l1")
        || cs == QLatin1String("iso_8859-1") || cs == QLatin1String("windows-1252")
        || cs == QLatin1String("cp1252")) {
        QStringDecoder w1252("Windows-1252");
        return w1252.isValid() ? w1252.decode(bytes) : QString::fromLatin1(bytes);
    }

    const QByteArray lookup = cs.toLatin1();
    QStringDecoder dec(lookup.constData());
    if (dec.isValid())
        return dec.decode(bytes);

    QStringDecoder utf8(QStringDecoder::Utf8);
    const QString u = utf8.decode(bytes);
    if (!utf8.hasError())
        return u;
    return QString::fromLatin1(bytes);
}

QString extractCharsetParam(const QString &contentType)
{
    static const QRegularExpression csRe(
        QStringLiteral("charset\\s*=\\s*(?:\"([^\"]+)\"|([^\\s;]+))"),
        QRegularExpression::CaseInsensitiveOption);
    const auto m = csRe.match(contentType);
    if (!m.hasMatch())
        return {};
    return (!m.captured(1).isEmpty() ? m.captured(1) : m.captured(2)).trimmed();
}

QString decodeRfc2047(const QString &input)
{
    if (!input.contains(QLatin1String("=?")))
        return input;
    // RFC 2047 §6.2: collapse whitespace solely between adjacent encoded-words.
    static const QRegularExpression betweenRe(QStringLiteral("\\?=\\s+=\\?"));
    QString s = input;
    s.replace(betweenRe, QStringLiteral("?==?"));

    static const QRegularExpression wordRe(QStringLiteral("=\\?([^?\\s]+)\\?([BbQq])\\?([^?\\s]*)\\?="));
    QString out;
    qsizetype pos = 0;
    QString pendingCharset;
    QByteArray pendingBytes;
    auto flushPending = [&] {
        if (!pendingBytes.isEmpty()) {
            out += decodeCharsetBytes(pendingBytes, pendingCharset);
            pendingBytes.clear();
            pendingCharset.clear();
        }
    };
    auto it = wordRe.globalMatch(s);
    while (it.hasNext()) {
        const auto m = it.next();
        if (m.capturedStart() > pos) {
            flushPending();
            out += s.mid(pos, m.capturedStart() - pos);
        }
        const QString charset = m.captured(1).toLower();
        const QString enc = m.captured(2).toUpper();
        const QByteArray payload = m.captured(3).toLatin1();
        const QByteArray raw = (enc == QLatin1String("B"))
            ? QByteArray::fromBase64(payload)
            : decodeQuotedPrintableBytes(payload, true);
        if (!pendingBytes.isEmpty() && pendingCharset == charset) {
            pendingBytes.append(raw);
        } else {
            flushPending();
            pendingCharset = charset;
            pendingBytes = raw;
        }
        pos = m.capturedEnd();
    }
    flushPending();
    out += s.mid(pos);
    return out;
}

QByteArray decodeBodyBytes(const QByteArray &body, const QString &encoding)
{
    const QString enc = encoding.trimmed().toLower();
    if (enc == QLatin1String("base64")) {
        QByteArray compact;
        compact.reserve(body.size());
        for (char ch : body) {
            if (ch != '\r' && ch != '\n' && ch != ' ' && ch != '\t')
                compact.append(ch);
        }
        return QByteArray::fromBase64(compact);
    }
    if (enc == QLatin1String("quoted-printable"))
        return decodeQuotedPrintableBytes(body, false);
    return body;
}

QString decodeBodyTransfer(const QByteArray &body, const QString &encoding, const QString &charset)
{
    const QByteArray bytes = decodeBodyBytes(body, encoding);
    return decodeCharsetBytes(bytes, charset);
}

QString extractFilenameParam(const QString &dispHeader, const QString &ctHeader)
{
    auto pickFrom = [](const QString &hdr, const QString &param) -> QString {
        // RFC 5987 extended parameter: filename*=CHARSET'lang'percent%20encoded
        const QRegularExpression extRe(
            param + QStringLiteral("\\*\\s*=\\s*([^';\\s]*)'[^']*'([^;\\r\\n]+)"),
            QRegularExpression::CaseInsensitiveOption);
        const auto em = extRe.match(hdr);
        if (em.hasMatch()) {
            const QString extCharset = em.captured(1).trimmed();
            const QByteArray raw = QByteArray::fromPercentEncoding(em.captured(2).trimmed().toLatin1());
            return decodeCharsetBytes(raw, extCharset);
        }
        const QRegularExpression re(
            param + QStringLiteral("\\s*=\\s*(?:\"([^\"]+)\"|([^\\s;]+))"),
            QRegularExpression::CaseInsensitiveOption);
        const auto m = re.match(hdr);
        if (m.hasMatch())
            return decodeRfc2047(!m.captured(1).isEmpty() ? m.captured(1) : m.captured(2));
        return {};
    };
    QString raw = pickFrom(dispHeader, QStringLiteral("filename"));
    if (raw.isEmpty())
        raw = pickFrom(ctHeader, QStringLiteral("name"));
    raw = raw.trimmed();
    raw.replace(QLatin1Char('\\'), QLatin1Char('/'));
    raw = QFileInfo(raw).fileName();
    raw.remove(QChar(0));
    raw.remove(QLatin1Char('\r'));
    raw.remove(QLatin1Char('\n'));
    while (raw.startsWith(QLatin1Char('.')))
        raw.remove(0, 1);
    if (raw.isEmpty() || raw == QLatin1String(".") || raw == QLatin1String(".."))
        return {};
    return raw.left(180);
}

QString stripHtmlToPlain(const QString &html)
{
    static const QRegularExpression styleScriptRe(
        QStringLiteral("<(style|script)\\b[^>]*>.*?</\\1>"),
        QRegularExpression::CaseInsensitiveOption | QRegularExpression::DotMatchesEverythingOption);
    static const QRegularExpression blockBreakRe(
        QStringLiteral("<(?:br\\s*/?|/(?:p|div|tr|li|h[1-6]|blockquote))>"),
        QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression tagRe(QStringLiteral("<[^>]+>"));
    static const QRegularExpression entityRe(QStringLiteral("&(nbsp|lt|gt|quot|apos|#39|amp);"),
                                             QRegularExpression::CaseInsensitiveOption);
    static const QRegularExpression blankRe(QStringLiteral("\\n{3,}"));

    QString s = html;
    s.remove(styleScriptRe);
    s.replace(blockBreakRe, QStringLiteral("\n"));
    s.remove(tagRe);

    QString out;
    out.reserve(s.size());
    qsizetype pos = 0;
    auto it = entityRe.globalMatch(s);
    while (it.hasNext()) {
        const auto m = it.next();
        out += s.mid(pos, m.capturedStart() - pos);
        const QString name = m.captured(1).toLower();
        if (name == QLatin1String("nbsp")) out += QLatin1Char(' ');
        else if (name == QLatin1String("lt")) out += QLatin1Char('<');
        else if (name == QLatin1String("gt")) out += QLatin1Char('>');
        else if (name == QLatin1String("quot")) out += QLatin1Char('"');
        else if (name == QLatin1String("apos") || name == QLatin1String("#39")) out += QLatin1Char('\'');
        else if (name == QLatin1String("amp")) out += QLatin1Char('&');
        pos = m.capturedEnd();
    }
    out += s.mid(pos);
    out.replace(blankRe, QStringLiteral("\n\n"));
    return out.trimmed();
}

QList<QPair<QString, QByteArray>> parseHeaderListBytes(const QByteArray &headBlock)
{
    QList<QPair<QString, QByteArray>> out;
    const QList<QByteArray> lines = headBlock.split('\n');
    for (const QByteArray &line : lines) {
        if ((line.startsWith(' ') || line.startsWith('\t')) && !out.isEmpty()) {
            out.last().second.append(' ');
            out.last().second.append(line.trimmed());
            continue;
        }
        const qsizetype colon = line.indexOf(':');
        if (colon > 0) {
            const QString key = QString::fromLatin1(line.left(colon)).trimmed().toLower();
            const QByteArray val = line.mid(colon + 1).trimmed();
            if (!key.isEmpty())
                out.append({key, val});
        }
    }
    return out;
}

QHash<QString, QByteArray> parseHeaderBlockBytes(const QByteArray &headBlock)
{
    QHash<QString, QByteArray> headers;
    for (const auto &[k, v] : parseHeaderListBytes(headBlock))
        headers[k] = v;
    return headers;
}

QString decodeHeaderValue(const QByteArray &rawVal, const QString &fallbackCharset)
{
    if (rawVal.contains("=?"))
        return decodeRfc2047(QString::fromLatin1(rawVal));
    // Raw unencoded 8-bit header value: decode via UTF-8 if valid, else message charset / Latin-1.
    QStringDecoder utf8(QStringDecoder::Utf8);
    const QString u = utf8.decode(rawVal);
    if (!utf8.hasError())
        return u;
    return decodeCharsetBytes(rawVal, fallbackCharset);
}

QString extractMimeBody(const QByteArray &rawBody, const QString &contentType, const QString &transferEnc,
                        const QString &attDir = QString(), QVariantList *outAttachments = nullptr, int depth = 0)
{
    const QString ctLower = contentType.toLower();
    if (depth < 6 && ctLower.contains(QLatin1String("multipart/"))) {
        static const QRegularExpression boundaryRe(
            QStringLiteral("boundary\\s*=\\s*(?:\"([^\"]+)\"|([^\\s;]+))"),
            QRegularExpression::CaseInsensitiveOption);
        const auto bm = boundaryRe.match(contentType);
        const QByteArray boundary = (bm.hasMatch()
            ? (!bm.captured(1).isEmpty() ? bm.captured(1) : bm.captured(2))
            : QString()).toLatin1();
        if (!boundary.isEmpty()) {
            const QByteArray delim = QByteArray("--") + boundary;
            const QByteArray closeDelim = delim + QByteArray("--");
            QString plainBest;
            QString fallbackBest;
            const QList<QByteArray> lines = rawBody.split('\n');
            bool inPart = false;
            QByteArray curPart;
            int partsSeen = 0;

            auto saveAttachmentPart = [&](const QByteArray &pBody, const QString &pct, const QString &pDisp, const QString &pEnc) {
                if (!outAttachments || attDir.isEmpty() || outAttachments->size() >= 16)
                    return;
                QString fname = extractFilenameParam(pDisp, pct);
                fname.remove(QChar(0));
                fname.replace(QLatin1Char('\\'), QLatin1Char('/'));
                fname = QFileInfo(fname).fileName().trimmed();
                while (fname.startsWith(QLatin1Char('.')))
                    fname.remove(0, 1);
                const QString mime = pct.section(QLatin1Char(';'), 0, 0).trimmed().toLower();
                if (fname.isEmpty() || fname == QLatin1String(".") || fname == QLatin1String("..")) {
                    const QString ext = QMimeDatabase().mimeTypeForName(mime).preferredSuffix();
                    fname = QStringLiteral("attachment-%1%2").arg(outAttachments->size() + 1).arg(ext.isEmpty() ? QString() : (QLatin1Char('.') + ext));
                }
                const QByteArray bytes = decodeBodyBytes(pBody, pEnc);
                if (bytes.isEmpty() || bytes.size() > 25 * 1024 * 1024)
                    return;
                if (!QDir().mkpath(attDir))
                    return;
                QString dest = attDir + QLatin1Char('/') + fname;
                if (QFileInfo::exists(dest)) {
                    const QFileInfo fi(fname);
                    const QString stem = fi.completeBaseName();
                    const QString ext = fi.suffix();
                    for (int n = 2; QFileInfo::exists(dest) && n < 1000; ++n) {
                        dest = attDir + QLatin1Char('/') + (ext.isEmpty()
                            ? QStringLiteral("%1 %2").arg(stem).arg(n)
                            : QStringLiteral("%1 %2.%3").arg(stem).arg(n).arg(ext));
                    }
                }
                QSaveFile sf(dest);
                if (!sf.open(QIODevice::WriteOnly))
                    return;
                sf.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
                if (sf.write(bytes) != bytes.size()) {
                    sf.cancelWriting();
                    return;
                }
                if (!sf.commit())
                    return;
                outAttachments->append(QVariantMap{
                    {QStringLiteral("name"), QFileInfo(dest).fileName()},
                    {QStringLiteral("path"), dest},
                    {QStringLiteral("size"), qint64(bytes.size())},
                    {QStringLiteral("mimeType"), mime.isEmpty() ? QStringLiteral("application/octet-stream") : mime},
                });
            };

            auto flushPart = [&] {
                if (!inPart || curPart.trimmed().isEmpty() || partsSeen >= 64)
                    return;
                ++partsSeen;
                const qsizetype sep = curPart.indexOf("\n\n");
                const QByteArray pHead = sep >= 0 ? curPart.left(sep) : QByteArray();
                const QByteArray pBody = sep >= 0 ? curPart.mid(sep + 2) : curPart;
                const QHash<QString, QByteArray> ph = parseHeaderBlockBytes(pHead);
                const QString pDisp = QString::fromLatin1(ph.value(QStringLiteral("content-disposition")));
                const QString disp = pDisp.toLower();
                const QString pct = QString::fromLatin1(ph.value(QStringLiteral("content-type"), QByteArray("text/plain")));
                const QString pctLower = pct.toLower();
                const QString pEnc = QString::fromLatin1(ph.value(QStringLiteral("content-transfer-encoding")));
                const bool isExplicitAttachment = disp.startsWith(QLatin1String("attachment"));
                const bool isNamedBinary = !pctLower.contains(QLatin1String("text/"))
                    && !pctLower.contains(QLatin1String("multipart/"))
                    && !extractFilenameParam(pDisp, pct).isEmpty();
                if (isExplicitAttachment || isNamedBinary) {
                    saveAttachmentPart(pBody, pct, pDisp, pEnc);
                    return;
                }
                if (!pctLower.contains(QLatin1String("text/")) && !pctLower.contains(QLatin1String("multipart/")))
                    return;
                const QString extracted = extractMimeBody(
                    pBody, pct, pEnc, attDir, outAttachments, depth + 1);
                if (extracted.trimmed().isEmpty())
                    return;
                if (pctLower.contains(QLatin1String("text/plain")) && plainBest.isEmpty())
                    plainBest = extracted;
                else if (fallbackBest.isEmpty())
                    fallbackBest = extracted;
            };

            for (const QByteArray &line : lines) {
                if (line == closeDelim) {
                    flushPart();
                    break;
                }
                if (line == delim) {
                    flushPart();
                    curPart.clear();
                    inPart = true;
                    continue;
                }
                if (inPart) {
                    if (!curPart.isEmpty())
                        curPart.append('\n');
                    curPart.append(line);
                }
            }
            if (!plainBest.isEmpty())
                return plainBest;
            if (!fallbackBest.isEmpty())
                return fallbackBest;
        }
    }
    const QString charset = extractCharsetParam(contentType);
    const QString decoded = decodeBodyTransfer(rawBody, transferEnc, charset);
    if (ctLower.contains(QLatin1String("text/html")))
        return stripHtmlToPlain(decoded);
    return decoded;
}

QString formatMailDateLabel(const QDateTime &dt)
{
    const QDateTime local = dt.toLocalTime();
    if (local.date() == QDate::currentDate())
        return kitFormatTimeShort(local.time());
    return kitFormatShortDate(local.date());
}

QVariantMap parseRfc5322Message(const QByteArray &rawBytes, const QString &mailbox, const QString &accountName, const QString &attachmentsRoot, const QString &accountId)
{
    QByteArray norm = rawBytes;
    norm.replace("\r\n", "\n");
    const qsizetype sep = norm.indexOf("\n\n");
    const QByteArray headBlock = sep >= 0 ? norm.left(sep) : norm;
    const QByteArray rawBody = sep >= 0 ? norm.mid(sep + 2) : QByteArray();

    const QList<QPair<QString, QByteArray>> orderedHeaders = parseHeaderListBytes(headBlock);
    QHash<QString, QByteArray> headers;
    for (const auto &[k, v] : orderedHeaders)
        headers[k] = v;

    const QString ctHeader = QString::fromLatin1(headers.value(QStringLiteral("content-type"), QByteArray("text/plain")));
    const QString msgCharset = extractCharsetParam(ctHeader);

    const QString fromRaw = decodeHeaderValue(headers.value(QStringLiteral("from")), msgCharset);
    QString sender = fromRaw;
    QString fromAddr = fromRaw;
    static const QRegularExpression angleRe(QStringLiteral("^(.*)<([^>]+)>"));
    const auto m = angleRe.match(fromRaw);
    if (m.hasMatch()) {
        sender = m.captured(1).trimmed().remove(QLatin1Char('"'));
        fromAddr = m.captured(2).trimmed();
        if (sender.isEmpty())
            sender = fromAddr;
    }
    if (sender.isEmpty())
        sender = QCoreApplication::translate("Ambrosia", "Unknown Sender");

    QDateTime dt = QDateTime::fromString(QString::fromLatin1(headers.value(QStringLiteral("date"))), Qt::RFC2822Date);
    if (!dt.isValid())
        dt = QDateTime::currentDateTime();
    const qint64 ts = dt.toSecsSinceEpoch();

    const QString msgUuid = QUuid::createUuid().toString(QUuid::WithoutBraces);
    const QString decodedSubj = decodeHeaderValue(headers.value(QStringLiteral("subject")), msgCharset).trimmed();
    const QString subject = decodedSubj.isEmpty() ? QCoreApplication::translate("Ambrosia", "(No Subject)") : decodedSubj;
    QVariantList attachments;
    const QString msgAttDir = attachmentsRoot.isEmpty() ? QString() : (attachmentsRoot + QLatin1Char('/') + msgUuid);
    const QString body = extractMimeBody(
        rawBody,
        ctHeader,
        QString::fromLatin1(headers.value(QStringLiteral("content-transfer-encoding"))),
        msgAttDir,
        &attachments);

    QVariantMap msg;
    msg[QStringLiteral("id")] = msgUuid;
    msg[QStringLiteral("mailbox")] = mailbox.isEmpty() ? QStringLiteral("inbox") : mailbox;
    msg[QStringLiteral("sender")] = sender;
    msg[QStringLiteral("from")] = fromAddr.isEmpty() ? sender : fromAddr;
    msg[QStringLiteral("to")] = decodeHeaderValue(headers.value(QStringLiteral("to")), msgCharset);
    msg[QStringLiteral("cc")] = decodeHeaderValue(headers.value(QStringLiteral("cc")), msgCharset);
    msg[QStringLiteral("subject")] = subject;
    msg[QStringLiteral("body")] = body;
    msg[QStringLiteral("preview")] = body.simplified().left(140);
    msg[QStringLiteral("timestamp")] = ts;
    msg[QStringLiteral("dateLabel")] = formatMailDateLabel(dt);
    msg[QStringLiteral("read")] = false;
    msg[QStringLiteral("flagged")] = false;
    msg[QStringLiteral("account")] = accountName.isEmpty() ? QStringLiteral("On My Computer") : accountName;
    if (!accountId.isEmpty())
        msg[QStringLiteral("accountId")] = accountId;
    const QString rfcMsgId = QString::fromLatin1(headers.value(QStringLiteral("message-id"))).trimmed();
    if (!rfcMsgId.isEmpty())
        msg[QStringLiteral("messageId")] = rfcMsgId;
    const QString unsub = ambrosia::mail::parseListUnsubscribe(QString::fromLatin1(headers.value(QStringLiteral("list-unsubscribe"))));
    if (!unsub.isEmpty())
        msg[QStringLiteral("listUnsubscribe")] = unsub;
    // Keep all message headers in message order within a 64 KiB total cap
    // (never truncating arbitrarily at 32 QHash buckets).
    QVariantMap customHdrs;
    int totalBytes = 0;
    constexpr int kMaxHeadersBytes = 65536;
    for (const auto &[key, rawVal] : orderedHeaders) {
        const QString val = decodeHeaderValue(rawVal, msgCharset).trimmed().left(1024);
        if (val.isEmpty())
            continue;
        const int cost = key.size() + val.size();
        if (totalBytes + cost > kMaxHeadersBytes)
            break;
        customHdrs.insert(key, val);
        totalBytes += cost;
    }
    if (!customHdrs.isEmpty())
        msg[QStringLiteral("headers")] = customHdrs;
    if (!attachments.isEmpty())
        msg[QStringLiteral("attachments")] = attachments;
    return msg;
}
} // namespace

static bool looksLikeRfc5322Block(const QByteArray &raw)
{
    if (raw.isEmpty() || raw.contains('\0'))
        return false;
    QByteArray norm = raw.left(8192);
    norm.replace("\r\n", "\n");
    const qsizetype sep = norm.indexOf("\n\n");
    const QByteArray head = sep >= 0 ? norm.left(sep) : norm;
    static const QRegularExpression hdrRe(QStringLiteral("^(From|To|Cc|Bcc|Subject|Date|Message-ID|Received|MIME-Version|Content-Type|Return-Path|Delivered-To|Reply-To|Sender):"),
                                          QRegularExpression::CaseInsensitiveOption);
    for (const QByteArray &line : head.split('\n')) {
        if (hdrRe.match(QString::fromLatin1(line)).hasMatch())
            return true;
    }
    return false;
}

QString MailStore::importEmlFile(const QString &path, const QString &mailbox)
{
    auto setErr = [&](const QString &err) {
        if (m_lastImportError != err) {
            m_lastImportError = err;
            Q_EMIT lastImportErrorChanged();
        }
    };
    setErr(QString());
    const QUrl u(path);
    const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? path : QString());
    const QFileInfo fi(local);
    const QString displayName = fi.fileName().isEmpty() ? path : fi.fileName();
    if (local.isEmpty() || !fi.isFile()) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” could not be read.").arg(displayName));
        return {};
    }
    constexpr qint64 kMaxEmlBytes = 32ll << 20;
    if (fi.size() == 0) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is empty and contains no email message.").arg(displayName));
        return {};
    }
    if (fi.size() > kMaxEmlBytes) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is too large to import into Mail.").arg(displayName));
        return {};
    }
    QFile f(local);
    if (!f.open(QIODevice::ReadOnly)) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” could not be read.").arg(displayName));
        return {};
    }
    const QByteArray raw = f.read(kMaxEmlBytes + 1);
    if (raw.size() > kMaxEmlBytes) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is too large to import into Mail.").arg(displayName));
        return {};
    }
    if (raw.trimmed().isEmpty()) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is empty and contains no email message.").arg(displayName));
        return {};
    }
    if (!looksLikeRfc5322Block(raw)) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” isn’t a valid email message.").arg(displayName));
        return {};
    }
    const QString targetBox = (mailbox == QLatin1String("all") || mailbox == QLatin1String("vip") || mailbox == QLatin1String("flagged") || mailbox.isEmpty())
        ? QStringLiteral("inbox")
        : mailbox;
    const QString accName = m_accounts.isEmpty() ? QStringLiteral("On My Computer") : m_accounts.first().toMap().value(QStringLiteral("name")).toString();
    const QString accId = m_accounts.isEmpty() ? QString() : m_accounts.first().toMap().value(QStringLiteral("id")).toString();
    QVariantMap msg = parseRfc5322Message(raw, targetBox, accName, m_dir + QStringLiteral("/attachments"), accId);
    msg[QStringLiteral("category")] = classifyCategory(msg.value(QStringLiteral("from")).toString(), msg.value(QStringLiteral("subject")).toString());
    m_messages.append(msg);
    if (!save()) {
        m_messages.removeLast();
        setErr(QCoreApplication::translate("Ambrosia", "The imported message from “%1” could not be saved.").arg(displayName));
        return {};
    }
    Q_EMIT changed();
    return msg.value(QStringLiteral("id")).toString();
}

int MailStore::importMboxFile(const QString &path, const QString &mailbox)
{
    auto setErr = [&](const QString &err) {
        if (m_lastImportError != err) {
            m_lastImportError = err;
            Q_EMIT lastImportErrorChanged();
        }
    };
    setErr(QString());
    const QUrl u(path);
    const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? path : QString());
    const QFileInfo fi(local);
    const QString displayName = fi.fileName().isEmpty() ? path : fi.fileName();
    if (local.isEmpty() || !fi.isFile()) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” could not be read.").arg(displayName));
        return 0;
    }
    constexpr qint64 kMaxMboxBytes = 64ll << 20;
    if (fi.size() == 0) {
        setErr(QCoreApplication::translate("Ambrosia", "No valid Mail messages were found in “%1”.").arg(displayName));
        return 0;
    }
    if (fi.size() > kMaxMboxBytes) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is too large to import into Mail.").arg(displayName));
        return 0;
    }
    QFile f(local);
    if (!f.open(QIODevice::ReadOnly)) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” could not be read.").arg(displayName));
        return 0;
    }
    QByteArray raw = f.read(kMaxMboxBytes + 1);
    if (raw.size() > kMaxMboxBytes) {
        setErr(QCoreApplication::translate("Ambrosia", "The file “%1” is too large to import into Mail.").arg(displayName));
        return 0;
    }
    if (raw.contains('\0')) {
        setErr(QCoreApplication::translate("Ambrosia", "No valid Mail messages were found in “%1”.").arg(displayName));
        return 0;
    }
    raw.replace("\r\n", "\n");
    const QString targetBox = (mailbox == QLatin1String("all") || mailbox == QLatin1String("vip") || mailbox == QLatin1String("flagged") || mailbox.isEmpty())
        ? QStringLiteral("inbox")
        : mailbox;
    const QString accName = m_accounts.isEmpty() ? QStringLiteral("On My Computer") : m_accounts.first().toMap().value(QStringLiteral("name")).toString();
    const QString accId = m_accounts.isEmpty() ? QString() : m_accounts.first().toMap().value(QStringLiteral("id")).toString();

    QList<QByteArray> chunks;
    QByteArray cur;
    constexpr int kMaxMboxMessages = 10000;
    for (const QByteArray &line : raw.split('\n')) {
        if (line.startsWith("From ") && !cur.trimmed().isEmpty()) {
            if (looksLikeRfc5322Block(cur))
                chunks.append(cur);
            cur.clear();
            if (chunks.size() >= kMaxMboxMessages)
                break;
            continue;
        }
        if (line.startsWith("From ") && cur.isEmpty())
            continue;
        if (line.startsWith(">From "))
            cur.append(line.mid(1));
        else
            cur.append(line);
        cur.append('\n');
    }
    if (!cur.trimmed().isEmpty() && chunks.size() < kMaxMboxMessages && looksLikeRfc5322Block(cur))
        chunks.append(cur);

    if (chunks.isEmpty()) {
        setErr(QCoreApplication::translate("Ambrosia", "No valid Mail messages were found in “%1”.").arg(displayName));
        return 0;
    }

    const QVariantList prev = m_messages;
    int added = 0;
    for (const QByteArray &chunk : chunks) {
        QVariantMap msg = parseRfc5322Message(chunk, targetBox, accName, m_dir + QStringLiteral("/attachments"), accId);
        msg[QStringLiteral("category")] = classifyCategory(msg.value(QStringLiteral("from")).toString(), msg.value(QStringLiteral("subject")).toString());
        m_messages.append(msg);
        added++;
    }
    if (added > 0) {
        if (!save()) {
            m_messages = prev;
            return 0;
        }
        Q_EMIT changed();
    }
    return added;
}

QString MailStore::exportMailboxMbox(const QString &mailbox) const
{
    auto cleanHeader = [](QString s) {
        s.remove(QLatin1Char('\r'));
        s.remove(QLatin1Char('\n'));
        return s.trimmed();
    };
    const QVariantList list = filtered(mailbox, QStringLiteral("all"), QString(), false);
    QString out;
    for (const QVariant &v : list) {
        const QVariantMap m = v.toMap();
        const QString fromAddr = cleanHeader(m.value(QStringLiteral("from")).toString());
        const QString sender = cleanHeader(m.value(QStringLiteral("sender")).toString());
        const qint64 ts = m.value(QStringLiteral("timestamp")).toLongLong();
        const QDateTime dt = ts > 0 ? QDateTime::fromSecsSinceEpoch(ts).toUTC() : QDateTime::currentDateTimeUtc();
        const QString envFrom = fromAddr.isEmpty() ? QStringLiteral("unknown@ambrosia.local") : fromAddr;
        out += QStringLiteral("From %1 %2\n").arg(envFrom, dt.toString(QStringLiteral("ddd MMM dd hh:mm:ss yyyy")));
        const QString fromHeader = (!sender.isEmpty() && !fromAddr.isEmpty() && sender != fromAddr)
            ? QStringLiteral("%1 <%2>").arg(sender, fromAddr)
            : (!fromAddr.isEmpty() ? fromAddr : sender);
        out += QStringLiteral("From: %1\n").arg(fromHeader);
        const QString toHeader = cleanHeader(m.value(QStringLiteral("to")).toString());
        if (!toHeader.isEmpty())
            out += QStringLiteral("To: %1\n").arg(toHeader);
        const QString ccHeader = cleanHeader(m.value(QStringLiteral("cc")).toString());
        if (!ccHeader.isEmpty())
            out += QStringLiteral("Cc: %1\n").arg(ccHeader);
        out += QStringLiteral("Subject: %1\n").arg(cleanHeader(m.value(QStringLiteral("subject")).toString()));
        out += QStringLiteral("Date: %1\n").arg(dt.toString(Qt::RFC2822Date));
        out += QStringLiteral("Content-Type: text/plain; charset=UTF-8\n");
        out += QStringLiteral("Message-ID: <%1@ambrosia.local>\n\n").arg(cleanHeader(m.value(QStringLiteral("id")).toString()));
        QString body = m.value(QStringLiteral("body")).toString();
        body.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
        for (const QString &line : body.split(QLatin1Char('\n'))) {
            if (line.startsWith(QLatin1String("From ")))
                out += QLatin1Char('>') + line + QLatin1Char('\n');
            else
                out += line + QLatin1Char('\n');
        }
        out += QLatin1Char('\n');
    }
    return out;
}
