#include "trackpad.h"
#include "dryrun.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>

#include <algorithm>
#include <cmath>

using namespace Qt::StringLiterals;

namespace
{
KConfigGroup missionConfig()
{
    const KSharedConfigPtr cfg = KSharedConfig::openConfig(u"kwinrc"_s);
    cfg->reparseConfiguration();
    return cfg->group(u"Effect-ambrosia_mission"_s);
}

void writeMissionKey(const QString &key, const QVariant &value)
{
    if (dryRun(qPrintable(u"set ambrosia_mission %1 (kwinrc)"_s.arg(key))))
        return;
    KConfigGroup group = missionConfig();
    group.writeEntry(key, value, KConfig::Notify);
    group.sync();
    QDBusMessage msg = QDBusMessage::createMethodCall(
        u"org.kde.KWin"_s, u"/Effects"_s, u"org.kde.kwin.Effects"_s, u"reconfigureEffect"_s);
    msg.setArguments({u"ambrosia_mission"_s});
    QDBusConnection::sessionBus().asyncCall(msg);
}

QString fingersToMode(int n)
{
    if (n <= 0)
        return u"off"_s;
    return n == 4 ? u"four"_s : u"three"_s;
}

int modeToFingers(const QString &mode)
{
    if (mode == u"off")
        return 0;
    return mode == u"four" ? 4 : 3;
}
}

Trackpad::Trackpad(QObject *parent)
    : QObject(parent)
{
    read();
}

void Trackpad::read()
{
    m_pads.read();
    Q_EMIT changed();
}

void Trackpad::setAll(const char *name, const QVariant &value)
{
    m_pads.setAll(name, value);
    Q_EMIT changed();
}

qreal Trackpad::speed() const
{
    return (m_pads.first("pointerAcceleration", "supportsPointerAcceleration").toDouble() + 1) / 2;
}
void Trackpad::setSpeed(qreal value)
{
    if (!std::isfinite(value))
        return;
    setAll("pointerAcceleration", std::clamp(value, 0.0, 1.0) * 2 - 1);
}

QString Trackpad::secondaryClick() const
{
    return m_pads.first("clickMethodAreas", "supportsClickMethodAreas").toBool() ? u"corner"_s : u"twoFingers"_s;
}
void Trackpad::setSecondaryClick(const QString &where)
{
    setAll(where == u"corner" ? "clickMethodAreas" : "clickMethodClickfinger", true);
}
bool Trackpad::twoFingerClick() const
{
    return m_pads.any("supportsClickMethodClickfinger");
}
bool Trackpad::cornerClick() const
{
    return m_pads.any("supportsClickMethodAreas");
}

bool Trackpad::canTap() const
{
    return m_pads.first("tapFingerCount").toInt() > 0;
}
bool Trackpad::tapToClick() const
{
    return m_pads.first("tapToClick").toBool();
}
void Trackpad::setTapToClick(bool on)
{
    setAll("tapToClick", on);
}

bool Trackpad::naturalScroll() const
{
    return m_pads.first("naturalScroll", "supportsNaturalScroll").toBool();
}
void Trackpad::setNaturalScroll(bool on)
{
    setAll("naturalScroll", on);
}

QString Trackpad::dragging() const
{
    if (!m_pads.first("tapAndDrag").toBool())
        return QStringLiteral("off");
    return m_pads.first("tapDragLock").toBool() ? QStringLiteral("lock") : QStringLiteral("tap");
}
void Trackpad::setDragging(const QString &how)
{
    setAll("tapAndDrag", how != QLatin1String("off"));
    setAll("tapDragLock", how == QLatin1String("lock"));
}

QString Trackpad::missionControlGesture() const
{
    return fingersToMode(missionConfig().readEntry("MissionControlFingers", 3));
}
void Trackpad::setMissionControlGesture(const QString &mode)
{
    writeMissionKey(u"MissionControlFingers"_s, modeToFingers(mode));
    Q_EMIT changed();
}

QString Trackpad::appExposeGesture() const
{
    return fingersToMode(missionConfig().readEntry("AppExposeFingers", 3));
}
void Trackpad::setAppExposeGesture(const QString &mode)
{
    writeMissionKey(u"AppExposeFingers"_s, modeToFingers(mode));
    Q_EMIT changed();
}

bool Trackpad::pinchSearch() const
{
    return missionConfig().readEntry("PinchSearch", true);
}
void Trackpad::setPinchSearch(bool on)
{
    writeMissionKey(u"PinchSearch"_s, on);
    Q_EMIT changed();
}

bool Trackpad::showDesktopGesture() const
{
    return missionConfig().readEntry("ShowDesktop", true);
}
void Trackpad::setShowDesktopGesture(bool on)
{
    writeMissionKey(u"ShowDesktop"_s, on);
    Q_EMIT changed();
}
