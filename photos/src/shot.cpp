#include "shot.h"

#include <QDateTime>
#include <QFile>
#include <QFileInfo>
#include <QSet>

#include <libexif/exif-data.h>

#include <cmath>
#include <cstring>

namespace
{
bool isJpeg(const QString &path)
{
    const QString suffix = QFileInfo(path).suffix().toLower();
    return suffix == QLatin1String("jpg") || suffix == QLatin1String("jpeg")
        || suffix == QLatin1String("jpe") || suffix == QLatin1String("jfif");
}

bool isTiffBased(const QString &suffix)
{
    static const QSet<QString> exts = {
        QStringLiteral("tif"), QStringLiteral("tiff"), QStringLiteral("dng"),
        QStringLiteral("cr2"), QStringLiteral("nef"),  QStringLiteral("arw"),
        QStringLiteral("orf"), QStringLiteral("pef"),  QStringLiteral("srw"),
        QStringLiteral("rwl"),
    };
    return exts.contains(suffix);
}

ExifData *exifFromPayload(const char *ptr, int len)
{
    if (!ptr || len < 8)
        return nullptr;
    if (len >= 6 && std::memcmp(ptr, "Exif\0\0", 6) == 0)
        return exif_data_new_from_data(reinterpret_cast<const unsigned char *>(ptr), static_cast<unsigned int>(len));
    QByteArray buf("Exif\0\0", 6);
    buf.append(ptr, len);
    return exif_data_new_from_data(reinterpret_cast<const unsigned char *>(buf.constData()),
                                   static_cast<unsigned int>(buf.size()));
}

ExifData *loadExif(const QString &path)
{
    if (!QFileInfo(path).isFile())
        return nullptr;
    if (isJpeg(path))
        return exif_data_new_from_file(QFile::encodeName(path).constData());
    const QString suffix = QFileInfo(path).suffix().toLower();
    if (suffix != QLatin1String("png") && suffix != QLatin1String("webp") && !isTiffBased(suffix))
        return nullptr;

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly))
        return nullptr;
    const QByteArray raw = file.read(suffix == QLatin1String("png") || suffix == QLatin1String("webp") ? 16 * 1024 * 1024 : 2 * 1024 * 1024);
    if (isTiffBased(suffix)) {
        if (raw.size() >= 8 && ((raw[0] == 'I' && raw[1] == 'I' && raw[2] == 42 && raw[3] == 0)
                                || (raw[0] == 'M' && raw[1] == 'M' && raw[2] == 0 && raw[3] == 42)))
            return exifFromPayload(raw.constData(), int(raw.size()));
        return nullptr;
    }
    if (suffix == QLatin1String("png") && raw.size() >= 24 && raw.startsWith("\x89PNG\r\n\x1a\n")) {
        qint64 pos = 8;
        while (pos + 12 <= raw.size()) {
            const quint32 len = (quint32(quint8(raw[pos])) << 24) | (quint32(quint8(raw[pos + 1])) << 16)
                              | (quint32(quint8(raw[pos + 2])) << 8) | quint32(quint8(raw[pos + 3]));
            const qint64 nextPos = pos + 12 + qint64(len);
            if (nextPos > raw.size())
                break;
            if (raw.mid(pos + 4, 4) == "eXIf" && len >= 8)
                return exifFromPayload(raw.constData() + pos + 8, int(len));
            pos = nextPos;
        }
        return nullptr;
    }
    if (suffix == QLatin1String("webp") && raw.size() >= 20 && raw.left(4) == "RIFF" && raw.mid(8, 4) == "WEBP") {
        qint64 pos = 12;
        while (pos + 8 <= raw.size()) {
            const quint32 len = quint32(quint8(raw[pos + 4])) | (quint32(quint8(raw[pos + 5])) << 8)
                              | (quint32(quint8(raw[pos + 6])) << 16) | (quint32(quint8(raw[pos + 7])) << 24);
            const qint64 padded = qint64(len) + (len & 1u);
            if (pos + 8 + qint64(len) > raw.size())
                break;
            if (raw.mid(pos, 4) == "EXIF" && len >= 8)
                return exifFromPayload(raw.constData() + pos + 8, int(len));
            pos += 8 + padded;
        }
    }
    return nullptr;
}

bool gpsCoord(ExifData *data, ExifTag coordTag, double *degOut)
{
    if (!data || !data->ifd[EXIF_IFD_GPS])
        return false;
    ExifEntry *entry = exif_content_get_entry(data->ifd[EXIF_IFD_GPS], coordTag);
    if (!entry || entry->format != EXIF_FORMAT_RATIONAL || entry->components < 3 || entry->size < 24 || !entry->data)
        return false;
    const ExifByteOrder order = exif_data_get_byte_order(data);
    double parts[3] = {0, 0, 0};
    for (int i = 0; i < 3; ++i) {
        const ExifRational r = exif_get_rational(entry->data + i * 8, order);
        if (r.denominator == 0)
            return false;
        parts[i] = double(r.numerator) / r.denominator;
    }
    *degOut = parts[0] + parts[1] / 60.0 + parts[2] / 3600.0;
    return std::isfinite(*degOut);
}

QString text(ExifData *data, ExifIfd ifd, ExifTag tag)
{
    if (!data || !data->ifd[ifd])
        return {};
    ExifEntry *entry = exif_content_get_entry(data->ifd[ifd], tag);
    if (!entry)
        return {};
    char said[256] = {0};
    exif_entry_get_value(entry, said, sizeof said);
    return QString::fromUtf8(said).trimmed();
}

// A fraction as the file has it: nothing where it has none.
bool rational(ExifData *data, ExifIfd ifd, ExifTag tag, double *value)
{
    if (!data || !data->ifd[ifd])
        return false;
    ExifEntry *entry = exif_content_get_entry(data->ifd[ifd], tag);
    if (!entry || entry->components < 1 || !entry->data)
        return false;
    const ExifByteOrder order = exif_data_get_byte_order(data);
    if (entry->format == EXIF_FORMAT_RATIONAL && entry->size >= 8) {
        const ExifRational r = exif_get_rational(entry->data, order);
        if (r.denominator == 0)
            return false;
        *value = double(r.numerator) / r.denominator;
        return std::isfinite(*value);
    }
    if (entry->format == EXIF_FORMAT_SRATIONAL && entry->size >= 8) {
        const ExifSRational r = exif_get_srational(entry->data, order);
        if (r.denominator == 0)
            return false;
        *value = double(r.numerator) / r.denominator;
        return std::isfinite(*value);
    }
    if (entry->format == EXIF_FORMAT_SHORT && entry->size >= 2) {
        *value = exif_get_short(entry->data, order);
        return true;
    }
    return false;
}

// A number as a Mac writes it there: 1.78, 24, 0.
QString number(double value, int places)
{
    QString said = QString::number(value, 'f', places);
    if (said.contains(QLatin1Char('.'))) {
        while (said.endsWith(QLatin1Char('0')))
            said.chop(1);
        if (said.endsWith(QLatin1Char('.')))
            said.chop(1);
    }
    return said == QLatin1String("-0") ? QStringLiteral("0") : said;
}
}

qint64 Shot::taken(const QString &path)
{
    ExifData *data = loadExif(path);
    if (!data)
        return 0;
    QString said = text(data, EXIF_IFD_EXIF, EXIF_TAG_DATE_TIME_ORIGINAL);
    if (said.isEmpty())
        said = text(data, EXIF_IFD_EXIF, EXIF_TAG_DATE_TIME_DIGITIZED);
    if (said.isEmpty())
        said = text(data, EXIF_IFD_0, EXIF_TAG_DATE_TIME);
    exif_data_unref(data);
    // "2026:12:10 15:41:22"
    const QDateTime when = QDateTime::fromString(said.left(19), QStringLiteral("yyyy:MM:dd HH:mm:ss"));
    // (A camera whose clock was never set says 0000 or 1970.)
    return when.isValid() && when.date().year() > 1970 ? when.toMSecsSinceEpoch() : 0;
}

QVariantMap Shot::values(const QString &path)
{
    QVariantMap values;
    ExifData *data = loadExif(path);
    if (!data)
        return values;
    const QString make = text(data, EXIF_IFD_0, EXIF_TAG_MAKE), model = text(data, EXIF_IFD_0, EXIF_TAG_MODEL);
    // "Apple iPhone 15 Pro"; a model that says its maker says it once.
    QString camera = model;
    if (!make.isEmpty() && !model.startsWith(make.section(QLatin1Char(' '), 0, 0), Qt::CaseInsensitive))
        camera = (make + QLatin1Char(' ') + model).trimmed();
    if (!camera.isEmpty())
        values.insert(QStringLiteral("camera"), camera);
    // (The lens's name: tag A434, which older libexif has no name for.)
    const QString lens = text(data, EXIF_IFD_EXIF, static_cast<ExifTag>(0xA434));
    if (!lens.isEmpty())
        values.insert(QStringLiteral("lens"), lens);
    double value = 0;
    if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_ISO_SPEED_RATINGS, &value))
        values.insert(QStringLiteral("iso"), QStringLiteral("ISO %1").arg(number(value, 0)));
    if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_FOCAL_LENGTH_IN_35MM_FILM, &value) && value > 0)
        values.insert(QStringLiteral("focal"), QStringLiteral("%1 mm").arg(number(value, 0)));
    else if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_FOCAL_LENGTH, &value) && value > 0)
        values.insert(QStringLiteral("focal"), QStringLiteral("%1 mm").arg(number(value, 1)));
    if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_EXPOSURE_BIAS_VALUE, &value))
        values.insert(QStringLiteral("ev"), QStringLiteral("%1 ev").arg(number(value, 1)));
    if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_FNUMBER, &value) && value > 0)
        values.insert(QStringLiteral("aperture"), QStringLiteral("ƒ%1").arg(number(value, 2)));
    else if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_APERTURE_VALUE, &value) && value >= 0 && value <= 64.0)
        values.insert(QStringLiteral("aperture"), QStringLiteral("ƒ%1").arg(number(std::pow(2.0, value / 2.0), 2)));
    if (rational(data, EXIF_IFD_EXIF, EXIF_TAG_EXPOSURE_TIME, &value) && value >= 1e-6) {
        values.insert(QStringLiteral("shutter"), value < 1 ? QStringLiteral("1/%1 s").arg(qRound64(1.0 / value))
                                                           : QStringLiteral("%1 s").arg(number(value, 1)));
    }
    double lat = 0, lon = 0;
    if (gpsCoord(data, static_cast<ExifTag>(EXIF_TAG_GPS_LATITUDE), &lat)
        && gpsCoord(data, static_cast<ExifTag>(EXIF_TAG_GPS_LONGITUDE), &lon)
        && std::fabs(lat) <= 90.0 && std::fabs(lon) <= 180.0) {
        const QString latRef = text(data, EXIF_IFD_GPS, static_cast<ExifTag>(EXIF_TAG_GPS_LATITUDE_REF)).toUpper();
        const QString lonRef = text(data, EXIF_IFD_GPS, static_cast<ExifTag>(EXIF_TAG_GPS_LONGITUDE_REF)).toUpper();
        values.insert(QStringLiteral("gps"), QStringLiteral("%1° %2, %3° %4")
                                                 .arg(QString::number(lat, 'f', 4),
                                                      latRef == QLatin1String("S") ? QStringLiteral("S") : QStringLiteral("N"),
                                                      QString::number(lon, 'f', 4),
                                                      lonRef == QLatin1String("W") ? QStringLiteral("W") : QStringLiteral("E")));
    }
    exif_data_unref(data);
    return values;
}

bool Shot::turn(const QString &path, bool left)
{
    if (!isJpeg(path) || !QFileInfo(path).isFile())
        return false;
    QFile file(path);
    if (!file.open(QIODevice::ReadWrite))
        return false;
    // The segments before the picture itself are at the file's start.
    const QByteArray head = file.read(256 << 10);
    const auto *p = reinterpret_cast<const uchar *>(head.constData());
    const qsizetype n = head.size();
    if (n < 4 || p[0] != 0xFF || p[1] != 0xD8)
        return false;
    for (qsizetype at = 2; at + 4 <= n && p[at] == 0xFF;) {
        while (at + 1 < n && p[at + 1] == 0xFF)
            ++at;
        if (at + 4 > n)
            break;
        const uchar marker = p[at + 1];
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
            at += 2;
            continue;
        }
        const qsizetype length = (qsizetype(p[at + 2]) << 8) | p[at + 3];
        if (marker == 0xDA || marker == 0xD9 || length < 2)
            break;
        if (marker == 0xE1 && at + 10 <= n && std::memcmp(p + at + 4, "Exif\0\0", 6) == 0) {
            const qsizetype tiff = at + 10, end = std::min(n, at + 2 + length);
            if (tiff + 8 > end)
                return false;
            const bool little = p[tiff] == 'I' && p[tiff + 1] == 'I';
            const bool big = p[tiff] == 'M' && p[tiff + 1] == 'M';
            if (!little && !big)
                return false;
            auto u16 = [&](qsizetype o) -> quint32 { return o + 2 > end ? 0 : little ? p[o] | (p[o + 1] << 8) : (p[o] << 8) | p[o + 1]; };
            auto u32 = [&](qsizetype o) -> quint32 {
                return o + 4 > end ? 0
                    : little ? quint32(p[o]) | (quint32(p[o + 1]) << 8) | (quint32(p[o + 2]) << 16) | (quint32(p[o + 3]) << 24)
                             : (quint32(p[o]) << 24) | (quint32(p[o + 1]) << 16) | (quint32(p[o + 2]) << 8) | quint32(p[o + 3]);
            };
            if (u16(tiff + 2) != 42)
                return false;
            const qsizetype base = tiff + qsizetype(u32(tiff + 4));
            if (base < tiff || base + 2 > end)
                return false;
            const quint32 count = std::min<quint32>(u16(base), 512);
            for (quint32 i = 0; i < count; ++i) {
                const qsizetype entry = base + 2 + 12 * i;
                if (entry + 12 > end)
                    return false;
                // Orientation: one short, in the entry itself.
                if (u16(entry) != 0x0112 || u16(entry + 2) != 3 || u32(entry + 4) != 1)
                    continue;
                // As held: 1 upright, 6 a quarter to the right, 3 upside
                // down, 8 a quarter to the left.
                static const int rightwards[] = {1, 6, 3, 8};
                int now = -1;
                for (int k = 0; k < 4; ++k) {
                    if (int(u16(entry + 8)) == rightwards[k])
                        now = k;
                }
                if (now < 0)
                    return false;
                const int next = rightwards[(now + (left ? 3 : 1)) % 4];
                const char bytes[2] = {char(little ? next : 0), char(little ? 0 : next)};
                return file.seek(entry + 8) && file.write(bytes, 2) == 2 && file.flush();
            }
            return false;
        }
        at += 2 + length;
    }
    return false;
}
