#include "datetime.h"

#include "dryrun.h"

#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusPendingCallWatcher>
#include <QDateTime>
#include <QProcess>
#include <QRegularExpression>
#include <QTimeZone>
#include <QTimer>
#include <QVariantMap>
#include <algorithm>
#include <limits>

using namespace Qt::StringLiterals;

namespace
{
const auto timedate = u"org.freedesktop.timedate1"_s;
const auto timedatePath = u"/org/freedesktop/timedate1"_s;
}

DateTime::DateTime(QObject *parent)
    : QObject(parent)
{
    QDBusConnection::systemBus().connect(
        timedate,
        timedatePath,
        u"org.freedesktop.DBus.Properties"_s,
        u"PropertiesChanged"_s,
        this,
        SLOT(read()));
    read();
}

void DateTime::read()
{
    QDBusInterface date(timedate, timedatePath, timedate, QDBusConnection::systemBus());
    m_automatic = date.property("NTP").toBool();
    m_zone = date.property("Timezone").toString();
    m_source.clear();
    // Only while it's on: asking would start it otherwise.
    if (m_automatic) {
        QDBusInterface sync(u"org.freedesktop.timesync1"_s, u"/org/freedesktop/timesync1"_s, u"org.freedesktop.timesync1.Manager"_s,
                            QDBusConnection::systemBus());
        m_source = sync.property("ServerName").toString();
    }
    Q_EMIT changed();
}

QString DateTime::zoneName() const
{
    const QTimeZone zone(m_zone.toUtf8());
    return zone.isValid() ? zone.displayName(QDateTime::currentDateTime(), QTimeZone::LongName) : m_zone;
}

QString DateTime::city() const
{
    return m_zone.section(u'/', -1).replace(u'_', u' ');
}

QVariantList DateTime::zones() const
{
    QVariantList list;
    const QList<QByteArray> ids = QTimeZone::availableTimeZoneIds();
    for (const QByteArray &id : ids) {
        if (!id.contains('/'))
            continue;
        if (id.startsWith("Etc/") || id.startsWith("SystemV/")
            || id.startsWith("posix/") || id.startsWith("right/")
            || id.startsWith("Posix/") || id.startsWith("Right/"))
            continue;
        const QString zone = QString::fromUtf8(id);
        list.append(QVariantMap{{u"text"_s, QString(zone).replace(u'_', u' ')}, {u"value"_s, zone}});
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"text"_s).toString().localeAwareCompare(b.toMap().value(u"text"_s).toString()) < 0;
    });
    return list;
}

void DateTime::call(const QString &method, const QVariantList &arguments)
{
    QDBusMessage message = QDBusMessage::createMethodCall(timedate, timedatePath, timedate, method);
    message.setArguments(arguments);
    message.setInteractiveAuthorizationAllowed(true);
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::systemBus().asyncCall(message, 120000), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, watcher] {
        watcher->deleteLater();
        if (watcher->isError())
            qWarning("Settings: timedated: %s", qPrintable(watcher->error().message()));
        read();
    });
}

void DateTime::setAutomatic(bool on)
{
    if (dryRun(on ? "turn NTP on (timedated SetNTP)" : "turn NTP off (timedated SetNTP)"))
        return;
    call(u"SetNTP"_s, {on, true});
}

void DateTime::setZone(const QString &zone)
{
    const QString cleaned = zone.trimmed();
    if (cleaned.isEmpty() || !QTimeZone::isTimeZoneIdAvailable(cleaned.toUtf8()))
        return;
    if (dryRun(qPrintable(u"set the time zone to "_s + cleaned + u" (timedated SetTimezone)"_s)))
        return;
    call(u"SetTimezone"_s, {cleaned, true});
}

void DateTime::detectZone()
{
    if (dryRun("detect time zone from network location"))
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart)
            proc->deleteLater();
    });
    connect(proc, &QProcess::finished, this, [this, proc](int exitCode, QProcess::ExitStatus status) {
        const QByteArray raw = proc->read(512).trimmed();
        proc->deleteLater();
        if (status != QProcess::NormalExit || exitCode != 0 || raw.isEmpty())
            return;
        const QString tz = QString::fromUtf8(raw);
        if (tz != m_zone && QTimeZone::isTimeZoneIdAvailable(raw))
            setZone(tz);
    });
    QTimer::singleShot(6000, proc, [proc] {
        if (proc->state() != QProcess::NotRunning)
            proc->kill();
    });
    proc->start(u"curl"_s, {u"-fsS"_s, u"--proto"_s, u"=https"_s, u"--proto-redir"_s, u"=https"_s,
                            u"--max-redirs"_s, u"3"_s, u"--max-time"_s, u"4"_s, u"--max-filesize"_s, u"256"_s,
                            u"https://ipapi.co/timezone/"_s});
}

void DateTime::setSource(const QString &server)
{
    const QString cleaned = server.trimmed();
    // Only allow safe hostname/IP tokens (space-separated NTP servers).
    static const QRegularExpression valid(u"^[A-Za-z0-9._:-]+(\\s+[A-Za-z0-9._:-]+)*$"_s);
    if (!cleaned.isEmpty() && !valid.match(cleaned).hasMatch())
        return;
    if (dryRun(qPrintable(u"configure systemd-timesyncd NTP source to "_s + (cleaned.isEmpty() ? u"(default)"_s : cleaned))))
        return;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            proc->deleteLater();
            read();
        }
    });
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        proc->deleteLater();
        read();
    });
    const QString script = cleaned.isEmpty()
        ? u"rm -f /etc/systemd/timesyncd.conf.d/ambrosia.conf && systemctl restart systemd-timesyncd.service"_s
        : u"mkdir -p /etc/systemd/timesyncd.conf.d && tmp=\"/etc/systemd/timesyncd.conf.d/.ambrosia.conf.$$.tmp\" && printf '[Time]\\nNTP=%s\\n' \"$1\" > \"$tmp\" && mv -f -- \"$tmp\" /etc/systemd/timesyncd.conf.d/ambrosia.conf && systemctl restart systemd-timesyncd.service"_s;
    QStringList args = {u"/bin/sh"_s, u"-c"_s, script, u"sh"_s};
    if (!cleaned.isEmpty())
        args << cleaned;
    proc->start(u"pkexec"_s, args);
}

bool DateTime::setTime(const QString &text)
{
    const QDateTime time = QDateTime::fromString(text.trimmed(), u"yyyy-MM-dd HH:mm:ss"_s);
    const qint64 ms = time.isValid() ? time.toMSecsSinceEpoch() : -1;
    if (!time.isValid() || ms < 0 || ms > std::numeric_limits<qint64>::max() / 1000)
        return false;
    if (dryRun(qPrintable(u"set the clock to "_s + time.toString(Qt::ISODate) + u" (timedated SetTime)"_s)))
        return true;
    call(u"SetTime"_s, {QVariant::fromValue(ms * 1000), false, true});
    return true;
}
