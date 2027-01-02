#include "watch.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QProcess>
#include <QStandardPaths>
#include <QVariantMap>

#include <cmath>

namespace
{
const QString service = QStringLiteral("org.freedesktop.Notifications");
const QString path = QStringLiteral("/org/freedesktop/Notifications");
// At least this often, whatever is due when.
const int longest = 10 * 60 * 1000;

QString statePath()
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.local/state");
    return base + QStringLiteral("/ambrosia/reminders-watch.conf");
}
}

Watcher::Watcher(const QString &root, QObject *parent)
    : QObject(parent)
    , m_store(root)
    , m_state(statePath(), QSettings::IniFormat)
{
    // The model, from the program's own resources (where the window's
    // QML finds it too).
    for (const QString &prefix : {QStringLiteral(":/qt/qml/Reminders/qml/"), QStringLiteral(":/Reminders/qml/")}) {
        m_module = m_engine.importModule(prefix + QStringLiteral("watch.mjs"));
        if (ready())
            break;
    }
    if (!ready()) {
        qWarning("Reminders: the watch couldn't read its model: %s", qPrintable(m_module.toString()));
        return;
    }
    QDBusConnection bus = QDBusConnection::sessionBus();
    bus.connect(service, path, service, QStringLiteral("ActionInvoked"), this, SLOT(acted(uint, QString)));
    bus.connect(service, path, service, QStringLiteral("NotificationClosed"), this, SLOT(closed(uint, uint)));
    m_timer.setSingleShot(true);
    connect(&m_timer, &QTimer::timeout, this, &Watcher::check);
    connect(&m_store, &Store::changed, this, &Watcher::check);
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QString ambDir = cfgDir + QStringLiteral("/ambrosia");
    m_prefsFile = ambDir + QStringLiteral("/reminders.conf");
    if (QFileInfo::exists(ambDir))
        m_prefsWatch.addPath(ambDir);
    if (QFileInfo(m_prefsFile).isFile())
        m_prefsWatch.addPath(m_prefsFile);
    auto onPrefsChanged = [this]() {
        if (QFileInfo(m_prefsFile).isFile() && !m_prefsWatch.files().contains(m_prefsFile))
            m_prefsWatch.addPath(m_prefsFile);
        check();
    };
    connect(&m_prefsWatch, &QFileSystemWatcher::fileChanged, this, onPrefsChanged);
    connect(&m_prefsWatch, &QFileSystemWatcher::directoryChanged, this, onPrefsChanged);
    check();
    // The Dock hears the count only while it listens: at login this may
    // be up before the shell is, and a shell started again knows nothing.
    // The shell is the one that holds the notifications' name.
    badgeAgain();
    auto *shell = new QDBusServiceWatcher(service, bus, QDBusServiceWatcher::WatchForRegistration, this);
    connect(shell, &QDBusServiceWatcher::serviceRegistered, this, &Watcher::badgeAgain);
}

QJSValue Watcher::ask(const QString &name, const QJSValueList &arguments)
{
    QJSValue answer = m_module.property(name).call(arguments);
    if (answer.isError())
        qWarning("Reminders: the watch's %s failed: %s", qPrintable(name), qPrintable(answer.toString()));
    return answer;
}

QJSValue Watcher::files()
{
    return m_engine.toScriptValue(m_store.read());
}

QString Watcher::dayTime() const
{
    // What the Settings window keeps (qml/Prefs.qml).
    const QFileInfo fi(m_prefsFile);
    if (fi.exists() && (!fi.isFile() || fi.size() > 1048576))
        return QStringLiteral("09:00");
    const QSettings prefs(m_prefsFile, QSettings::IniFormat);
    if (!prefs.value(QStringLiteral("reminders/todayNotify"), true).toBool())
        return {};
    return prefs.value(QStringLiteral("reminders/todayAt"), QStringLiteral("09:00")).toString();
}

void Watcher::check()
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    // The first time, nothing is old news; a clock set back loses nothing.
    const qint64 last = qMin(now, m_state.value(QStringLiteral("last"), now).toLongLong());
    const QString hour = dayTime();
    const QJSValue read = files();
    QVariantMap earlyLabels;
    earlyLabels.insert(QStringLiteral("5 minutes before"), QCoreApplication::translate("Ambrosia", "5 minutes before"));
    earlyLabels.insert(QStringLiteral("15 minutes before"), QCoreApplication::translate("Ambrosia", "15 minutes before"));
    earlyLabels.insert(QStringLiteral("30 minutes before"), QCoreApplication::translate("Ambrosia", "30 minutes before"));
    earlyLabels.insert(QStringLiteral("1 hour before"), QCoreApplication::translate("Ambrosia", "1 hour before"));
    earlyLabels.insert(QStringLiteral("2 hours before"), QCoreApplication::translate("Ambrosia", "2 hours before"));
    earlyLabels.insert(QStringLiteral("1 day before"), QCoreApplication::translate("Ambrosia", "1 day before"));
    earlyLabels.insert(QStringLiteral("2 days before"), QCoreApplication::translate("Ambrosia", "2 days before"));
    earlyLabels.insert(QStringLiteral("1 week before"), QCoreApplication::translate("Ambrosia", "1 week before"));
    earlyLabels.insert(QStringLiteral("1 month before"), QCoreApplication::translate("Ambrosia", "1 month before"));
    const QJSValue due = ask(QStringLiteral("due"), {read, double(last), double(now), hour, m_engine.toScriptValue(earlyLabels)});
    bool told = !due.isError();
    const int count = told ? due.property(QStringLiteral("length")).toInt() : 0;
    for (int i = 0; i < count; ++i) {
        const QJSValue each = due.property(quint32(i));
        const uint id = notify(each.property(QStringLiteral("title")).toString(), each.property(QStringLiteral("body")).toString());
        // No one to show it (the shell isn't up yet): asked again soon.
        if (id == 0) {
            told = false;
            break;
        }
        if (m_shown.size() >= 512)
            m_shown.clear();
        m_shown.insert(id, each.property(QStringLiteral("key")).toString());
    }
    if (told) {
        m_state.setValue(QStringLiteral("last"), now);
        m_state.sync();
    }
    const QJSValue today = ask(QStringLiteral("badge"), {read, double(now)});
    if (today.isNumber())
        badge(qMax(0, today.toInt()));
    const QJSValue next = ask(QStringLiteral("next"), {read, double(now), hour});
    const double when = next.isNumber() ? next.toNumber() : 0.0;
    int wait = !told ? 20000 : (std::isfinite(when) && when > 0.0) ? int(qBound(1000.0, when - double(now) + 500, double(longest))) : longest;
    // (When the day turns, tomorrow's are today's: the count changes.)
    const qint64 midnight = QDateTime::currentDateTime().date().addDays(1).startOfDay().toMSecsSinceEpoch();
    wait = int(qMin(qint64(wait), qMax(qint64(1000), midnight - now + 1000)));
    m_timer.start(wait);
}

uint Watcher::notify(const QString &title, const QString &body)
{
    QDBusMessage call = QDBusMessage::createMethodCall(service, path, service, QStringLiteral("Notify"));
    const QStringList actions{QStringLiteral("default"), QString(), QStringLiteral("complete"), tr("Complete"), QStringLiteral("later"),
                              tr("In an Hour")};
    const QVariantMap hints{
        {QStringLiteral("desktop-entry"), QStringLiteral("org.ambrosia.reminders")},
        {QStringLiteral("sound-name"), QStringLiteral("bell")},
    };
    // 0: it stays until it is answered, as a Mac's reminder does.
    // (The shell reads a body as marked-up text: the words are made plain.)
    call << tr("Reminders") << uint(0) << QStringLiteral("org.ambrosia.reminders") << title << body.toHtmlEscaped() << actions << hints << int(0);
    const QDBusMessage reply = QDBusConnection::sessionBus().call(call, QDBus::Block, 5000);
    if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().isEmpty())
        return 0;
    // NotificationStore honors hints["sound-name"] ("bell") while respecting
    // Focus / Do Not Disturb / per-app mute settings (avoiding double chimes).
    return reply.arguments().constFirst().toUInt();
}

void Watcher::badgeAgain()
{
    for (const int after : {3000, 15000}) {
        QTimer::singleShot(after, this, [this] {
            if (m_badge >= 0)
                badge(m_badge);
        });
    }
}

void Watcher::badge(int count)
{
    m_badge = count;
    // (Said each time, not only when it changes: a shell started after
    // this hears it at the next look.)
    QDBusMessage signal = QDBusMessage::createSignal(QStringLiteral("/org/ambrosia/reminders/watch"), QStringLiteral("com.canonical.Unity.LauncherEntry"),
                                                     QStringLiteral("Update"));
    const QVariantMap said{{QStringLiteral("count"), qlonglong(count)}, {QStringLiteral("count-visible"), count > 0}};
    signal << QStringLiteral("application://org.ambrosia.reminders.desktop") << said;
    QDBusConnection::sessionBus().send(signal);
}

void Watcher::acted(uint id, const QString &action)
{
    const QString key = m_shown.value(id);
    if (key.isEmpty())
        return;
    if (action == QLatin1String("default")) {
        // Reminders, in front (a second one hands over to the first).
        if (!QProcess::startDetached(QStringLiteral("ambrosia-reminders"), {}))
            qWarning("Reminders: couldn’t open Reminders");
        return;
    }
    if (action != QLatin1String("complete") && action != QLatin1String("later"))
        return;
    const qsizetype cut = key.indexOf(QLatin1Char('/'));
    if (cut <= 0)
        return;
    const QString list = key.left(cut), uid = key.mid(cut + 1);
    const QVariantList all = m_store.read();
    for (const QVariant &each : all) {
        const QVariantMap file = each.toMap();
        if (file.value(QStringLiteral("id")).toString() != list)
            continue;
        const QJSValue text = ask(action == QLatin1String("complete") ? QStringLiteral("completed") : QStringLiteral("later"),
                                  {file.value(QStringLiteral("text")).toString(), list, uid, double(QDateTime::currentMSecsSinceEpoch())});
        // (Written, the Store says so, and what is due is looked at again.)
        if (text.isString() && !text.toString().isEmpty()) {
            if (!m_store.write(list, text.toString()))
                qWarning("Reminders: couldn’t write the list %s", qPrintable(list));
            else if (action == QLatin1String("complete"))
                QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
        }
        break;
    }
}

void Watcher::closed(uint id, uint)
{
    m_shown.remove(id);
}
