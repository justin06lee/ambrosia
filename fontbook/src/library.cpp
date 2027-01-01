#include "library.h"

#include <QChar>
#include <QCollator>
#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QFontDatabase>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QRegularExpression>
#include <QSaveFile>
#include <QSet>
#include <QStandardPaths>
#include <QTimer>
#include <QUuid>

#include <algorithm>
#include <cmath>
#include <sys/stat.h>

#include <fontconfig/fontconfig.h>
#include <fontconfig/fcfreetype.h>

#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_MULTIPLE_MASTERS_H
#include FT_SFNT_NAMES_H
#include FT_TRUETYPE_IDS_H
#include FT_TRUETYPE_TABLES_H

namespace
{
FT_Library freetype()
{
    static FT_Library library = nullptr;
    if (!library)
        FT_Init_FreeType(&library);
    return library;
}

// What a font can write, told by one character of each script: the keys
// are named and shown by fontbook.mjs.
const struct {
    const char *key;
    FcChar32 probe;
} kScripts[] = {
    {"latin", 0x0061},     {"cyrillic", 0x0436}, {"greek", 0x03B1},    {"armenian", 0x0561}, {"georgian", 0x10D0},   {"hebrew", 0x05D0},
    {"arabic", 0x0639},    {"devanagari", 0x0915}, {"bengali", 0x0995}, {"gurmukhi", 0x0A15}, {"gujarati", 0x0A95},   {"oriya", 0x0B15},
    {"tamil", 0x0B95},     {"telugu", 0x0C15},   {"kannada", 0x0C95},  {"malayalam", 0x0D15}, {"sinhala", 0x0D9A},   {"thai", 0x0E01},
    {"lao", 0x0E81},       {"tibetan", 0x0F40},  {"myanmar", 0x1000},  {"khmer", 0x1780},    {"ethiopic", 0x12A0},   {"cherokee", 0x13A0},
    {"mongolian", 0x1820}, {"hangul", 0xAC00},   {"hiragana", 0x3042}, {"katakana", 0x30A2}, {"han", 0x6F22},        {"braille", 0x283F},
    {"emoji", 0x1F600},    {"math", 0x2211},
};

QString text(const FcChar8 *chars)
{
    return QString::fromUtf8(reinterpret_cast<const char *>(chars));
}

// The value of a pattern's name in English where it has several (a family
// may carry its name in each language it is sold in).
QString named(FcPattern *pattern, const char *object, const char *langObject)
{
    FcChar8 *value = nullptr;
    QString first;
    for (int i = 0; FcPatternGetString(pattern, object, i, &value) == FcResultMatch; ++i) {
        if (i == 0)
            first = text(value);
        FcChar8 *lang = nullptr;
        if (FcPatternGetString(pattern, langObject, i, &lang) == FcResultMatch && qstrcmp(reinterpret_cast<const char *>(lang), "en") == 0)
            return text(value);
    }
    return first;
}

// The kind of file, in a Mac's words (canonical English key for filtering).
QString formatRawName(FcPattern *pattern)
{
    FcChar8 *format = nullptr;
    if (FcPatternGetString(pattern, FC_FONTFORMAT, 0, &format) != FcResultMatch)
        return {};
    const QString kind = text(format);
    if (kind == QLatin1String("CFF"))
        return QStringLiteral("OpenType PostScript");
    if (kind == QLatin1String("TrueType")) {
        // With OpenType's layout tables it is an OpenType font.
        FcChar8 *capability = nullptr;
        if (FcPatternGetString(pattern, FC_CAPABILITY, 0, &capability) == FcResultMatch && text(capability).contains(QLatin1String("otlayout")))
            return QStringLiteral("OpenType TrueType");
        return QStringLiteral("TrueType");
    }
    if (kind == QLatin1String("Type 1"))
        return QStringLiteral("PostScript Type 1");
    return kind;
}

QString localizeFormatName(const QString &raw)
{
    if (raw == QLatin1String("OpenType PostScript"))
        return QCoreApplication::translate("Ambrosia", "OpenType PostScript");
    if (raw == QLatin1String("OpenType TrueType"))
        return QCoreApplication::translate("Ambrosia", "OpenType TrueType");
    if (raw == QLatin1String("TrueType"))
        return QCoreApplication::translate("Ambrosia", "TrueType");
    if (raw == QLatin1String("PostScript Type 1"))
        return QCoreApplication::translate("Ambrosia", "PostScript Type 1");
    return raw;
}

struct Face {
    QString family;
    QString style;
    QString file;
    QString postscript;
    QString full;
    QString format;
    QString formatRaw;
    int index = 0;
    int weight = 80;
    int width = 100;
    int slant = 0;
    bool variable = false;
    bool mono = false;
    bool color = false;
    QStringList scripts;
    QString first;
    QStringList langs;
};

Face faceOf(FcPattern *pattern)
{
    Face face;
    face.family = named(pattern, FC_FAMILY, FC_FAMILYLANG);
    face.style = named(pattern, FC_STYLE, FC_STYLELANG);
    FcChar8 *value = nullptr;
    if (FcPatternGetString(pattern, FC_FILE, 0, &value) == FcResultMatch)
        face.file = QFile::decodeName(reinterpret_cast<const char *>(value));
    if (FcPatternGetString(pattern, FC_POSTSCRIPT_NAME, 0, &value) == FcResultMatch)
        face.postscript = text(value);
    if (FcPatternGetString(pattern, FC_FULLNAME, 0, &value) == FcResultMatch)
        face.full = text(value);
    face.formatRaw = formatRawName(pattern);
    face.format = localizeFormatName(face.formatRaw);
    FcPatternGetInteger(pattern, FC_INDEX, 0, &face.index);
    // A variable font's weight is a range, which reads as no integer: the
    // defaults stand then.
    FcPatternGetInteger(pattern, FC_WEIGHT, 0, &face.weight);
    FcPatternGetInteger(pattern, FC_WIDTH, 0, &face.width);
    FcPatternGetInteger(pattern, FC_SLANT, 0, &face.slant);
    FcBool flag = FcFalse;
    if (FcPatternGetBool(pattern, FC_VARIABLE, 0, &flag) == FcResultMatch)
        face.variable = flag;
    if (FcPatternGetBool(pattern, FC_COLOR, 0, &flag) == FcResultMatch)
        face.color = flag;
    int spacing = FC_PROPORTIONAL;
    if (FcPatternGetInteger(pattern, FC_SPACING, 0, &spacing) == FcResultMatch)
        face.mono = spacing >= FC_MONO;

    FcCharSet *chars = nullptr;
    if (FcPatternGetCharSet(pattern, FC_CHARSET, 0, &chars) == FcResultMatch && chars) {
        for (const auto &script : kScripts) {
            if (FcCharSetHasChar(chars, script.probe))
                face.scripts << QLatin1String(script.key);
        }
        // The first two letters or symbols it draws past the Latin most
        // fonts carry: what stands for a font of symbols alone, or of a
        // script not told above. One with nothing there has its first
        // two letters or numbers.
        FcChar32 map[FC_CHARSET_MAP_SIZE];
        FcChar32 next = 0;
        QString plain, far;
        int plainFound = 0, farFound = 0;
        for (FcChar32 base = FcCharSetFirstPage(chars, map, &next); base != FC_CHARSET_DONE && farFound < 2; base = FcCharSetNextPage(chars, map, &next)) {
            for (int word = 0; word < FC_CHARSET_MAP_SIZE && farFound < 2; ++word) {
                for (int bit = 0; bit < 32 && farFound < 2; ++bit) {
                    if (!(map[word] & (1u << bit)))
                        continue;
                    const char32_t code = base + word * 32 + bit;
                    if (code < 0x250) {
                        if (plainFound < 2 && QChar::isLetterOrNumber(code)) {
                            plain += QString::fromUcs4(&code, 1);
                            ++plainFound;
                        }
                        continue;
                    }
                    // Not marks that join a letter, spaces, punctuation, the
                    // dotted ring marks are shown on, or private characters.
                    const QChar::Category category = QChar::category(code);
                    const bool letter = category >= QChar::Letter_Uppercase && category <= QChar::Letter_Other;
                    const bool symbol = category == QChar::Symbol_Math || category == QChar::Symbol_Other || category == QChar::Number_Other;
                    if ((!letter && !symbol) || code == 0x25CC || (code >= 0x2000 && code < 0x2100))
                        continue;
                    far += QString::fromUcs4(&code, 1);
                    ++farFound;
                }
            }
        }
        face.first = far.isEmpty() ? plain : far;
    }
    FcLangSet *langs = nullptr;
    if (FcPatternGetLangSet(pattern, FC_LANG, 0, &langs) == FcResultMatch && langs) {
        FcStrSet *set = FcLangSetGetLangs(langs);
        FcStrList *list = FcStrListCreate(set);
        while (FcChar8 *lang = FcStrListNext(list))
            face.langs << text(lang);
        FcStrListDone(list);
        FcStrSetDestroy(set);
    }
    return face;
}

// A language by fontconfig's code, in English: "en" English, "zh-cn"
// Chinese, Simplified. Empty for a code Qt has no name for.
QString languageName(const QString &code)
{
    if (code == QLatin1String("zh-cn") || code == QLatin1String("zh-sg"))
        return QCoreApplication::translate("Ambrosia", "Chinese, Simplified");
    if (code == QLatin1String("zh-tw") || code == QLatin1String("zh-hk") || code == QLatin1String("zh-mo"))
        return QCoreApplication::translate("Ambrosia", "Chinese, Traditional");
    const QLocale locale(QString(code).replace(QLatin1Char('-'), QLatin1Char('_')));
    if (locale.language() == QLocale::C || locale.language() == QLocale::AnyLanguage)
        return {};
    // Qt answers English for a code it doesn't know.
    if (locale.language() == QLocale::English && !code.startsWith(QLatin1String("en")))
        return {};
    return QLocale::languageToString(locale.language());
}

// One of a font file's own names (its name table), in English where it
// says it in several languages.
QString sfntName(FT_Face face, int id)
{
    QString mac;
    const FT_UInt count = FT_Get_Sfnt_Name_Count(face);
    for (FT_UInt i = 0; i < count; ++i) {
        FT_SfntName name;
        if (FT_Get_Sfnt_Name(face, i, &name) != 0 || name.name_id != id || name.string_len == 0)
            continue;
        if (name.platform_id == TT_PLATFORM_MICROSOFT || name.platform_id == TT_PLATFORM_APPLE_UNICODE) {
            // UTF-16, big end first.
            QString value;
            value.reserve(name.string_len / 2);
            for (FT_UInt k = 0; k + 1 < name.string_len; k += 2)
                value += QChar(char16_t((name.string[k] << 8) | name.string[k + 1]));
            if (name.platform_id == TT_PLATFORM_APPLE_UNICODE || name.language_id == TT_MS_LANGID_ENGLISH_UNITED_STATES)
                return value.trimmed();
            if (mac.isEmpty())
                mac = value.trimmed();
        } else if (name.platform_id == TT_PLATFORM_MACINTOSH && name.language_id == TT_MAC_LANGID_ENGLISH && mac.isEmpty()) {
            mac = QString::fromLatin1(reinterpret_cast<const char *>(name.string), name.string_len).trimmed();
        }
    }
    return mac;
}

// What a font allows of being put inside a document (its OS/2 table), in
// the words the OpenType specification gives each.
QString embedding(FT_Face face)
{
    const auto *os2 = static_cast<TT_OS2 *>(FT_Get_Sfnt_Table(face, FT_SFNT_OS2));
    if (!os2)
        return {};
    const int type = os2->fsType & 0x000F;
    if (type & 0x2)
        return QCoreApplication::translate("Ambrosia", "Restricted License embedding. This font must not be modified, embedded or exchanged in any manner without first obtaining permission of the legal owner.");
    if (type & 0x4)
        return QCoreApplication::translate("Ambrosia", "Preview and print embedding. This font may be embedded in documents and temporarily loaded on the remote system. Documents containing this font must be opened read-only.");
    if (type & 0x8)
        return QCoreApplication::translate("Ambrosia", "Editable embedding. This font may be embedded in documents and temporarily loaded on the remote system. Documents containing this font may be edited.");
    return QCoreApplication::translate("Ambrosia", "Installable embedding. This font may be embedded in documents and permanently installed on the remote system.");
}

// The same bytes in both files (bounded to real font file sizes).
bool isRegularPath(const QString &path)
{
    const QByteArray native = QFile::encodeName(path);
    struct stat st {};
    return !native.isEmpty() && ::stat(native.constData(), &st) == 0 && S_ISREG(st.st_mode);
}

bool sameFile(const QString &a, const QString &b)
{
    static constexpr qint64 kMaxFontCompareBytes = 128 << 20;
    if (!isRegularPath(a) || !isRegularPath(b))
        return false;
    QFile first(a), second(b);
    if (!first.open(QIODevice::ReadOnly) || !second.open(QIODevice::ReadOnly))
        return false;
    if (first.isSequential() || second.isSequential())
        return false;
    const qint64 sz = first.size();
    if (sz < 0 || sz > kMaxFontCompareBytes || sz != second.size())
        return false;
    QCryptographicHash one(QCryptographicHash::Sha1), two(QCryptographicHash::Sha1);
    return one.addData(&first) && two.addData(&second) && one.result() == two.result();
}

// How far a style is from the plain one: regular weight, upright, of
// normal width.
int plainness(const Face &face)
{
    return (face.width != 100 ? 2000 : 0) + (face.slant != 0 ? 1000 : 0) + qAbs(face.weight - 80);
}

QVariantMap styleMap(const Face &face, bool user)
{
    return {
        {QStringLiteral("name"), face.style.isEmpty() ? QStringLiteral("Regular") : face.style},
        {QStringLiteral("file"), face.file},
        {QStringLiteral("index"), face.index},
        {QStringLiteral("postscript"), face.postscript},
        {QStringLiteral("full"), face.full},
        {QStringLiteral("weight"), face.weight},
        {QStringLiteral("width"), face.width},
        {QStringLiteral("slant"), face.slant},
        {QStringLiteral("format"), face.format},
        {QStringLiteral("user"), user},
    };
}
QString xmlEscape(const QString &in)
{
    QString out = in;
    out.replace(QLatin1Char('&'), QStringLiteral("&amp;"));
    out.replace(QLatin1Char('<'), QStringLiteral("&lt;"));
    out.replace(QLatin1Char('>'), QStringLiteral("&gt;"));
    out.replace(QLatin1Char('"'), QStringLiteral("&quot;"));
    out.replace(QLatin1Char('\''), QStringLiteral("&apos;"));
    return out;
}

QString formatAxisBound(FT_Fixed value)
{
    const double d = double(value) / 65536.0;
    const double rounded = std::round(d * 100.0) / 100.0;
    if (std::abs(rounded - std::round(rounded)) < 0.005)
        return QString::number(qint64(std::llround(rounded)));
    return QString::number(rounded, 'f', 2).remove(QRegularExpression(QStringLiteral("\\.?0+$")));
}

QString variationAxes(FT_Face face)
{
    if (!face || !FT_HAS_MULTIPLE_MASTERS(face))
        return {};
    FT_MM_Var *mm = nullptr;
    if (FT_Get_MM_Var(face, &mm) != 0 || !mm)
        return {};
    QStringList out;
    for (FT_UInt i = 0; i < mm->num_axis; ++i) {
        const FT_Var_Axis &ax = mm->axis[i];
        const unsigned long t = ax.tag;
        const char tagChars[5] = {
            char((t >> 24) & 0xFF), char((t >> 16) & 0xFF),
            char((t >> 8) & 0xFF), char(t & 0xFF), '\0'
        };
        const QString tag = QString::fromLatin1(tagChars).trimmed();
        const QString name = ax.name ? QString::fromUtf8(ax.name).trimmed() : tag;
        const QString lo = formatAxisBound(ax.minimum);
        const QString hi = formatAxisBound(ax.maximum);
        out << (tag.isEmpty() || name.compare(tag, Qt::CaseInsensitive) == 0
                    ? QStringLiteral("%1: %2–%3").arg(name, lo, hi)
                    : QStringLiteral("%1 (%2): %3–%4").arg(name, tag, lo, hi));
    }
    FT_Done_MM_Var(freetype(), mm);
    return out.join(QStringLiteral(", "));
}

QString globEscape(const QString &path)
{
    QString out;
    out.reserve(path.size());
    for (const QChar c : path) {
        if (c == QLatin1Char('*') || c == QLatin1Char('?') || c == QLatin1Char('['))
            out += QStringLiteral("[%1]").arg(c);
        else
            out += c;
    }
    return out;
}

QString buildRejectFontConfigXml(const QStringList &disabledFamilies, const QStringList &disabledPaths)
{
    QStringList sorted = disabledFamilies;
    sorted.removeDuplicates();
    std::sort(sorted.begin(), sorted.end());
    QStringList sortedPaths = disabledPaths;
    sortedPaths.removeDuplicates();
    std::sort(sortedPaths.begin(), sortedPaths.end());
    QStringList lines;
    lines << QStringLiteral("<?xml version=\"1.0\"?>");
    lines << QStringLiteral("<!DOCTYPE fontconfig SYSTEM \"urn:fontconfig:fonts.dtd\">");
    lines << QStringLiteral("<!-- Managed by Ambrosia Font Book (Activate / Deactivate Fonts) -->");
    lines << QStringLiteral("<fontconfig>");
    lines << QStringLiteral("  <selectfont>");
    lines << QStringLiteral("    <rejectfont>");
    for (const QString &fam : std::as_const(sorted)) {
        if (fam.trimmed().isEmpty())
            continue;
        lines << QStringLiteral("      <pattern>");
        lines << QStringLiteral("        <patelt name=\"family\"><string>%1</string></patelt>").arg(xmlEscape(fam));
        lines << QStringLiteral("      </pattern>");
    }
    for (const QString &path : std::as_const(sortedPaths)) {
        if (path.trimmed().isEmpty())
            continue;
        lines << QStringLiteral("      <glob>%1</glob>").arg(xmlEscape(globEscape(path)));
    }
    lines << QStringLiteral("    </rejectfont>");
    lines << QStringLiteral("  </selectfont>");
    lines << QStringLiteral("</fontconfig>");
    lines << QString();
    return lines.join(QLatin1Char('\n'));
}
}

Library::Library(QObject *parent)
    : QObject(parent)
    , m_watcher(new QFileSystemWatcher(this))
    , m_settle(new QTimer(this))
{
    loadDisabled();
    // A font put into the user's folder by other hands (or taken out)
    // shows without being asked for: a moment after the folder settles.
    m_settle->setSingleShot(true);
    m_settle->setInterval(600);
    connect(m_settle, &QTimer::timeout, this, &Library::refresh);
    connect(m_watcher, &QFileSystemWatcher::directoryChanged, m_settle, qOverload<>(&QTimer::start));
    for (const QString &folder : userFolders()) {
        if (QFileInfo(folder).isDir())
            m_watcher->addPath(folder);
    }
    refresh();
}

QString Library::userFolder() const
{
    QString data = qEnvironmentVariable("XDG_DATA_HOME").trimmed();
    if (data.isEmpty())
        data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (data.isEmpty())
        data = QDir::homePath() + QStringLiteral("/.local/share");
    return data + QStringLiteral("/fonts");
}

QStringList Library::userFolders() const
{
    return {userFolder(), QDir::homePath() + QStringLiteral("/.fonts")};
}

bool Library::isUser(const QString &file) const
{
    if (file.isEmpty())
        return false;
    const QFileInfo fi(file);
    QString clean = fi.canonicalFilePath();
    if (clean.isEmpty())
        clean = QDir::cleanPath(fi.absoluteFilePath());
    for (const QString &folder : userFolders()) {
        const QFileInfo dfi(folder);
        QString base = dfi.canonicalFilePath();
        if (base.isEmpty())
            base = QDir::cleanPath(dfi.absoluteFilePath());
        if (clean.startsWith(base + QLatin1Char('/')))
            return true;
    }
    return false;
}

QVariantList Library::languages() const
{
    QVariantList languages;
    QSet<QString> seen;
    for (const QString &tag : QLocale::system().uiLanguages()) {
        const QString code = tag.section(QLatin1Char('-'), 0, 0).toLower();
        if (code.isEmpty() || code == QLatin1String("c") || seen.contains(code))
            continue;
        seen.insert(code);
        const QString name = languageName(code);
        if (!name.isEmpty())
            languages << QVariantMap{{QStringLiteral("code"), code}, {QStringLiteral("name"), name}};
    }
    if (languages.isEmpty())
        languages << QVariantMap{{QStringLiteral("code"), QStringLiteral("en")}, {QStringLiteral("name"), QStringLiteral("English")}};
    return languages;
}

void Library::refresh()
{
    // A configuration of our own, read anew: the one Qt draws by is left
    // as it is, and a font added a moment ago is in this one.
    FcConfig *config = FcInitLoadConfigAndFonts();
    FcPattern *all = FcPatternCreate();
    FcObjectSet *wanted = FcObjectSetBuild(FC_FAMILY, FC_FAMILYLANG, FC_STYLE, FC_STYLELANG, FC_FILE, FC_INDEX, FC_FONTFORMAT, FC_POSTSCRIPT_NAME,
                                           FC_FULLNAME, FC_WEIGHT, FC_SLANT, FC_WIDTH, FC_SPACING, FC_LANG, FC_CHARSET, FC_VARIABLE, FC_COLOR,
                                           FC_CAPABILITY, FC_SCALABLE, nullptr);
    FcFontSet *set = (config && all && wanted) ? FcFontList(config, all, wanted) : nullptr;

    QList<Face> faces;
    QSet<QString> instanced; // files that name their own styles
    for (int i = 0; set && i < set->nfont; ++i) {
        // Fonts of fixed pictures (X's old bitmap fonts) draw at their own
        // few sizes only: left out.
        FcBool scalable = FcTrue;
        if (FcPatternGetBool(set->fonts[i], FC_SCALABLE, 0, &scalable) == FcResultMatch && !scalable)
            continue;
        Face face = faceOf(set->fonts[i]);
        if (face.family.isEmpty() || face.file.isEmpty())
            continue;
        if (!face.variable)
            instanced.insert(face.file + QLatin1Char('#') + QString::number(face.index & 0xFFFF));
        faces << face;
    }
    if (set)
        FcFontSetDestroy(set);
    if (wanted)
        FcObjectSetDestroy(wanted);
    if (all)
        FcPatternDestroy(all);
    if (config)
        FcConfigDestroy(config);

    // A variable font is listed once as itself and once for each style it
    // names: the named ones are its styles, itself only where it names none.
    QHash<QString, QList<Face>> byFamily;
    for (const Face &face : std::as_const(faces)) {
        if (face.variable && instanced.contains(face.file + QLatin1Char('#') + QString::number(face.index & 0xFFFF)))
            continue;
        byFamily[face.family] << face;
    }

    // Also include deactivated families directly from their files on disk so
    // Font Book continues to display them dimmed with an "Off" badge and lets
    // the user re-activate them at any time.
    for (auto it = m_disabledFiles.constBegin(); it != m_disabledFiles.constEnd(); ++it) {
        const QString &disabledFamily = it.key();
        if (byFamily.contains(disabledFamily))
            continue;
        QSet<QString> seenFiles;
        for (const QString &filePath : it.value()) {
            if (filePath.isEmpty() || seenFiles.contains(filePath) || !QFileInfo::exists(filePath))
                continue;
            seenFiles.insert(filePath);
            FcFontSet *fs = FcFontSetCreate();
            if (!fs)
                continue;
            if (FcFreeTypeQueryAll(reinterpret_cast<const FcChar8 *>(QFile::encodeName(filePath).constData()), -1, nullptr, nullptr, fs) > 0) {
                for (int i = 0; i < fs->nfont; ++i) {
                    Face face = faceOf(fs->fonts[i]);
                    if (face.family.isEmpty())
                        face.family = disabledFamily;
                    if (face.file.isEmpty())
                        face.file = filePath;
                    if (face.family == disabledFamily)
                        byFamily[disabledFamily] << face;
                }
            }
            FcFontSetDestroy(fs);
        }
    }

    QStringList names = byFamily.keys();
    QCollator collator;
    collator.setCaseSensitivity(Qt::CaseInsensitive);
    collator.setNumericMode(true);
    std::sort(names.begin(), names.end(), [&collator](const QString &a, const QString &b) { return collator.compare(a, b) < 0; });

    QVariantList families;
    for (const QString &name : std::as_const(names)) {
        QList<Face> styles = byFamily.value(name);
        // The upright widths first, light to bold, then the narrow and
        // the wide ones; a style under the same name twice (the system's
        // and the user's copy) is kept once, the user's.
        std::stable_sort(styles.begin(), styles.end(), [this](const Face &a, const Face &b) {
            const int aw = a.width == 100 ? 0 : 1, bw = b.width == 100 ? 0 : 1;
            if (aw != bw)
                return aw < bw;
            if (a.width != b.width)
                return a.width < b.width;
            if (a.weight != b.weight)
                return a.weight < b.weight;
            if (a.slant != b.slant)
                return a.slant < b.slant;
            return isUser(a.file) && !isUser(b.file);
        });
        QVariantList list;
        QSet<QString> seen;
        bool user = false;
        // The plainest style speaks for the family.
        const Face *plain = nullptr;
        for (const Face &face : std::as_const(styles)) {
            const QString style = face.style.isEmpty() ? QStringLiteral("Regular") : face.style;
            if (seen.contains(style))
                continue;
            seen.insert(style);
            const bool mine = isUser(face.file);
            user = user || mine;
            list << styleMap(face, mine);
            if (!plain || plainness(face) < plainness(*plain))
                plain = &face;
        }
        if (!plain)
            continue;
        families << QVariantMap{
            {QStringLiteral("family"), name},
            {QStringLiteral("styles"), list},
            {QStringLiteral("user"), user},
            {QStringLiteral("disabled"), m_disabledFiles.contains(name)},
            {QStringLiteral("mono"), plain->mono},
            {QStringLiteral("color"), plain->color},
            {QStringLiteral("format"), plain->format},
            {QStringLiteral("formatRaw"), plain->formatRaw},
            {QStringLiteral("scripts"), plain->scripts},
            {QStringLiteral("first"), plain->first},
            {QStringLiteral("langs"), plain->langs},
        };
    }
    m_families = families;
    Q_EMIT changed();
}

QString Library::disabledConfigPath() const
{
    QString cfg = qEnvironmentVariable("XDG_CONFIG_HOME").trimmed();
    if (cfg.isEmpty())
        cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    return QDir(cfg).filePath(QStringLiteral("fontconfig/conf.d/70-ambrosia-disabled-fonts.conf"));
}

QString Library::disabledStorePath() const
{
    QString data = qEnvironmentVariable("XDG_DATA_HOME").trimmed();
    if (data.isEmpty())
        data = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (data.isEmpty())
        data = QDir::homePath() + QStringLiteral("/.local/share");
    return QDir(data).filePath(QStringLiteral("ambrosia/fontbook-disabled.json"));
}

void Library::loadDisabled()
{
    static constexpr qint64 kMaxDisabledStoreBytes = 4 << 20;
    m_disabledFiles.clear();
    m_disabledPaths.clear();
    m_disabledCorrupt = false;
    const QString dp = disabledStorePath();
    if (!QFileInfo::exists(dp)) {
        const QString confPath = disabledConfigPath();
        if (QFileInfo(confPath).isFile())
            QFile::remove(confPath);
        return;
    }
    if (!QFileInfo(dp).isFile()) {
        m_disabledCorrupt = true;
        return;
    }
    QFile f(dp);
    if (!f.open(QIODevice::ReadOnly)) {
        m_disabledCorrupt = true;
        return;
    }
    const QByteArray raw = f.read(kMaxDisabledStoreBytes + 1);
    if (raw.size() > kMaxDisabledStoreBytes) {
        m_disabledCorrupt = true;
        return;
    }
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject()) {
        m_disabledCorrupt = true;
        return;
    }
    const QJsonObject obj = doc.object();
    for (auto it = obj.constBegin(); it != obj.constEnd(); ++it) {
        QStringList files;
        for (const QJsonValue &v : it.value().toArray()) {
            const QString s = v.toString();
            if (!s.isEmpty() && !files.contains(s))
                files << s;
        }
        if (files.isEmpty())
            continue;
        // "_files" (and legacy "Duplicates") stores individually deactivated font file paths
        // rejected via fontconfig <glob>, rather than whole-family <pattern> rejections.
        if (it.key() == QLatin1String("_files") || it.key() == QLatin1String("Duplicates")) {
            for (const QString &p : std::as_const(files)) {
                if (!m_disabledPaths.contains(p))
                    m_disabledPaths << p;
            }
        } else if (!it.key().isEmpty()) {
            m_disabledFiles.insert(it.key(), files);
        }
    }

    // Self-heal crash between fontconfig XML commit and JSON commit: reconcile
    // the derived fontconfig XML against authoritative fontbook-disabled.json.
    const QString confPath = disabledConfigPath();
    if (m_disabledFiles.isEmpty() && m_disabledPaths.isEmpty()) {
        if (QFileInfo(confPath).isFile())
            QFile::remove(confPath);
    } else {
        const QByteArray expected = buildRejectFontConfigXml(m_disabledFiles.keys(), m_disabledPaths).toUtf8();
        QByteArray current;
        if (QFileInfo(confPath).isFile()) {
            QFile cf(confPath);
            if (cf.open(QIODevice::ReadOnly))
                current = cf.read(4 << 20);
        }
        if (current != expected) {
            QDir().mkpath(QFileInfo(confPath).absolutePath());
            QSaveFile cf(confPath);
            if (cf.open(QIODevice::WriteOnly | QIODevice::Text)) {
                if (cf.write(expected) == expected.size())
                    cf.commit();
                else
                    cf.cancelWriting();
            }
        }
    }
}

bool Library::saveDisabled() const
{
    if (m_disabledCorrupt)
        return false;
    const QString confPath = disabledConfigPath();
    const bool hadConf = QFile::exists(confPath);
    QByteArray prevConf;
    if (hadConf) {
        QFile prevFile(confPath);
        if (prevFile.open(QIODevice::ReadOnly))
            prevConf = prevFile.read(4 << 20);
    }

    // Update fontconfig rejectfont XML FIRST (and check remove()!) so a read-only
    // fontconfig/conf.d never leaves fontbook-disabled.json and XML out of sync.
    if (m_disabledFiles.isEmpty() && m_disabledPaths.isEmpty()) {
        if (hadConf && !QFile::remove(confPath))
            return false;
    } else {
        QDir().mkpath(QFileInfo(confPath).absolutePath());
        QSaveFile cf(confPath);
        if (!cf.open(QIODevice::WriteOnly | QIODevice::Text))
            return false;
        const QByteArray xml = buildRejectFontConfigXml(m_disabledFiles.keys(), m_disabledPaths).toUtf8();
        if (cf.write(xml) != xml.size()) {
            cf.cancelWriting();
            return false;
        }
        if (!cf.commit())
            return false;
    }

    const QString store = disabledStorePath();
    QDir().mkpath(QFileInfo(store).absolutePath());
    QJsonObject obj;
    for (auto it = m_disabledFiles.constBegin(); it != m_disabledFiles.constEnd(); ++it) {
        QJsonArray arr;
        for (const QString &p : it.value())
            arr.append(p);
        obj.insert(it.key(), arr);
    }
    if (!m_disabledPaths.isEmpty()) {
        QJsonArray arr;
        for (const QString &p : m_disabledPaths)
            arr.append(p);
        obj.insert(QStringLiteral("_files"), arr);
    }
    {
        QSaveFile sf(store);
        bool ok = sf.open(QIODevice::WriteOnly);
        if (ok) {
            const QByteArray payload = QJsonDocument(obj).toJson(QJsonDocument::Indented);
            if (sf.write(payload) != payload.size()) {
                sf.cancelWriting();
                ok = false;
            } else {
                ok = sf.commit();
            }
        }
        if (!ok) {
            // Roll back fontconfig XML to match previous state on disk.
            if (hadConf) {
                QSaveFile rb(confPath);
                if (rb.open(QIODevice::WriteOnly | QIODevice::Text) && rb.write(prevConf) == prevConf.size())
                    rb.commit();
                else
                    rb.cancelWriting();
            } else if (QFile::exists(confPath)) {
                QFile::remove(confPath);
            }
            return false;
        }
    }
    return true;
}

bool Library::isFamilyDisabled(const QString &family) const
{
    return m_disabledFiles.contains(family);
}

bool Library::setFamilyEnabled(const QString &family, bool enabled)
{
    if (family.isEmpty())
        return false;
    const auto prevDisabled = m_disabledFiles;
    if (enabled) {
        if (!m_disabledFiles.contains(family))
            return true;
        m_disabledFiles.remove(family);
    } else {
        QStringList files;
        for (const QVariant &entry : std::as_const(m_families)) {
            const QVariantMap map = entry.toMap();
            if (map.value(QStringLiteral("family")).toString() != family)
                continue;
            for (const QVariant &styleEntry : map.value(QStringLiteral("styles")).toList()) {
                const QString path = styleEntry.toMap().value(QStringLiteral("file")).toString();
                if (!path.isEmpty() && !files.contains(path))
                    files << path;
            }
            break;
        }
        if (files.isEmpty())
            return false;
        m_disabledFiles.insert(family, files);
    }
    if (!saveDisabled()) {
        m_disabledFiles = prevDisabled;
        return false;
    }
    refresh();
    return true;
}

QVariantMap Library::details(const QString &family) const
{
    QVariantList styles;
    QStringList langs;
    for (const QVariant &entry : m_families) {
        const QVariantMap map = entry.toMap();
        if (map.value(QStringLiteral("family")).toString() != family)
            continue;
        langs = map.value(QStringLiteral("langs")).toStringList();
        const QVariantList list = map.value(QStringLiteral("styles")).toList();
        for (const QVariant &styleEntry : list) {
            QVariantMap style = styleEntry.toMap();
            const QString file = style.value(QStringLiteral("file")).toString();
            const int index = style.value(QStringLiteral("index")).toInt();
            FT_Face face = nullptr;
            // The low half of fontconfig's index is the face in the file;
            // the high half a variable font's named style.
            if (freetype() && FT_New_Face(freetype(), QFile::encodeName(file).constData(), index & 0xFFFF, &face) == 0) {
                style.insert(QStringLiteral("glyphs"), int(face->num_glyphs));
                style.insert(QStringLiteral("copyright"), sfntName(face, TT_NAME_ID_COPYRIGHT));
                style.insert(QStringLiteral("unique"), sfntName(face, TT_NAME_ID_UNIQUE_ID));
                style.insert(QStringLiteral("version"), sfntName(face, TT_NAME_ID_VERSION_STRING));
                style.insert(QStringLiteral("trademark"), sfntName(face, TT_NAME_ID_TRADEMARK));
                style.insert(QStringLiteral("manufacturer"), sfntName(face, TT_NAME_ID_MANUFACTURER));
                style.insert(QStringLiteral("designer"), sfntName(face, TT_NAME_ID_DESIGNER));
                style.insert(QStringLiteral("license"), sfntName(face, TT_NAME_ID_LICENSE));
                style.insert(QStringLiteral("embedding"), embedding(face));
                const QString axes = variationAxes(face);
                if (!axes.isEmpty())
                    style.insert(QStringLiteral("axes"), axes);
                FT_Done_Face(face);
            }
            styles << style;
        }
        break;
    }
    QStringList languages;
    for (const QString &code : std::as_const(langs)) {
        const QString name = languageName(code);
        if (!name.isEmpty() && !languages.contains(name))
            languages << name;
    }
    languages.sort(Qt::CaseInsensitive);
    return {{QStringLiteral("styles"), styles}, {QStringLiteral("languages"), languages}};
}

QVariantMap Library::inspect(const QUrl &url)
{
    const QString file = url.isLocalFile() ? url.toLocalFile() : url.toString();
    const QFileInfo fi(file);
    QVariantMap result{{QStringLiteral("ok"), false}, {QStringLiteral("file"), file}, {QStringLiteral("name"), fi.fileName()}};
    constexpr qint64 kMaxFontBytes = 128ll * 1024 * 1024;
    if (!fi.exists() || !fi.isFile() || fi.size() == 0)
        return result;
    if (fi.size() > kMaxFontBytes) {
        result.insert(QStringLiteral("error"), QCoreApplication::translate("Ambrosia", "“%1” is too large for Font Book to read.").arg(fi.fileName()));
        return result;
    }
    FcFontSet *set = FcFontSetCreate();
    if (!set)
        return result;
    int count = 0;
    FcFreeTypeQueryAll(reinterpret_cast<const FcChar8 *>(QFile::encodeName(file).constData()), static_cast<unsigned int>(-1), nullptr, &count, set);
    QList<Face> faces;
    QSet<QString> instanced;
    for (int i = 0; i < set->nfont; ++i) {
        Face face = faceOf(set->fonts[i]);
        if (face.family.isEmpty())
            continue;
        if (!face.variable)
            instanced.insert(QString::number(face.index & 0xFFFF));
        faces << face;
    }
    FcFontSetDestroy(set);
    if (faces.isEmpty())
        return result;

    // Is each of its styles on the computer already?
    QSet<QString> have;
    for (const QVariant &entry : std::as_const(m_families)) {
        const QVariantMap map = entry.toMap();
        const QVariantList list = map.value(QStringLiteral("styles")).toList();
        for (const QVariant &style : list)
            have.insert(map.value(QStringLiteral("family")).toString() + QLatin1Char('\n') + style.toMap().value(QStringLiteral("name")).toString());
    }
    QVariantList styles;
    bool installed = true;
    QSet<QString> seen;
    for (const Face &face : std::as_const(faces)) {
        if (face.variable && instanced.contains(QString::number(face.index & 0xFFFF)))
            continue;
        QVariantMap style = styleMap(face, false);
        const QString key = face.family + QLatin1Char('\n') + style.value(QStringLiteral("name")).toString();
        if (seen.contains(key))
            continue;
        seen.insert(key);
        style.insert(QStringLiteral("family"), face.family);
        styles << style;
        installed = installed && have.contains(key);
    }
    // Loaded into this app alone, so its sample draws in it.
    const int id = QFontDatabase::addApplicationFont(file);
    const QStringList loaded = id >= 0 ? QFontDatabase::applicationFontFamilies(id) : QStringList();
    result.insert(QStringLiteral("ok"), true);
    result.insert(QStringLiteral("family"), faces.first().family);
    result.insert(QStringLiteral("loaded"), loaded.isEmpty() ? faces.first().family : loaded.first());
    result.insert(QStringLiteral("styles"), styles);
    result.insert(QStringLiteral("scripts"), faces.first().scripts);
    result.insert(QStringLiteral("first"), faces.first().first);
    result.insert(QStringLiteral("color"), faces.first().color);
    result.insert(QStringLiteral("installed"), installed);
    return result;
}

QVariantMap Library::install(const QList<QUrl> &files, const QString &location)
{
    QStringList installed, failed;
    QString folder = userFolder();
    QString scope = QStringLiteral("user");
    if (location == QLatin1String("system")) {
        const QString sysFolder = QStringLiteral("/usr/local/share/fonts/ambrosia");
        QDir().mkpath(sysFolder);
        const QFileInfo sysInfo(sysFolder);
        if (sysInfo.isDir() && sysInfo.isWritable()) {
            folder = sysFolder;
            scope = QStringLiteral("system");
        }
    }
    QDir().mkpath(folder);
    if (!m_watcher->directories().contains(folder))
        m_watcher->addPath(folder);
    for (const QUrl &url : files) {
        const QString source = url.isLocalFile() ? url.toLocalFile() : url.toString();
        const QFileInfo info(source);
        const QString baseName = info.fileName();
        constexpr qint64 kMaxFontBytes = 128ll * 1024 * 1024;
        if (!info.isFile() || info.size() == 0 || info.size() > kMaxFontBytes
            || baseName.isEmpty() || baseName == QLatin1String(".") || baseName == QLatin1String("..")
            || baseName.contains(QLatin1Char('/')) || baseName.contains(QLatin1Char('\\')) || baseName.contains(QChar(0))) {
            failed << (baseName.isEmpty() ? source : baseName);
            continue;
        }
        // Is it a font at all?
        int count = 0;
        FcPattern *pattern = FcFreeTypeQuery(reinterpret_cast<const FcChar8 *>(QFile::encodeName(source).constData()), 0, nullptr, &count);
        if (!pattern) {
            failed << baseName;
            continue;
        }
        const QString family = named(pattern, FC_FAMILY, FC_FAMILYLANG);
        FcPatternDestroy(pattern);

        // Under its own name; a different file already there by that name
        // keeps it, and this one takes a number.
        const QString suffix = info.suffix();
        const QString stem = suffix.isEmpty() ? baseName : info.completeBaseName();
        QString target = folder + QLatin1Char('/') + baseName;
        bool there = false;
        for (int n = 2; QFileInfo::exists(target) && n < 10000; ++n) {
            if (sameFile(source, target)) {
                there = true;
                break;
            }
            target = folder + QLatin1Char('/') + stem + QLatin1Char(' ') + QString::number(n)
                + (suffix.isEmpty() ? QString() : QLatin1Char('.') + suffix);
        }
        if (!there) {
            if (QFileInfo::exists(target)) {
                failed << info.fileName();
                continue;
            }
            const QString tmp = target + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
            if (!QFile::copy(source, tmp)) {
                QFile::remove(tmp);
                failed << info.fileName();
                continue;
            }
            QFile::setPermissions(tmp, QFile::ReadOwner | QFile::WriteOwner | QFile::ReadGroup | QFile::ReadOther);
            if (!QFile::rename(tmp, target)) {
                QFile::remove(tmp);
                failed << info.fileName();
                continue;
            }
        }
        // Qt read the fonts once, as the app started: this one is told to
        // it by hand so its samples draw.
        QFontDatabase::addApplicationFont(target);
        if (!installed.contains(family))
            installed << family;
    }
    m_settle->stop();
    refresh();
    return {{QStringLiteral("installed"), installed}, {QStringLiteral("failed"), failed}, {QStringLiteral("scope"), scope}};
}

int Library::remove(const QString &family)
{
    QSet<QString> files;
    for (const QVariant &entry : std::as_const(m_families)) {
        const QVariantMap map = entry.toMap();
        if (map.value(QStringLiteral("family")).toString() != family)
            continue;
        const QVariantList list = map.value(QStringLiteral("styles")).toList();
        for (const QVariant &style : list) {
            const QString file = style.toMap().value(QStringLiteral("file")).toString();
            if (isUser(file))
                files.insert(file);
        }
    }
    int gone = 0;
    for (const QString &file : std::as_const(files)) {
        if (QFile::moveToTrash(file))
            ++gone;
    }
    m_settle->stop();
    refresh();
    return gone;
}

int Library::removeFiles(const QStringList &paths)
{
    QSet<QString> unique;
    for (const QString &path : paths) {
        if (isUser(path))
            unique.insert(path);
    }
    int gone = 0;
    for (const QString &path : std::as_const(unique)) {
        if (QFile::moveToTrash(path))
            ++gone;
    }
    if (gone > 0) {
        m_settle->stop();
        refresh();
    }
    return gone;
}

int Library::disableFiles(const QStringList &paths)
{
    int added = 0;
    for (const QString &path : paths) {
        if (!path.isEmpty() && !m_disabledPaths.contains(path)) {
            m_disabledPaths << path;
            ++added;
        }
    }
    if (added > 0) {
        saveDisabled();
        m_settle->stop();
        refresh();
    }
    return added;
}

QVariantMap Library::validate(const QStringList &files) const
{
    QVariantList results;
    int passed = 0, warnings = 0, errors = 0;
    QSet<QString> seen;
    for (const QString &path : files) {
        if (path.isEmpty() || seen.contains(path))
            continue;
        seen.insert(path);
        const QFileInfo fi(path);
        QStringList issues;
        QString status = QStringLiteral("pass");
        QString family, style;
        const auto addWarning = [&](const QString &msg) {
            if (status == QLatin1String("pass"))
                status = QStringLiteral("warning");
            if (!issues.contains(msg))
                issues << msg;
        };
        const auto addError = [&](const QString &msg) {
            status = QStringLiteral("error");
            if (!issues.contains(msg))
                issues << msg;
        };
        constexpr qint64 kMaxFontBytes = 128ll * 1024 * 1024;
        if (!fi.exists() || !fi.isReadable() || fi.size() == 0 || !isRegularPath(path)) {
            addError(QCoreApplication::translate("Ambrosia", "Font file is missing, unreadable, or empty."));
        } else if (fi.size() > kMaxFontBytes) {
            addError(QCoreApplication::translate("Ambrosia", "Font file is too large to validate."));
        } else if (!freetype()) {
            addError(QCoreApplication::translate("Ambrosia", "FreeType library failed to initialize."));
        } else {
            FT_Face face0 = nullptr;
            const FT_Error err0 = FT_New_Face(freetype(), QFile::encodeName(path).constData(), 0, &face0);
            if (err0 != 0 || !face0) {
                addError(QCoreApplication::translate("Ambrosia", "Font table structure is unreadable or corrupt (FreeType error %1).").arg(err0));
            } else {
                const FT_Long numFaces = std::max<FT_Long>(1, std::min<FT_Long>(face0->num_faces, 64));
                family = QString::fromUtf8(face0->family_name ? face0->family_name : "");
                style = QString::fromUtf8(face0->style_name ? face0->style_name : "");
                for (FT_Long fiIdx = 0; fiIdx < numFaces; ++fiIdx) {
                    FT_Face face = face0;
                    if (fiIdx > 0) {
                        face = nullptr;
                        const FT_Error subErr = FT_New_Face(freetype(), QFile::encodeName(path).constData(), fiIdx, &face);
                        if (subErr != 0 || !face) {
                            addError(QCoreApplication::translate("Ambrosia", "Collection face %1 is unreadable (FreeType error %2).").arg(fiIdx).arg(subErr));
                            continue;
                        }
                    }
                    if (face->num_glyphs <= 0)
                        addError(QCoreApplication::translate("Ambrosia", "Font contains no glyphs."));
                    if (FT_IS_SCALABLE(face) && face->units_per_EM == 0)
                        addError(QCoreApplication::translate("Ambrosia", "Invalid units-per-EM in font header."));
                    if (FT_IS_SFNT(face)) {
                        if (!FT_Get_Sfnt_Table(face, FT_SFNT_HEAD))
                            addError(QCoreApplication::translate("Ambrosia", "Missing required 'head' SFNT table."));
                        if (!FT_Get_Sfnt_Table(face, FT_SFNT_MAXP))
                            addError(QCoreApplication::translate("Ambrosia", "Missing required 'maxp' SFNT table."));
                        if (!FT_Get_Sfnt_Table(face, FT_SFNT_HHEA))
                            addWarning(QCoreApplication::translate("Ambrosia", "Missing horizontal header ('hhea') table."));
                        if (!FT_Get_Sfnt_Table(face, FT_SFNT_POST))
                            addWarning(QCoreApplication::translate("Ambrosia", "Missing PostScript ('post') table."));
                        if (FT_Get_Sfnt_Name_Count(face) == 0)
                            addWarning(QCoreApplication::translate("Ambrosia", "Missing 'name' table entries."));
                    }
                    if (!face->family_name || face->family_name[0] == '\0')
                        addWarning(QCoreApplication::translate("Ambrosia", "Font does not declare a family name."));
                    if (FT_Select_Charmap(face, FT_ENCODING_UNICODE) != 0)
                        addWarning(QCoreApplication::translate("Ambrosia", "No Unicode character map (cmap) found."));
                    if (fiIdx > 0)
                        FT_Done_Face(face);
                }
                FT_Done_Face(face0);
            }
        }
        if (status == QLatin1String("pass"))
            ++passed;
        else if (status == QLatin1String("warning"))
            ++warnings;
        else
            ++errors;
        results.append(QVariantMap{
            {QStringLiteral("file"), path},
            {QStringLiteral("name"), fi.fileName()},
            {QStringLiteral("family"), family.isEmpty() ? fi.completeBaseName() : family},
            {QStringLiteral("style"), style},
            {QStringLiteral("status"), status},
            {QStringLiteral("issues"), issues},
            {QStringLiteral("user"), isUser(path)},
        });
    }
    return {
        {QStringLiteral("passed"), passed},
        {QStringLiteral("warnings"), warnings},
        {QStringLiteral("errors"), errors},
        {QStringLiteral("results"), results},
    };
}

Repertoire::Repertoire(QObject *parent)
    : QAbstractListModel(parent)
{
}

void Repertoire::setFile(const QString &file)
{
    if (file == m_file)
        return;
    m_file = file;
    Q_EMIT sourceChanged();
    load();
}

void Repertoire::setIndex(int index)
{
    if (index == m_index)
        return;
    m_index = index;
    Q_EMIT sourceChanged();
    load();
}

void Repertoire::load()
{
    beginResetModel();
    m_codes.clear();
    FT_Face face = nullptr;
    if (!m_file.isEmpty() && freetype() && FT_New_Face(freetype(), QFile::encodeName(m_file).constData(), m_index & 0xFFFF, &face) == 0) {
        FT_UInt glyph = 0;
        FT_ULong code = FT_Get_First_Char(face, &glyph);
        while (glyph != 0 && m_codes.size() < 200000) {
            if (code >= 0x21 && !(code >= 0x7F && code <= 0xA0) && code <= 0x10FFFF) {
                const QChar::Category category = QChar::category(char32_t(code));
                if (category != QChar::Other_Control && category != QChar::Other_Format && category != QChar::Separator_Space
                    && category != QChar::Separator_Line && category != QChar::Separator_Paragraph && category != QChar::Other_Surrogate
                    && category != QChar::Other_NotAssigned) {
                    m_codes << char32_t(code);
                }
            }
            const FT_ULong next = FT_Get_Next_Char(face, code, &glyph);
            if (glyph == 0 || next <= code)
                break;
            code = next;
        }
        FT_Done_Face(face);
    }
    endResetModel();
    Q_EMIT loaded();
}

int Repertoire::rowCount(const QModelIndex &parent) const
{
    return parent.isValid() ? 0 : m_codes.size();
}

QVariant Repertoire::data(const QModelIndex &index, int role) const
{
    if (!index.isValid() || index.row() < 0 || index.row() >= m_codes.size())
        return {};
    const char32_t code = m_codes.at(index.row());
    if (role == GlyphRole) {
        // A mark that joins the letter before it is shown on a dotted ring.
        const QChar::Category category = QChar::category(code);
        const QString glyph = QString::fromUcs4(&code, 1);
        if (category == QChar::Mark_NonSpacing || category == QChar::Mark_Enclosing)
            return QString(QChar(0x25CC)) + glyph;
        return glyph;
    }
    if (role == CodeRole)
        return int(code);
    return {};
}

QHash<int, QByteArray> Repertoire::roleNames() const
{
    return {{GlyphRole, "glyph"}, {CodeRole, "code"}};
}
