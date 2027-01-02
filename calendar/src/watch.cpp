#include "watch.h"
#include "../../kit/clock.h"
#include "../../kit/zones.h"

#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QLocale>
#include <QProcess>
#include <QRegularExpression>
#include <QStandardPaths>
#include <QVariantMap>

#include <cmath>

namespace
{
const QString service = QStringLiteral("org.freedesktop.Notifications");
const QString path = QStringLiteral("/org/freedesktop/Notifications");
// At least this often, whatever is due when.
const int longest = 10 * 60 * 1000;
// Default Snooze (15 min) and upper bound for multi-length snooze (25 hours).
const qint64 defaultSnooze = 15 * 60 * 1000;
const qint64 maxSnooze = 25 * 60 * 60 * 1000;

qint64 snoozeDurationForAction(const QString &action)
{
    if (action == QLatin1String("snooze-5"))
        return 5 * 60 * 1000;
    if (action == QLatin1String("snooze-15") || action == QLatin1String("snooze"))
        return defaultSnooze;
    if (action == QLatin1String("snooze-60"))
        return 60 * 60 * 1000;
    if (action == QLatin1String("snooze-1440"))
        return 24 * 60 * 60 * 1000;
    return 0;
}

QString statePath()
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (base.isEmpty())
        base = QDir::homePath() + QStringLiteral("/.local/state");
    return base + QStringLiteral("/ambrosia/calendar-watch.conf");
}
}

QString Zones::here() const
{
    return kitZoneHere();
}

double Zones::offset(const QString &name, double at) const
{
    return kitZoneOffset(name, at);
}

Watcher::Watcher(const QString &root, QObject *parent)
    : QObject(parent)
    , m_store(root)
    , m_state(statePath(), QSettings::IniFormat)
{
    // The model, from the program's own resources (where the window's
    // QML finds it too).
    for (const QString &prefix : {QStringLiteral(":/qt/qml/Calendar/qml/"), QStringLiteral(":/Calendar/qml/")}) {
        m_module = m_engine.importModule(prefix + QStringLiteral("watch.mjs"));
        if (ready())
            break;
    }
    if (!ready()) {
        qWarning("Calendar: the watch couldn't read its model: %s", qPrintable(m_module.toString()));
        return;
    }
    // (An event written for another zone is told of at its moment.)
    ask(QStringLiteral("useZones"), {m_engine.newQObject(new Zones(this))});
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
    m_prefsFile = ambDir + QStringLiteral("/calendar.conf");
    if (QFileInfo(ambDir).isDir())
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
}

QSet<QString> Watcher::hiddenCalendars() const
{
    QSet<QString> hidden;
    const QFileInfo fi(m_prefsFile);
    if (!fi.exists() || !fi.isFile() || fi.size() > 1048576)
        return hidden;
    const QSettings prefs(m_prefsFile, QSettings::IniFormat);
    const QString raw = prefs.value(QStringLiteral("calendar/hidden")).toString();
    for (const QString &part : raw.split(QLatin1Char('/'), Qt::SkipEmptyParts)) {
        const QString clean = part.trimmed();
        if (!clean.isEmpty())
            hidden.insert(clean);
    }
    return hidden;
}

QJSValue Watcher::ask(const QString &name, const QJSValueList &arguments)
{
    QJSValue answer = m_module.property(name).call(arguments);
    if (answer.isError())
        qWarning("Calendar: the watch's %s failed: %s", qPrintable(name), qPrintable(answer.toString()));
    return answer;
}

QList<QJsonObject> Watcher::snoozed() const
{
    QList<QJsonObject> all;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(m_state.value(QStringLiteral("snoozed")).toString().toUtf8(), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray())
        return all;
    const QJsonArray kept = doc.array();
    for (const QJsonValue &each : kept)
        all.append(each.toObject());
    return all;
}

void Watcher::setSnoozed(const QList<QJsonObject> &all)
{
    QJsonArray kept;
    const int start = qMax(0, int(all.size()) - 128);
    for (int i = start; i < all.size(); ++i)
        kept.append(all.at(i));
    m_state.setValue(QStringLiteral("snoozed"), QString::fromUtf8(QJsonDocument(kept).toJson(QJsonDocument::Compact)));
    m_state.sync();
}

void Watcher::check()
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    // The first time, nothing is old news; a clock set back loses nothing.
    const qint64 last = qMin(now, m_state.value(QStringLiteral("last"), now).toLongLong());
    const bool hour24 = kitClock24();
    const QSet<QString> hidden = hiddenCalendars();
    QVariantList visibleFiles;
    for (const QVariant &entry : m_store.read()) {
        const QString id = entry.toMap().value(QStringLiteral("id")).toString();
        if (!hidden.contains(id))
            visibleFiles.append(entry);
    }
    const QJSValue read = m_engine.toScriptValue(visibleFiles);
    const QString defaultTitle = QCoreApplication::translate("Ambrosia", "New Event");
    const QLocale loc;
    QVariantList months;
    months.reserve(12);
    for (int m = 1; m <= 12; ++m)
        months.append(loc.monthName(m, QLocale::ShortFormat));
    QVariantMap labels;
    labels.insert(QStringLiteral("today"), QCoreApplication::translate("Ambrosia", "Today"));
    labels.insert(QStringLiteral("tomorrow"), QCoreApplication::translate("Ambrosia", "Tomorrow"));
    labels.insert(QStringLiteral("yesterday"), QCoreApplication::translate("Ambrosia", "Yesterday"));
    labels.insert(QStringLiteral("atFormat"), QCoreApplication::translate("Ambrosia", "%1 at %2"));
    labels.insert(QStringLiteral("locale"), loc.name());
    labels.insert(QStringLiteral("months"), months);
    const QJSValue due = ask(QStringLiteral("due"), {read, double(last), double(now), hour24, defaultTitle, m_engine.toScriptValue(labels)});
    bool told = !due.isError();
    // What came due, then what was put off until now.
    QList<QJsonObject> tell;
    const int count = told ? due.property(QStringLiteral("length")).toInt() : 0;
    for (int i = 0; i < count; ++i)
        tell.append(QJsonObject::fromVariantMap(due.property(quint32(i)).toVariant().toMap()));
    QList<QJsonObject> later;
    qint64 soonest = 0;
    for (const QJsonObject &each : snoozed()) {
        const double atVal = each.value(QLatin1String("at")).toDouble(0.0);
        if (!std::isfinite(atVal) || atVal <= 0.0)
            continue;
        const qint64 at = qint64(atVal);
        // (A clock set far back: not put off for longer than was asked.)
        if (at <= now || at > now + maxSnooze) {
            tell.append(each);
        } else {
            later.append(each);
            soonest = soonest == 0 ? at : qMin(soonest, at);
        }
    }
    for (const QJsonObject &each : tell) {
        const uint id = told ? notify(each.value(QLatin1String("title")).toString(), each.value(QLatin1String("body")).toString()) : 0;
        // No one to show it (the shell isn't up yet): asked again soon,
        // and one that was put off stays put off.
        if (id == 0) {
            told = false;
            if (each.contains(QLatin1String("at")))
                later.append(each);
            continue;
        }
        if (m_shown.size() >= 512)
            m_shown.clear();
        m_shown.insert(id, each);
    }
    if (told) {
        m_state.setValue(QStringLiteral("last"), now);
        setSnoozed(later);
    }
    const QJSValue next = ask(QStringLiteral("next"), {read, double(now)});
    const double nextNum = next.isNumber() ? next.toNumber() : 0.0;
    qint64 when = (std::isfinite(nextNum) && nextNum > 0.0) ? qint64(nextNum) : 0;
    if (soonest > 0 && (when == 0 || soonest < when))
        when = soonest;
    const int wait = !told ? 20000 : when > 0 ? int(qBound(qint64(1000), when - now + 500, qint64(longest))) : longest;
    m_timer.start(wait);
}

uint Watcher::notify(const QString &title, const QString &body)
{
    QDBusMessage call = QDBusMessage::createMethodCall(service, path, service, QStringLiteral("Notify"));
    const QStringList actions{
        QStringLiteral("default"), QString(),
        QStringLiteral("snooze-5"), tr("Snooze 5 min"),
        QStringLiteral("snooze-15"), tr("Snooze 15 min"),
        QStringLiteral("snooze-60"), tr("Snooze 1 hr"),
        QStringLiteral("snooze-1440"), tr("Tomorrow"),
    };
    const QVariantMap hints{
        {QStringLiteral("desktop-entry"), QStringLiteral("org.ambrosia.calendar")},
        {QStringLiteral("sound-name"), QStringLiteral("bell")},
    };
    // 0: it stays until it is answered, as a Mac's alert does.
    // (The shell reads a body as marked-up text: the words are made plain
    // and a new line said its way.)
    const QString said = body.toHtmlEscaped().replace(QLatin1Char('\n'), QLatin1String("<br/>"));
    call << tr("Calendar") << uint(0) << QStringLiteral("org.ambrosia.calendar") << title << said << actions << hints << int(0);
    const QDBusMessage reply = QDBusConnection::sessionBus().call(call, QDBus::Block, 5000);
    if (reply.type() != QDBusMessage::ReplyMessage || reply.arguments().isEmpty())
        return 0;
    // NotificationStore honors hints["sound-name"] ("bell") while respecting
    // Focus / Do Not Disturb / per-app mute settings (avoiding double chimes).
    return reply.arguments().constFirst().toUInt();
}

void Watcher::acted(uint id, const QString &action)
{
    if (!m_shown.contains(id))
        return;
    QJsonObject told = m_shown.value(id);
    if (action == QLatin1String("default")) {
        // Calendar, in front, on the event's day (a second one hands
        // over to the first).
        const QString day = told.value(QLatin1String("day")).toString().trimmed();
        static const QRegularExpression isoDay(QStringLiteral("^\\d{4}-\\d{2}-\\d{2}$"));
        const QStringList args = isoDay.match(day).hasMatch() ? QStringList{QStringLiteral("--day"), day} : QStringList{};
        if (!QProcess::startDetached(QStringLiteral("ambrosia-calendar"), args))
            qWarning("Calendar: couldn’t open Calendar");
        return;
    }
    const qint64 delay = snoozeDurationForAction(action);
    if (delay <= 0)
        return;
    told.insert(QLatin1String("at"), double(QDateTime::currentMSecsSinceEpoch() + delay));
    QList<QJsonObject> all = snoozed();
    all.append(told);
    setSnoozed(all);
    check();
}

void Watcher::closed(uint id, uint)
{
    m_shown.remove(id);
}
