#include "format.h"

#include <strings.h>
#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocale>
#include <QMimeDatabase>
#include <QRegularExpression>
#include <QStandardPaths>

#include <sys/xattr.h>

QString Format::size(qint64 bytes)
{
    if (bytes < 0)
        return QStringLiteral("--");
    if (bytes == 0)
        return QStringLiteral("Zero bytes");
    if (bytes == 1)
        return QStringLiteral("1 byte");
    if (bytes < 1000)
        return QStringLiteral("%1 bytes").arg(bytes);
    static const char *const units[] = {"KB", "MB", "GB", "TB", "PB"};
    double value = bytes / 1000.0;
    int unit = 0;
    while (value >= 999.5 && unit < 4) {
        value /= 1000.0;
        ++unit;
    }
    // Finder's precision: whole KB, one decimal for MB, two above.
    const int decimals = unit == 0 ? 0 : unit == 1 ? 1 : 2;
    const QLocale locale;
    QString text = locale.toString(value, 'f', decimals);
    if (decimals > 0) {
        while (text.endsWith(QLatin1Char('0')))
            text.chop(1);
        if (text.endsWith(locale.decimalPoint()))
            text.chop(locale.decimalPoint().size());
    }
    return text + QLatin1Char(' ') + QLatin1String(units[unit]);
}

namespace {

// Returns -1 if clock24 is unset in settings.json, 1 if 24-hour, 0 if 12-hour.
int ambrosiaClock24Pref()
{
    const QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QStringLiteral("/ambrosia/settings.json");
    static qint64 s_mtime = -2;
    static int s_pref = -1;
    const QFileInfo fi(cfg);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    if (mt != s_mtime) {
        s_mtime = mt;
        s_pref = -1;
        QFile f(cfg);
        if (f.open(QIODevice::ReadOnly)) {
            const QJsonObject obj = QJsonDocument::fromJson(f.readAll()).object();
            if (obj.contains(QLatin1String("clock24")))
                s_pref = obj.value(QLatin1String("clock24")).toBool(false) ? 1 : 0;
        }
    }
    return s_pref;
}

QString formatTimeShort(const QTime &t, const QLocale &locale)
{
    const int pref = ambrosiaClock24Pref();
    if (pref == 1)
        return locale.toString(t, QStringLiteral("HH:mm"));
    if (pref == 0)
        return locale.toString(t, QStringLiteral("h:mm AP"));
    return locale.toString(t, QLocale::ShortFormat);
}

QString formatTimeSeconds(const QTime &t, const QLocale &locale)
{
    const int pref = ambrosiaClock24Pref();
    if (pref == 1)
        return locale.toString(t, QStringLiteral("HH:mm:ss"));
    if (pref == 0)
        return locale.toString(t, QStringLiteral("h:mm:ss AP"));
    static const QRegularExpression zone(QStringLiteral("\\s*t+\\s*"));
    QString fmt = locale.timeFormat(QLocale::LongFormat);
    fmt.replace(zone, QStringLiteral(" "));
    return locale.toString(t, fmt.trimmed());
}

}

QString Format::date(qint64 secs, int level)
{
    if (secs <= 0)
        return QStringLiteral("--");
    const QDateTime when = QDateTime::fromSecsSinceEpoch(secs);
    const QDate today = QDate::currentDate();
    const QLocale locale;
    const QString time = formatTimeShort(when.time(), locale);
    const QString day = when.date() == today ? QStringLiteral("Today")
        : when.date() == today.addDays(-1)    ? QStringLiteral("Yesterday")
        : when.date() == today.addDays(1)     ? QStringLiteral("Tomorrow")
        : level == 0                          ? locale.toString(when.date(), QStringLiteral("MMM d, yyyy"))
                                              : locale.toString(when.date(), QStringLiteral("M/d/yy"));
    switch (level) {
    case 0:
        return QStringLiteral("%1 at %2").arg(day, time);
    case 1:
        return QStringLiteral("%1, %2").arg(day, time);
    default:
        return when.date() == today ? time : day;
    }
}

QString Format::longDate(qint64 secs)
{
    if (secs <= 0)
        return QStringLiteral("--");
    const QDateTime when = QDateTime::fromSecsSinceEpoch(secs);
    const QLocale locale = QLocale().language() == QLocale::C ? QLocale(QLocale::English, QLocale::UnitedStates) : QLocale();
    return QStringLiteral("%1 at %2").arg(locale.toString(when.date(), QStringLiteral("MMMM d, yyyy")),
                                          formatTimeShort(when.time(), locale));
}

QString Format::secondsDate(qint64 secs)
{
    if (secs <= 0)
        return QStringLiteral("--");
    const QDateTime when = QDateTime::fromSecsSinceEpoch(secs);
    const QLocale locale;
    return QStringLiteral("%1 at %2").arg(locale.toString(when.date(), QStringLiteral("MMM d, yyyy")),
                                          formatTimeSeconds(when.time(), locale));
}

QString Format::bytes(qint64 bytes)
{
    if (bytes < 0)
        return QStringLiteral("--");
    if (bytes == 0)
        return QStringLiteral("Zero bytes");
    if (bytes == 1)
        return QStringLiteral("1 byte");
    const QLocale locale = QLocale().language() == QLocale::C ? QLocale(QLocale::English, QLocale::UnitedStates) : QLocale();
    return QStringLiteral("%1 bytes").arg(locale.toString(bytes));
}

namespace {

// Finder's names for the kinds people meet most; others take
// shared-mime-info's description.
const QHash<QString, QString> &finderKinds()
{
    static const QHash<QString, QString> kinds = {
        {QStringLiteral("application/pdf"), QStringLiteral("PDF Document")},
        {QStringLiteral("application/rtf"), QStringLiteral("Rich Text Document")},
        {QStringLiteral("text/rtf"), QStringLiteral("Rich Text Document")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.wordprocessingml.document"), QStringLiteral("Word 2007 (.docx) Document")},
        {QStringLiteral("application/msword"), QStringLiteral("Word 97 (.doc) Document")},
        {QStringLiteral("application/vnd.oasis.opendocument.text"), QStringLiteral("OpenDocument Text (.odt) Document")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"), QStringLiteral("Excel (.xlsx) Spreadsheet")},
        {QStringLiteral("application/vnd.ms-excel"), QStringLiteral("Excel (.xls) Spreadsheet")},
        {QStringLiteral("application/vnd.oasis.opendocument.spreadsheet"), QStringLiteral("OpenDocument Spreadsheet")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.presentationml.presentation"), QStringLiteral("PowerPoint (.pptx) Presentation")},
        {QStringLiteral("application/vnd.ms-powerpoint"), QStringLiteral("PowerPoint (.ppt) Presentation")},
        {QStringLiteral("application/vnd.oasis.opendocument.presentation"), QStringLiteral("OpenDocument Presentation")},
        {QStringLiteral("text/plain"), QStringLiteral("Plain Text")},
        {QStringLiteral("text/markdown"), QStringLiteral("Markdown Document")},
        {QStringLiteral("text/html"), QStringLiteral("HTML text")},
        {QStringLiteral("text/css"), QStringLiteral("CSS style sheet")},
        {QStringLiteral("text/csv"), QStringLiteral("comma-separated values")},
        {QStringLiteral("text/tab-separated-values"), QStringLiteral("tab-separated values")},
        {QStringLiteral("application/json"), QStringLiteral("JSON File")},
        {QStringLiteral("application/yaml"), QStringLiteral("YAML Document")},
        {QStringLiteral("text/yaml"), QStringLiteral("YAML Document")},
        {QStringLiteral("application/x-yaml"), QStringLiteral("YAML Document")},
        {QStringLiteral("application/toml"), QStringLiteral("TOML Document")},
        {QStringLiteral("application/xml"), QStringLiteral("XML text")},
        {QStringLiteral("application/sql"), QStringLiteral("SQL Script")},
        {QStringLiteral("application/x-sqlite3"), QStringLiteral("SQLite Database")},
        {QStringLiteral("application/vnd.sqlite3"), QStringLiteral("SQLite Database")},
        {QStringLiteral("application/x-ipynb+json"), QStringLiteral("Jupyter Notebook")},
        {QStringLiteral("application/wasm"), QStringLiteral("WebAssembly Module")},
        {QStringLiteral("application/x-shellscript"), QStringLiteral("Shell Script")},
        {QStringLiteral("text/x-makefile"), QStringLiteral("Makefile")},
        {QStringLiteral("text/x-python3"), QStringLiteral("Python Script")},
        {QStringLiteral("text/x-python"), QStringLiteral("Python Script")},
        {QStringLiteral("text/x-c++src"), QStringLiteral("C++ Source")},
        {QStringLiteral("text/x-c++hdr"), QStringLiteral("C++ Header Source")},
        {QStringLiteral("text/x-csrc"), QStringLiteral("C Source")},
        {QStringLiteral("text/x-chdr"), QStringLiteral("C Header Source")},
        {QStringLiteral("text/rust"), QStringLiteral("Rust Source")},
        {QStringLiteral("text/x-go"), QStringLiteral("Go Source")},
        {QStringLiteral("text/x-qml"), QStringLiteral("QML Source")},
        {QStringLiteral("application/typescript"), QStringLiteral("TypeScript Source")},
        {QStringLiteral("text/x-typescript"), QStringLiteral("TypeScript Source")},
        {QStringLiteral("application/javascript"), QStringLiteral("JavaScript script")},
        {QStringLiteral("text/javascript"), QStringLiteral("JavaScript script")},
        {QStringLiteral("image/png"), QStringLiteral("PNG image")},
        {QStringLiteral("image/jpeg"), QStringLiteral("JPEG image")},
        {QStringLiteral("image/gif"), QStringLiteral("GIF image")},
        {QStringLiteral("image/heif"), QStringLiteral("HEIF image")},
        {QStringLiteral("image/heic"), QStringLiteral("HEIF image")},
        {QStringLiteral("image/avif"), QStringLiteral("AVIF image")},
        {QStringLiteral("image/jxl"), QStringLiteral("JPEG XL image")},
        {QStringLiteral("image/webp"), QStringLiteral("WebP image")},
        {QStringLiteral("image/svg+xml"), QStringLiteral("SVG image")},
        {QStringLiteral("image/tiff"), QStringLiteral("TIFF image")},
        {QStringLiteral("image/bmp"), QStringLiteral("Windows BMP image")},
        {QStringLiteral("image/vnd.adobe.photoshop"), QStringLiteral("Adobe Photoshop document")},
        {QStringLiteral("image/x-adobe-dng"), QStringLiteral("Digital Negative image")},
        {QStringLiteral("application/zip"), QStringLiteral("ZIP archive")},
        {QStringLiteral("application/x-tar"), QStringLiteral("tar archive")},
        {QStringLiteral("application/gzip"), QStringLiteral("gzip compressed archive")},
        {QStringLiteral("application/x-compressed-tar"), QStringLiteral("gzip tar archive")},
        {QStringLiteral("application/zstd"), QStringLiteral("Zstandard archive")},
        {QStringLiteral("application/x-zstd-compressed-tar"), QStringLiteral("Zstandard tar archive")},
        {QStringLiteral("application/x-xz"), QStringLiteral("XZ archive")},
        {QStringLiteral("application/x-xz-compressed-tar"), QStringLiteral("XZ tar archive")},
        {QStringLiteral("application/x-bzip2"), QStringLiteral("bzip2 archive")},
        {QStringLiteral("application/x-7z-compressed"), QStringLiteral("7-Zip archive")},
        {QStringLiteral("application/x-iso9660-image"), QStringLiteral("Disk Image")},
        {QStringLiteral("application/x-apple-diskimage"), QStringLiteral("Disk Image")},
        {QStringLiteral("application/vnd.debian.binary-package"), QStringLiteral("Debian Package")},
        {QStringLiteral("application/x-rpm"), QStringLiteral("RPM Package")},
        {QStringLiteral("application/vnd.flatpak.ref"), QStringLiteral("Flatpak Reference")},
        {QStringLiteral("application/x-bittorrent"), QStringLiteral("BitTorrent Document")},
        {QStringLiteral("audio/mpeg"), QStringLiteral("MP3 audio")},
        {QStringLiteral("audio/flac"), QStringLiteral("FLAC audio")},
        {QStringLiteral("audio/x-wav"), QStringLiteral("Waveform audio")},
        {QStringLiteral("audio/mp4"), QStringLiteral("MPEG-4 audio")},
        {QStringLiteral("audio/aac"), QStringLiteral("AAC audio")},
        {QStringLiteral("audio/ogg"), QStringLiteral("Ogg Vorbis audio")},
        {QStringLiteral("audio/opus"), QStringLiteral("Opus audio")},
        {QStringLiteral("audio/aiff"), QStringLiteral("AIFF audio")},
        {QStringLiteral("audio/x-aiff"), QStringLiteral("AIFF audio")},
        {QStringLiteral("video/mp4"), QStringLiteral("MPEG-4 movie")},
        {QStringLiteral("video/quicktime"), QStringLiteral("QuickTime movie")},
        {QStringLiteral("video/x-matroska"), QStringLiteral("Matroska video")},
        {QStringLiteral("video/webm"), QStringLiteral("WebM video")},
        {QStringLiteral("text/calendar"), QStringLiteral("iCalendar Event")},
        {QStringLiteral("text/vcard"), QStringLiteral("vCard Contact")},
        {QStringLiteral("message/rfc822"), QStringLiteral("Email Message")},
        {QStringLiteral("application/epub+zip"), QStringLiteral("EPUB Publication")},
        {QStringLiteral("font/ttf"), QStringLiteral("TrueType font")},
        {QStringLiteral("font/otf"), QStringLiteral("OpenType font")},
        {QStringLiteral("font/woff2"), QStringLiteral("WOFF2 Web Font")},
        {QStringLiteral("application/pkix-cert"), QStringLiteral("X.509 Certificate")},
        {QStringLiteral("application/x-x509-ca-cert"), QStringLiteral("X.509 Certificate")},
        {QStringLiteral("application/x-executable"), QStringLiteral("Unix executable")},
        {QStringLiteral("application/x-desktop"), QStringLiteral("Application")},
    };
    return kinds;
}

}

bool Format::isPackage(const QString &name)
{
    return name.size() > 5 && name.endsWith(QLatin1String(".rtfd"), Qt::CaseInsensitive);
}

bool Format::isPackage(const char *name, size_t length)
{
    return length > 5 && strncasecmp(name + length - 5, ".rtfd", 5) == 0;
}

QString Format::kind(const QString &name, bool dir)
{
    if (isPackage(name))
        return QStringLiteral("Rich Text Document with Attachments");
    if (dir) {
        if (name.endsWith(QLatin1String(".icbu"), Qt::CaseInsensitive))
            return QStringLiteral("Calendar Archive");
        return QStringLiteral("Folder");
    }
    if (name.endsWith(QLatin1String(".icbu"), Qt::CaseInsensitive))
        return QStringLiteral("Calendar Archive");
    if (name.endsWith(QLatin1String(".pages"), Qt::CaseInsensitive))
        return QStringLiteral("Pages Document");
    if (name.endsWith(QLatin1String(".numbers"), Qt::CaseInsensitive))
        return QStringLiteral("Numbers Spreadsheet");
    if (name.endsWith(QLatin1String(".key"), Qt::CaseInsensitive))
        return QStringLiteral("Keynote Presentation");
    if (name.endsWith(QLatin1String(".ipynb"), Qt::CaseInsensitive))
        return QStringLiteral("Jupyter Notebook");
    if (name.endsWith(QLatin1String(".pcap"), Qt::CaseInsensitive) || name.endsWith(QLatin1String(".pcapng"), Qt::CaseInsensitive))
        return QStringLiteral("Packet Capture");
    static const QMimeDatabase mimes;
    const QMimeType mime = mimes.mimeTypeForFile(name, QMimeDatabase::MatchExtension);
    if (!mime.isValid() || mime.isDefault())
        return QStringLiteral("Document");
    const auto &kinds = finderKinds();
    if (auto it = kinds.find(mime.name()); it != kinds.end())
        return *it;
    for (const QString &alias : mime.aliases())
        if (auto it = kinds.find(alias); it != kinds.end())
            return *it;
    QString comment = mime.comment();
    if (!comment.isEmpty())
        comment[0] = comment[0].toUpper();
    return comment.isEmpty() ? QStringLiteral("Document") : comment;
}

QString Format::shortKind(const QString &kind)
{
    // "Plain Text" is "Text"; an acronym's document, archive, image, audio
    // or movie is the acronym ("PDF", "ZIP", "PNG"). "JSON File", "HTML
    // text" and "Markdown Document" have no shorter name.
    if (kind == QLatin1String("Plain Text"))
        return QStringLiteral("Text");
    static const QRegularExpression acronym(QStringLiteral("^([A-Z0-9][A-Z0-9-]*) (Document|archive|image|audio|movie)$"));
    const auto m = acronym.match(kind);
    return m.hasMatch() ? m.captured(1) : kind;
}

QString Format::icon(const QString &, bool dir)
{
    return dir ? QStringLiteral("folder") : QStringLiteral("document");
}

QString Format::badge(const QString &name, bool dir)
{
    if (dir)
        return {};
    const int dot = name.lastIndexOf(QLatin1Char('.'));
    if (dot <= 0 || name.size() - dot > 6)
        return {};
    return name.mid(dot + 1).toUpper();
}

QString Format::displayName(const QString &name, bool dir, bool hideExtension, bool showAllExtensions)
{
    if (showAllExtensions || (dir && !isPackage(name)))
        return name;
    const bool hideDesktop = name.endsWith(QLatin1String(".desktop"), Qt::CaseInsensitive);
    if (!hideExtension && !hideDesktop)
        return name;
    const int dot = name.lastIndexOf(QLatin1Char('.'));
    if (dot <= 0 || dot + 1 >= name.size())
        return name;
    return name.left(dot);
}

bool Format::hasHiddenExtensionAttr(const QString &localPath)
{
    if (localPath.isEmpty())
        return false;
    const QByteArray native = QFile::encodeName(localPath);
    char val[8] = {};
#ifdef __APPLE__
    const ssize_t got = getxattr(native.constData(), "user.ambrosia.hide_extension", val, sizeof val, 0, 0);
#else
    const ssize_t got = getxattr(native.constData(), "user.ambrosia.hide_extension", val, sizeof val);
#endif
    return got > 0 && val[0] == '1';
}
