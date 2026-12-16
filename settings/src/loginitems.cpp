#include "loginitems.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QDir>
#include <QFile>
#include <QProcess>
#include <QSet>
#include <QStandardPaths>
#include <QVariantMap>
#include <algorithm>

using namespace Qt::StringLiterals;

namespace
{
QString autostartFolder()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + u"/autostart"_s;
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
    QDir().mkpath(autostartFolder());
    const QString target = autostartFolder() + u'/' + file;
    const QString source = QStandardPaths::locate(QStandardPaths::ApplicationsLocation, file);
    if (source.isEmpty() || (!QFile::exists(target) && !QFile::copy(source, target)))
        qWarning("Settings: couldn't add %s to login items", qPrintable(file));
    Q_EMIT changed();
}

void LoginItems::remove(const QString &file)
{
    if (!QFile::remove(autostartFolder() + u'/' + file))
        qWarning("Settings: couldn't remove %s from login items", qPrintable(file));
    Q_EMIT changed();
}

QVariantList LoginItems::background() const
{
    QVariantList list;
    QSet<QString> seen;
    const QString userUnits = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation) + u"/systemd/user"_s;
    const QStringList dirs = {userUnits, u"/usr/lib/systemd/user"_s};
    for (const QString &dir : dirs) {
        const QStringList filter = dir == userUnits ? QStringList{u"*.service"_s} : QStringList{u"ambrosia-*-watch.service"_s};
        const QStringList files = QDir(dir).entryList(filter, QDir::Files);
        for (const QString &unit : files) {
            if (seen.contains(unit))
                continue;
            seen.insert(unit);
            QString label = unit;
            label.chop(8); // .service
            QProcess active;
            active.start(u"systemctl"_s, {u"--user"_s, u"is-active"_s, unit});
            const bool running = active.waitForFinished(400) && active.exitCode() == 0;
            QProcess en;
            en.start(u"systemctl"_s, {u"--user"_s, u"is-enabled"_s, unit});
            const bool enabled = en.waitForFinished(400) && en.exitCode() == 0;
            list.append(QVariantMap{
                {u"id"_s, unit},
                {u"name"_s, label},
                {u"running"_s, running},
                {u"enabled"_s, enabled || running},
                {u"status"_s, running ? tr("Running in background") : tr("Not running in background")},
            });
        }
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"name"_s).toString().localeAwareCompare(b.toMap().value(u"name"_s).toString()) < 0;
    });
    return list;
}

void LoginItems::setBackground(const QString &id, bool enabled)
{
    QProcess::execute(u"systemctl"_s, {u"--user"_s, enabled ? u"enable"_s : u"disable"_s, u"--now"_s, id});
    Q_EMIT changed();
}
