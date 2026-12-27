#include "store.h"
#include "smtp_url.h"
#include "unsubscribe.h"
#include "../../kit/clock.h"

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
#include <QTemporaryFile>
#include <QTimer>
#include <QUrl>
#include <QUuid>

#include <algorithm>
#include <cstring>
#include <functional>

MailStore *MailStore::s_instance = nullptr;

MailStore::MailStore(const QString &dataDir, QObject *parent)
    : QObject(parent)
    , m_dir(dataDir)
{
    s_instance = this;
    QDir().mkpath(m_dir);
    m_msgFile = m_dir + QStringLiteral("/messages.json");
    m_vipsFile = m_dir + QStringLiteral("/vips.json");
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
    QFile f(m_vipsFile);
    if (!QFileInfo(m_vipsFile).isFile() || !f.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(4 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return;
    const QJsonArray arr = doc.array();
    for (const QJsonValue &v : arr) {
        const QString k = normalizeVipKey(v.toString());
        if (!k.isEmpty() && !m_vips.contains(k))
            m_vips.append(k);
    }
}

bool MailStore::saveVips()
{
    QJsonArray arr;
    for (const QString &k : m_vips)
        arr.append(k);
    QSaveFile f(m_vipsFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QStringLiteral("Couldn’t save VIP senders (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QStringLiteral("Couldn’t save VIP senders (%1). Check disk space and permissions.").arg(f.errorString()));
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
    Q_EMIT changed();
}

void MailStore::load()
{
    QFile f(m_msgFile);
    if (!QFileInfo(m_msgFile).isFile() || !f.open(QIODevice::ReadOnly))
        return;
    const QByteArray raw = f.read(64 << 20);
    if (raw == m_lastMsgBytes && !m_messages.isEmpty())
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return;
    m_lastMsgBytes = raw;
    m_messages.clear();
    for (const QJsonValue &v : doc.array()) {
        if (v.isObject())
            m_messages.append(v.toObject().toVariantMap());
    }
}

bool MailStore::save()
{
    QJsonArray arr;
    for (const QVariant &v : m_messages)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    const QByteArray raw = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    QSaveFile f(m_msgFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QStringLiteral("Couldn’t save mail store (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(raw) != raw.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QStringLiteral("Couldn’t save mail store (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    m_lastMsgBytes = raw;
    return true;
}

void MailStore::loadAccounts()
{
    QFile f(m_accFile);
    if (!QFileInfo(m_accFile).isFile() || !f.open(QIODevice::ReadOnly))
        return;
    QJsonParseError err{};
    const QJsonDocument doc = QJsonDocument::fromJson(f.read(4 << 20), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return;
    m_accounts.clear();
    for (const QJsonValue &v : doc.array()) {
        if (v.isObject())
            m_accounts.append(v.toObject().toVariantMap());
    }
}

bool MailStore::saveAccounts()
{
    QJsonArray arr;
    for (const QVariant &v : m_accounts)
        arr.append(QJsonObject::fromVariantMap(v.toMap()));
    QSaveFile f(m_accFile);
    if (!f.open(QIODevice::WriteOnly)) {
        Q_EMIT saveError(QStringLiteral("Couldn’t save mail accounts (%1). Check disk space and permissions.").arg(f.errorString()));
        return false;
    }
    const QByteArray payload = QJsonDocument(arr).toJson(QJsonDocument::Indented);
    f.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (f.write(payload) != payload.size() || !f.commit()) {
        f.cancelWriting();
        Q_EMIT saveError(QStringLiteral("Couldn’t save mail accounts (%1). Check disk space and permissions.").arg(f.errorString()));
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

void MailStore::seedWelcomeIfEmpty()
{
    if (!m_messages.isEmpty())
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
        m[QStringLiteral("account")] = QStringLiteral("On My Mac");
        return m;
    };

    m_messages.append(make(
        QStringLiteral("Ambrosia"),
        QStringLiteral("welcome@ambrosia.local"),
        QStringLiteral("Welcome to Mail"),
        QStringLiteral("Add an IMAP / SMTP account from Mail ▸ Add Account… to sync your inbox and send messages directly from Ambrosia Mail.\n\nMessages are automatically sorted into Primary, Transactions, Updates, and Promotions categories."),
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
    QVariantList out;
    for (const QVariant &v : m_messages) {
        const QVariantMap m = v.toMap();
        const QString mb = m.value(QStringLiteral("mailbox")).toString();
        bool matchBox = false;
        if (mailbox == QLatin1String("flagged"))
            matchBox = m.value(QStringLiteral("flagged")).toBool() && mb != QLatin1String("trash");
        else if (mailbox == QLatin1String("vip"))
            matchBox = (isVip(m.value(QStringLiteral("from")).toString()) || isVip(m.value(QStringLiteral("sender")).toString()))
                && mb != QLatin1String("trash") && mb != QLatin1String("junk");
        else if (mailbox == QLatin1String("unread"))
            matchBox = !m.value(QStringLiteral("read")).toBool() && mb == QLatin1String("inbox");
        else if (mailbox.startsWith(QLatin1String("account:")))
            matchBox = m.value(QStringLiteral("account")).toString() == mailbox.mid(8) && mb != QLatin1String("trash");
        else
            matchBox = (mb == mailbox);

        if (!matchBox)
            continue;
        if (mailbox == QLatin1String("inbox") && !category.isEmpty() && category != QLatin1String("all")) {
            if (m.value(QStringLiteral("category")).toString() != category)
                continue;
        }
        if (unreadOnly && m.value(QStringLiteral("read")).toBool())
            continue;
        if (!tokens.isEmpty()) {
            const QString sender = m.value(QStringLiteral("sender")).toString().toLower();
            const QString from = m.value(QStringLiteral("from")).toString().toLower();
            const QString to = m.value(QStringLiteral("to")).toString().toLower();
            const QString cc = m.value(QStringLiteral("cc")).toString().toLower();
            const QString subject = m.value(QStringLiteral("subject")).toString().toLower();
            const QString body = m.value(QStringLiteral("body")).toString().toLower();
            const QVariantList attachments = m.value(QStringLiteral("attachments")).toList();
            const bool isRead = m.value(QStringLiteral("read")).toBool();
            const bool isFlagged = m.value(QStringLiteral("flagged")).toBool();
            const bool vipMatch = isVip(from) || isVip(sender);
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
                    hit = val.isEmpty() || sender.contains(val) || from.contains(val);
                } else if (tok.startsWith(QLatin1String("to:"))) {
                    const QString val = tok.mid(3);
                    hit = val.isEmpty() || to.contains(val) || cc.contains(val);
                } else if (tok.startsWith(QLatin1String("cc:"))) {
                    const QString val = tok.mid(3);
                    hit = val.isEmpty() || cc.contains(val);
                } else if (tok.startsWith(QLatin1String("subject:"))) {
                    const QString val = tok.mid(8);
                    hit = val.isEmpty() || subject.contains(val);
                } else if (tok == QLatin1String("is:unread")) {
                    hit = !isRead;
                } else if (tok == QLatin1String("is:read")) {
                    hit = isRead;
                } else if (tok == QLatin1String("is:flagged")) {
                    hit = isFlagged;
                } else if (tok == QLatin1String("is:unflagged")) {
                    hit = !isFlagged;
                } else if (tok == QLatin1String("is:vip")) {
                    hit = vipMatch;
                } else if (tok == QLatin1String("has:attachment") || tok == QLatin1String("has:attachments")) {
                    hit = !attachments.isEmpty();
                } else {
                    hit = sender.contains(tok) || from.contains(tok) || to.contains(tok)
                        || cc.contains(tok) || subject.contains(tok) || body.contains(tok);
                    if (!hit && !attachments.isEmpty()) {
                        for (const QVariant &av : attachments) {
                            const QString attName = av.typeId() == QMetaType::QVariantMap
                                ? av.toMap().value(QStringLiteral("name")).toString().toLower()
                                : av.toString().toLower();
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
        out.append(m);
    }
    std::sort(out.begin(), out.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("timestamp")).toLongLong() >
               b.toMap().value(QStringLiteral("timestamp")).toLongLong();
    });
    return out;
}

int MailStore::countFor(const QString &mailbox, bool unreadOnly) const
{
    int count = 0;
    for (const QVariant &v : m_messages) {
        const QVariantMap m = v.toMap();
        const QString mb = m.value(QStringLiteral("mailbox")).toString();
        bool match = false;
        if (mailbox == QLatin1String("flagged"))
            match = m.value(QStringLiteral("flagged")).toBool() && mb != QLatin1String("trash");
        else if (mailbox == QLatin1String("vip"))
            match = (isVip(m.value(QStringLiteral("from")).toString()) || isVip(m.value(QStringLiteral("sender")).toString()))
                && mb != QLatin1String("trash") && mb != QLatin1String("junk");
        else if (mailbox == QLatin1String("unread"))
            match = !m.value(QStringLiteral("read")).toBool() && mb == QLatin1String("inbox");
        else if (mailbox.startsWith(QLatin1String("account:")))
            match = m.value(QStringLiteral("account")).toString() == mailbox.mid(8) && mb != QLatin1String("trash");
        else
            match = (mb == mailbox);
        if (!match)
            continue;
        if (unreadOnly && m.value(QStringLiteral("read")).toBool())
            continue;
        count++;
    }
    return count;
}

QVariantMap MailStore::messageById(const QString &id) const
{
    for (const QVariant &v : m_messages) {
        const QVariantMap m = v.toMap();
        if (m.value(QStringLiteral("id")).toString() == id)
            return m;
    }
    return {};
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
            || (mailbox.startsWith(QLatin1String("account:")) && m.value(QStringLiteral("account")).toString() == mailbox.mid(8))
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
    for (int i = 0; i < m_messages.size(); ++i) {
        const QVariant prev = m_messages[i];
        QVariantMap m = prev.toMap();
        if (m.value(QStringLiteral("id")).toString() == id) {
            const bool permanent = m.value(QStringLiteral("mailbox")).toString() == QLatin1String("trash");
            if (permanent) {
                m_messages.removeAt(i);
            } else {
                m[QStringLiteral("mailbox")] = QStringLiteral("trash");
                m_messages[i] = m;
            }
            if (!save()) {
                if (permanent)
                    m_messages.insert(i, prev);
                else
                    m_messages[i] = prev;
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
    bool any = false;
    for (int i = m_messages.size() - 1; i >= 0; --i) {
        if (m_messages[i].toMap().value(QStringLiteral("mailbox")).toString() == QLatin1String("trash")) {
            m_messages.removeAt(i);
            any = true;
        }
    }
    if (any) {
        if (!save()) {
            m_messages = prev;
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
            : (!bcc.trimmed().isEmpty() ? bcc : QStringLiteral("(No Recipient)")));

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
    m[QStringLiteral("subject")] = subject.isEmpty() ? QStringLiteral("(No Subject)") : subject;
    m[QStringLiteral("body")] = body;
    m[QStringLiteral("preview")] = body.simplified().left(140);
    m[QStringLiteral("timestamp")] = now;
    m[QStringLiteral("dateLabel")] = QDateTime::fromSecsSinceEpoch(now).toString(QStringLiteral("M/d/yy"));
    m[QStringLiteral("read")] = true;
    m[QStringLiteral("flagged")] = false;
    m[QStringLiteral("account")] = acc.isEmpty() ? QStringLiteral("On My Mac") : acc.value(QStringLiteral("name")).toString();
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
        return QStringLiteral("Please enter a recipient address.");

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
            return QStringLiteral("The account selected for this message is no longer configured. Message kept in Drafts.");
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
                return QStringLiteral("Could not create temporary authentication config.");
            authCfg.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            QByteArray authPayload = QStringLiteral("user = \"%1:%2\"\n").arg(escCurl(cleanEmail), escCurl(pass)).toUtf8();
            const bool authOk = authCfg.write(authPayload) == authPayload.size() && authCfg.flush();
            if (!authPayload.isEmpty())
                ::explicit_bzero(authPayload.data(), size_t(authPayload.size()));
            if (!authOk)
                return QStringLiteral("Could not write temporary authentication config.");
            QProcess proc;
            QStringList args = {QStringLiteral("--silent"), QStringLiteral("--show-error"),
                                QStringLiteral("--ssl-reqd"),
                                QStringLiteral("--proto"), QStringLiteral("=smtp,smtps"),
                                QStringLiteral("--max-redirs"), QStringLiteral("0"),
                                QStringLiteral("--connect-timeout"), QStringLiteral("10"),
                                QStringLiteral("--max-time"), QStringLiteral("15"),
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
                return QStringLiteral("Please enter a valid recipient address.");
            args << QStringLiteral("--upload-file") << QStringLiteral("-");
            proc.start(QStringLiteral("curl"), args);
            if (!proc.waitForStarted(5000))
                return QStringLiteral("Could not start curl to send message.");
            proc.write(rawPayload);
            proc.closeWriteChannel();
            if (!proc.waitForFinished(15000)) {
                proc.kill();
                proc.waitForFinished(2000);
                return QStringLiteral("Timed out sending message.");
            }
            if (proc.exitStatus() != QProcess::NormalExit || proc.exitCode() != 0) {
                proc.setReadChannel(QProcess::StandardError);
                return QString::fromUtf8(proc.read(64 * 1024)).trimmed();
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
            Q_EMIT accountsChanged();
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
            return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("Couldn’t save mail accounts. Check disk space and permissions.")}};
        }
        Q_EMIT accountsChanged();
        return {{QStringLiteral("ok"), true}, {QStringLiteral("error"), QString()}};
    }
    return {{QStringLiteral("ok"), false}, {QStringLiteral("error"), QStringLiteral("Account not found.")}};
}

namespace {
QVariantMap parseRfc5322Message(const QString &raw, const QString &mailbox, const QString &accountName, const QString &attachmentsRoot, const QString &accountId = QString());
}

void MailStore::syncAll()
{
    if (m_syncing || m_accounts.isEmpty())
        return;
    m_syncing = true;
    m_statusText = QStringLiteral("Checking for Mail…");
    Q_EMIT syncingChanged();

    auto escCurl = [](QString s) {
        s.remove(QLatin1Char('\r'));
        s.remove(QLatin1Char('\n'));
        s.replace(QLatin1Char('\\'), QStringLiteral("\\\\"));
        s.replace(QLatin1Char('"'), QStringLiteral("\\\""));
        return s;
    };

    auto sanitizeError = [&escCurl](QString raw, const QString &password) {
        QString s = raw.trimmed();
        if (!password.isEmpty()) {
            s.replace(password, QStringLiteral("[redacted]"));
            const QString esc = escCurl(password);
            if (!esc.isEmpty() && esc != password)
                s.replace(esc, QStringLiteral("[redacted]"));
            const QString pct = QString::fromLatin1(QUrl::toPercentEncoding(password));
            if (!pct.isEmpty() && pct != password)
                s.replace(pct, QStringLiteral("[redacted]"));
        }
        const QStringList lines = s.split(QLatin1Char('\n'), Qt::SkipEmptyParts);
        return lines.isEmpty() ? QStringLiteral("Connection failed") : lines.first().trimmed().left(200);
    };

    auto parseUidValidity = [](const QString &statusOut) -> QString {
        static const QRegularExpression uvRe(QStringLiteral("UIDVALIDITY\\s+(\\d+)"), QRegularExpression::CaseInsensitiveOption);
        const auto m = uvRe.match(statusOut);
        return m.hasMatch() ? m.captured(1) : QString();
    };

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

    auto remaining = std::make_shared<int>(0);
    auto anyChanged = std::make_shared<bool>(false);
    auto accountsDirty = std::make_shared<bool>(false);
    auto errors = std::make_shared<QStringList>();
    auto addError = [errors](const QString &accLabel, const QString &reason) {
        const QString entry = accLabel + QStringLiteral(": ") + reason;
        if (!errors->contains(entry))
            errors->append(entry);
    };

    auto finishOne = [this, remaining, anyChanged, accountsDirty, errors]() {
        if (*remaining > 0)
            --(*remaining);
        if (*remaining == 0) {
            if (*accountsDirty) {
                saveAccounts();
                Q_EMIT accountsChanged();
            }
            if (*anyChanged) {
                if (save())
                    Q_EMIT changed();
            }
            m_syncing = false;
            m_statusText = errors->isEmpty() ? QString() : errors->first();
            Q_EMIT syncingChanged();
            if (!errors->isEmpty())
                Q_EMIT syncError(errors->join(QStringLiteral(" · ")));
        }
    };

    // Helper to launch an async curl process with timeout & auth-cfg wipe.
    auto runCurlAsync = [this](const QStringList &args, const QByteArray &authCfg, int timeoutMs,
                               std::function<void(bool ok, const QString &stdoutStr, const QString &errStr)> cb) {
        auto done = std::make_shared<bool>(false);
        auto *proc = new QProcess(this);
        auto *timer = new QTimer(proc);
        timer->setSingleShot(true);
        connect(timer, &QTimer::timeout, proc, [proc, done, cb]() {
            if (*done)
                return;
            *done = true;
            proc->kill();
            proc->deleteLater();
            cb(false, QString(), QStringLiteral("Timed out contacting server"));
        });
        connect(proc, &QProcess::errorOccurred, this, [proc, timer, done, cb](QProcess::ProcessError err) {
            if (err != QProcess::FailedToStart || *done)
                return;
            *done = true;
            timer->stop();
            const QString msg = proc->errorString();
            proc->deleteLater();
            cb(false, QString(), msg.isEmpty() ? QStringLiteral("Could not launch curl") : msg);
        });
        connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this,
                [proc, timer, done, cb](int code, QProcess::ExitStatus status) {
            if (*done)
                return;
            *done = true;
            timer->stop();
            proc->setReadChannel(QProcess::StandardOutput);
            const QString out = QString::fromUtf8(proc->read(32 << 20));
            proc->setReadChannel(QProcess::StandardError);
            const QString err = QString::fromUtf8(proc->read(64 * 1024));
            proc->deleteLater();
            if (status == QProcess::NormalExit && code == 0)
                cb(true, out, QString());
            else
                cb(false, out, err.trimmed().isEmpty() ? QStringLiteral("IMAP error (exit %1)").arg(code) : err);
        });
        timer->start(timeoutMs);
        proc->start(QStringLiteral("curl"), args);
        proc->write(authCfg);
        proc->closeWriteChannel();
    };

    // Fetch latest UIDs via curl imaps:// across EVERY configured account asynchronously;
    // one account failing or running slow never blocks the UI or prevents other accounts from syncing.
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

        QString cleanImap = imap.trimmed();
        cleanImap.remove(QLatin1Char('\r'));
        cleanImap.remove(QLatin1Char('\n'));
        QString baseUrl;
        if (cleanImap.contains(QStringLiteral("://"))) {
            if (!cleanImap.startsWith(QLatin1String("imap://"), Qt::CaseInsensitive)
                && !cleanImap.startsWith(QLatin1String("imaps://"), Qt::CaseInsensitive)) {
                addError(accLabel, QStringLiteral("Unsupported IMAP URL scheme"));
                continue;
            }
            baseUrl = cleanImap;
        } else {
            baseUrl = QStringLiteral("imaps://") + cleanImap;
        }
        while (baseUrl.endsWith(QLatin1Char('/')))
            baseUrl.chop(1);

        auto authCfg = std::make_shared<QByteArray>(
            QStringLiteral("user = \"%1:%2\"\n").arg(escCurl(email), escCurl(pass)).toUtf8());

        // Track active sub-operations for this account so authCfg is wiped when all finish.
        auto accPending = std::make_shared<int>(1);
        auto releaseAuth = [authCfg, accPending]() {
            if (*accPending > 0)
                --(*accPending);
            if (*accPending == 0 && !authCfg->isEmpty()) {
                ::explicit_bzero(authCfg->data(), size_t(authCfg->size()));
                authCfg->clear();
            }
        };

        ++(*remaining);
        const QStringList statusArgs{
            QStringLiteral("--silent"), QStringLiteral("--show-error"), QStringLiteral("--ssl-reqd"),
            QStringLiteral("--proto"), QStringLiteral("=imap,imaps"),
            QStringLiteral("--max-redirs"), QStringLiteral("0"),
            QStringLiteral("--connect-timeout"), QStringLiteral("10"),
            QStringLiteral("--max-time"), QStringLiteral("20"),
            QStringLiteral("--max-filesize"), QStringLiteral("4194304"),
            QStringLiteral("--config"), QStringLiteral("-"),
            QStringLiteral("--url"), baseUrl + QStringLiteral("/INBOX"),
            QStringLiteral("-X"), QStringLiteral("STATUS INBOX (UIDVALIDITY)")
        };

        runCurlAsync(statusArgs, *authCfg, 22000,
                     [this, baseUrl, email, pass, accName, accLabel, accId, storedUv, authCfg, accPending, releaseAuth,
                      remaining, anyChanged, accountsDirty, addError, finishOne, runCurlAsync, sanitizeError,
                      parseUidValidity, findDuplicateIndex](bool statusOk, const QString &statusOut, const QString &statusErr) {
            if (!statusOk) {
                addError(accLabel, sanitizeError(statusErr, pass));
                releaseAuth();
                finishOne();
                return;
            }
            const QString uv = parseUidValidity(statusOut);
            const QString effUv = uv.isEmpty() ? (storedUv.isEmpty() ? QStringLiteral("0") : storedUv) : uv;
            if (!uv.isEmpty() && uv != storedUv && !accId.isEmpty()) {
                for (int i = 0; i < m_accounts.size(); ++i) {
                    QVariantMap cur = m_accounts[i].toMap();
                    if (cur.value(QStringLiteral("id")).toString() == accId) {
                        cur[QStringLiteral("uidValidity")] = uv;
                        m_accounts[i] = cur;
                        *accountsDirty = true;
                        break;
                    }
                }
            }

            // Stage 2: UID SEARCH ALL (persistent UIDs — never sequence numbers!)
            const QStringList searchArgs{
                QStringLiteral("--silent"), QStringLiteral("--show-error"), QStringLiteral("--ssl-reqd"),
                QStringLiteral("--proto"), QStringLiteral("=imap,imaps"),
                QStringLiteral("--max-redirs"), QStringLiteral("0"),
                QStringLiteral("--connect-timeout"), QStringLiteral("10"),
                QStringLiteral("--max-time"), QStringLiteral("25"),
                QStringLiteral("--max-filesize"), QStringLiteral("4194304"),
                QStringLiteral("--config"), QStringLiteral("-"),
                QStringLiteral("--url"), baseUrl + QStringLiteral("/INBOX"),
                QStringLiteral("-X"), QStringLiteral("UID SEARCH ALL")
            };
            ++(*remaining);
            ++(*accPending);
            runCurlAsync(searchArgs, *authCfg, 26000,
                         [this, baseUrl, email, pass, accName, accLabel, accId, uv, effUv, authCfg, accPending, releaseAuth,
                          remaining, anyChanged, addError, finishOne, runCurlAsync, sanitizeError,
                          findDuplicateIndex](bool searchOk, const QString &searchOut, const QString &searchErr) {
                if (!searchOk) {
                    addError(accLabel, sanitizeError(searchErr, pass));
                    releaseAuth();
                    finishOne();
                    return;
                }
                if (searchOut.contains(QStringLiteral("SEARCH"))) {
                    const QStringList uids = searchOut.section(QStringLiteral("SEARCH"), 1).trimmed().split(QLatin1Char(' '), Qt::SkipEmptyParts);
                    const int take = std::min<int>(10, int(uids.size()));
                    const QString accKey = accId.isEmpty() ? accName : accId;
                    for (int k = 0; k < take; ++k) {
                        const QString uid = uids.at(uids.size() - 1 - k);
                        if (uid.isEmpty() || !std::all_of(uid.cbegin(), uid.cend(), [](QChar c) { return c.isDigit(); }))
                            continue;
                        const QString msgId = accKey + QStringLiteral(":uid:") + effUv + QLatin1Char(':') + uid;
                        if (!messageById(msgId).isEmpty())
                            continue;

                        // Stage 3: Asynchronous UID fetch per message (RFC 5092 URL: /INBOX;UIDVALIDITY=<uv>/;UID=<uid>)
                        const QString fetchUrl = uv.isEmpty()
                            ? (baseUrl + QStringLiteral("/INBOX/;UID=") + uid)
                            : (baseUrl + QStringLiteral("/INBOX;UIDVALIDITY=") + uv + QStringLiteral("/;UID=") + uid);
                        const QStringList fetchArgs{
                            QStringLiteral("--silent"), QStringLiteral("--show-error"), QStringLiteral("--ssl-reqd"),
                            QStringLiteral("--proto"), QStringLiteral("=imap,imaps"),
                            QStringLiteral("--max-redirs"), QStringLiteral("0"),
                            QStringLiteral("--connect-timeout"), QStringLiteral("10"),
                            QStringLiteral("--max-time"), QStringLiteral("15"),
                            QStringLiteral("--max-filesize"), QStringLiteral("33554432"),
                            QStringLiteral("--config"), QStringLiteral("-"),
                            QStringLiteral("--url"), fetchUrl
                        };
                        ++(*remaining);
                        ++(*accPending);
                        runCurlAsync(fetchArgs, *authCfg, 16000,
                                     [this, email, pass, accName, accLabel, accId, effUv, uid, msgId, releaseAuth,
                                      anyChanged, addError, finishOne, sanitizeError,
                                      findDuplicateIndex](bool fetchOk, const QString &raw, const QString &fetchErr) {
                            if (!fetchOk) {
                                addError(accLabel, sanitizeError(fetchErr, pass));
                            } else if (!raw.trimmed().isEmpty()) {
                                QVariantMap m = parseRfc5322Message(raw, QStringLiteral("inbox"), accName, m_dir + QStringLiteral("/attachments"), accId);
                                m[QStringLiteral("id")] = msgId;
                                m[QStringLiteral("imapUid")] = uid;
                                m[QStringLiteral("imapUidValidity")] = effUv;
                                if (m.value(QStringLiteral("to")).toString().isEmpty())
                                    m[QStringLiteral("to")] = email;
                                m[QStringLiteral("category")] = classifyCategory(
                                    m.value(QStringLiteral("from")).toString(),
                                    m.value(QStringLiteral("subject")).toString());
                                const int dupIdx = findDuplicateIndex(accId, accName, email, msgId, m);
                                if (dupIdx >= 0) {
                                    // Migrate existing legacy message to UID id in place without creating a duplicate!
                                    QVariantMap existing = m_messages[dupIdx].toMap();
                                    if (existing.value(QStringLiteral("id")).toString() != msgId
                                        || existing.value(QStringLiteral("imapUid")).toString() != uid) {
                                        existing[QStringLiteral("id")] = msgId;
                                        existing[QStringLiteral("imapUid")] = uid;
                                        existing[QStringLiteral("imapUidValidity")] = effUv;
                                        if (!accId.isEmpty())
                                            existing[QStringLiteral("accountId")] = accId;
                                        if (!m.value(QStringLiteral("messageId")).toString().isEmpty())
                                            existing[QStringLiteral("messageId")] = m.value(QStringLiteral("messageId"));
                                        m_messages[dupIdx] = existing;
                                        *anyChanged = true;
                                    }
                                } else {
                                    m_messages.append(m);
                                    *anyChanged = true;
                                }
                            }
                            releaseAuth();
                            finishOne();
                        });
                    }
                }
                releaseAuth();
                finishOne();
            });
            releaseAuth();
            finishOne();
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
    auto it = wordRe.globalMatch(s);
    while (it.hasNext()) {
        const auto m = it.next();
        out += s.mid(pos, m.capturedStart() - pos);
        const QString charset = m.captured(1).toLower();
        const QString enc = m.captured(2).toUpper();
        const QByteArray payload = m.captured(3).toLatin1();
        const QByteArray raw = (enc == QLatin1String("B"))
            ? QByteArray::fromBase64(payload)
            : decodeQuotedPrintableBytes(payload, true);
        if (charset == QLatin1String("iso-8859-1") || charset == QLatin1String("latin1") || charset == QLatin1String("windows-1252"))
            out += QString::fromLatin1(raw);
        else
            out += QString::fromUtf8(raw);
        pos = m.capturedEnd();
    }
    out += s.mid(pos);
    return out;
}

QByteArray decodeBodyBytes(const QString &body, const QString &encoding)
{
    const QString enc = encoding.trimmed().toLower();
    if (enc == QLatin1String("base64")) {
        QByteArray compact = body.toLatin1();
        compact.replace('\r', "");
        compact.replace('\n', "");
        compact.replace(' ', "");
        compact.replace('\t', "");
        return QByteArray::fromBase64(compact);
    }
    if (enc == QLatin1String("quoted-printable"))
        return decodeQuotedPrintableBytes(body.toUtf8(), false);
    return body.toUtf8();
}

QString decodeBodyTransfer(const QString &body, const QString &encoding)
{
    const QString enc = encoding.trimmed().toLower();
    if (enc == QLatin1String("base64") || enc == QLatin1String("quoted-printable"))
        return QString::fromUtf8(decodeBodyBytes(body, encoding));
    return body;
}

QString extractFilenameParam(const QString &dispHeader, const QString &ctHeader)
{
    auto pickFrom = [](const QString &hdr, const QString &param) -> QString {
        // RFC 5987 extended parameter: filename*=UTF-8''percent%20encoded
        const QRegularExpression extRe(
            param + QStringLiteral("\\*\\s*=\\s*[^';\\s]*'[^']*'([^;\\r\\n]+)"),
            QRegularExpression::CaseInsensitiveOption);
        const auto em = extRe.match(hdr);
        if (em.hasMatch())
            return QUrl::fromPercentEncoding(em.captured(1).trimmed().toUtf8());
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

QList<QPair<QString, QString>> parseHeaderList(const QString &headBlock)
{
    QList<QPair<QString, QString>> out;
    for (const QString &line : headBlock.split(QLatin1Char('\n'))) {
        if ((line.startsWith(QLatin1Char(' ')) || line.startsWith(QLatin1Char('\t'))) && !out.isEmpty()) {
            out.last().second += QLatin1Char(' ') + line.trimmed();
            continue;
        }
        const qsizetype colon = line.indexOf(QLatin1Char(':'));
        if (colon > 0) {
            const QString key = line.left(colon).trimmed().toLower();
            const QString val = line.mid(colon + 1).trimmed();
            if (!key.isEmpty())
                out.append({key, val});
        }
    }
    return out;
}

QHash<QString, QString> parseHeaderBlock(const QString &headBlock)
{
    QHash<QString, QString> headers;
    for (const auto &[k, v] : parseHeaderList(headBlock))
        headers[k] = v;
    return headers;
}

QString extractMimeBody(const QString &rawBody, const QString &contentType, const QString &transferEnc,
                        const QString &attDir = QString(), QVariantList *outAttachments = nullptr, int depth = 0)
{
    const QString ctLower = contentType.toLower();
    if (depth < 6 && ctLower.contains(QLatin1String("multipart/"))) {
        static const QRegularExpression boundaryRe(
            QStringLiteral("boundary\\s*=\\s*(?:\"([^\"]+)\"|([^\\s;]+))"),
            QRegularExpression::CaseInsensitiveOption);
        const auto bm = boundaryRe.match(contentType);
        const QString boundary = bm.hasMatch()
            ? (!bm.captured(1).isEmpty() ? bm.captured(1) : bm.captured(2))
            : QString();
        if (!boundary.isEmpty()) {
            const QString delim = QStringLiteral("--") + boundary;
            const QString closeDelim = delim + QStringLiteral("--");
            QString plainBest;
            QString fallbackBest;
            const QStringList lines = rawBody.split(QLatin1Char('\n'));
            bool inPart = false;
            QString curPart;
            int partsSeen = 0;

            auto saveAttachmentPart = [&](const QString &pBody, const QString &pct, const QString &pDisp, const QString &pEnc) {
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
                const qsizetype sep = curPart.indexOf(QStringLiteral("\n\n"));
                const QString pHead = sep >= 0 ? curPart.left(sep) : QString();
                const QString pBody = sep >= 0 ? curPart.mid(sep + 2) : curPart;
                const QHash<QString, QString> ph = parseHeaderBlock(pHead);
                const QString pDisp = ph.value(QStringLiteral("content-disposition"));
                const QString disp = pDisp.toLower();
                const QString pct = ph.value(QStringLiteral("content-type"), QStringLiteral("text/plain"));
                const QString pctLower = pct.toLower();
                const QString pEnc = ph.value(QStringLiteral("content-transfer-encoding"));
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

            for (const QString &line : lines) {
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
                        curPart += QLatin1Char('\n');
                    curPart += line;
                }
            }
            if (!plainBest.isEmpty())
                return plainBest;
            if (!fallbackBest.isEmpty())
                return fallbackBest;
        }
    }
    const QString decoded = decodeBodyTransfer(rawBody, transferEnc);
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

QVariantMap parseRfc5322Message(const QString &raw, const QString &mailbox, const QString &accountName, const QString &attachmentsRoot, const QString &accountId)
{
    QString norm = raw;
    norm.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
    const qsizetype sep = norm.indexOf(QStringLiteral("\n\n"));
    const QString headBlock = sep >= 0 ? norm.left(sep) : norm;
    const QString rawBody = sep >= 0 ? norm.mid(sep + 2) : QString();

    const QList<QPair<QString, QString>> orderedHeaders = parseHeaderList(headBlock);
    QHash<QString, QString> headers;
    for (const auto &[k, v] : orderedHeaders)
        headers[k] = v;

    const QString fromRaw = decodeRfc2047(headers.value(QStringLiteral("from")));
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
        sender = QStringLiteral("Unknown Sender");

    QDateTime dt = QDateTime::fromString(headers.value(QStringLiteral("date")), Qt::RFC2822Date);
    if (!dt.isValid())
        dt = QDateTime::currentDateTime();
    const qint64 ts = dt.toSecsSinceEpoch();

    const QString msgUuid = QUuid::createUuid().toString(QUuid::WithoutBraces);
    const QString decodedSubj = decodeRfc2047(headers.value(QStringLiteral("subject"))).trimmed();
    const QString subject = decodedSubj.isEmpty() ? QStringLiteral("(No Subject)") : decodedSubj;
    QVariantList attachments;
    const QString msgAttDir = attachmentsRoot.isEmpty() ? QString() : (attachmentsRoot + QLatin1Char('/') + msgUuid);
    const QString body = extractMimeBody(
        rawBody,
        headers.value(QStringLiteral("content-type"), QStringLiteral("text/plain")),
        headers.value(QStringLiteral("content-transfer-encoding")),
        msgAttDir,
        &attachments);

    QVariantMap msg;
    msg[QStringLiteral("id")] = msgUuid;
    msg[QStringLiteral("mailbox")] = mailbox.isEmpty() ? QStringLiteral("inbox") : mailbox;
    msg[QStringLiteral("sender")] = sender;
    msg[QStringLiteral("from")] = fromAddr.isEmpty() ? sender : fromAddr;
    msg[QStringLiteral("to")] = decodeRfc2047(headers.value(QStringLiteral("to")));
    msg[QStringLiteral("cc")] = decodeRfc2047(headers.value(QStringLiteral("cc")));
    msg[QStringLiteral("subject")] = subject;
    msg[QStringLiteral("body")] = body;
    msg[QStringLiteral("preview")] = body.simplified().left(140);
    msg[QStringLiteral("timestamp")] = ts;
    msg[QStringLiteral("dateLabel")] = formatMailDateLabel(dt);
    msg[QStringLiteral("read")] = false;
    msg[QStringLiteral("flagged")] = false;
    msg[QStringLiteral("account")] = accountName.isEmpty() ? QStringLiteral("On My Mac") : accountName;
    if (!accountId.isEmpty())
        msg[QStringLiteral("accountId")] = accountId;
    const QString rfcMsgId = headers.value(QStringLiteral("message-id")).trimmed();
    if (!rfcMsgId.isEmpty())
        msg[QStringLiteral("messageId")] = rfcMsgId;
    const QString unsub = ambrosia::mail::parseListUnsubscribe(headers.value(QStringLiteral("list-unsubscribe")));
    if (!unsub.isEmpty())
        msg[QStringLiteral("listUnsubscribe")] = unsub;
    // Keep all message headers in message order within a 64 KiB total cap
    // (never truncating arbitrarily at 32 QHash buckets).
    QVariantMap customHdrs;
    int totalBytes = 0;
    constexpr int kMaxHeadersBytes = 65536;
    for (const auto &[key, rawVal] : orderedHeaders) {
        const QString val = decodeRfc2047(rawVal).trimmed().left(1024);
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

QString MailStore::importEmlFile(const QString &path, const QString &mailbox)
{
    const QUrl u(path);
    const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? path : QString());
    if (local.isEmpty() || !QFileInfo(local).isFile())
        return {};
    QFile f(local);
    if (!f.open(QIODevice::ReadOnly))
        return {};
    const QString raw = QString::fromUtf8(f.read(32 << 20));
    if (raw.trimmed().isEmpty())
        return {};
    const QString targetBox = (mailbox == QLatin1String("all") || mailbox == QLatin1String("vip") || mailbox == QLatin1String("flagged") || mailbox.isEmpty())
        ? QStringLiteral("inbox")
        : mailbox;
    const QString accName = m_accounts.isEmpty() ? QStringLiteral("On My Mac") : m_accounts.first().toMap().value(QStringLiteral("name")).toString();
    const QString accId = m_accounts.isEmpty() ? QString() : m_accounts.first().toMap().value(QStringLiteral("id")).toString();
    QVariantMap msg = parseRfc5322Message(raw, targetBox, accName, m_dir + QStringLiteral("/attachments"), accId);
    msg[QStringLiteral("category")] = classifyCategory(msg.value(QStringLiteral("from")).toString(), msg.value(QStringLiteral("subject")).toString());
    m_messages.append(msg);
    if (!save()) {
        m_messages.removeLast();
        return {};
    }
    Q_EMIT changed();
    return msg.value(QStringLiteral("id")).toString();
}

int MailStore::importMboxFile(const QString &path, const QString &mailbox)
{
    const QUrl u(path);
    const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? path : QString());
    if (local.isEmpty() || !QFileInfo(local).isFile())
        return 0;
    QFile f(local);
    if (!f.open(QIODevice::ReadOnly))
        return 0;
    QString raw = QString::fromUtf8(f.read(64 << 20));
    raw.replace(QStringLiteral("\r\n"), QStringLiteral("\n"));
    const QString targetBox = (mailbox == QLatin1String("all") || mailbox == QLatin1String("vip") || mailbox == QLatin1String("flagged") || mailbox.isEmpty())
        ? QStringLiteral("inbox")
        : mailbox;
    const QString accName = m_accounts.isEmpty() ? QStringLiteral("On My Mac") : m_accounts.first().toMap().value(QStringLiteral("name")).toString();
    const QString accId = m_accounts.isEmpty() ? QString() : m_accounts.first().toMap().value(QStringLiteral("id")).toString();

    QStringList chunks;
    QString cur;
    constexpr int kMaxMboxMessages = 10000;
    for (const QString &line : raw.split(QLatin1Char('\n'))) {
        if (line.startsWith(QLatin1String("From ")) && !cur.trimmed().isEmpty()) {
            chunks.append(cur);
            cur.clear();
            if (chunks.size() >= kMaxMboxMessages)
                break;
            continue;
        }
        if (line.startsWith(QLatin1String("From ")) && cur.isEmpty())
            continue;
        if (line.startsWith(QLatin1String(">From ")))
            cur += line.mid(1) + QLatin1Char('\n');
        else
            cur += line + QLatin1Char('\n');
    }
    if (!cur.trimmed().isEmpty() && chunks.size() < kMaxMboxMessages)
        chunks.append(cur);

    const QVariantList prev = m_messages;
    int added = 0;
    for (const QString &chunk : chunks) {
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
