#include "keyboard.h"
#include "keyboard_layouts.h"

#include "dryrun.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QDBusConnection>
#include <QDBusInterface>
#include <QDBusMessage>
#include <QDBusReply>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <cmath>

using namespace Qt::StringLiterals;

namespace
{
// The Mac's key repeat intervals and delays, in its 15 ms units (its
// KeyRepeat and InitialKeyRepeat steps), as KDE's repeats a second and ms.
constexpr int repeatTicks[] = {120, 90, 60, 30, 12, 6, 2};
constexpr int delayTicks[] = {120, 94, 68, 35, 25, 15};

KConfigGroup keyboardGroup()
{
    static KSharedConfigPtr config = KSharedConfig::openConfig(u"kcminputrc"_s, KConfig::NoGlobals);
    config->reparseConfiguration();
    return config->group(u"Keyboard"_s);
}

const auto upower = u"org.freedesktop.UPower"_s;
const auto backlightPath = u"/org/freedesktop/UPower/KbdBacklight"_s;
const auto backlightInterface = u"org.freedesktop.UPower.KbdBacklight"_s;

// "us" → "English (US)", from xkb's own list.
QString layoutName(const QString &layout, const QString &variant)
{
    static const QStringList lines = [] {
        const QString evdev = u"/usr/share/X11/xkb/rules/evdev.lst"_s;
        QFile list(evdev);
        if (!QFileInfo(evdev).isFile() || !list.open(QIODevice::ReadOnly))
            return QStringList();
        return QString::fromUtf8(list.read(2 << 20)).split(u'\n');
    }();
    if (lines.isEmpty())
        return layout;
    QString section;
    QString found;
    static const QRegularExpression wsRe(u"\\s"_s);
    for (const QString &line : lines) {
        if (line.startsWith(u'!')) {
            section = line.mid(1).trimmed();
            continue;
        }
        const QString trimmed = line.trimmed();
        const int gap = trimmed.indexOf(wsRe);
        if (gap < 0)
            continue;
        const QString key = trimmed.left(gap);
        const QString name = trimmed.mid(gap).trimmed();
        if (variant.isEmpty() && section == u"layout" && key == layout)
            return name;
        if (!variant.isEmpty() && section == u"variant" && key == variant && name.startsWith(layout + u':'))
            found = name.mid(layout.size() + 1).trimmed();
    }
    return found.isEmpty() ? layout : found;
}
}

Keyboard::Keyboard(QObject *parent)
    : QObject(parent)
{
    QDBusConnection::systemBus().connect(
        upower,
        backlightPath,
        backlightInterface,
        u"BrightnessChanged"_s,
        this,
        SLOT(read()));
    read();
}

void Keyboard::read()
{
    QDBusInterface light(upower, backlightPath, backlightInterface, QDBusConnection::systemBus());
    const QDBusReply<int> max = light.call(u"GetMaxBrightness"_s);
    m_maxBrightness = max.isValid() ? max.value() : 0;
    const QDBusReply<int> now = light.call(u"GetBrightness"_s);
    m_brightness = now.isValid() ? now.value() : 0;
    Q_EMIT changed();
}

// The step nearest what's set (on a log scale: rates far apart), so a value
// KDE's own module chose still shows.
int Keyboard::repeatStep() const
{
    const KConfigGroup group = keyboardGroup();
    if (group.readEntry("KeyRepeat", u"repeat"_s) != u"repeat")
        return 0;
    double rate = group.readEntry("RepeatRate", 25.0);
    if (!std::isfinite(rate) || rate < 0.1)
        rate = 25.0;
    int best = 1;
    for (int i = 0; i < 7; ++i)
        if (std::abs(std::log(1000.0 / (15 * repeatTicks[i])) - std::log(rate)) < std::abs(std::log(1000.0 / (15 * repeatTicks[best - 1])) - std::log(rate)))
            best = i + 1;
    return best;
}

void Keyboard::setRepeatStep(int step)
{
    step = std::clamp(step, 0, 7);
    if (step == repeatStep())
        return;
    if (!dryRun(qPrintable(u"set key repeat to step %1 (kcminputrc)"_s.arg(step)))) {
        KConfigGroup group = keyboardGroup();
        group.writeEntry("KeyRepeat", step == 0 ? u"nothing"_s : u"repeat"_s, KConfig::Notify);
        if (step > 0)
            group.writeEntry("RepeatRate", std::round(100000.0 / (15 * repeatTicks[step - 1])) / 100, KConfig::Notify);
        group.sync();
    }
    Q_EMIT changed();
}

int Keyboard::delayStep() const
{
    const int delay = keyboardGroup().readEntry("RepeatDelay", 600);
    int best = 0;
    for (int i = 0; i < 6; ++i)
        if (std::abs(delayTicks[i] * 15 - delay) < std::abs(delayTicks[best] * 15 - delay))
            best = i;
    return best;
}

void Keyboard::setDelayStep(int step)
{
    step = std::clamp(step, 0, 5);
    if (step == delayStep())
        return;
    if (!dryRun(qPrintable(u"set the delay until repeat to %1 ms (kcminputrc)"_s.arg(delayTicks[step] * 15)))) {
        KConfigGroup group = keyboardGroup();
        group.writeEntry("RepeatDelay", delayTicks[step] * 15, KConfig::Notify);
        group.sync();
    }
    Q_EMIT changed();
}

qreal Keyboard::brightness() const
{
    return m_maxBrightness > 0 ? qreal(m_brightness) / m_maxBrightness : 0;
}

void Keyboard::setBrightness(qreal value)
{
    if (m_maxBrightness <= 0 || !std::isfinite(value))
        return;
    const int level = qRound(std::clamp(value, 0.0, 1.0) * m_maxBrightness);
    if (level == m_brightness)
        return;
    m_brightness = level;
    if (!dryRun("set the keyboard's backlight (UPower)")) {
        QDBusInterface light(upower, backlightPath, backlightInterface, QDBusConnection::systemBus());
        light.asyncCall(u"SetBrightness"_s, level);
    }
    Q_EMIT changed();
}

// The layouts in use, as the Mac names its sources: "A and B", "A, B and C".
QString Keyboard::inputSources() const
{
    KSharedConfigPtr kxkb = KSharedConfig::openConfig(u"kxkbrc"_s, KConfig::NoGlobals);
    kxkb->reparseConfiguration();
    const KConfigGroup layout = kxkb->group(u"Layout"_s);
    QStringList layouts = layout.readEntry("Use", false) ? layout.readEntry("LayoutList", QString()).split(u',', Qt::SkipEmptyParts) : QStringList();
    QStringList variants = layout.readEntry("VariantList", QString()).split(u',');
    if (layouts.isEmpty()) {
        QDBusInterface localed(u"org.freedesktop.locale1"_s, u"/org/freedesktop/locale1"_s, u"org.freedesktop.locale1"_s, QDBusConnection::systemBus());
        layouts = localed.property("X11Layout").toString().split(u',', Qt::SkipEmptyParts);
        variants = localed.property("X11Variant").toString().split(u',');
    }
    if (layouts.isEmpty())
        layouts = {u"us"_s};
    QStringList names;
    for (int i = 0; i < layouts.size(); ++i)
        names.append(layoutName(layouts.at(i).trimmed(), variants.value(i).trimmed()));
    if (names.size() == 1)
        return names.first();
    const QString last = names.takeLast();
    return tr("%1 and %2").arg(names.join(u", "_s), last);
}

QVariantList Keyboard::availableInputSources() const
{
    QVariantList out;
    const QString evdev = u"/usr/share/X11/xkb/rules/evdev.lst"_s;
    QFile list(evdev);
    if (QFileInfo(evdev).isFile() && list.open(QIODevice::ReadOnly)) {
        const QStringList lines = QString::fromUtf8(list.read(2 << 20)).split(u'\n');
        QString section;
        static const QRegularExpression wsRe(u"\\s"_s);
        for (const QString &line : lines) {
            if (line.startsWith(u'!')) {
                section = line.mid(1).trimmed();
                continue;
            }
            if (section != u"layout")
                continue;
            const QString trimmed = line.trimmed();
            const int gap = trimmed.indexOf(wsRe);
            if (gap <= 0)
                continue;
            const QString code = trimmed.left(gap);
            const QString name = trimmed.mid(gap).trimmed();
            if (!code.isEmpty() && !name.isEmpty())
                out.append(QVariantMap{{u"value"_s, code}, {u"text"_s, name}});
        }
    }
    if (out.isEmpty()) {
        out = {
            QVariantMap{{u"value"_s, u"us"_s}, {u"text"_s, u"English (US)"_s}},
            QVariantMap{{u"value"_s, u"gb"_s}, {u"text"_s, u"English (UK)"_s}},
            QVariantMap{{u"value"_s, u"kr"_s}, {u"text"_s, u"Korean"_s}},
            QVariantMap{{u"value"_s, u"jp"_s}, {u"text"_s, u"Japanese"_s}},
            QVariantMap{{u"value"_s, u"de"_s}, {u"text"_s, u"German"_s}},
            QVariantMap{{u"value"_s, u"fr"_s}, {u"text"_s, u"French"_s}},
            QVariantMap{{u"value"_s, u"es"_s}, {u"text"_s, u"Spanish"_s}},
        };
    }
    return out;
}

void Keyboard::addInputSource(const QString &code)
{
    const QString clean = code.trimmed();
    static const QRegularExpression validCode(u"^[A-Za-z0-9_-]{1,24}$"_s);
    if (!validCode.match(clean).hasMatch())
        return;
    if (!dryRun(qPrintable(u"add keyboard input source %1 (kxkbrc)"_s.arg(clean)))) {
        KSharedConfigPtr kxkb = KSharedConfig::openConfig(u"kxkbrc"_s, KConfig::NoGlobals);
        kxkb->reparseConfiguration();
        KConfigGroup group = kxkb->group(u"Layout"_s);
        const bool use = group.readEntry("Use", false);
        const QString kxkbLayouts = group.readEntry("LayoutList", QString());
        const QString kxkbVariants = group.readEntry("VariantList", QString());
        QString localedLayouts;
        QString localedVariants;
        if (!use || kxkbLayouts.trimmed().isEmpty()) {
            QDBusInterface localed(u"org.freedesktop.locale1"_s, u"/org/freedesktop/locale1"_s, u"org.freedesktop.locale1"_s, QDBusConnection::systemBus());
            localedLayouts = localed.property("X11Layout").toString();
            localedVariants = localed.property("X11Variant").toString();
        }
        const auto merged = ambrosia::keyboard::mergeAddedLayout(
            use, kxkbLayouts, kxkbVariants, localedLayouts, localedVariants, clean);
        if (merged.changed || !use) {
            group.writeEntry("Use", true, KConfig::Notify);
            group.writeEntry("LayoutList", merged.layouts.join(u','), KConfig::Notify);
            group.writeEntry("VariantList", merged.variants.join(u','), KConfig::Notify);
            group.sync();
            // Notify KWin's XKB layout daemon to reload kxkbrc immediately without re-login.
            QDBusConnection::sessionBus().send(
                QDBusMessage::createSignal(u"/Layouts"_s, u"org.kde.keyboard"_s, u"reloadConfig"_s));
        }
    }
    Q_EMIT changed();
}

namespace
{
QString replacementsFilePath()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    return cfg + QStringLiteral("/ambrosia/text-replacements.json");
}

QJsonObject loadReplacementsObject(bool *okOut = nullptr)
{
    if (okOut) *okOut = true;
    const QString path = replacementsFilePath();
    QFile f(path);
    if (f.exists()) {
        constexpr qint64 kMaxBytes = 1 << 20;
        const QFileInfo fi(path);
        if (!fi.isFile() || fi.size() > kMaxBytes || !f.open(QIODevice::ReadOnly)) {
            if (okOut) *okOut = false;
            return {};
        }
        const QByteArray raw = f.read(kMaxBytes + 1);
        if (raw.size() > kMaxBytes) {
            if (okOut) *okOut = false;
            return {};
        }
        QJsonParseError err;
        const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
        if (err.error != QJsonParseError::NoError || !doc.isObject()) {
            if (okOut) *okOut = false;
            return {};
        }
        return doc.object();
    }
    return QJsonObject{{QStringLiteral("omw"), QStringLiteral("On my way!")}};
}

bool saveReplacementsObject(const QJsonObject &obj, QString *errOut = nullptr)
{
    const QString path = replacementsFilePath();
    QDir().mkpath(QFileInfo(path).path());
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly)) {
        if (errOut) *errOut = out.errorString();
        return false;
    }
    const QByteArray payload = QJsonDocument(obj).toJson(QJsonDocument::Indented);
    if (out.write(payload) != payload.size() || !out.commit()) {
        if (errOut) *errOut = out.errorString();
        out.cancelWriting();
        return false;
    }
    return true;
}
}

QVariantList Keyboard::textReplacements() const
{
    const QJsonObject obj = loadReplacementsObject();
    QStringList keys = obj.keys();
    keys.sort(Qt::CaseInsensitive);
    QVariantList out;
    for (const QString &k : keys) {
        const QString val = obj.value(k).toString();
        if (!k.trimmed().isEmpty() && !val.isEmpty())
            out.append(QVariantMap{{QStringLiteral("replace"), k}, {QStringLiteral("with"), val}});
    }
    return out;
}

void Keyboard::addTextReplacement(const QString &replace, const QString &with)
{
    const QString key = replace.trimmed();
    const QString phrase = with.trimmed();
    if (key.isEmpty() || phrase.isEmpty())
        return;
    if (!dryRun("add keyboard text replacement")) {
        bool readOk = false;
        QJsonObject obj = loadReplacementsObject(&readOk);
        if (!readOk) {
            Q_EMIT saveError(QStringLiteral("Couldn’t save text replacements: file is unreadable or corrupt and was left unchanged."));
            return;
        }
        obj.insert(key, phrase);
        QString err;
        if (!saveReplacementsObject(obj, &err))
            Q_EMIT saveError(QStringLiteral("Couldn’t save text replacements (%1). Check disk space and permissions.").arg(err));
    }
    Q_EMIT changed();
}

void Keyboard::removeTextReplacement(const QString &replace)
{
    const QString key = replace.trimmed();
    if (key.isEmpty())
        return;
    if (!dryRun("remove keyboard text replacement")) {
        bool readOk = false;
        QJsonObject obj = loadReplacementsObject(&readOk);
        if (!readOk) {
            Q_EMIT saveError(QStringLiteral("Couldn’t save text replacements: file is unreadable or corrupt and was left unchanged."));
            return;
        }
        obj.remove(key);
        QString err;
        if (!saveReplacementsObject(obj, &err))
            Q_EMIT saveError(QStringLiteral("Couldn’t save text replacements (%1). Check disk space and permissions.").arg(err));
    }
    Q_EMIT changed();
}
