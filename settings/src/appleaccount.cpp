#include "appleaccount.h"

#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QProcess>
#include <QStandardPaths>
#include <QUrl>
#include <cstring>

namespace
{
void secureZero(void *p, size_t n)
{
    if (!p || n == 0)
        return;
#if defined(__APPLE__)
    volatile unsigned char *vp = static_cast<volatile unsigned char *>(p);
    while (n-- > 0)
        *vp++ = 0;
#else
    ::explicit_bzero(p, n);
#endif
}

bool isSafeServiceKey(const QString &service)
{
    if (service.isEmpty() || service.size() > 32)
        return false;
    for (const QChar c : service) {
        if (!(c.isLetterOrNumber() || c == u'_' || c == u'-'))
            return false;
    }
    return !service.startsWith(u'-');
}
}

AppleAccount::AppleAccount(QObject *parent)
    : QObject(parent)
{
    m_driveDir = QDir::homePath() + QStringLiteral("/iCloud Drive");
    m_photosDir = QDir::homePath() + QStringLiteral("/Pictures/iCloud Photos");
    const QString cfg = configPath();
    QDir().mkpath(QFileInfo(cfg).absolutePath());
    m_watcher.addPath(QFileInfo(cfg).absolutePath());
    if (QFile::exists(cfg))
        m_watcher.addPath(cfg);
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [this](const QString &path) {
        if (QFile::exists(path) && !m_watcher.files().contains(path))
            m_watcher.addPath(path);
        loadFromDisk();
    });
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        const QString cfg = configPath();
        if (QFile::exists(cfg) && !m_watcher.files().contains(cfg))
            m_watcher.addPath(cfg);
        loadFromDisk();
    });
    loadFromDisk();
}

QString AppleAccount::executable() const
{
    const QString env = qEnvironmentVariable("AMBROSIA_ICLOUD_BIN");
    if (!env.isEmpty() && QFileInfo::exists(env))
        return env;
    const QString installed = QStandardPaths::findExecutable(QStringLiteral("ambrosia-icloud"));
    if (!installed.isEmpty())
        return installed;
    return QStringLiteral("/usr/bin/ambrosia-icloud");
}

QString AppleAccount::configPath() const
{
    QString base = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (base.isEmpty())
        base = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.config");
    return base + QStringLiteral("/ambrosia/icloud.json");
}

QString AppleAccount::initials() const
{
    const QString src = m_displayName.trimmed().isEmpty() ? m_appleId.section(QLatin1Char('@'), 0, 0) : m_displayName.trimmed();
    const QStringList parts = src.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    if (parts.size() >= 2)
        return (parts.first().left(1) + parts.last().left(1)).toUpper();
    return src.left(2).toUpper();
}

void AppleAccount::loadFromDisk()
{
    const QString path = configPath();
    auto clearSignedIn = [&]() {
        m_signedIn = false;
        m_appleId.clear();
        m_displayName.clear();
        m_avatarPath.clear();
        m_hasAppPassword = false;
        m_hasWebSession = false;
        m_twoFactorRequired = false;
        m_adpBlocked = false;
        m_webAuthStatus.clear();
        m_services.clear();
        m_counts.clear();
        m_lastSync.clear();
        m_partial.clear();
    };
    if (!QFileInfo::exists(path)) {
        if (m_signedIn || !m_appleId.isEmpty() || m_stateCorrupt || !m_lastError.isEmpty()) {
            clearSignedIn();
            m_stateCorrupt = false;
            m_lastError.clear();
            Q_EMIT changed();
        }
        return;
    }
    constexpr qint64 kMaxStateBytes = 1 << 20;
    QFile f(path);
    if (!QFileInfo(path).isFile() || QFileInfo(path).size() > kMaxStateBytes || !f.open(QIODevice::ReadOnly)) {
        clearSignedIn();
        m_stateCorrupt = true;
        m_lastError = QStringLiteral("Couldn’t read Apple Account state (%1). Use Sign Out & Reset to recover without deleting local files.").arg(path);
        Q_EMIT changed();
        return;
    }
    const QByteArray raw = f.read(kMaxStateBytes + 1);
    if (raw.size() > kMaxStateBytes) {
        clearSignedIn();
        m_stateCorrupt = true;
        m_lastError = QStringLiteral("Apple Account state file (%1) is too large. Use Sign Out & Reset to recover without deleting local files.").arg(path);
        Q_EMIT changed();
        return;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        clearSignedIn();
        m_stateCorrupt = true;
        m_lastError = QStringLiteral("Apple Account state file (%1) is corrupt. Use Sign Out & Reset to recover without deleting local files.").arg(path);
        Q_EMIT changed();
        return;
    }
    m_stateCorrupt = false;
    const QJsonObject obj = doc.object();
    m_signedIn = obj.value(QStringLiteral("signedIn")).toBool(false);
    m_appleId = obj.value(QStringLiteral("appleId")).toString();
    m_displayName = obj.value(QStringLiteral("displayName")).toString();
    m_avatarPath = obj.value(QStringLiteral("avatarPath")).toString();
    m_hasAppPassword = obj.value(QStringLiteral("hasAppPassword")).toBool(false);
    m_hasWebSession = obj.value(QStringLiteral("hasWebSession")).toBool(false);
    m_twoFactorRequired = obj.value(QStringLiteral("twoFactorRequired")).toBool(false);
    m_adpBlocked = obj.value(QStringLiteral("adpBlocked")).toBool(false);
    m_webAuthStatus = obj.value(QStringLiteral("webAuthStatus")).toString();
    m_lastError = obj.value(QStringLiteral("lastError")).toString();
    m_services = obj.value(QStringLiteral("services")).toObject().toVariantMap();
    m_counts = obj.value(QStringLiteral("counts")).toObject().toVariantMap();
    m_lastSync = obj.value(QStringLiteral("lastSync")).toObject().toVariantMap();
    m_partial = obj.value(QStringLiteral("partial")).toObject().toVariantMap();
    Q_EMIT changed();
}

void AppleAccount::refresh()
{
    loadFromDisk();
}

void AppleAccount::runHelper(const QStringList &args, const QByteArray &stdinData, const QString &tag)
{
    if (m_busy)
        return;
    m_busy = true;
    Q_EMIT busyChanged();

    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc, tag](QProcess::ProcessError err) {
        if (err != QProcess::FailedToStart)
            return;
        const QString msg = proc->errorString();
        const QString human = msg.isEmpty() ? QStringLiteral("iCloud helper could not be started.") : msg;
        proc->deleteLater();
        m_busy = false;
        Q_EMIT busyChanged();
        if (tag == QLatin1String("login-app") || tag == QLatin1String("login-web") || tag == QLatin1String("verify-2fa")) {
            Q_EMIT authFinished(false, human);
        } else {
            m_lastError = human;
            Q_EMIT changed();
        }
    });
    connect(proc, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, [this, proc, tag](int code, QProcess::ExitStatus exitStatus) {
        proc->setReadChannel(QProcess::StandardOutput);
        const QByteArray out = proc->read(1 << 20).trimmed();
        proc->setReadChannel(QProcess::StandardError);
        const QByteArray err = proc->read(64 * 1024).trimmed();
        proc->deleteLater();

        m_busy = false;
        Q_EMIT busyChanged();
        loadFromDisk();

        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(out, &parseErr);
        const QJsonObject json = (parseErr.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
        const QString status = json.value(QStringLiteral("status")).toString();
        const QString msg = json.value(QStringLiteral("error")).toString(
            json.value(QStringLiteral("message")).toString(QString::fromUtf8(err)));

        if (tag == QLatin1String("login-web") && status == QLatin1String("2fa_required")) {
            Q_EMIT twoFactorNeeded();
            return;
        }
        const bool ok = exitStatus == QProcess::NormalExit && code == 0 && json.value(QStringLiteral("ok")).toBool(true);
        const bool cleanSignOut = json.value(QStringLiteral("cleanSignOut")).toBool(true);
        QStringList warningList;
        for (const QJsonValue &w : json.value(QStringLiteral("warnings")).toArray()) {
            const QString s = w.toString().trimmed();
            if (!s.isEmpty())
                warningList.append(s);
        }
        if (tag == QLatin1String("login-app") || tag == QLatin1String("login-web") || tag == QLatin1String("verify-2fa")) {
            Q_EMIT authFinished(ok, ok ? QString() : (msg.isEmpty() ? QStringLiteral("Sign-in failed") : msg));
            if (ok)
                syncNow();
        } else if (!ok) {
            if (!msg.isEmpty()) {
                m_lastError = msg;
                Q_EMIT changed();
            } else if (m_lastError.isEmpty()) {
                m_lastError = QStringLiteral("iCloud operation failed (exit code %1).").arg(code);
                Q_EMIT changed();
            }
        } else if (!cleanSignOut || !warningList.isEmpty()) {
            const QString joined = warningList.join(QStringLiteral("; "));
            m_lastError = joined.isEmpty()
                ? QStringLiteral("Sign out could not clear all saved credentials.")
                : QStringLiteral("Sign out could not clear all saved credentials: %1").arg(joined);
            Q_EMIT changed();
        }
    });
    proc->start(executable(), args);
    if (!stdinData.isEmpty())
        proc->write(stdinData);
    proc->closeWriteChannel();
}

void AppleAccount::loginApp(const QString &appleId, const QString &name, const QString &appPassword)
{
    QStringList args = {QStringLiteral("login-app"), QStringLiteral("--apple-id"), appleId.trimmed()};
    if (!name.trimmed().isEmpty())
        args << QStringLiteral("--name") << name.trimmed();
    QByteArray secret = appPassword.trimmed().toUtf8();
    runHelper(args, secret, QStringLiteral("login-app"));
    if (!secret.isEmpty())
        secureZero(secret.data(), size_t(secret.size()));
}

void AppleAccount::loginWeb(const QString &appleId, const QString &password)
{
    QStringList args = {QStringLiteral("login-web"), QStringLiteral("--apple-id"), appleId.trimmed()};
    QByteArray secret = password.toUtf8();
    runHelper(args, secret, QStringLiteral("login-web"));
    if (!secret.isEmpty())
        secureZero(secret.data(), size_t(secret.size()));
}

void AppleAccount::verifyTwoFactor(const QString &code)
{
    runHelper({QStringLiteral("verify-2fa"), QStringLiteral("--code"), code.trimmed()}, {}, QStringLiteral("verify-2fa"));
}

void AppleAccount::setService(const QString &service, bool enabled)
{
    if (!isSafeServiceKey(service))
        return;
    runHelper({QStringLiteral("set-service"), service, enabled ? QStringLiteral("on") : QStringLiteral("off")}, {}, QStringLiteral("service"));
}

void AppleAccount::syncNow(const QString &service)
{
    QStringList args = {QStringLiteral("sync")};
    if (!service.isEmpty()) {
        if (!isSafeServiceKey(service))
            return;
        args << service;
    }
    runHelper(args, {}, QStringLiteral("sync"));
}

void AppleAccount::signOut()
{
    runHelper({QStringLiteral("logout")}, {}, QStringLiteral("logout"));
}

void AppleAccount::openUrl(const QString &url) const
{
    const QUrl parsed(url.trimmed());
    const QString scheme = parsed.scheme().toLower();
    if (parsed.isValid() && (scheme == QLatin1String("https") || scheme == QLatin1String("http")))
        QDesktopServices::openUrl(parsed);
}
