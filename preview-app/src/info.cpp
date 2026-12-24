#include "info.h"
#include "../../kit/clock.h"
#include "edits.h"

#include <QColorSpace>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>
#include <QLocale>
#include <QMimeDatabase>
#include <QPixelFormat>
#include <QRegularExpression>
#include <QVariantMap>

#include <algorithm>
#include <cmath>
#include <cstring>
#include <sys/stat.h>

#ifdef PREVIEW_EXIF
#include <libexif/exif-data.h>
#include <libexif/exif-loader.h>
#endif

namespace
{
QVariantList row(const QString &label, const QString &value)
{
    return {label, value.isEmpty() ? QStringLiteral("-") : value};
}

// 72.009 is 72; 300.5 stays.
QString number(double value)
{
    const double whole = std::round(value);
    if (std::abs(value - whole) < 0.05)
        return QLocale().toString(qint64(whole));
    return QLocale().toString(value, 'f', 1);
}

// Pixels to the inch. A picture that doesn't say (0 or Qt's default 3780 to
// the metre, a screen's 96) is called 72 on a Mac.
double dpi(int dotsPerMeter)
{
    return (dotsPerMeter <= 0 || dotsPerMeter == 3780) ? 72.0 : dotsPerMeter * 0.0254;
}

QString colorModel(const QImage &picture)
{
    if (picture.isGrayscale() && picture.format() != QImage::Format_Indexed8)
        return QStringLiteral("Gray");
    switch (picture.pixelFormat().colorModel()) {
    case QPixelFormat::Grayscale:
    case QPixelFormat::Alpha:
        return QStringLiteral("Gray");
    case QPixelFormat::CMYK:
        return QStringLiteral("CMYK");
    case QPixelFormat::Indexed:
        return QStringLiteral("Indexed");
    default:
        return QStringLiteral("RGB");
    }
}

// Bits to a component.
int depth(const QImage &picture)
{
    const QPixelFormat format = picture.pixelFormat();
    switch (format.colorModel()) {
    case QPixelFormat::Indexed:
        return 8;
    case QPixelFormat::Grayscale:
    case QPixelFormat::Alpha:
        return format.bitsPerPixel();
    case QPixelFormat::CMYK:
        return format.cyanSize();
    default:
        return format.redSize() > 0 ? format.redSize() : 8;
    }
}

QString profile(const QImage &picture)
{
    return picture.colorSpace().isValid() ? picture.colorSpace().description() : QString();
}

#ifdef PREVIEW_EXIF
// One of a JPEG's tables of tags, by name; nothing a person can't read
// (a maker's own notes, a picture inside the picture).
QVariantList tags(ExifData *data, ExifIfd ifd)
{
    QVariantList rows;
    ExifContent *content = data->ifd[ifd];
    if (!content)
        return rows;
    for (unsigned int i = 0; i < content->count; ++i) {
        ExifEntry *entry = content->entries[i];
        if (!entry || entry->tag == EXIF_TAG_MAKER_NOTE || entry->tag == EXIF_TAG_EXIF_IFD_POINTER
            || entry->tag == EXIF_TAG_GPS_INFO_IFD_POINTER || entry->tag == EXIF_TAG_INTEROPERABILITY_IFD_POINTER)
            continue;
        if (entry->format == EXIF_FORMAT_UNDEFINED && entry->size > 64)
            continue;
        const char *title = exif_tag_get_title_in_ifd(entry->tag, ifd);
        char text[256] = {};
        exif_entry_get_value(entry, text, sizeof text);
        const QString value = QString::fromUtf8(text).trimmed();
        if (!title || value.isEmpty())
            continue;
        rows.append(QVariant(row(QString::fromUtf8(title), value)));
    }
    std::sort(rows.begin(), rows.end(), [](const QVariant &a, const QVariant &b) {
        return a.toList().value(0).toString().localeAwareCompare(b.toList().value(0).toString()) < 0;
    });
    return rows;
}
#endif

QVariantMap group(const QString &title, const QVariantList &rows)
{
    return {{QStringLiteral("title"), title}, {QStringLiteral("rows"), rows}};
}
}

QString Info::bytes(qint64 count)
{
    if (count < 0)
        count = 0;
    const QLocale locale;
    if (count < 1000)
        return count == 1 ? QStringLiteral("1 byte") : QStringLiteral("%1 bytes").arg(count);
    if (count < 999500)
        return QStringLiteral("%1 KB").arg(locale.toString(qint64(std::round(count / 1e3))));
    if (count < 999950000)
        return QStringLiteral("%1 MB").arg(locale.toString(count / 1e6, 'f', 1));
    if (count < 999950000000LL)
        return QStringLiteral("%1 GB").arg(locale.toString(count / 1e9, 'f', 2));
    return QStringLiteral("%1 TB").arg(locale.toString(count / 1e12, 'f', 2));
}

QString Info::date(const QDateTime &when)
{
    if (!when.isValid())
        return QStringLiteral("-");
    // The place's long date without its day of the week.
    const QLocale locale;
    QString format = locale.dateFormat(QLocale::LongFormat);
    format.remove(QRegularExpression(QStringLiteral("d{3,4}[,.]?\\s*")));
    return QStringLiteral("%1 at %2").arg(locale.toString(when.toLocalTime().date(), format.trimmed()),
                                          kitFormatTimeShort(when.toLocalTime().time(), locale));
}

QVariantList Info::file(const QString &path)
{
    const QFileInfo info(path);
    return {
        QVariant(row(QStringLiteral("File name:"), info.fileName())),
        QVariant(row(QStringLiteral("Document type:"), QMimeDatabase().mimeTypeForFile(path).comment())),
        QVariant(row(QStringLiteral("File size:"), info.exists() ? bytes(info.size()) : QString())),
    };
}

QVariantList Info::picture(const QString &path)
{
    const QFileInfo info(path);
    QVariantList rows = file(path);
    // A file system that keeps no time of birth says when it last changed.
    const QDateTime born = info.birthTime().isValid() ? info.birthTime() : info.lastModified();
    rows.append(QVariant(row(QStringLiteral("Creation date:"), date(born))));
    rows.append(QVariant(row(QStringLiteral("Modification date:"), date(info.lastModified()))));
    rows.append(QVariant(QVariantList()));
    const QImage picture = Edits::read(path);
    if (picture.isNull()) {
        for (const char *label : {"Image size:", "Image DPI:", "Color model:", "ColorSync profile:"})
            rows.append(QVariant(row(QString::fromLatin1(label), QString())));
        return rows;
    }
    rows.append(QVariant(row(QStringLiteral("Image size:"), QStringLiteral("%1 × %2 pixels").arg(picture.width()).arg(picture.height()))));
    rows.append(QVariant(row(QStringLiteral("Image DPI:"), QStringLiteral("%1 pixels/inch").arg(number(dpi(picture.dotsPerMeterX()))))));
    rows.append(QVariant(row(QStringLiteral("Color model:"), colorModel(picture))));
    rows.append(QVariant(row(QStringLiteral("ColorSync profile:"), profile(picture))));
    return rows;
}

QVariantList Info::pictureMore(const QString &path)
{
    QVariantList groups;
    const bool isFile = QFileInfo(path).isFile();
    QByteArray fmt;
    int frameCount = 0;
    if (isFile) {
        QImageReader reader(path);
        fmt = reader.format().toUpper();
        frameCount = reader.imageCount();
    }
    const QImage picture = Edits::read(path);
    if (!picture.isNull()) {
        QVariantList rows = {
            QVariant(row(QStringLiteral("Color Model"), colorModel(picture))),
            QVariant(row(QStringLiteral("Depth"), QString::number(depth(picture)))),
            QVariant(row(QStringLiteral("DPI Height"), number(dpi(picture.dotsPerMeterY())))),
            QVariant(row(QStringLiteral("DPI Width"), number(dpi(picture.dotsPerMeterX())))),
            QVariant(row(QStringLiteral("Has Alpha"), picture.hasAlphaChannel() ? QStringLiteral("Yes") : QStringLiteral("No"))),
            QVariant(row(QStringLiteral("Pixel Height"), QLocale().toString(picture.height()))),
            QVariant(row(QStringLiteral("Pixel Width"), QLocale().toString(picture.width()))),
        };
        if (!fmt.isEmpty())
            rows.append(QVariant(row(QStringLiteral("Format"), QString::fromLatin1(fmt))));
        if (frameCount > 1)
            rows.append(QVariant(row(QStringLiteral("Frames"), QLocale().toString(frameCount))));
        if (!profile(picture).isEmpty())
            rows.append(QVariant(row(QStringLiteral("Profile Name"), profile(picture))));
        groups.append(group(QStringLiteral("General"), rows));

        // Embedded text metadata (PNG tEXt/iTXt/zTXt, TIFF descriptions, WebP/GIF comments).
        QStringList textKeys = picture.textKeys();
        std::sort(textKeys.begin(), textKeys.end(), [](const QString &a, const QString &b) {
            return a.localeAwareCompare(b) < 0;
        });
        QVariantList textRows;
        for (const QString &key : textKeys) {
            const QString val = picture.text(key).trimmed();
            if (!val.isEmpty())
                textRows.append(QVariant(row(key, val)));
        }
        if (!textRows.isEmpty())
            groups.append(group(fmt.isEmpty() ? QStringLiteral("Metadata") : QString::fromLatin1(fmt), textRows));
    }
#ifdef PREVIEW_EXIF
    // What the file itself says: JPEG APP1, raw TIFF (II/MM), PNG eXIf chunk,
    // or WebP EXIF RIFF chunk. (Only what is written there: libexif would add
    // the tags the standard asks for.)
    struct stat st {};
    const QByteArray nativePath = QFile::encodeName(path);
    const bool isRegularFile = !nativePath.isEmpty() && ::stat(nativePath.constData(), &st) == 0 && S_ISREG(st.st_mode);
    ExifData *data = isRegularFile ? exif_data_new() : nullptr;
    if (data) {
        exif_data_unset_option(data, EXIF_DATA_OPTION_FOLLOW_SPECIFICATION);
        const auto loadExifPayload = [&](const char *ptr, int len) {
            if (!ptr || len < 8)
                return;
            if (len >= 6 && std::memcmp(ptr, "Exif\0\0", 6) == 0) {
                exif_data_load_data(data, reinterpret_cast<const unsigned char *>(ptr),
                                    static_cast<unsigned int>(len));
            } else {
                QByteArray exifBuf("Exif\0\0", 6);
                exifBuf.append(ptr, len);
                exif_data_load_data(data, reinterpret_cast<const unsigned char *>(exifBuf.constData()),
                                    static_cast<unsigned int>(exifBuf.size()));
            }
        };
        bool loaded = false;
        if (ExifLoader *loader = exif_loader_new()) {
            exif_loader_write_file(loader, nativePath.constData());
            const unsigned char *bytes = nullptr;
            unsigned int count = 0;
            exif_loader_get_buf(loader, &bytes, &count);
            if (bytes && count > 0) {
                exif_data_load_data(data, bytes, count);
                loaded = true;
            }
            exif_loader_unref(loader);
        }
        if (!loaded && QFileInfo(path).isFile()) {
            QFile rawFile(path);
            if (rawFile.open(QIODevice::ReadOnly)) {
                const QByteArray raw = rawFile.read(16 * 1024 * 1024);
                // Direct TIFF header ("II*\0" or "MM\0*")
                if (raw.size() >= 8 && ((raw[0] == 'I' && raw[1] == 'I' && raw[2] == 42 && raw[3] == 0)
                                        || (raw[0] == 'M' && raw[1] == 'M' && raw[2] == 0 && raw[3] == 42))) {
                    exif_data_load_data(data, reinterpret_cast<const unsigned char *>(raw.constData()),
                                        static_cast<unsigned int>(raw.size()));
                } else if (raw.size() >= 24 && raw.startsWith("\x89PNG\r\n\x1a\n")) {
                    // PNG eXIf chunk carries a raw TIFF header payload.
                    qint64 pos = 8;
                    while (pos + 12 <= raw.size()) {
                        const quint32 len = (quint32(quint8(raw[pos])) << 24) | (quint32(quint8(raw[pos + 1])) << 16)
                                          | (quint32(quint8(raw[pos + 2])) << 8) | quint32(quint8(raw[pos + 3]));
                        const qint64 nextPos = pos + 12 + qint64(len);
                        if (nextPos > raw.size())
                            break;
                        if (raw.mid(pos + 4, 4) == "eXIf" && len >= 8) {
                            loadExifPayload(raw.constData() + pos + 8, int(len));
                            break;
                        }
                        pos = nextPos;
                    }
                } else if (raw.size() >= 20 && raw.left(4) == "RIFF" && raw.mid(8, 4) == "WEBP") {
                    // WebP RIFF EXIF chunk (little-endian chunk size, padded to even byte boundary).
                    qint64 pos = 12;
                    while (pos + 8 <= raw.size()) {
                        const quint32 len = quint32(quint8(raw[pos + 4])) | (quint32(quint8(raw[pos + 5])) << 8)
                                          | (quint32(quint8(raw[pos + 6])) << 16) | (quint32(quint8(raw[pos + 7])) << 24);
                        const qint64 padded = qint64(len) + (len & 1u);
                        if (pos + 8 + qint64(len) > raw.size())
                            break;
                        if (raw.mid(pos, 4) == "EXIF" && len >= 8) {
                            loadExifPayload(raw.constData() + pos + 8, int(len));
                            break;
                        }
                        pos += 8 + padded;
                    }
                }
            }
        }
        const QVariantList exif = tags(data, EXIF_IFD_EXIF);
        const QVariantList gps = tags(data, EXIF_IFD_GPS);
        const QVariantList tiff = tags(data, EXIF_IFD_0);
        if (!exif.isEmpty())
            groups.append(group(QStringLiteral("Exif"), exif));
        if (!gps.isEmpty())
            groups.append(group(QStringLiteral("GPS"), gps));
        if (!tiff.isEmpty())
            groups.append(group(QStringLiteral("TIFF"), tiff));
        exif_data_unref(data);
    }
#endif
    return groups;
}
