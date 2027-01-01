#include "displays.h"

#include <KConfigGroup>
#include <KSharedConfig>

#include <KScreen/Config>
#include <KScreen/ConfigMonitor>
#include <KScreen/EDID>
#include <KScreen/GetConfigOperation>
#include <KScreen/Mode>
#include <KScreen/Output>
#include <KScreen/SetConfigOperation>
#include <QCoreApplication>
#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QStandardPaths>
#include <QtEndian>

#include <algorithm>
#include <cmath>

using namespace KScreen;

namespace
{
const QString brightnessService = QStringLiteral("org.kde.ScreenBrightness");
const QString brightnessPath = QStringLiteral("/org/kde/ScreenBrightness");

// The Mac's choices run from "Larger Text" to "More Space"; KWin's scale
// gives the same, each looking like the mode's size divided by it. None
// smaller than a Mac offers (1024 wide).
constexpr double scales[] = {2.0, 1.75, 1.5, 1.25, 1.0};

QString nameOf(const OutputPtr &output)
{
    if (output->type() == Output::Panel)
        return QCoreApplication::translate("Ambrosia", "Built-in Display");
    if (output->edid()) {
        const QString model = output->edid()->name().trimmed();
        if (!model.isEmpty())
            return model;
        const QString vendor = output->edid()->vendor().trimmed();
        if (!vendor.isEmpty())
            return QCoreApplication::translate("Ambrosia", "%1 Display").arg(vendor);
    }
    const QString port = output->name().trimmed();
    return port.isEmpty() ? QCoreApplication::translate("Ambrosia", "Display") : port;
}

QString hertz(float rate)
{
    if (!std::isfinite(rate) || rate <= 0.0f)
        return QCoreApplication::translate("Ambrosia", "%1 Hertz").arg(60);
    const double rounded = std::round(rate);
    const QString value = std::abs(rate - rounded) < 0.005 ? QString::number(int(rounded)) : QString::number(rate, 'f', 2);
    return QCoreApplication::translate("Ambrosia", "%1 Hertz").arg(value);
}

QString rotationName(Output::Rotation rotation)
{
    switch (rotation) {
    case Output::Right:
        return QStringLiteral("90");
    case Output::Inverted:
        return QStringLiteral("180");
    case Output::Left:
        return QStringLiteral("270");
    default:
        return QStringLiteral("0");
    }
}

// An ICC profile's own name (its 'desc' tag, in a v2 or v4 profile), else
// its file's.
QString profileName(const QString &path)
{
    if (!QFileInfo(path).isFile())
        return QFileInfo(path).completeBaseName();
    QFile file(path);
    const QByteArray icc = file.open(QIODevice::ReadOnly) ? file.read(1 << 20) : QByteArray();
    const auto u32 = [&](qsizetype at) { return at + 4 <= icc.size() ? qFromBigEndian<quint32>(icc.constData() + at) : 0u; };
    const quint32 tags = u32(128);
    for (quint32 i = 0; i < tags && i < 256; ++i) {
        const qsizetype entry = 132 + 12 * i;
        if (entry + 12 > icc.size())
            break;
        if (icc.mid(entry, 4) != "desc")
            continue;
        const qsizetype at = u32(entry + 4);
        if (at <= 0 || at + 12 > icc.size())
            break;
        if (icc.mid(at, 4) == "desc") {
            const qsizetype len = std::min<qsizetype>(u32(at + 8), std::min<qsizetype>(icc.size() - (at + 12), 4096));
            const QString text = len > 0 ? QString::fromLatin1(icc.mid(at + 12, len)).trimmed().remove(QChar(0)) : QString();
            if (!text.isEmpty())
                return text;
        } else if (icc.mid(at, 4) == "mluc" && u32(at + 8) > 0 && at + 28 <= icc.size()) {
            const quint32 off = u32(at + 24);
            const quint32 rawLen = u32(at + 20);
            if (qsizetype(off) < icc.size() - at && rawLen > 0) {
                const qsizetype len = std::min<qsizetype>(rawLen, std::min<qsizetype>(icc.size() - at - qsizetype(off), 4096));
                const QByteArray utf16 = icc.mid(at + qsizetype(off), len);
                QString text;
                for (qsizetype c = 0; c + 1 < utf16.size(); c += 2)
                    text += QChar(qFromBigEndian<quint16>(utf16.constData() + c));
                if (!text.trimmed().isEmpty())
                    return text.trimmed();
            }
        }
        break;
    }
    return QFileInfo(path).completeBaseName();
}

// ICC profiles installed for anyone or for this user (including colord/subdirectories), by name.
QVariantList iccProfiles()
{
    QStringList dirs = QStandardPaths::locateAll(QStandardPaths::GenericDataLocation, QStringLiteral("icc"), QStandardPaths::LocateDirectory);
    dirs << QStringLiteral("/usr/share/color/icc") << QStringLiteral("/var/lib/colord/icc");
    QVariantList profiles;
    QSet<QString> seen;
    for (const QString &dir : std::as_const(dirs)) {
        if (!QFileInfo(dir).isDir())
            continue;
        QDirIterator it(dir, {QStringLiteral("*.icc"), QStringLiteral("*.icm")}, QDir::Files | QDir::NoSymLinks, QDirIterator::Subdirectories);
        while (it.hasNext() && profiles.size() < 2000) {
            const QFileInfo file(it.next());
            if (!file.isFile())
                continue;
            const QString canon = file.canonicalFilePath();
            if (canon.isEmpty() || seen.contains(canon))
                continue;
            seen.insert(canon);
            profiles.append(QVariantMap{{QStringLiteral("id"), file.absoluteFilePath()}, {QStringLiteral("name"), profileName(file.absoluteFilePath())}});
        }
    }
    std::sort(profiles.begin(), profiles.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(QStringLiteral("name")).toString().localeAwareCompare(b.toMap().value(QStringLiteral("name")).toString()) < 0;
    });
    return profiles;
}
}

namespace
{
KConfigGroup preferences()
{
    return KSharedConfig::openConfig(QStringLiteral("ambrosiarc"))->group(QStringLiteral("Displays"));
}
}

Displays::Displays(QObject *parent)
    : QObject(parent)
{
    m_showAsList = preferences().readEntry("ShowResolutionsAsList", false);
    connect(ConfigMonitor::instance(), &ConfigMonitor::configurationChanged, this, &Displays::readBrightness);
    read();

    QDBusConnection bus = QDBusConnection::sessionBus();
    bus.connect(brightnessService, QString(), QStringLiteral("org.freedesktop.DBus.Properties"), QStringLiteral("PropertiesChanged"),
                this, SLOT(readBrightness()));
    bus.connect(brightnessService, brightnessPath, brightnessService, QStringLiteral("DisplayAdded"), this, SLOT(readBrightness()));
    bus.connect(brightnessService, brightnessPath, brightnessService, QStringLiteral("DisplayRemoved"), this, SLOT(readBrightness()));
}

void Displays::read()
{
    auto *get = new GetConfigOperation();
    connect(get, &ConfigOperation::finished, this, [this](ConfigOperation *op) {
        if (op->hasError()) {
            qWarning("Settings: no display configuration: %s", qPrintable(op->errorString()));
            return;
        }
        m_config = qobject_cast<GetConfigOperation *>(op)->config();
        ConfigMonitor::instance()->addConfig(m_config);
        readBrightness();
    });
}

OutputPtr Displays::output(int id) const
{
    return m_config ? m_config->output(id) : OutputPtr();
}

// Which of the brightness service's displays is which output: the built-in
// one by being built in, the others by the model their label carries.
void Displays::readBrightness()
{
    m_brightness.clear();
    if (!m_config)
        return;
    QDBusInterface service(brightnessService, brightnessPath, brightnessService);
    const QStringList names = service.isValid() ? service.property("DisplaysDBusNames").toStringList() : QStringList();
    QList<QVariantMap> unclaimed;
    for (const QString &name : names) {
        if (name.isEmpty())
            continue;
        const QString path = brightnessPath + QLatin1Char('/') + name;
        QDBusInterface display(brightnessService, path, QStringLiteral("org.kde.ScreenBrightness.Display"));
        const int max = display.property("MaxBrightness").toInt();
        if (max <= 0)
            continue;
        unclaimed.append({{QStringLiteral("path"), path},
                          {QStringLiteral("label"), display.property("Label")},
                          {QStringLiteral("internal"), display.property("IsInternal")},
                          {QStringLiteral("max"), max},
                          {QStringLiteral("value"), std::clamp(display.property("Brightness").toInt() / double(max), 0.0, 1.0)}});
    }
    QList<OutputPtr> unmatchedExternal;
    for (const OutputPtr &output : m_config->outputs()) {
        if (!output->isConnected() || !output->isEnabled())
            continue;
        const bool builtIn = output->type() == Output::Panel;
        const QString model = output->edid() ? output->edid()->name().trimmed() : QString();
        bool matched = false;
        for (auto it = unclaimed.begin(); it != unclaimed.end(); ++it) {
            const bool internal = it->value(QStringLiteral("internal")).toBool();
            if (builtIn ? internal : (!internal && !model.isEmpty() && it->value(QStringLiteral("label")).toString().contains(model, Qt::CaseInsensitive))) {
                m_brightness.insert(output->id(), *it);
                unclaimed.erase(it);
                matched = true;
                break;
            }
        }
        if (!matched && !builtIn)
            unmatchedExternal.append(output);
    }
    // Single external monitor with a single unclaimed DDC/CI brightness device: pair them
    // even when PowerDevil's display label differs slightly from EDID product name.
    if (unmatchedExternal.size() == 1) {
        QList<QVariantMap> externalBright;
        for (const QVariantMap &b : std::as_const(unclaimed)) {
            if (!b.value(QStringLiteral("internal")).toBool())
                externalBright.append(b);
        }
        if (externalBright.size() == 1)
            m_brightness.insert(unmatchedExternal.first()->id(), externalBright.first());
    }
    refresh();
}

void Displays::refresh()
{
    if (!m_config)
        return;
    QList<OutputPtr> outputs;
    for (const OutputPtr &output : m_config->outputs()) {
        if (output->isConnected() && output->isEnabled() && output->currentMode())
            outputs.append(output);
    }
    std::sort(outputs.begin(), outputs.end(), [](const OutputPtr &a, const OutputPtr &b) { return a->priority() < b->priority(); });

    QVariantList list;
    for (const OutputPtr &output : std::as_const(outputs)) {
        const ModePtr mode = output->currentMode();
        const QSize size = mode->size();
        const bool builtIn = output->type() == Output::Panel;

        QVariantList choices;
        for (const double scale : scales) {
            const int width = std::lround(size.width() / scale);
            if (width >= 1024 || scale == 1.0)
                choices.append(QVariantMap{{QStringLiteral("scale"), scale},
                                           {QStringLiteral("width"), width},
                                           {QStringLiteral("height"), int(std::lround(size.height() / scale))}});
        }
        // KWin's own default: the scale that brings the display to the
        // density meant for it (a laptop's is seen closer than a desk's).
        double defaultScale = 1.0;
        if (output->sizeMm().height() > 0) {
            const double dpi = size.height() / (output->sizeMm().height() / 25.4);
            const double wanted = dpi / (builtIn ? 125.0 : 96.0);
            for (const QVariant &choice : std::as_const(choices)) {
                const double scale = choice.toMap().value(QStringLiteral("scale")).toDouble();
                if (std::abs(scale - wanted) < std::abs(defaultScale - wanted))
                    defaultScale = scale;
            }
        }

        // The rates the mode's size comes in, fastest first.
        QList<ModePtr> modes;
        for (const ModePtr &other : output->modes()) {
            if (other->size() == size)
                modes.append(other);
        }
        std::sort(modes.begin(), modes.end(), [](const ModePtr &a, const ModePtr &b) { return a->refreshRate() > b->refreshRate(); });
        QVariantList rates;
        QSet<QString> texts;
        for (const ModePtr &other : std::as_const(modes)) {
            const QString text = hertz(other->refreshRate());
            if (other->id() != mode->id() && texts.contains(text))
                continue;
            texts.insert(text);
            rates.append(QVariantMap{{QStringLiteral("id"), other->id()}, {QStringLiteral("text"), text}});
        }

        QVariantList profiles{QVariantMap{{QStringLiteral("id"), QStringLiteral("srgb")}, {QStringLiteral("name"), QStringLiteral("sRGB IEC61966-2.1")}}};
        if (output->capabilities() & Output::Capability::BuiltInColorProfile)
            profiles.append(QVariantMap{{QStringLiteral("id"), QStringLiteral("edid")}, {QStringLiteral("name"), nameOf(output)}});
        if (output->capabilities() & Output::Capability::IccProfile)
            profiles += iccProfiles();
        QString profile = QStringLiteral("srgb");
        if (output->colorProfileSource() == Output::ColorProfileSource::EDID)
            profile = QStringLiteral("edid");
        else if (output->colorProfileSource() == Output::ColorProfileSource::ICC && !output->iccProfilePath().isEmpty())
            profile = output->iccProfilePath();

        const QVariantMap brightness = m_brightness.value(output->id());
        const bool hdrCapable = bool(output->capabilities() & Output::Capability::HighDynamicRange);
        const bool isPrimary = (!outputs.isEmpty() && outputs.first()->id() == output->id());
        const QString useAs = isPrimary ? QStringLiteral("main")
            : (output->replicationSource() != 0 ? QStringLiteral("mirror") : QStringLiteral("extended"));
        list.append(QVariantMap{
            {QStringLiteral("id"), output->id()},
            {QStringLiteral("name"), nameOf(output)},
            {QStringLiteral("builtIn"), builtIn},
            {QStringLiteral("scale"), output->scale()},
            {QStringLiteral("scales"), choices},
            {QStringLiteral("defaultScale"), defaultScale},
            {QStringLiteral("rate"), mode->id()},
            {QStringLiteral("rates"), rates},
            {QStringLiteral("rotation"), rotationName(output->rotation())},
            {QStringLiteral("profile"), profile},
            {QStringLiteral("profiles"), profiles},
            {QStringLiteral("dimmable"), !brightness.isEmpty()},
            {QStringLiteral("brightness"), brightness.value(QStringLiteral("value"), 1.0)},
            {QStringLiteral("hdrCapable"), hdrCapable},
            {QStringLiteral("hdr"), hdrCapable && output->isHdrEnabled()},
            {QStringLiteral("primary"), isPrimary},
            {QStringLiteral("useAs"), useAs},
        });
    }
    if (list == m_list)
        return;
    m_list = list;
    Q_EMIT changed();
}

void Displays::apply()
{
    if (!m_config)
        return;
    auto *set = new SetConfigOperation(m_config);
    connect(set, &ConfigOperation::finished, this, [](ConfigOperation *op) {
        if (op->hasError())
            qWarning("Settings: the displays didn't change: %s", qPrintable(op->errorString()));
    });
}

void Displays::setShowAsList(bool on)
{
    if (m_showAsList == on)
        return;
    m_showAsList = on;
    KConfigGroup group = preferences();
    group.writeEntry("ShowResolutionsAsList", on);
    group.sync();
    Q_EMIT showAsListChanged();
}

void Displays::setScale(int id, double scale)
{
    if (!std::isfinite(scale))
        return;
    const double clamped = std::clamp(scale, 0.5, 4.0);
    if (const OutputPtr out = output(id); out && !qFuzzyCompare(out->scale(), clamped)) {
        out->setScale(clamped);
        apply();
    }
}

void Displays::setRate(int id, const QString &modeId)
{
    if (const OutputPtr out = output(id); out && out->mode(modeId) && out->currentModeId() != modeId) {
        out->setCurrentModeId(modeId);
        apply();
    }
}

void Displays::setRotation(int id, const QString &rotation)
{
    const OutputPtr out = output(id);
    if (!out)
        return;
    const Output::Rotation wanted = rotation == QLatin1String("90") ? Output::Right
        : rotation == QLatin1String("180")                           ? Output::Inverted
        : rotation == QLatin1String("270")                           ? Output::Left
                                                                     : Output::None;
    if (out->rotation() != wanted) {
        out->setRotation(wanted);
        apply();
    }
}

void Displays::setProfile(int id, const QString &profile)
{
    const OutputPtr out = output(id);
    if (!out)
        return;
    if (profile == QLatin1String("srgb")) {
        out->setColorProfileSource(Output::ColorProfileSource::sRGB);
    } else if (profile == QLatin1String("edid")) {
        out->setColorProfileSource(Output::ColorProfileSource::EDID);
    } else {
        if (!QFileInfo(profile).isFile())
            return;
        out->setIccProfilePath(profile);
        out->setColorProfileSource(Output::ColorProfileSource::ICC);
    }
    apply();
}

void Displays::setBrightness(int id, double value)
{
    if (!std::isfinite(value))
        return;
    const QVariantMap display = m_brightness.value(id);
    if (display.isEmpty())
        return;
    QDBusMessage call = QDBusMessage::createMethodCall(brightnessService, display.value(QStringLiteral("path")).toString(),
                                                       QStringLiteral("org.kde.ScreenBrightness.Display"), QStringLiteral("SetBrightness"));
    call << int(std::lround(std::clamp(value, 0.0, 1.0) * display.value(QStringLiteral("max")).toInt())) << 0u;
    QDBusConnection::sessionBus().asyncCall(call);
}

void Displays::setHdr(int id, bool on)
{
    const OutputPtr out = output(id);
    if (!out || !(out->capabilities() & Output::Capability::HighDynamicRange))
        return;
    if (out->isHdrEnabled() != on) {
        out->setHdrEnabled(on);
        apply();
    }
}

void Displays::setUseAs(int id, const QString &mode)
{
    if (!m_config)
        return;
    const OutputPtr target = output(id);
    if (!target)
        return;
    QList<OutputPtr> active;
    for (const OutputPtr &o : m_config->outputs()) {
        if (o->isConnected() && o->isEnabled())
            active.append(o);
    }
    if (active.size() < 2)
        return;
    std::sort(active.begin(), active.end(), [](const OutputPtr &a, const OutputPtr &b) { return a->priority() < b->priority(); });

    if (mode == QLatin1String("main")) {
        target->setReplicationSource(0);
        target->setPriority(1);
        uint32_t next = 2;
        for (const OutputPtr &o : std::as_const(active)) {
            if (o->id() == target->id())
                continue;
            o->setPriority(next++);
        }
        apply();
    } else if (mode == QLatin1String("extended")) {
        if (target->replicationSource() != 0) {
            target->setReplicationSource(0);
            apply();
        }
    } else if (mode == QLatin1String("mirror")) {
        const OutputPtr primary = active.first();
        if (primary && primary->id() != target->id() && target->replicationSource() != primary->id()) {
            target->setReplicationSource(primary->id());
            apply();
        }
    }
}
