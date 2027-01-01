#include "format.h"
#include "../../kit/clock.h"

#include <strings.h>
#include <QCoreApplication>
#include <QDateTime>
#include <QFile>
#include <QHash>
#include <QLocale>
#include <QMimeDatabase>
#include <QRegularExpression>

#include <sys/xattr.h>

QString Format::size(qint64 bytes)
{
    if (bytes < 0)
        return QStringLiteral("--");
    if (bytes == 0)
        return QCoreApplication::translate("Ambrosia", "Zero bytes");
    if (bytes == 1)
        return QCoreApplication::translate("Ambrosia", "1 byte");
    if (bytes < 1000)
        return QCoreApplication::translate("Ambrosia", "%1 bytes").arg(bytes);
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

QString Format::date(qint64 secs, int level)
{
    if (secs <= 0)
        return QStringLiteral("--");
    const QDateTime when = QDateTime::fromSecsSinceEpoch(secs);
    const QDate today = QDate::currentDate();
    const QLocale locale;
    const QString time = kitFormatTimeShort(when.time(), locale);
    const QString day = when.date() == today ? QCoreApplication::translate("Ambrosia", "Today")
        : when.date() == today.addDays(-1)    ? QCoreApplication::translate("Ambrosia", "Yesterday")
        : when.date() == today.addDays(1)     ? QCoreApplication::translate("Ambrosia", "Tomorrow")
        : level == 0                          ? kitFormatMediumDate(when.date(), locale)
                                              : kitFormatShortDate(when.date(), locale);
    switch (level) {
    case 0:
        return QCoreApplication::translate("Ambrosia", "%1 at %2").arg(day, time);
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
    return QCoreApplication::translate("Ambrosia", "%1 at %2").arg(kitFormatLongDate(when.date(), locale),
                                          kitFormatTimeShort(when.time(), locale));
}

QString Format::secondsDate(qint64 secs)
{
    if (secs <= 0)
        return QStringLiteral("--");
    const QDateTime when = QDateTime::fromSecsSinceEpoch(secs);
    const QLocale locale;
    return QCoreApplication::translate("Ambrosia", "%1 at %2").arg(kitFormatMediumDate(when.date(), locale),
                                          kitFormatTimeSeconds(when.time(), locale));
}

QString Format::bytes(qint64 bytes)
{
    if (bytes < 0)
        return QStringLiteral("--");
    if (bytes == 0)
        return QCoreApplication::translate("Ambrosia", "Zero bytes");
    if (bytes == 1)
        return QCoreApplication::translate("Ambrosia", "1 byte");
    const QLocale locale = QLocale().language() == QLocale::C ? QLocale(QLocale::English, QLocale::UnitedStates) : QLocale();
    return QCoreApplication::translate("Ambrosia", "%1 bytes").arg(locale.toString(bytes));
}

namespace {

// Finder's names for the kinds people meet most; others take
// shared-mime-info's description.
const QHash<QString, const char *> &finderKinds()
{
    static const QHash<QString, const char *> kinds = {
        {QStringLiteral("application/pdf"), QT_TRANSLATE_NOOP("Ambrosia", "PDF Document")},
        {QStringLiteral("application/rtf"), QT_TRANSLATE_NOOP("Ambrosia", "Rich Text Document")},
        {QStringLiteral("text/rtf"), QT_TRANSLATE_NOOP("Ambrosia", "Rich Text Document")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.wordprocessingml.document"), QT_TRANSLATE_NOOP("Ambrosia", "Word 2007 (.docx) Document")},
        {QStringLiteral("application/msword"), QT_TRANSLATE_NOOP("Ambrosia", "Word 97 (.doc) Document")},
        {QStringLiteral("application/vnd.oasis.opendocument.text"), QT_TRANSLATE_NOOP("Ambrosia", "OpenDocument Text (.odt) Document")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"), QT_TRANSLATE_NOOP("Ambrosia", "Excel (.xlsx) Spreadsheet")},
        {QStringLiteral("application/vnd.ms-excel"), QT_TRANSLATE_NOOP("Ambrosia", "Excel (.xls) Spreadsheet")},
        {QStringLiteral("application/vnd.oasis.opendocument.spreadsheet"), QT_TRANSLATE_NOOP("Ambrosia", "OpenDocument Spreadsheet")},
        {QStringLiteral("application/vnd.openxmlformats-officedocument.presentationml.presentation"), QT_TRANSLATE_NOOP("Ambrosia", "PowerPoint (.pptx) Presentation")},
        {QStringLiteral("application/vnd.ms-powerpoint"), QT_TRANSLATE_NOOP("Ambrosia", "PowerPoint (.ppt) Presentation")},
        {QStringLiteral("application/vnd.oasis.opendocument.presentation"), QT_TRANSLATE_NOOP("Ambrosia", "OpenDocument Presentation")},
        {QStringLiteral("text/plain"), QT_TRANSLATE_NOOP("Ambrosia", "Plain Text")},
        {QStringLiteral("text/markdown"), QT_TRANSLATE_NOOP("Ambrosia", "Markdown Document")},
        {QStringLiteral("text/html"), QT_TRANSLATE_NOOP("Ambrosia", "HTML text")},
        {QStringLiteral("text/css"), QT_TRANSLATE_NOOP("Ambrosia", "CSS style sheet")},
        {QStringLiteral("text/csv"), QT_TRANSLATE_NOOP("Ambrosia", "comma-separated values")},
        {QStringLiteral("text/tab-separated-values"), QT_TRANSLATE_NOOP("Ambrosia", "tab-separated values")},
        {QStringLiteral("application/json"), QT_TRANSLATE_NOOP("Ambrosia", "JSON File")},
        {QStringLiteral("application/yaml"), QT_TRANSLATE_NOOP("Ambrosia", "YAML Document")},
        {QStringLiteral("text/yaml"), QT_TRANSLATE_NOOP("Ambrosia", "YAML Document")},
        {QStringLiteral("application/x-yaml"), QT_TRANSLATE_NOOP("Ambrosia", "YAML Document")},
        {QStringLiteral("application/toml"), QT_TRANSLATE_NOOP("Ambrosia", "TOML Document")},
        {QStringLiteral("application/xml"), QT_TRANSLATE_NOOP("Ambrosia", "XML text")},
        {QStringLiteral("application/sql"), QT_TRANSLATE_NOOP("Ambrosia", "SQL Script")},
        {QStringLiteral("application/x-sqlite3"), QT_TRANSLATE_NOOP("Ambrosia", "SQLite Database")},
        {QStringLiteral("application/vnd.sqlite3"), QT_TRANSLATE_NOOP("Ambrosia", "SQLite Database")},
        {QStringLiteral("application/x-ipynb+json"), QT_TRANSLATE_NOOP("Ambrosia", "Jupyter Notebook")},
        {QStringLiteral("application/wasm"), QT_TRANSLATE_NOOP("Ambrosia", "WebAssembly Module")},
        {QStringLiteral("application/x-shellscript"), QT_TRANSLATE_NOOP("Ambrosia", "Shell Script")},
        {QStringLiteral("text/x-makefile"), QT_TRANSLATE_NOOP("Ambrosia", "Makefile")},
        {QStringLiteral("text/x-python3"), QT_TRANSLATE_NOOP("Ambrosia", "Python Script")},
        {QStringLiteral("text/x-python"), QT_TRANSLATE_NOOP("Ambrosia", "Python Script")},
        {QStringLiteral("text/x-c++src"), QT_TRANSLATE_NOOP("Ambrosia", "C++ Source")},
        {QStringLiteral("text/x-c++hdr"), QT_TRANSLATE_NOOP("Ambrosia", "C++ Header Source")},
        {QStringLiteral("text/x-csrc"), QT_TRANSLATE_NOOP("Ambrosia", "C Source")},
        {QStringLiteral("text/x-chdr"), QT_TRANSLATE_NOOP("Ambrosia", "C Header Source")},
        {QStringLiteral("text/rust"), QT_TRANSLATE_NOOP("Ambrosia", "Rust Source")},
        {QStringLiteral("text/x-go"), QT_TRANSLATE_NOOP("Ambrosia", "Go Source")},
        {QStringLiteral("text/x-qml"), QT_TRANSLATE_NOOP("Ambrosia", "QML Source")},
        {QStringLiteral("application/typescript"), QT_TRANSLATE_NOOP("Ambrosia", "TypeScript Source")},
        {QStringLiteral("text/x-typescript"), QT_TRANSLATE_NOOP("Ambrosia", "TypeScript Source")},
        {QStringLiteral("application/javascript"), QT_TRANSLATE_NOOP("Ambrosia", "JavaScript script")},
        {QStringLiteral("text/javascript"), QT_TRANSLATE_NOOP("Ambrosia", "JavaScript script")},
        {QStringLiteral("image/png"), QT_TRANSLATE_NOOP("Ambrosia", "PNG image")},
        {QStringLiteral("image/jpeg"), QT_TRANSLATE_NOOP("Ambrosia", "JPEG image")},
        {QStringLiteral("image/gif"), QT_TRANSLATE_NOOP("Ambrosia", "GIF image")},
        {QStringLiteral("image/heif"), QT_TRANSLATE_NOOP("Ambrosia", "HEIF image")},
        {QStringLiteral("image/heic"), QT_TRANSLATE_NOOP("Ambrosia", "HEIF image")},
        {QStringLiteral("image/avif"), QT_TRANSLATE_NOOP("Ambrosia", "AVIF image")},
        {QStringLiteral("image/jxl"), QT_TRANSLATE_NOOP("Ambrosia", "JPEG XL image")},
        {QStringLiteral("image/webp"), QT_TRANSLATE_NOOP("Ambrosia", "WebP image")},
        {QStringLiteral("image/svg+xml"), QT_TRANSLATE_NOOP("Ambrosia", "SVG image")},
        {QStringLiteral("image/tiff"), QT_TRANSLATE_NOOP("Ambrosia", "TIFF image")},
        {QStringLiteral("image/bmp"), QT_TRANSLATE_NOOP("Ambrosia", "Windows BMP image")},
        {QStringLiteral("image/vnd.adobe.photoshop"), QT_TRANSLATE_NOOP("Ambrosia", "Adobe Photoshop document")},
        {QStringLiteral("image/x-adobe-dng"), QT_TRANSLATE_NOOP("Ambrosia", "Digital Negative image")},
        {QStringLiteral("application/zip"), QT_TRANSLATE_NOOP("Ambrosia", "ZIP archive")},
        {QStringLiteral("application/x-tar"), QT_TRANSLATE_NOOP("Ambrosia", "tar archive")},
        {QStringLiteral("application/gzip"), QT_TRANSLATE_NOOP("Ambrosia", "gzip compressed archive")},
        {QStringLiteral("application/x-compressed-tar"), QT_TRANSLATE_NOOP("Ambrosia", "gzip tar archive")},
        {QStringLiteral("application/zstd"), QT_TRANSLATE_NOOP("Ambrosia", "Zstandard archive")},
        {QStringLiteral("application/x-zstd-compressed-tar"), QT_TRANSLATE_NOOP("Ambrosia", "Zstandard tar archive")},
        {QStringLiteral("application/x-xz"), QT_TRANSLATE_NOOP("Ambrosia", "XZ archive")},
        {QStringLiteral("application/x-xz-compressed-tar"), QT_TRANSLATE_NOOP("Ambrosia", "XZ tar archive")},
        {QStringLiteral("application/x-bzip2"), QT_TRANSLATE_NOOP("Ambrosia", "bzip2 archive")},
        {QStringLiteral("application/x-7z-compressed"), QT_TRANSLATE_NOOP("Ambrosia", "7-Zip archive")},
        {QStringLiteral("application/x-iso9660-image"), QT_TRANSLATE_NOOP("Ambrosia", "Disk Image")},
        {QStringLiteral("application/x-apple-diskimage"), QT_TRANSLATE_NOOP("Ambrosia", "Disk Image")},
        {QStringLiteral("application/vnd.debian.binary-package"), QT_TRANSLATE_NOOP("Ambrosia", "Debian Package")},
        {QStringLiteral("application/x-rpm"), QT_TRANSLATE_NOOP("Ambrosia", "RPM Package")},
        {QStringLiteral("application/vnd.flatpak.ref"), QT_TRANSLATE_NOOP("Ambrosia", "Flatpak Reference")},
        {QStringLiteral("application/x-bittorrent"), QT_TRANSLATE_NOOP("Ambrosia", "BitTorrent Document")},
        {QStringLiteral("audio/mpeg"), QT_TRANSLATE_NOOP("Ambrosia", "MP3 audio")},
        {QStringLiteral("audio/flac"), QT_TRANSLATE_NOOP("Ambrosia", "FLAC audio")},
        {QStringLiteral("audio/x-wav"), QT_TRANSLATE_NOOP("Ambrosia", "Waveform audio")},
        {QStringLiteral("audio/mp4"), QT_TRANSLATE_NOOP("Ambrosia", "MPEG-4 audio")},
        {QStringLiteral("audio/aac"), QT_TRANSLATE_NOOP("Ambrosia", "AAC audio")},
        {QStringLiteral("audio/ogg"), QT_TRANSLATE_NOOP("Ambrosia", "Ogg Vorbis audio")},
        {QStringLiteral("audio/opus"), QT_TRANSLATE_NOOP("Ambrosia", "Opus audio")},
        {QStringLiteral("audio/aiff"), QT_TRANSLATE_NOOP("Ambrosia", "AIFF audio")},
        {QStringLiteral("audio/x-aiff"), QT_TRANSLATE_NOOP("Ambrosia", "AIFF audio")},
        {QStringLiteral("video/mp4"), QT_TRANSLATE_NOOP("Ambrosia", "MPEG-4 movie")},
        {QStringLiteral("video/quicktime"), QT_TRANSLATE_NOOP("Ambrosia", "QuickTime movie")},
        {QStringLiteral("video/x-matroska"), QT_TRANSLATE_NOOP("Ambrosia", "Matroska video")},
        {QStringLiteral("video/webm"), QT_TRANSLATE_NOOP("Ambrosia", "WebM video")},
        {QStringLiteral("text/calendar"), QT_TRANSLATE_NOOP("Ambrosia", "iCalendar Event")},
        {QStringLiteral("text/vcard"), QT_TRANSLATE_NOOP("Ambrosia", "vCard Contact")},
        {QStringLiteral("message/rfc822"), QT_TRANSLATE_NOOP("Ambrosia", "Email Message")},
        {QStringLiteral("application/epub+zip"), QT_TRANSLATE_NOOP("Ambrosia", "EPUB Publication")},
        {QStringLiteral("font/ttf"), QT_TRANSLATE_NOOP("Ambrosia", "TrueType font")},
        {QStringLiteral("font/otf"), QT_TRANSLATE_NOOP("Ambrosia", "OpenType font")},
        {QStringLiteral("font/woff2"), QT_TRANSLATE_NOOP("Ambrosia", "WOFF2 Web Font")},
        {QStringLiteral("application/pkix-cert"), QT_TRANSLATE_NOOP("Ambrosia", "X.509 Certificate")},
        {QStringLiteral("application/x-x509-ca-cert"), QT_TRANSLATE_NOOP("Ambrosia", "X.509 Certificate")},
        {QStringLiteral("application/x-executable"), QT_TRANSLATE_NOOP("Ambrosia", "Unix executable")},
        {QStringLiteral("application/x-desktop"), QT_TRANSLATE_NOOP("Ambrosia", "Application")},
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
        return QCoreApplication::translate("Ambrosia", "Rich Text Document with Attachments");
    if (dir) {
        if (name.endsWith(QLatin1String(".icbu"), Qt::CaseInsensitive))
            return QCoreApplication::translate("Ambrosia", "Calendar Archive");
        return QCoreApplication::translate("Ambrosia", "Folder");
    }
    if (name.endsWith(QLatin1String(".icbu"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Calendar Archive");
    if (name.endsWith(QLatin1String(".pages"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Pages Document");
    if (name.endsWith(QLatin1String(".numbers"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Numbers Spreadsheet");
    if (name.endsWith(QLatin1String(".key"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Keynote Presentation");
    if (name.endsWith(QLatin1String(".ipynb"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Jupyter Notebook");
    if (name.endsWith(QLatin1String(".pcap"), Qt::CaseInsensitive) || name.endsWith(QLatin1String(".pcapng"), Qt::CaseInsensitive))
        return QCoreApplication::translate("Ambrosia", "Packet Capture");
    static const QMimeDatabase mimes;
    const QMimeType mime = mimes.mimeTypeForFile(name, QMimeDatabase::MatchExtension);
    if (!mime.isValid() || mime.isDefault())
        return QCoreApplication::translate("Ambrosia", "Document");
    const auto &kinds = finderKinds();
    if (auto it = kinds.find(mime.name()); it != kinds.end())
        return QCoreApplication::translate("Ambrosia", it.value());
    for (const QString &alias : mime.aliases())
        if (auto it = kinds.find(alias); it != kinds.end())
            return QCoreApplication::translate("Ambrosia", it.value());
    QString comment = mime.comment();
    if (!comment.isEmpty())
        comment[0] = comment[0].toUpper();
    return comment.isEmpty() ? QCoreApplication::translate("Ambrosia", "Document") : comment;
}

QString Format::shortKind(const QString &kind)
{
    // "Plain Text" is "Text"; an acronym's document, archive, image, audio
    // or movie is the acronym ("PDF", "ZIP", "PNG"). "JSON File", "HTML
    // text" and "Markdown Document" have no shorter name.
    if (kind == QLatin1String("Plain Text") || kind == QCoreApplication::translate("Ambrosia", "Plain Text"))
        return QCoreApplication::translate("Ambrosia", "Text");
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
    const ssize_t got = getxattr(native.constData(), "user.ambrosia.hide_extension", val, sizeof val, 0, XATTR_NOFOLLOW);
#else
    const ssize_t got = lgetxattr(native.constData(), "user.ambrosia.hide_extension", val, sizeof val);
#endif
    return got > 0 && val[0] == '1';
}
