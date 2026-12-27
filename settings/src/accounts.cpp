#include "accounts.h"

#include "avatar_crop.h"
#include "dryrun.h"
#include "password_gen.h"

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusObjectPath>
#include <QDBusPendingCallWatcher>
#include <QDBusReply>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QSet>
#include <QSettings>
#include <QSocketNotifier>
#include <QStandardPaths>
#include <QTimer>
#include <QUrl>

#include <algorithm>
#include <cerrno>
#include <crypt.h>
#include <csignal>
#include <cstring>
#include <fcntl.h>
#include <grp.h>
#include <memory>
#include <pty.h>
#include <pwd.h>
#include <sys/wait.h>
#include <unistd.h>

using namespace Qt::StringLiterals;

namespace
{
const auto accounts = u"org.freedesktop.Accounts"_s;
const auto accountsPath = u"/org/freedesktop/Accounts"_s;
const auto userInterface = u"org.freedesktop.Accounts.User"_s;

// A password as /etc/shadow keeps it, in the system's default hash (yescrypt).
QString hashed(const QString &password)
{
    char salt[CRYPT_GENSALT_OUTPUT_SIZE];
    if (!crypt_gensalt_rn(nullptr, 0, nullptr, 0, salt, sizeof salt))
        return {};
    auto data = std::make_unique<crypt_data>();
    QByteArray utf8 = password.toUtf8();
    const char *hash = crypt_r(utf8.constData(), salt, data.get());
    const QString result = (hash && hash[0] != '*') ? QString::fromLatin1(hash) : QString();
    ::explicit_bzero(utf8.data(), size_t(utf8.size()));
    ::explicit_bzero(data.get(), sizeof(crypt_data));
    ::explicit_bzero(salt, sizeof salt);
    return result;
}
}

Accounts::Accounts(QObject *parent)
    : QObject(parent)
{
    QDBusConnection bus = QDBusConnection::systemBus();
    bus.connect(accounts, accountsPath, accounts, u"UserAdded"_s, this, SLOT(read()));
    bus.connect(accounts, accountsPath, accounts, u"UserDeleted"_s, this, SLOT(read()));
    bus.connect(accounts, QString(), userInterface, u"Changed"_s, this, SLOT(read()));
    read();
    readAutoLogin();
    readGroups();
    m_ready = true;
}

Accounts::~Accounts()
{
    if (m_child > 0) {
        ::kill(m_child, SIGKILL);
        ::waitpid(m_child, nullptr, 0);
    }
    if (m_pty >= 0)
        ::close(m_pty);
    if (!m_old.isEmpty())
        ::explicit_bzero(m_old.data(), size_t(m_old.size()));
    if (!m_new.isEmpty())
        ::explicit_bzero(m_new.data(), size_t(m_new.size()));
    m_old.clear();
    m_new.clear();
}

void Accounts::read()
{
    QDBusInterface manager(accounts, accountsPath, accounts, QDBusConnection::systemBus());
    const QDBusReply<QList<QDBusObjectPath>> paths = manager.call(u"ListCachedUsers"_s);
    QVariantList mine, others;
    const qlonglong me = ::getuid();
    if (paths.isValid()) {
        for (const QDBusObjectPath &path : paths.value()) {
            QDBusInterface user(accounts, path.path(), userInterface, QDBusConnection::systemBus());
            if (user.property("SystemAccount").toBool())
                continue;
            const qlonglong uid = user.property("Uid").toLongLong();
            const QString icon = user.property("IconFile").toString();
            QVariantMap entry{
                {u"path"_s, path.path()},
                {u"uid"_s, uid},
                {u"name"_s, user.property("UserName").toString()},
                {u"fullName"_s, user.property("RealName").toString()},
                {u"icon"_s, !icon.isEmpty() && QFileInfo(icon).isReadable() && QFileInfo(icon).size() > 0 ? QUrl::fromLocalFile(icon).toString() : QString()},
                {u"admin"_s, user.property("AccountType").toInt() == 1},
                {u"me"_s, uid == me},
            };
            if (uid == me) {
                m_passwordSet = user.property("PasswordMode").toInt() != 2;
                mine.append(entry);
            } else {
                others.append(entry);
            }
        }
    }
    std::sort(others.begin(), others.end(), [](const QVariant &a, const QVariant &b) {
        const QVariantMap ma = a.toMap();
        const QVariantMap mb = b.toMap();
        const QString na = ma.value(u"fullName"_s).toString().isEmpty() ? ma.value(u"name"_s).toString() : ma.value(u"fullName"_s).toString();
        const QString nb = mb.value(u"fullName"_s).toString().isEmpty() ? mb.value(u"name"_s).toString() : mb.value(u"fullName"_s).toString();
        return na.localeAwareCompare(nb) < 0;
    });
    m_users = mine + others;
    readGroups();
    if (m_ready)
        Q_EMIT changed();
}

int Accounts::admins() const
{
    return std::count_if(m_users.cbegin(), m_users.cend(), [](const QVariant &user) {
        return user.toMap().value(u"admin"_s).toBool();
    });
}

QStringList Accounts::pictures() const
{
    QStringList list;
    const QDir folder(u"/usr/share/plasma/avatars"_s);
    for (const QFileInfo &file : folder.entryInfoList({u"*.png"_s, u"*.jpg"_s}, QDir::Files, QDir::Name))
        list.append(QUrl::fromLocalFile(file.absoluteFilePath()).toString());
    return list;
}

QString Accounts::suggestName(const QString &fullName) const
{
    QString name = fullName.normalized(QString::NormalizationForm_KD).toLower();
    name.remove(QRegularExpression(u"[^a-z0-9_-]"_s));
    while (!name.isEmpty() && !name.front().isLetter() && name.front() != u'_')
        name.remove(0, 1);
    return name.left(32);
}

QString Accounts::suggestPassword(const QString &kind, int length) const
{
    return ambrosia::password::generate(kind, length);
}

QVariantMap Accounts::suggestPasswordInfo(const QString &kind, int length) const
{
    const auto gen = ambrosia::password::generateWithEntropy(kind, length);
    return {
        {u"password"_s, gen.password},
        {u"entropyBits"_s, gen.entropyBits},
    };
}

QString Accounts::nameProblem(const QString &name) const
{
    if (name.isEmpty())
        return {};
    if (!QRegularExpression(u"^[a-z_][a-z0-9_-]{0,31}$"_s).match(name).hasMatch())
        return tr("Use lowercase letters, digits, - and _, starting with a letter.");
    for (const QVariant &user : m_users)
        if (user.toMap().value(u"name"_s).toString() == name)
            return tr("This name is already used.");
    if (::getpwnam(name.toLatin1().constData()))
        return tr("This name is already used by the system.");
    return {};
}

// The user's own call, answered through polkit where it asks.
void Accounts::call(const QString &path, const QString &method, const QVariantList &arguments, const char *what)
{
    if (dryRun(what))
        return;
    QDBusMessage message = QDBusMessage::createMethodCall(accounts, path, path == accountsPath ? accounts : userInterface, method);
    message.setArguments(arguments);
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        if (watcher->isError())
            qWarning("Settings: AccountsService: %s", qPrintable(watcher->error().message()));
        read();
    });
}

void Accounts::setAdmin(const QString &path, bool admin)
{
    call(path, u"SetAccountType"_s, {admin ? 1 : 0}, admin ? "make a user an administrator" : "make a user standard");
}

void Accounts::setFullName(const QString &path, const QString &name)
{
    QString clean = name.trimmed();
    clean.remove(u':').remove(u'\r').remove(u'\n');
    if (!clean.isEmpty())
        call(path, u"SetRealName"_s, {clean}, "set a user's full name");
}

void Accounts::callPicture(const QString &path, const QString &iconFile, const char *what)
{
    if (dryRun(what)) {
        Q_EMIT pictureDone(true, {});
        return;
    }
    QDBusMessage message = QDBusMessage::createMethodCall(accounts, path, userInterface, u"SetIconFile"_s);
    message.setArguments({iconFile});
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        if (watcher->isError()) {
            const QString err = watcher->error().message().isEmpty()
                ? tr("Couldn't change the user's picture.")
                : watcher->error().message();
            qWarning("Settings: AccountsService SetIconFile: %s", qPrintable(err));
            Q_EMIT pictureDone(false, err);
            return;
        }
        read();
        Q_EMIT pictureDone(true, {});
    });
}

void Accounts::setPicture(const QString &path, const QString &file)
{
    const QString local = QUrl(file).isLocalFile() ? QUrl(file).toLocalFile() : file;
    callPicture(path, local, "set a user's picture");
}

void Accounts::setCroppedPicture(const QString &path, const QString &file, qreal zoom)
{
    const QString local = QUrl(file).isLocalFile() ? QUrl(file).toLocalFile() : file;
    if (zoom <= 0.001) {
        callPicture(path, local, "set a user's picture");
        return;
    }
    const QString dataDir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dataDir.isEmpty()) {
        Q_EMIT pictureDone(false, tr("Couldn't save the cropped picture."));
        return;
    }
    const QString base = dataDir + u"/avatars"_s;
    const QString dest = base + u"/cropped-"_s + QString::number(qHash(path + u":"_s + local + u":"_s + QString::number(zoom, 'f', 3))) + u".png"_s;
    if (!ambrosia::avatar::cropAvatarImage(local, zoom, dest, 256)) {
        Q_EMIT pictureDone(false, tr("Couldn't save the cropped picture."));
        return;
    }
    callPicture(path, dest, "set a user's cropped picture");
}

void Accounts::deleteUser(qlonglong uid, bool removeHome)
{
    if (uid == ::getuid())
        return;
    call(accountsPath, u"DeleteUser"_s, {uid, removeHome}, removeHome ? "delete a user and their home folder" : "delete a user, keeping their home folder");
}

// The account, then its password: both asked for once, polkit keeping the
// answer between them.
void Accounts::createUser(const QString &fullName, const QString &name, const QString &password, bool admin)
{
    if (name.isEmpty() || !nameProblem(name).isEmpty()) {
        Q_EMIT createDone(false, tr("That account name can't be used."));
        return;
    }
    QString cleanFull = fullName.trimmed();
    cleanFull.remove(u':').remove(u'\r').remove(u'\n');
    const QString hash = hashed(password);
    if (hash.isEmpty()) {
        Q_EMIT createDone(false, tr("The password couldn't be stored."));
        return;
    }
    if (dryRun(qPrintable(u"add the user "_s + name + (admin ? u" (administrator)"_s : u" (standard)"_s)))) {
        Q_EMIT createDone(true, {});
        return;
    }
    QDBusMessage message = QDBusMessage::createMethodCall(accounts, accountsPath, accounts, u"CreateUser"_s);
    message.setArguments({name, cleanFull, admin ? 1 : 0});
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher, hash] {
        watcher->deleteLater();
        const QDBusReply<QDBusObjectPath> reply = *watcher;
        if (!reply.isValid()) {
            qWarning("Settings: AccountsService: %s", qPrintable(reply.error().message()));
            Q_EMIT createDone(false, reply.error().type() == QDBusError::AccessDenied ? QString() : reply.error().message());
            read();
            return;
        }
        QDBusMessage password = QDBusMessage::createMethodCall(accounts, reply.value().path(), userInterface, u"SetPassword"_s);
        password.setArguments({hash, QString()});
        password.setInteractiveAuthorizationAllowed(true);
        auto *second = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(password, 120000), this);
        connect(second, &QDBusPendingCallWatcher::finished, this, [this, second] {
            second->deleteLater();
            if (second->isError()) {
                qWarning("Settings: AccountsService: %s", qPrintable(second->error().message()));
                Q_EMIT createDone(false, tr("The user was added, but their password couldn't be set."));
            } else {
                Q_EMIT createDone(true, {});
            }
            read();
        });
    });
}

void Accounts::resetPassword(const QString &path, const QString &newPassword, const QString &hint)
{
    if (path.trimmed().isEmpty() || newPassword.isEmpty()) {
        Q_EMIT resetPasswordDone(false, tr("Enter a new password."));
        return;
    }
    const QString hash = hashed(newPassword);
    if (hash.isEmpty()) {
        Q_EMIT resetPasswordDone(false, tr("The password couldn't be stored."));
        return;
    }
    QString cleanHint = hint.trimmed();
    cleanHint.remove(u'\r').remove(u'\n');
    if (dryRun("reset a user's password (AccountsService SetPassword)")) {
        Q_EMIT resetPasswordDone(true, {});
        return;
    }
    QDBusMessage message = QDBusMessage::createMethodCall(accounts, path, userInterface, u"SetPassword"_s);
    message.setArguments({hash, cleanHint});
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        if (watcher->isError()) {
            qWarning("Settings: AccountsService SetPassword: %s", qPrintable(watcher->error().message()));
            Q_EMIT resetPasswordDone(false, watcher->error().type() == QDBusError::AccessDenied ? QString() : watcher->error().message());
        } else {
            Q_EMIT resetPasswordDone(true, {});
        }
        read();
    });
}

// passwd on a terminal of its own, in plain English so its prompts can be
// told apart: the old password when it asks for the current one, the new
// one twice. A second "New password" means it didn't take the first (too
// short, say, where a rule says so): it's stopped and its reason shown.
void Accounts::changePassword(const QString &oldPassword, const QString &newPassword)
{
    if (m_child > 0)
        return;
    if (dryRun("change your login password (passwd)")) {
        Q_EMIT passwordDone(true, {});
        return;
    }
    int pty = -1;
    const pid_t child = ::forkpty(&pty, nullptr, nullptr, nullptr);
    if (child < 0) {
        Q_EMIT passwordDone(false, tr("The password couldn't be changed."));
        return;
    }
    if (child == 0) {
        ::setenv("LC_ALL", "C", 1);
        ::setenv("LANG", "C", 1);
        ::execlp("passwd", "passwd", static_cast<char *>(nullptr));
        ::_exit(127);
    }
    ::fcntl(pty, F_SETFD, FD_CLOEXEC);
    m_child = child;
    m_pty = pty;
    m_output.clear();
    m_old = oldPassword.toUtf8();
    m_new = newPassword.toUtf8();
    m_asked = 0;
    m_sawNew = false;
    m_newPrompts = 0;
    m_notifier = new QSocketNotifier(pty, QSocketNotifier::Read, this);
    connect(m_notifier, &QSocketNotifier::activated, this, &Accounts::ptyReady);
    m_deadline = new QTimer(this);
    m_deadline->setSingleShot(true);
    connect(m_deadline, &QTimer::timeout, this, [this] {
        finishPassword(true);
    });
    m_deadline->start(30000);
    Q_EMIT changingPasswordChanged();
}

void Accounts::ptyReady()
{
    char buffer[512];
    const ssize_t got = ::read(m_pty, buffer, sizeof buffer);
    if (got < 0 && errno == EINTR)
        return;
    if (got <= 0) {
        finishPassword(false);
        return;
    }
    if (m_output.size() < 64 * 1024)
        m_output.append(buffer, int(std::min<ssize_t>(got, 64 * 1024 - m_output.size())));
    const QByteArray fresh = m_output.mid(m_asked).trimmed().toLower();
    auto answer = [this](const QByteArray &text) {
        QByteArray line = text + '\n';
        if (::write(m_pty, line.constData(), line.size()) < 0)
            qWarning("Settings: passwd: couldn't answer");
        ::explicit_bzero(line.data(), size_t(line.size()));
        m_asked = m_output.size();
    };
    if (fresh.endsWith("retype new password:")) {
        answer(m_new);
    } else if (fresh.endsWith("new password:")) {
        if (++m_newPrompts > 1) {
            finishPassword(true);
            return;
        }
        m_sawNew = true;
        answer(m_new);
    } else if (fresh.endsWith("password:")) {
        answer(m_old);
    }
}

void Accounts::finishPassword(bool killed)
{
    if (m_child <= 0)
        return;
    if (killed)
        ::kill(m_child, SIGKILL);
    int status = 0;
    pid_t waited = -1;
    while ((waited = ::waitpid(m_child, &status, 0)) < 0 && errno == EINTR) {}
    m_child = 0;
    delete m_notifier;
    m_notifier = nullptr;
    delete m_deadline;
    m_deadline = nullptr;
    ::close(m_pty);
    m_pty = -1;
    if (!m_old.isEmpty())
        ::explicit_bzero(m_old.data(), size_t(m_old.size()));
    if (!m_new.isEmpty())
        ::explicit_bzero(m_new.data(), size_t(m_new.size()));
    m_old.clear();
    m_new.clear();
    Q_EMIT changingPasswordChanged();

    const bool ok = !killed && waited > 0 && WIFEXITED(status) && WEXITSTATUS(status) == 0;
    if (ok) {
        Q_EMIT passwordDone(true, {});
        read();
        return;
    }
    if (!m_sawNew) {
        Q_EMIT passwordDone(false, u"old"_s);
        return;
    }
    // What passwd said that wasn't a prompt: its reason.
    QStringList said;
    for (const QByteArray &raw : m_output.split('\n')) {
        const QString line = QString::fromUtf8(raw).trimmed();
        const QString lower = line.toLower();
        if (line.isEmpty() || lower.endsWith(u"password:"_s) || lower.startsWith(u"changing password"_s) || lower.contains(u"password unchanged"_s))
            continue;
        said.append(line.startsWith(u"passwd: "_s) ? line.mid(8) : line);
    }
    m_output.clear();
    Q_EMIT passwordDone(false, said.isEmpty() ? tr("The password couldn't be changed.") : said.join(u' '));
}

void Accounts::readAutoLogin()
{
    QString found = u"off"_s;
    QStringList files;
    files << u"/etc/sddm.conf"_s;
    const QDir dir(u"/etc/sddm.conf.d"_s);
    for (const QString &entry : dir.entryList({u"*.conf"_s}, QDir::Files, QDir::Name))
        files << dir.filePath(entry);
    for (const QString &path : files) {
        if (!QFile::exists(path))
            continue;
        QSettings ini(path, QSettings::IniFormat);
        ini.beginGroup(u"Autologin"_s);
        const QString user = ini.value(u"User"_s).toString().trimmed();
        ini.endGroup();
        if (!user.isEmpty())
            found = user;
        else if (path.endsWith(u"/autologin.conf"_s))
            found = u"off"_s;
    }
    if (found != m_autoLoginUser) {
        m_autoLoginUser = found;
        if (m_ready)
            Q_EMIT autoLoginChanged();
    }
}

void Accounts::setAutoLogin(const QString &username)
{
    const QString clean = username.trimmed();
    const bool off = clean.isEmpty() || clean == "off"_L1;
    static const QRegularExpression validUser(u"^[a-z_][a-z0-9_-]{0,31}$"_s);
    if (!off && !validUser.match(clean).hasMatch())
        return;
    if ((off && m_autoLoginUser == "off"_L1) || (!off && m_autoLoginUser == clean))
        return;
    if (dryRun("setAutoLogin")) {
        m_autoLoginUser = off ? u"off"_s : clean;
        Q_EMIT autoLoginChanged();
        return;
    }
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            readAutoLogin();
            Q_EMIT autoLoginChanged();
            proc->deleteLater();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        readAutoLogin();
        Q_EMIT autoLoginChanged();
        proc->deleteLater();
    });
    if (off) {
        proc->start(u"pkexec"_s, {u"sh"_s, u"-c"_s, u"rm -f /etc/sddm.conf.d/autologin.conf"_s});
    } else {
        proc->start(u"pkexec"_s, {
            u"sh"_s, u"-c"_s,
            u"mkdir -p /etc/sddm.conf.d && tmp=\"/etc/sddm.conf.d/.autologin.conf.$$.tmp\" && printf '[Autologin]\\nUser=%s\\nSession=ambrosia\\n' \"$1\" > \"$tmp\" && mv -f -- \"$tmp\" /etc/sddm.conf.d/autologin.conf"_s,
            u"sh"_s, clean,
        });
    }
}

void Accounts::readGroups()
{
    QSet<QString> userNames;
    for (const QVariant &u : m_users)
        userNames.insert(u.toMap().value(u"name"_s).toString());

    QVariantList found;
    QFile file(u"/etc/group"_s);
    if (QFileInfo(u"/etc/group"_s).isFile() && file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        while (!file.atEnd()) {
            const QString line = QString::fromUtf8(file.readLine(65536)).trimmed();
            if (line.isEmpty() || line.startsWith(QLatin1Char('#')))
                continue;
            const QStringList parts = line.split(QLatin1Char(':'));
            if (parts.size() < 4)
                continue;
            const QString name = parts[0].trimmed();
            bool ok = false;
            const qlonglong gid = parts[2].toLongLong(&ok);
            if (!ok || gid < 1000 || gid >= 60000)
                continue;
            QStringList members;
            for (const QString &m : parts[3].split(QLatin1Char(','), Qt::SkipEmptyParts)) {
                const QString trimmed = m.trimmed();
                if (!trimmed.isEmpty() && !members.contains(trimmed))
                    members.append(trimmed);
            }
            // Skip per-user private primary groups unless other members were added.
            if (userNames.contains(name) && members.isEmpty())
                continue;
            found.append(QVariantMap{
                {u"name"_s, name},
                {u"gid"_s, gid},
                {u"members"_s, members},
            });
        }
    }
    std::sort(found.begin(), found.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"name"_s).toString().compare(b.toMap().value(u"name"_s).toString(), Qt::CaseInsensitive) < 0;
    });
    if (found != m_groups) {
        m_groups = found;
        if (m_ready)
            Q_EMIT groupsChanged();
    }
}

QString Accounts::groupNameProblem(const QString &name) const
{
    const QString clean = name.trimmed();
    if (clean.isEmpty())
        return {};
    static const QRegularExpression validGroup(u"^[a-z_][a-z0-9_-]{0,31}$"_s);
    if (!validGroup.match(clean).hasMatch())
        return tr("Use lowercase letters, digits, - and _, starting with a letter.");
    for (const QVariant &g : m_groups) {
        if (g.toMap().value(u"name"_s).toString() == clean)
            return tr("A group with this name already exists.");
    }
    if (::getgrnam(clean.toLatin1().constData()))
        return tr("This name is already used by the system.");
    return {};
}

void Accounts::createGroup(const QString &name)
{
    const QString clean = name.trimmed();
    if (clean.isEmpty() || !groupNameProblem(clean).isEmpty())
        return;
    if (dryRun("createGroup")) {
        m_groups.append(QVariantMap{{u"name"_s, clean}, {u"gid"_s, 2000 + m_groups.size()}, {u"members"_s, QStringList{}}});
        Q_EMIT groupsChanged();
        return;
    }
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            readGroups();
            proc->deleteLater();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        readGroups();
        proc->deleteLater();
    });
    proc->start(u"pkexec"_s, {u"groupadd"_s, u"--"_s, clean});
}

void Accounts::deleteGroup(const QString &name)
{
    const QString clean = name.trimmed();
    static const QRegularExpression validGroup(u"^[a-z_][a-z0-9_-]{0,31}$"_s);
    if (!validGroup.match(clean).hasMatch())
        return;
    if (dryRun("deleteGroup")) {
        m_groups.removeIf([&clean](const QVariant &g) { return g.toMap().value(u"name"_s).toString() == clean; });
        Q_EMIT groupsChanged();
        return;
    }
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            readGroups();
            proc->deleteLater();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        readGroups();
        proc->deleteLater();
    });
    proc->start(u"pkexec"_s, {u"groupdel"_s, u"--"_s, clean});
}

void Accounts::setGroupMember(const QString &group, const QString &username, bool member)
{
    const QString g = group.trimmed();
    const QString u = username.trimmed();
    static const QRegularExpression validIdent(u"^[a-z_][a-z0-9_-]{0,31}$"_s);
    if (!validIdent.match(g).hasMatch() || !validIdent.match(u).hasMatch())
        return;
    if (dryRun("setGroupMember")) {
        for (QVariant &entry : m_groups) {
            QVariantMap m = entry.toMap();
            if (m.value(u"name"_s).toString() != g)
                continue;
            QStringList members = m.value(u"members"_s).toStringList();
            if (member && !members.contains(u))
                members.append(u);
            else if (!member)
                members.removeAll(u);
            m[u"members"_s] = members;
            entry = m;
        }
        Q_EMIT groupsChanged();
        return;
    }
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            readGroups();
            proc->deleteLater();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        readGroups();
        proc->deleteLater();
    });
    proc->start(u"pkexec"_s, {u"gpasswd"_s, member ? u"-a"_s : u"-d"_s, u, g});
}
