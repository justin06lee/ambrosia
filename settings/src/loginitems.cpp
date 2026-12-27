#include "loginitems.h"

#include "dryrun.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QProcess>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QVariantMap>
#include <algorithm>

using namespace Qt::StringLiterals;

namespace
{
QString configBase()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + u"/.config"_s;
    return cfg;
}

QString autostartFolder()
{
    return configBase() + u"/autostart"_s;
}

QString filesConfPath()
{
    return configBase() + u"/ambrosia/files.conf"_s;
}

struct QuickActionSpec {
    const char *id;
    const char *label;
};

constexpr QuickActionSpec kQuickActions[] = {
    {"rotateLeft", "Rotate Left"},
    {"markup", "Markup"},
    {"removeBackground", "Remove Background"},
    {"createPdf", "Create PDF"},
    {"convertImage", "Convert Image"},
    {"compress", "Compress"},
    {"duplicate", "Duplicate"},
};

bool isKnownQuickAction(const QString &id)
{
    for (const auto &spec : kQuickActions) {
        if (id == QLatin1String(spec.id))
            return true;
    }
    return false;
}

bool isSafeDesktopFile(const QString &file)
{
    if (file.isEmpty() || !file.endsWith(u".desktop"_s))
        return false;
    if (file.contains(u'/') || file.contains(u'\\') || file.contains(u"..") || file.contains(QChar(0)))
        return false;
    return QFileInfo(file).fileName() == file;
}

bool isSafeServiceUnit(const QString &id)
{
    static const QRegularExpression validUnit(u"^[A-Za-z0-9@._:-]+\\.service$"_s);
    return !id.contains(u"..") && validUnit.match(id).hasMatch();
}

QVariantList entriesIn(const QStringList &folders)
{
    QVariantList list;
    QSet<QString> seen;
    for (const QString &folder : folders) {
        const QStringList files = QDir(folder).entryList({u"*.desktop"_s}, QDir::Files);
        for (const QString &file : files) {
            if (seen.contains(file))
                continue;
            seen.insert(file);
            const KConfigGroup entry = KSharedConfig::openConfig(folder + u'/' + file, KConfig::SimpleConfig)->group(u"Desktop Entry"_s);
            if (entry.readEntry("Hidden", false) || entry.readEntry("NoDisplay", false) || entry.readEntry("Type") != "Application"_L1)
                continue;
            list.append(QVariantMap{{u"value"_s, file}, {u"text"_s, entry.readEntry("Name", file)}, {u"icon"_s, entry.readEntry("Icon")}});
        }
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"text"_s).toString().localeAwareCompare(b.toMap().value(u"text"_s).toString()) < 0;
    });
    return list;
}
}

LoginItems::LoginItems(QObject *parent)
    : QObject(parent)
{
    const QString conf = filesConfPath();
    const QString dir = QFileInfo(conf).absolutePath();
    if (QFileInfo::exists(dir))
        m_watcher.addPath(dir);
    if (QFileInfo::exists(conf))
        m_watcher.addPath(conf);
    auto notify = [this, conf, dir] {
        if (QFileInfo::exists(dir) && !m_watcher.directories().contains(dir))
            m_watcher.addPath(dir);
        if (QFileInfo::exists(conf) && !m_watcher.files().contains(conf))
            m_watcher.addPath(conf);
        Q_EMIT changed();
    };
    connect(&m_watcher, &QFileSystemWatcher::fileChanged, this, [notify](const QString &) { notify(); });
    connect(&m_watcher, &QFileSystemWatcher::directoryChanged, this, [notify](const QString &) { notify(); });
}

QVariantList LoginItems::items() const
{
    return entriesIn({autostartFolder()});
}

QVariantList LoginItems::apps() const
{
    return entriesIn(QStandardPaths::standardLocations(QStandardPaths::ApplicationsLocation));
}

void LoginItems::add(const QString &file)
{
    if (!isSafeDesktopFile(file)) {
        qWarning("Settings: ignoring invalid login item name %s", qPrintable(file));
        return;
    }
    if (dryRun(qPrintable(u"add login item "_s + file)))
        return;
    QDir().mkpath(autostartFolder());
    const QString target = autostartFolder() + u'/' + file;
    const QString source = QStandardPaths::locate(QStandardPaths::ApplicationsLocation, file);
    if (source.isEmpty() || !QFileInfo(source).isFile()) {
        qWarning("Settings: couldn't add %s to login items", qPrintable(file));
        Q_EMIT changed();
        return;
    }
    if (!QFile::exists(target)) {
        QFile in(source);
        QSaveFile out(target);
        const QByteArray bytes = in.open(QIODevice::ReadOnly) ? in.read(256 * 1024) : QByteArray{};
        if (bytes.isEmpty() || !out.open(QIODevice::WriteOnly) || out.write(bytes) != bytes.size() || !out.commit()) {
            out.cancelWriting();
            qWarning("Settings: couldn't add %s to login items", qPrintable(file));
        }
    }
    Q_EMIT changed();
}

void LoginItems::remove(const QString &file)
{
    if (!isSafeDesktopFile(file)) {
        qWarning("Settings: ignoring invalid login item name %s", qPrintable(file));
        return;
    }
    if (dryRun(qPrintable(u"remove login item "_s + file)))
        return;
    if (!QFile::remove(autostartFolder() + u'/' + file))
        qWarning("Settings: couldn't remove %s from login items", qPrintable(file));
    Q_EMIT changed();
}

QVariantList LoginItems::background() const
{
    QVariantList list;
    QSet<QString> seen;
    QStringList units;
    const QString userUnits = configBase() + u"/systemd/user"_s;
    const QStringList dirs = {userUnits, u"/usr/lib/systemd/user"_s};
    for (const QString &dir : dirs) {
        const QStringList filter = dir == userUnits ? QStringList{u"*.service"_s} : QStringList{u"ambrosia-*-watch.service"_s};
        const QStringList files = QDir(dir).entryList(filter, QDir::Files);
        for (const QString &unit : files) {
            if (seen.contains(unit) || !isSafeServiceUnit(unit))
                continue;
            seen.insert(unit);
            units.append(unit);
        }
    }
    if (units.isEmpty())
        return list;

    auto batchQuery = [&units](const QString &subcmd) -> QStringList {
        QProcess p;
        QStringList args = {u"--user"_s, subcmd, u"--"_s};
        args.append(units);
        p.start(u"systemctl"_s, args);
        if (!p.waitForFinished(1200)) {
            p.kill();
            p.waitForFinished(200);
            return {};
        }
        const QStringList lines = QString::fromUtf8(p.read(256 * 1024)).split(u'\n', Qt::SkipEmptyParts);
        return lines.size() == units.size() ? lines : QStringList{};
    };
    const QStringList activeStates = batchQuery(u"is-active"_s);
    const QStringList enabledStates = batchQuery(u"is-enabled"_s);

    for (int i = 0; i < units.size(); ++i) {
        const QString &unit = units.at(i);
        QString label = unit;
        label.chop(8); // .service
        bool running = false;
        if (!activeStates.isEmpty()) {
            const QString s = activeStates.at(i).trimmed();
            running = (s == u"active"_s || s == u"activating"_s || s == u"reloading"_s);
        } else {
            QProcess active;
            active.start(u"systemctl"_s, {u"--user"_s, u"is-active"_s, u"--"_s, unit});
            if (active.waitForFinished(400)) {
                const QString s = QString::fromUtf8(active.read(1024)).trimmed();
                running = (active.exitStatus() == QProcess::NormalExit)
                    && (s == u"active"_s || s == u"activating"_s || s == u"reloading"_s);
            } else {
                active.kill();
                active.waitForFinished(150);
            }
        }
        bool enabled = false;
        if (!enabledStates.isEmpty()) {
            const QString s = enabledStates.at(i).trimmed();
            enabled = (s == u"enabled"_s || s == u"enabled-runtime"_s || s == u"linked"_s || s == u"alias"_s);
        } else {
            QProcess en;
            en.start(u"systemctl"_s, {u"--user"_s, u"is-enabled"_s, u"--"_s, unit});
            if (en.waitForFinished(400)) {
                // systemctl is-enabled exits 0 for static/indirect/generated too; inspect stdout!
                const QString s = QString::fromUtf8(en.read(1024)).trimmed();
                enabled = (en.exitStatus() == QProcess::NormalExit)
                    && (s == u"enabled"_s || s == u"enabled-runtime"_s || s == u"linked"_s || s == u"alias"_s);
            } else {
                en.kill();
                en.waitForFinished(150);
            }
        }
        list.append(QVariantMap{
            {u"id"_s, unit},
            {u"name"_s, label},
            {u"running"_s, running},
            {u"enabled"_s, enabled || running},
            {u"status"_s, running ? tr("Running in background") : tr("Not running in background")},
        });
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"name"_s).toString().localeAwareCompare(b.toMap().value(u"name"_s).toString()) < 0;
    });
    return list;
}

void LoginItems::setBackground(const QString &id, bool enabled)
{
    if (!isSafeServiceUnit(id)) {
        qWarning("Settings: ignoring invalid background unit %s", qPrintable(id));
        return;
    }
    if (dryRun(qPrintable((enabled ? u"enable background unit "_s : u"disable background unit "_s) + id)))
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            proc->deleteLater();
            Q_EMIT changed();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        Q_EMIT changed();
    });
    proc->start(u"systemctl"_s, {u"--user"_s, enabled ? u"enable"_s : u"disable"_s, u"--now"_s, u"--"_s, id});
}

QVariantList LoginItems::quickActions() const
{
    QSettings conf(filesConfPath(), QSettings::IniFormat);
    const QStringList disabled = conf.value(u"quickActionsDisabled"_s).toStringList();
    QVariantList list;
    list.reserve(static_cast<qsizetype>(std::size(kQuickActions)));
    for (const auto &spec : kQuickActions) {
        const QString id = QString::fromLatin1(spec.id);
        list.append(QVariantMap{
            {u"id"_s, id},
            {u"label"_s, QString::fromLatin1(spec.label)},
            {u"enabled"_s, !disabled.contains(id)},
        });
    }
    return list;
}

void LoginItems::setQuickActionEnabled(const QString &id, bool enabled)
{
    if (!isKnownQuickAction(id)) {
        qWarning("Settings: ignoring unknown quick action %s", qPrintable(id));
        return;
    }
    if (dryRun(qPrintable((enabled ? u"enable quick action "_s : u"disable quick action "_s) + id)))
        return;
    QDir().mkpath(QFileInfo(filesConfPath()).absolutePath());
    QSettings conf(filesConfPath(), QSettings::IniFormat);
    QStringList disabled = conf.value(u"quickActionsDisabled"_s).toStringList();
    const bool has = disabled.contains(id);
    if (enabled && has) {
        disabled.removeAll(id);
    } else if (!enabled && !has) {
        disabled.append(id);
    } else {
        return;
    }
    conf.setValue(u"quickActionsDisabled"_s, disabled);
    conf.sync();
    Q_EMIT changed();
}
