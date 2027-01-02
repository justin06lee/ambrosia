#include "region.h"
#include "../../kit/clock.h"

#include <KConfigGroup>
#include <KSharedConfig>
#include <QCoreApplication>
#include <QDateTime>
#include <QDir>
#include <QHash>
#include <QLocale>
#include <QProcess>
#include <QSet>
#include <QVariantMap>

#include <algorithm>

using namespace Qt::StringLiterals;

namespace
{
KSharedConfigPtr config()
{
    const KSharedConfigPtr cfg = KSharedConfig::openConfig(u"plasma-localerc"_s);
    cfg->reparseConfiguration();
    return cfg;
}

QString currentRegion()
{
    return config()->group(u"Formats"_s).readEntry("LANG", qEnvironmentVariable("LANG", u"en_US.UTF-8"_s));
}

QLocale locale()
{
    return QLocale(currentRegion().section(u'.', 0, 0));
}

QStringList chosenLanguages()
{
    const QString saved = config()->group(u"Translations"_s).readEntry("LANGUAGE", QString());
    if (!saved.isEmpty())
        return saved.split(u':', Qt::SkipEmptyParts);
    return {currentRegion().section(u'.', 0, 0)};
}

void saveLanguages(const QStringList &languages)
{
    KConfigGroup group = config()->group(u"Translations"_s);
    group.writeEntry("LANGUAGE", languages.join(u':'), KConfig::Notify);
    group.sync();
}

QVariantMap languageEntry(const QString &code, bool primary = false)
{
    const QLocale language(code);
    const QString native = language.nativeLanguageName();
    const QString english = QLocale::languageToString(language.language());
    QString text = native.isEmpty() ? code : native.left(1).toUpper() + native.mid(1);
    if (code.contains(u'_'))
        text += u" ("_s + language.nativeTerritoryName() + u')';
    QString sub = english.isEmpty() ? text : english;
    if (primary)
        sub += u" — Primary"_s;
    return {{u"value"_s, code}, {u"text"_s, text}, {u"sub"_s, sub}};
}
}

Region::Region(QObject *parent)
    : QObject(parent)
{
}

QVariantList Region::languages() const
{
    QVariantList list;
    const QStringList chosen = chosenLanguages();
    for (int i = 0; i < chosen.size(); ++i)
        list.append(languageEntry(chosen[i], i == 0));
    return list;
}

QVariantList Region::available() const
{
    // Those with translations installed.
    QVariantList list;
    const QStringList codes = QDir(u"/usr/share/locale"_s).entryList(QDir::Dirs | QDir::NoDotAndDotDot, QDir::Name);
    for (const QString &code : codes) {
        if (code.contains(u'@') || code == "C"_L1 || !QDir(u"/usr/share/locale/"_s + code + u"/LC_MESSAGES"_s).exists())
            continue;
        if (QLocale(code).language() == QLocale::C)
            continue;
        list.append(languageEntry(code));
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return a.toMap().value(u"text"_s).toString().localeAwareCompare(b.toMap().value(u"text"_s).toString()) < 0;
    });
    return list;
}

QString Region::region() const
{
    return currentRegion();
}

QVariantList Region::regions() const
{
    QVariantList list;
    QProcess locales;
    locales.start(u"locale"_s, {u"-a"_s});
    if (!locales.waitForFinished(3000)) {
        locales.kill();
        locales.waitForFinished(200);
    }
    const QStringList names = QString::fromLocal8Bit(locales.read(1 << 20)).split(u'\n', Qt::SkipEmptyParts);
    QSet<QString> seen;
    for (const QString &name : names) {
        if (!name.contains(u'_') || (!name.contains("utf8"_L1, Qt::CaseInsensitive) && !name.contains("utf-8"_L1, Qt::CaseInsensitive)))
            continue;
        const QString base = name.section(u'.', 0, 0);
        if (seen.contains(base))
            continue;
        seen.insert(base);
        const QLocale each(base);
        list.append(QVariantMap{{u"text"_s, QLocale::territoryToString(each.territory())}, {u"value"_s, base + u".UTF-8"_s}});
    }
    // What's set stays on the list, generated or not.
    if (!seen.contains(currentRegion().section(u'.', 0, 0))) {
        const QLocale each = locale();
        list.append(QVariantMap{{u"text"_s, QLocale::territoryToString(each.territory())}, {u"value"_s, currentRegion()}});
    }
    // Disambiguate territories with multiple locales (e.g. en_US vs es_US) and sort alphabetically.
    QHash<QString, int> counts;
    for (const QVariant &v : std::as_const(list))
        ++counts[v.toMap().value(u"text"_s).toString()];
    for (QVariant &v : list) {
        QVariantMap map = v.toMap();
        const QString text = map.value(u"text"_s).toString();
        if (counts.value(text) > 1) {
            const QLocale each(map.value(u"value"_s).toString().section(u'.', 0, 0));
            map.insert(u"text"_s, text + u" ("_s + QLocale::languageToString(each.language()) + u")"_s);
            v = map;
        }
    }
    std::sort(list.begin(), list.end(), [](const QVariant &a, const QVariant &b) {
        return QString::compare(a.toMap().value(u"text"_s).toString(),
                                b.toMap().value(u"text"_s).toString(), Qt::CaseInsensitive) < 0;
    });
    return list;
}

QString Region::sampleLong() const
{
    const QDateTime now = QDateTime::currentDateTime();
    const QLocale here = locale();
    const QString dateStr = here.toString(now.date(), QLocale::LongFormat);
    const QString timeStr = kitFormatTimeShort(now.time(), here);
    if (here.language() == QLocale::Korean)
        return dateStr + u" "_s + timeStr;
    if (here.language() == QLocale::Arabic)
        return dateStr + u"، "_s + timeStr;
    return QCoreApplication::translate("Ambrosia", "%1 at %2").arg(dateStr, timeStr);
}

QString Region::sampleShort() const
{
    return kitFormatShortDateTime(QDateTime::currentDateTime(), locale());
}

QString Region::sampleNumbers() const
{
    const QLocale here = locale();
    return here.toCurrencyString(12345.67) + u"   "_s + here.toString(4567.89, 'f', 2);
}

QString Region::firstDay() const
{
    // Canonical English weekday key ("Sunday".."Saturday") matching LanguagePage.qml PopUpButton values.
    return QLocale::c().standaloneDayName(int(locale().firstDayOfWeek()), QLocale::LongFormat);
}

QString Region::dateFormat() const
{
    return kitFormatShortDate(QDate(2026, 8, 19), locale());
}

QString Region::numberFormat() const
{
    return locale().toString(1234567.89, 'f', 2);
}

void Region::addLanguage(const QString &code)
{
    const QString clean = code.trimmed();
    if (clean.isEmpty() || clean.size() > 64 || clean.contains(u':') || clean.contains(u'\n') || clean.contains(u'\r') || clean.contains(QChar(0)))
        return;
    QStringList chosen = chosenLanguages();
    if (!chosen.contains(clean))
        chosen.append(clean);
    saveLanguages(chosen);
    Q_EMIT changed();
}

void Region::removeLanguage(const QString &code)
{
    QStringList chosen = chosenLanguages();
    chosen.removeAll(code);
    if (chosen.isEmpty())
        return;
    saveLanguages(chosen);
    Q_EMIT changed();
}

void Region::setRegion(const QString &value)
{
    const QString clean = value.trimmed();
    if (clean.isEmpty() || clean.size() > 64)
        return;
    for (const QChar c : clean) {
        if (!(c.isLetterOrNumber() || c == u'_' || c == u'.' || c == u'-' || c == u'@'))
            return;
    }
    KConfigGroup group = config()->group(u"Formats"_s);
    group.writeEntry("LANG", clean, KConfig::Notify);
    // A single region here, not one per format.
    for (const auto key : {"LC_ADDRESS", "LC_MEASUREMENT", "LC_MONETARY", "LC_NAME", "LC_NUMERIC", "LC_PAPER", "LC_TELEPHONE", "LC_TIME"})
        group.deleteEntry(key);
    group.sync();
    Q_EMIT changed();
}
