#include "metadata.h"
#include "format.h"

#include <QDateTime>
#include <QFileInfo>
#include <QIODevice>
#include <QLocale>
#include <QMap>
#include <QRegularExpression>

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstring>

namespace {

using Metadata::Row;

quint32 be32(const uchar *p)
{
    return quint32(p[0]) << 24 | quint32(p[1]) << 16 | quint32(p[2]) << 8 | p[3];
}

quint64 be64(const uchar *p)
{
    return (quint64(be32(p)) << 32) | quint64(be32(p + 4));
}

quint16 be16(const uchar *p)
{
    return quint16(p[0] << 8 | p[1]);
}

quint16 le16(const uchar *p)
{
    return quint16(p[0] | p[1] << 8);
}

quint32 le32(const uchar *p)
{
    return quint32(p[0]) | (quint32(p[1]) << 8) | (quint32(p[2]) << 16) | (quint32(p[3]) << 24);
}

quint64 le64(const uchar *p)
{
    return quint64(le32(p)) | (quint64(le32(p + 4)) << 32);
}

QString formatDuration(double secs)
{
    if (!std::isfinite(secs) || secs <= 0.0 || secs > 86400.0 * 365.0)
        return {};
    const qint64 total = qRound64(secs);
    const qint64 h = total / 3600;
    const qint64 m = (total % 3600) / 60;
    const qint64 s = total % 60;
    if (h > 0)
        return QStringLiteral("%1:%2:%3").arg(h).arg(m, 2, 10, QLatin1Char('0')).arg(s, 2, 10, QLatin1Char('0'));
    return QStringLiteral("%1:%2").arg(m, 2, 10, QLatin1Char('0')).arg(s, 2, 10, QLatin1Char('0'));
}

QString formatRateHz(quint32 hz)
{
    if (hz == 0)
        return {};
    return QLocale(QLocale::English).toString(hz) + QStringLiteral(" Hz");
}

QString formatBitrateKbps(quint32 kbps)
{
    if (kbps == 0)
        return {};
    return QLocale(QLocale::English).toString(kbps) + QStringLiteral(" kbps");
}

// "5.0938", "5.8", "4": at most the decimals given, without trailing zeros.
QString number(double value, int decimals)
{
    QString text = QLocale(QLocale::English).toString(value, 'f', decimals);
    if (text.contains(QLatin1Char('.'))) {
        while (text.endsWith(QLatin1Char('0')))
            text.chop(1);
        if (text.endsWith(QLatin1Char('.')))
            text.chop(1);
    }
    return text;
}

QString utf16be(const uchar *p, qsizetype bytes)
{
    QString text;
    text.reserve(bytes / 2);
    for (qsizetype i = 0; i + 1 < bytes; i += 2)
        text.append(QChar(char16_t(p[i] << 8 | p[i + 1])));
    return text;
}

// What a picture's header says, as read.
struct Picture {
    double dpiX = 0, dpiY = 0; // JFIF's or PNG's density, in dots an inch
    double exifX = 0, exifY = 0;
    int exifUnit = 2; // EXIF's ResolutionUnit: 2 inches, 3 centimetres
    QString space; // "RGB", "Gray", "CMYK"
    QString profile; // the ICC profile's description
    QString make, model, lens, taken; // taken as EXIF writes it: "2012:01:26 19:07:41"
    double exposure = 0, aperture = -1, fNumber = 0, focal = 0;
    int iso = 0;
    int exifSpace = 0; // EXIF's ColorSpace: 1 sRGB
    int alpha = -1; // -1 unknown, 0 No, 1 Yes
};

// An EXIF block (a TIFF header and its IFDs): the camera, its settings,
// when it was taken and the resolution it gives.
struct Tiff {
    const uchar *p;
    qsizetype n;
    bool le;
    quint16 u16(qsizetype at) const
    {
        if (at < 0 || at + 2 > n)
            return 0;
        return le ? quint16(p[at] | p[at + 1] << 8) : quint16(p[at] << 8 | p[at + 1]);
    }
    quint32 u32(qsizetype at) const
    {
        if (at < 0 || at + 4 > n)
            return 0;
        return le ? quint32(p[at]) | quint32(p[at + 1]) << 8 | quint32(p[at + 2]) << 16 | quint32(p[at + 3]) << 24 : be32(p + at);
    }
    // Where an entry's value is: in the entry when it takes 4 bytes or fewer.
    qsizetype valueAt(qsizetype entry, quint16 type, quint32 count) const
    {
        static const int sizes[] = {0, 1, 1, 2, 4, 8, 1, 1, 2, 4, 8, 4, 8};
        const qint64 bytes = type < 13 ? qint64(sizes[type]) * count : 0;
        return bytes <= 4 ? entry + 8 : qsizetype(u32(entry + 8));
    }
    QString ascii(qsizetype at, quint32 count) const
    {
        if (at < 0 || count == 0 || count > 65536 || qsizetype(count) > n || at > n - qsizetype(count))
            return {};
        QByteArray text(reinterpret_cast<const char *>(p + at), qsizetype(count));
        if (const qsizetype end = text.indexOf('\0'); end >= 0)
            text.truncate(end);
        return QString::fromLatin1(text).trimmed();
    }
    double rational(qsizetype at, bool sign) const
    {
        const quint32 num = u32(at), den = u32(at + 4);
        if (den == 0)
            return 0;
        return sign ? double(qint32(num)) / qint32(den) : double(num) / den;
    }
    template<typename Each>
    void ifd(qsizetype at, Each each) const
    {
        if (at <= 0 || at + 2 > n)
            return;
        const int entries = std::min<int>(u16(at), 512);
        for (int i = 0; i < entries; ++i) {
            const qsizetype entry = at + 2 + 12 * i;
            if (entry + 12 > n)
                return;
            const quint16 type = u16(entry + 2);
            const quint32 count = u32(entry + 4);
            each(u16(entry), type, count, valueAt(entry, type, count));
        }
    }
};

QString iccName(const QByteArray &icc);

void readTiff(const uchar *p, qsizetype n, Picture &pic)
{
    if (n < 8 || !((p[0] == 'I' && p[1] == 'I') || (p[0] == 'M' && p[1] == 'M')))
        return;
    const Tiff tiff{p, n, p[0] == 'I'};
    if (tiff.u16(2) != 42)
        return;
    qsizetype exif = 0;
    tiff.ifd(tiff.u32(4), [&](quint16 tag, quint16, quint32 count, qsizetype value) {
        switch (tag) {
        case 0x0106: { // PhotometricInterpretation
            const int photo = tiff.u16(value);
            if (pic.space.isEmpty()) {
                if (photo == 0 || photo == 1) pic.space = QStringLiteral("Gray");
                else if (photo == 2 || photo == 3 || photo == 6) pic.space = QStringLiteral("RGB");
                else if (photo == 5) pic.space = QStringLiteral("CMYK");
            }
            break;
        }
        case 0x010F: pic.make = tiff.ascii(value, count); break;
        case 0x0110: pic.model = tiff.ascii(value, count); break;
        case 0x011A: pic.exifX = tiff.rational(value, false); break;
        case 0x011B: pic.exifY = tiff.rational(value, false); break;
        case 0x0128: pic.exifUnit = tiff.u16(value); break;
        case 0x8769: exif = tiff.u32(value); break;
        case 0x8773: // InterColorProfile (ICC embedded in TIFF)
            if (pic.profile.isEmpty() && count > 0 && count <= (4 << 20) && value >= 0 && value + qsizetype(count) <= n)
                pic.profile = iccName(QByteArray(reinterpret_cast<const char *>(p + value), qsizetype(count)));
            break;
        }
    });
    tiff.ifd(exif, [&](quint16 tag, quint16, quint32 count, qsizetype value) {
        switch (tag) {
        case 0x9003: pic.taken = tiff.ascii(value, count); break;
        case 0x829A: pic.exposure = tiff.rational(value, false); break;
        case 0x829D: pic.fNumber = tiff.rational(value, false); break;
        case 0x8827: pic.iso = tiff.u16(value); break;
        case 0x9202: pic.aperture = tiff.rational(value, false); break;
        case 0x920A: pic.focal = tiff.rational(value, false); break;
        case 0xA001: pic.exifSpace = tiff.u16(value); break;
        case 0xA434: pic.lens = tiff.ascii(value, count); break;
        }
    });
}

// An ICC profile's description ('desc', in v2's form or v4's 'mluc').
QString iccName(const QByteArray &icc)
{
    const auto *p = reinterpret_cast<const uchar *>(icc.constData());
    const qsizetype n = icc.size();
    if (n < 132)
        return {};
    const quint32 count = be32(p + 128);
    for (quint32 i = 0; i < count && 132 + 12 * qsizetype(i + 1) <= n; ++i) {
        const uchar *entry = p + 132 + 12 * i;
        if (std::memcmp(entry, "desc", 4) != 0)
            continue;
        const quint32 at = be32(entry + 4), size = be32(entry + 8);
        if (size < 16 || qint64(at) + size > n)
            return {};
        const uchar *tag = p + at;
        if (std::memcmp(tag, "desc", 4) == 0) {
            const quint32 length = be32(tag + 8);
            if (12 + qint64(length) > size)
                return {};
            QByteArray text(reinterpret_cast<const char *>(tag + 12), length);
            if (const qsizetype end = text.indexOf('\0'); end >= 0)
                text.truncate(end);
            return QString::fromLatin1(text).trimmed();
        }
        if (size >= 28 && std::memcmp(tag, "mluc", 4) == 0 && be32(tag + 8) > 0) {
            const uchar *record = tag + 16; // the first language's
            const quint32 length = be32(record + 4), from = be32(record + 8);
            if (qint64(from) + length > size)
                return {};
            return utf16be(tag + from, length).trimmed();
        }
        return {};
    }
    return {};
}

void readJpeg(QIODevice &file, Picture &pic)
{
    file.seek(0);
    const QByteArray head = file.read(256 * 1024);
    const auto *p = reinterpret_cast<const uchar *>(head.constData());
    const qsizetype n = head.size();
    if (n < 4 || p[0] != 0xFF || p[1] != 0xD8)
        return;
    QMap<int, QByteArray> icc; // its pieces by number, from 1
    qsizetype at = 2;
    while (at + 4 <= n && p[at] == 0xFF) {
        const uchar marker = p[at + 1];
        if (marker == 0xFF) { // fill
            ++at;
            continue;
        }
        if (marker == 0xD8 || marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
            at += 2;
            continue;
        }
        if (marker == 0xDA || marker == 0xD9) // the picture itself
            break;
        const qsizetype segLen = (p[at + 2] << 8) | p[at + 3];
        if (segLen < 2)
            break;
        const qsizetype segment = at + 4, end = std::min(n, at + 2 + segLen);
        if (marker == 0xE0 && segment + 12 <= end && std::memcmp(p + segment, "JFIF\0", 5) == 0) {
            const int units = p[segment + 7];
            const double x = p[segment + 8] << 8 | p[segment + 9], y = p[segment + 10] << 8 | p[segment + 11];
            if (units == 1 || units == 2) {
                pic.dpiX = units == 1 ? x : x * 2.54;
                pic.dpiY = units == 1 ? y : y * 2.54;
            }
        } else if (marker == 0xE1 && segment + 6 <= end && std::memcmp(p + segment, "Exif\0\0", 6) == 0) {
            readTiff(p + segment + 6, end - segment - 6, pic);
        } else if (marker == 0xE2 && segment + 14 <= end && std::memcmp(p + segment, "ICC_PROFILE\0", 12) == 0) {
            icc.insert(p[segment + 12], QByteArray(reinterpret_cast<const char *>(p + segment + 14), end - segment - 14));
        } else if (marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC && segment + 6 <= end) {
            const int components = p[segment + 5];
            pic.space = components == 1 ? QStringLiteral("Gray") : components == 4 ? QStringLiteral("CMYK") : QStringLiteral("RGB");
        }
        at = end;
    }
    QByteArray profile;
    for (const QByteArray &piece : std::as_const(icc))
        profile += piece;
    pic.profile = iccName(profile);
}

void readPng(QIODevice &file, Picture &pic)
{
    file.seek(8);
    for (int chunks = 0; chunks < 64; ++chunks) {
        const QByteArray header = file.read(8);
        if (header.size() < 8)
            return;
        const quint32 length = be32(reinterpret_cast<const uchar *>(header.constData()));
        const QByteArray type = header.mid(4, 4);
        if (type == "IDAT" || type == "IEND" || length > 4 * 1024 * 1024)
            return;
        const bool wanted = type == "IHDR" || type == "pHYs" || type == "iCCP" || type == "sRGB" || type == "eXIf" || type == "tRNS";
        if (!wanted) {
            if (!file.seek(file.pos() + qint64(length) + 4))
                return;
            continue;
        }
        const QByteArray data = file.read(length);
        if (data.size() < qsizetype(length))
            return;
        file.read(4); // its CRC
        const auto *d = reinterpret_cast<const uchar *>(data.constData());
        if (type == "IHDR" && data.size() >= 13) {
            pic.space = d[9] == 0 || d[9] == 4 ? QStringLiteral("Gray") : QStringLiteral("RGB");
            pic.alpha = (d[9] == 4 || d[9] == 6) ? 1 : 0;
        } else if (type == "tRNS") {
            pic.alpha = 1;
        } else if (type == "pHYs" && data.size() >= 9 && d[8] == 1) { // dots a metre
            pic.dpiX = be32(d) * 0.0254;
            pic.dpiY = be32(d + 4) * 0.0254;
        } else if (type == "iCCP") {
            const qsizetype end = data.indexOf('\0');
            if (end > 0 && end + 2 < data.size() && data[end + 1] == 0) {
                // qUncompress wants the size first; bound input to prevent zlib bomb OOM.
                const QByteArray zipped = data.mid(end + 2);
                if (zipped.size() <= (64 << 10)) {
                    const quint32 guess = std::min<quint32>(quint32(zipped.size()) * 4, 512 * 1024);
                    const char size[4] = {char(guess >> 24), char(guess >> 16), char(guess >> 8), char(guess)};
                    pic.profile = iccName(qUncompress(QByteArray(size, 4) + zipped));
                }
            }
        } else if (type == "sRGB" && pic.profile.isEmpty()) {
            pic.profile = QStringLiteral("sRGB IEC61966-2.1");
        } else if (type == "eXIf") {
            readTiff(d, data.size(), pic);
        }
    }
}

void readWebp(QIODevice &file, Picture &pic)
{
    file.seek(0);
    const QByteArray riff = file.read(12);
    if (riff.size() < 12 || riff.left(4) != "RIFF" || riff.mid(8, 4) != "WEBP")
        return;
    pic.space = QStringLiteral("RGB");
    for (int chunks = 0; chunks < 64; ++chunks) {
        const QByteArray hdr = file.read(8);
        if (hdr.size() < 8)
            return;
        const QByteArray fourcc = hdr.left(4);
        const auto *h = reinterpret_cast<const uchar *>(hdr.constData());
        const quint32 size = quint32(h[4]) | (quint32(h[5]) << 8) | (quint32(h[6]) << 16) | (quint32(h[7]) << 24);
        const qint64 padded = qint64(size) + (size & 1u);
        if (size > 4 * 1024 * 1024)
            return;
        if (fourcc == "EXIF" || fourcc == "ICCP" || fourcc == "VP8X") {
            const QByteArray payload = file.read(size);
            if (size & 1u)
                file.read(1);
            if (fourcc == "VP8X") {
                if (payload.size() >= 1)
                    pic.alpha = (uchar(payload[0]) & 0x10u) ? 1 : 0;
            } else if (fourcc == "ICCP") {
                pic.profile = iccName(payload);
            } else {
                const auto *d = reinterpret_cast<const uchar *>(payload.constData());
                qsizetype off = (payload.size() >= 6 && std::memcmp(d, "Exif\0\0", 6) == 0) ? 6 : 0;
                readTiff(d + off, payload.size() - off, pic);
            }
        } else if (fourcc == "ALPH") {
            pic.alpha = 1;
            if (!file.seek(file.pos() + padded))
                return;
        } else {
            if (!file.seek(file.pos() + padded))
                return;
        }
    }
}

// A PDF string after a key: a literal's escapes undone, a hex string read;
// UTF-16 when it starts with its byte-order mark, PDFDocEncoding (about
// Latin-1) otherwise.
QString pdfString(const QByteArray &data, qsizetype at)
{
    while (at < data.size() && std::isspace(uchar(data[at])))
        ++at;
    QByteArray bytes;
    if (at < data.size() && data[at] == '(') {
        int depth = 1;
        for (++at; at < data.size() && depth > 0 && bytes.size() < 4096; ++at) {
            const char c = data[at];
            if (c == '\\' && at + 1 < data.size()) {
                const char e = data[++at];
                if (e >= '0' && e <= '7') {
                    int value = 0;
                    for (int digits = 0; digits < 3 && at < data.size() && data[at] >= '0' && data[at] <= '7'; ++digits, ++at)
                        value = value * 8 + (data[at] - '0');
                    --at;
                    bytes += char(value);
                } else {
                    const char *from = "nrtbf", *to = "\n\r\t\b\f";
                    const char *hit = std::strchr(from, e);
                    if (hit && e != '\0')
                        bytes += to[hit - from];
                    else if (e != '\n' && e != '\r')
                        bytes += e;
                }
            } else if (c == '(') {
                ++depth;
                bytes += c;
            } else if (c == ')') {
                if (--depth > 0)
                    bytes += c;
            } else {
                bytes += c;
            }
        }
    } else if (at + 1 < data.size() && data[at] == '<' && data[at + 1] != '<') {
        const qsizetype end = data.indexOf('>', at + 1);
        if (end < 0 || end - at - 1 > 8192)
            return {};
        QByteArray hex = data.mid(at + 1, end - at - 1);
        hex.replace(' ', "").replace('\n', "").replace('\r', "");
        bytes = QByteArray::fromHex(hex);
    } else {
        return {};
    }
    if (bytes.startsWith("\xFE\xFF"))
        return utf16be(reinterpret_cast<const uchar *>(bytes.constData()) + 2, bytes.size() - 2).trimmed();
    if (bytes.startsWith("\xEF\xBB\xBF"))
        return QString::fromUtf8(bytes.constData() + 3, bytes.size() - 3).trimmed();
    return QString::fromLatin1(bytes).trimmed();
}

QList<Row> readPdf(QIODevice &file)
{
    file.seek(0);
    const QByteArray head = file.read(64 * 1024);
    if (!head.startsWith("%PDF-"))
        return {};
    QByteArray all = head;
    if (const qint64 size = file.size(); size > head.size()) {
        file.seek(std::max<qint64>(head.size(), size - 64 * 1024));
        all += file.read(64 * 1024);
    }
    QList<Row> rows;
    QString title;
    if (const qsizetype at = all.lastIndexOf("/Title"); at >= 0)
        title = pdfString(all, at + 6);
    if (!title.isEmpty())
        rows.append({QStringLiteral("Title"), title, true});
    QString author;
    if (const qsizetype at = all.lastIndexOf("/Author"); at >= 0)
        author = pdfString(all, at + 7);
    if (!author.isEmpty())
        rows.append({QStringLiteral("Authors"), author, true});
    static const QRegularExpression version(QStringLiteral("^%PDF-(\\d\\.\\d)"));
    if (const auto m = version.match(QString::fromLatin1(head.left(16))); m.hasMatch())
        rows.append({QStringLiteral("Version"), m.captured(1), true});
    // Its pages: the linearization dictionary's count, else the page tree's.
    const QString text = QString::fromLatin1(all);
    static const QRegularExpression linearized(QStringLiteral("/Linearized\\b[^>]*?/N\\s+(\\d+)"));
    static const QRegularExpression tree(QStringLiteral("<<((?:(?!>>|<<).)*?/Type\\s*/Pages\\b(?:(?!>>|<<).)*)>>"),
                                         QRegularExpression::DotMatchesEverythingOption);
    static const QRegularExpression countKey(QStringLiteral("/Count\\s+(\\d+)"));
    int pages = 0;
    if (const auto m = linearized.match(text); m.hasMatch()) {
        pages = m.captured(1).toInt();
    } else {
        for (auto it = tree.globalMatch(text); it.hasNext();)
            if (const auto count = countKey.match(it.next().captured(1)); count.hasMatch())
                pages = std::max(pages, count.captured(1).toInt());
    }
    if (pages > 0)
        rows.append({QStringLiteral("Pages"), QLocale(QLocale::English).toString(pages), true});
    rows.append({QStringLiteral("Security"), all.contains("/Encrypt") ? QStringLiteral("Encrypted") : QStringLiteral("None"), true});
    QString producer;
    if (const qsizetype at = all.lastIndexOf("/Producer"); at >= 0)
        producer = pdfString(all, at + 9);
    static const QRegularExpression xmp(QStringLiteral("<pdf:Producer>([^<]*)</pdf:Producer>"));
    if (producer.isEmpty())
        if (const auto m = xmp.match(text); m.hasMatch())
            producer = m.captured(1).trimmed();
    if (!producer.isEmpty())
        rows.append({QStringLiteral("Encoding software"), producer, true});
    return rows;
}

QList<Row> readWav(QIODevice &file)
{
    file.seek(0);
    const QByteArray riff = file.read(12);
    if (riff.size() < 12 || riff.left(4) != "RIFF" || riff.mid(8, 4) != "WAVE")
        return {};
    quint16 formatTag = 0, channels = 0, bitsPerSample = 0;
    quint32 sampleRate = 0, byteRate = 0;
    qint64 dataBytes = -1;
    for (int i = 0; i < 64; ++i) {
        const QByteArray hdr = file.read(8);
        if (hdr.size() < 8)
            break;
        const QByteArray id = hdr.left(4);
        const quint32 sz = le32(reinterpret_cast<const uchar *>(hdr.constData()) + 4);
        const qint64 padded = qint64(sz) + (sz & 1u);
        if (id == "fmt " && sz >= 16 && sz <= 4096) {
            const QByteArray body = file.read(sz);
            if (sz & 1u)
                file.read(1);
            if (body.size() >= 16) {
                const auto *b = reinterpret_cast<const uchar *>(body.constData());
                formatTag = le16(b);
                channels = le16(b + 2);
                sampleRate = le32(b + 4);
                byteRate = le32(b + 8);
                bitsPerSample = le16(b + 14);
            }
        } else if (id == "data") {
            dataBytes = sz;
            break;
        } else {
            if (!file.seek(file.pos() + padded))
                break;
        }
    }
    QList<Row> rows;
    if (dataBytes > 0 && byteRate > 0) {
        if (const QString dur = formatDuration(double(dataBytes) / double(byteRate)); !dur.isEmpty())
            rows.append({QStringLiteral("Duration"), dur, false});
    }
    if (sampleRate > 0)
        rows.append({QStringLiteral("Sample rate"), formatRateHz(sampleRate), true});
    if (channels > 0)
        rows.append({QStringLiteral("Audio channels"), QString::number(channels), true});
    if (bitsPerSample > 0)
        rows.append({QStringLiteral("Bits per sample"), QString::number(bitsPerSample), true});
    if (byteRate > 0)
        rows.append({QStringLiteral("Audio bit rate"), formatBitrateKbps(quint32((quint64(byteRate) * 8) / 1000)), true});
    if (formatTag == 1)
        rows.append({QStringLiteral("Codecs"), QStringLiteral("Linear PCM"), true});
    else if (formatTag == 3)
        rows.append({QStringLiteral("Codecs"), QStringLiteral("IEEE Float PCM"), true});
    return rows;
}

QList<Row> readFlac(QIODevice &file)
{
    file.seek(0);
    const QByteArray head = file.read(42);
    if (head.size() < 42 || head.left(4) != "fLaC")
        return {};
    const auto *p = reinterpret_cast<const uchar *>(head.constData());
    const uchar blockType = p[4] & 0x7Fu;
    const quint32 blockLen = (quint32(p[5]) << 16) | (quint32(p[6]) << 8) | p[7];
    if (blockType != 0 || blockLen < 34)
        return {};
    const uchar *s = p + 8;
    const quint32 sampleRate = (quint32(s[10]) << 12) | (quint32(s[11]) << 4) | (quint32(s[12]) >> 4);
    const quint32 channels = ((s[12] >> 1) & 0x07u) + 1u;
    const quint32 bps = (((quint32(s[12]) & 0x01u) << 4) | (quint32(s[13]) >> 4)) + 1u;
    const quint64 totalSamples = (quint64(s[13] & 0x0Fu) << 32) | quint64(be32(s + 14));
    QList<Row> rows;
    if (sampleRate > 0 && totalSamples > 0) {
        if (const QString dur = formatDuration(double(totalSamples) / double(sampleRate)); !dur.isEmpty())
            rows.append({QStringLiteral("Duration"), dur, false});
    }
    if (sampleRate > 0)
        rows.append({QStringLiteral("Sample rate"), formatRateHz(sampleRate), true});
    rows.append({QStringLiteral("Audio channels"), QString::number(channels), true});
    rows.append({QStringLiteral("Bits per sample"), QString::number(bps), true});
    rows.append({QStringLiteral("Codecs"), QStringLiteral("FLAC"), true});
    return rows;
}

QList<Row> readMp3(QIODevice &file)
{
    file.seek(0);
    qint64 audioStart = 0;
    const QByteArray tagHdr = file.read(10);
    if (tagHdr.size() == 10 && tagHdr.left(3) == "ID3") {
        const auto *t = reinterpret_cast<const uchar *>(tagHdr.constData());
        const qint64 tagSize = (qint64(t[6] & 0x7Fu) << 21) | (qint64(t[7] & 0x7Fu) << 14)
                             | (qint64(t[8] & 0x7Fu) << 7) | qint64(t[9] & 0x7Fu);
        const bool footer = (t[5] & 0x10u) != 0;
        audioStart = 10 + tagSize + (footer ? 10 : 0);
    }
    if (audioStart < 0 || !file.seek(audioStart))
        return {};
    const QByteArray buf = file.read(16 * 1024);
    const auto *p = reinterpret_cast<const uchar *>(buf.constData());
    const qsizetype n = buf.size();

    static const quint16 brV1L3[16] = {0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0};
    static const quint16 brV2L3[16] = {0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0};
    static const quint16 srV1[4] = {44100, 48000, 32000, 0};
    static const quint16 srV2[4] = {22050, 24000, 16000, 0};
    static const quint16 srV25[4] = {11025, 12000, 8000, 0};

    for (qsizetype i = 0; i + 4 <= n; ++i) {
        if (p[i] != 0xFF || (p[i + 1] & 0xE0u) != 0xE0u)
            continue;
        const int ver = (p[i + 1] >> 3) & 0x03;
        const int layer = (p[i + 1] >> 1) & 0x03;
        const int brIdx = (p[i + 2] >> 4) & 0x0F;
        const int srIdx = (p[i + 2] >> 2) & 0x03;
        const int chanMode = (p[i + 3] >> 6) & 0x03;
        if (ver == 1 || layer != 1 || brIdx == 0 || brIdx == 15 || srIdx == 3)
            continue;
        const quint32 bitrate = (ver == 3) ? brV1L3[brIdx] : brV2L3[brIdx];
        const quint32 sampleRate = (ver == 3) ? srV1[srIdx] : (ver == 2 ? srV2[srIdx] : srV25[srIdx]);
        if (bitrate == 0 || sampleRate == 0)
            continue;
        const int channels = (chanMode == 3) ? 1 : 2;
        const int samplesPerFrame = (ver == 3) ? 1152 : 576;
        double duration = 0.0;
        // Check for Xing/Info VBR header inside this first frame.
        const qsizetype xingOff = i + 4 + ((ver == 3) ? (channels == 1 ? 17 : 32) : (channels == 1 ? 9 : 17));
        if (xingOff + 12 <= n && (std::memcmp(p + xingOff, "Xing", 4) == 0 || std::memcmp(p + xingOff, "Info", 4) == 0)) {
            const quint32 flags = be32(p + xingOff + 4);
            if ((flags & 0x01u) != 0) {
                const quint32 frames = be32(p + xingOff + 8);
                if (frames > 0)
                    duration = (double(frames) * samplesPerFrame) / double(sampleRate);
            }
        }
        if (duration <= 0.0 && file.size() > audioStart + i)
            duration = double(file.size() - audioStart - i) * 8.0 / (double(bitrate) * 1000.0);

        QList<Row> rows;
        if (const QString dur = formatDuration(duration); !dur.isEmpty())
            rows.append({QStringLiteral("Duration"), dur, false});
        rows.append({QStringLiteral("Sample rate"), formatRateHz(sampleRate), true});
        rows.append({QStringLiteral("Audio channels"), QString::number(channels), true});
        rows.append({QStringLiteral("Audio bit rate"), formatBitrateKbps(bitrate), true});
        rows.append({QStringLiteral("Codecs"), QStringLiteral("MP3"), true});
        return rows;
    }
    return {};
}

QList<Row> readOgg(QIODevice &file)
{
    file.seek(0);
    const QByteArray head = file.read(4096);
    if (head.size() < 28 || head.left(4) != "OggS")
        return {};
    const auto *p = reinterpret_cast<const uchar *>(head.constData());
    const qsizetype segCount = p[26];
    const qsizetype payloadOff = 27 + segCount;
    if (payloadOff >= head.size())
        return {};
    QString codec;
    quint32 channels = 0, sampleRate = 0, bitrateKbps = 0;
    quint64 granuleRate = 0;
    if (payloadOff + 30 <= head.size() && std::memcmp(p + payloadOff, "\x01vorbis", 7) == 0) {
        codec = QStringLiteral("Vorbis");
        channels = p[payloadOff + 11];
        sampleRate = le32(p + payloadOff + 12);
        const qint32 nom = qint32(le32(p + payloadOff + 20));
        if (nom > 0)
            bitrateKbps = quint32(nom / 1000);
        granuleRate = sampleRate;
    } else if (payloadOff + 19 <= head.size() && std::memcmp(p + payloadOff, "OpusHead", 8) == 0) {
        codec = QStringLiteral("Opus");
        channels = p[payloadOff + 9];
        sampleRate = 48000;
        granuleRate = 48000;
    } else {
        return {};
    }
    double duration = 0.0;
    if (granuleRate > 0 && file.size() > 27) {
        const qint64 tailStart = std::max<qint64>(0, file.size() - 65536);
        file.seek(tailStart);
        const QByteArray tail = file.read(65536);
        const qsizetype last = tail.lastIndexOf("OggS");
        if (last >= 0 && last + 14 <= tail.size()) {
            const quint64 granule = le64(reinterpret_cast<const uchar *>(tail.constData()) + last + 6);
            if (granule != ~quint64(0) && granule > 0)
                duration = double(granule) / double(granuleRate);
        }
    }
    QList<Row> rows;
    if (const QString dur = formatDuration(duration); !dur.isEmpty())
        rows.append({QStringLiteral("Duration"), dur, false});
    if (sampleRate > 0)
        rows.append({QStringLiteral("Sample rate"), formatRateHz(sampleRate), true});
    if (channels > 0)
        rows.append({QStringLiteral("Audio channels"), QString::number(channels), true});
    if (bitrateKbps > 0)
        rows.append({QStringLiteral("Audio bit rate"), formatBitrateKbps(bitrateKbps), true});
    rows.append({QStringLiteral("Codecs"), codec, true});
    return rows;
}

QString mp4CodecName(const QByteArray &fourcc)
{
    if (fourcc == "avc1" || fourcc == "avc3") return QStringLiteral("H.264");
    if (fourcc == "hvc1" || fourcc == "hev1") return QStringLiteral("HEVC");
    if (fourcc == "av01") return QStringLiteral("AV1");
    if (fourcc == "vp09") return QStringLiteral("VP9");
    if (fourcc == "mp4v") return QStringLiteral("MPEG-4 Video");
    if (fourcc == "mp4a") return QStringLiteral("AAC");
    if (fourcc == "Opus") return QStringLiteral("Opus");
    if (fourcc == "fLaC") return QStringLiteral("FLAC");
    if (fourcc == "alac") return QStringLiteral("Apple Lossless");
    if (fourcc == "ac-3" || fourcc == "ec-3") return QStringLiteral("Dolby Digital");
    return {};
}

QList<Row> readMp4(QIODevice &file)
{
    file.seek(0);
    const qint64 total = file.size();
    QByteArray moov;
    for (int boxes = 0; boxes < 64 && file.pos() + 8 <= total; ++boxes) {
        const qint64 start = file.pos();
        const QByteArray hdr = file.read(8);
        if (hdr.size() < 8)
            break;
        const auto *h = reinterpret_cast<const uchar *>(hdr.constData());
        qint64 boxSize = be32(h);
        const QByteArray type = hdr.mid(4, 4);
        qint64 hdrLen = 8;
        if (boxSize == 1) {
            const QByteArray ext = file.read(8);
            if (ext.size() < 8)
                break;
            const quint64 big = be64(reinterpret_cast<const uchar *>(ext.constData()));
            if (big > quint64(total - start))
                break;
            boxSize = qint64(big);
            hdrLen = 16;
        } else if (boxSize == 0) {
            boxSize = total - start;
        }
        if (boxSize < hdrLen || boxSize > total - start)
            break;
        if (type == "moov") {
            if (boxSize - hdrLen <= 4 * 1024 * 1024)
                moov = file.read(boxSize - hdrLen);
            break;
        }
        if (!file.seek(start + boxSize))
            break;
    }
    if (moov.isEmpty())
        return {};

    double duration = 0.0;
    int videoW = 0, videoH = 0;
    quint32 audioChannels = 0, audioRate = 0;
    QStringList codecs;

    auto walkBoxes = [](const uchar *base, qsizetype len, auto &&fn) {
        qsizetype pos = 0;
        for (int guard = 0; guard < 128 && pos + 8 <= len; ++guard) {
            qsizetype sz = qsizetype(be32(base + pos));
            const QByteArray type(reinterpret_cast<const char *>(base + pos + 4), 4);
            qsizetype hdr = 8;
            if (sz == 1 && pos + 16 <= len) {
                const quint64 big = be64(base + pos + 8);
                if (big > quint64(len - pos))
                    break;
                sz = qsizetype(big);
                hdr = 16;
            } else if (sz == 0) {
                sz = len - pos;
            }
            if (sz < hdr || pos + sz > len)
                break;
            fn(type, base + pos + hdr, sz - hdr);
            pos += sz;
        }
    };

    const auto *mp = reinterpret_cast<const uchar *>(moov.constData());
    walkBoxes(mp, moov.size(), [&](const QByteArray &type, const uchar *data, qsizetype len) {
        if (type == "mvhd" && len >= 20) {
            const uchar ver = data[0];
            if (ver == 0 && len >= 20) {
                const quint32 ts = be32(data + 12);
                const quint32 dur = be32(data + 16);
                if (ts > 0 && dur > 0)
                    duration = double(dur) / double(ts);
            } else if (ver == 1 && len >= 32) {
                const quint32 ts = be32(data + 20);
                const quint64 dur = be64(data + 24);
                if (ts > 0 && dur > 0)
                    duration = double(dur) / double(ts);
            }
        } else if (type == "trak") {
            int tw = 0, th = 0;
            QByteArray handler;
            QByteArray sampleFourcc;
            quint32 ch = 0, sr = 0;
            walkBoxes(data, len, [&](const QByteArray &tt, const uchar *td, qsizetype tl) {
                if (tt == "tkhd" && tl >= 84) {
                    const uchar ver = td[0];
                    const qsizetype off = (ver == 1) ? 88 : 76;
                    if (off + 8 <= tl) {
                        tw = int(be32(td + off) >> 16);
                        th = int(be32(td + off + 4) >> 16);
                    }
                } else if (tt == "mdia") {
                    walkBoxes(td, tl, [&](const QByteArray &mt, const uchar *md, qsizetype ml) {
                        if (mt == "hdlr" && ml >= 12) {
                            handler = QByteArray(reinterpret_cast<const char *>(md + 8), 4);
                        } else if (mt == "minf") {
                            walkBoxes(md, ml, [&](const QByteArray &it, const uchar *id, qsizetype il) {
                                if (it == "stbl") {
                                    walkBoxes(id, il, [&](const QByteArray &st, const uchar *sd, qsizetype sl) {
                                        if (st == "stsd" && sl >= 16) {
                                            const quint32 entrySize = be32(sd + 8);
                                            if (entrySize >= 8 && qsizetype(8 + entrySize) <= sl) {
                                                sampleFourcc = QByteArray(reinterpret_cast<const char *>(sd + 12), 4);
                                                if (handler == "soun" && entrySize >= 36) {
                                                    ch = be16(sd + 8 + 24);
                                                    sr = be32(sd + 8 + 32) >> 16;
                                                }
                                            }
                                        }
                                    });
                                }
                            });
                        }
                    });
                }
            });
            if (handler == "vide" && tw > 0 && th > 0 && videoW == 0) {
                videoW = tw;
                videoH = th;
            }
            if (handler == "soun") {
                if (ch > 0 && audioChannels == 0) audioChannels = ch;
                if (sr > 0 && audioRate == 0) audioRate = sr;
            }
            const QString cname = mp4CodecName(sampleFourcc);
            if (!cname.isEmpty() && !codecs.contains(cname))
                codecs.append(cname);
        }
    });

    QList<Row> rows;
    if (videoW > 0 && videoH > 0)
        rows.append({QStringLiteral("Dimensions"), QStringLiteral("%1×%2").arg(videoW).arg(videoH), false});
    if (const QString dur = formatDuration(duration); !dur.isEmpty())
        rows.append({QStringLiteral("Duration"), dur, false});
    if (!codecs.isEmpty())
        rows.append({QStringLiteral("Codecs"), codecs.join(QStringLiteral(", ")), true});
    if (audioRate > 0)
        rows.append({QStringLiteral("Sample rate"), formatRateHz(audioRate), true});
    if (audioChannels > 0)
        rows.append({QStringLiteral("Audio channels"), QString::number(audioChannels), true});
    return rows;
}

} // namespace

namespace Metadata {

QList<Row> read(QIODevice &file, const QString &name, QSize shown)
{
    const QString ext = QFileInfo(name).suffix().toLower();
    if (ext == u"pdf")
        return readPdf(file);
    if (ext == u"wav" || ext == u"wave")
        return readWav(file);
    if (ext == u"flac")
        return readFlac(file);
    if (ext == u"mp3")
        return readMp3(file);
    if (ext == u"ogg" || ext == u"oga" || ext == u"opus")
        return readOgg(file);
    if (ext == u"mp4" || ext == u"m4a" || ext == u"m4v" || ext == u"mov")
        return readMp4(file);
    if (!shown.isValid() || ext == u"svg" || ext == u"svgz") {
        if (!shown.isValid())
            return {};
        QList<Row> rows;
        rows.append({QStringLiteral("Dimensions"), QStringLiteral("%1×%2").arg(shown.width()).arg(shown.height()), false});
        return rows;
    }

    Picture pic;
    if (ext == u"jpg" || ext == u"jpeg" || ext == u"jpe" || ext == u"jfif") {
        readJpeg(file, pic);
    } else if (ext == u"png") {
        readPng(file, pic);
    } else if (ext == u"webp") {
        readWebp(file, pic);
    } else if (ext == u"tif" || ext == u"tiff") {
        file.seek(0);
        const QByteArray head = file.read(512 * 1024);
        readTiff(reinterpret_cast<const uchar *>(head.constData()), head.size(), pic);
    }
    QList<Row> rows;
    if (!pic.taken.isEmpty()) {
        const QDateTime taken = QDateTime::fromString(pic.taken, QStringLiteral("yyyy:MM:dd HH:mm:ss"));
        if (taken.isValid())
            rows.append({QStringLiteral("Content created"), Format::date(taken.toSecsSinceEpoch(), 1), true});
    }
    rows.append({QStringLiteral("Dimensions"), QStringLiteral("%1×%2").arg(shown.width()).arg(shown.height())});
    // Its resolution: EXIF's, else JFIF's or PNG's, else the 72 dpi
    // Finder takes for a picture that gives none.
    double x = 72, y = 72;
    if (std::isfinite(pic.exifX) && std::isfinite(pic.exifY) && pic.exifX > 0 && pic.exifY > 0 && pic.exifX <= 1e6 && pic.exifY <= 1e6) {
        const double scale = pic.exifUnit == 3 ? 2.54 : 1;
        x = pic.exifX * scale;
        y = pic.exifY * scale;
    } else if (std::isfinite(pic.dpiX) && std::isfinite(pic.dpiY) && pic.dpiX > 0 && pic.dpiY > 0 && pic.dpiX <= 1e6 && pic.dpiY <= 1e6) {
        x = pic.dpiX;
        y = pic.dpiY;
    }
    rows.append({QStringLiteral("Resolution"), QStringLiteral("%1×%2").arg(qRound(x)).arg(qRound(y))});
    if (!pic.space.isEmpty())
        rows.append({QStringLiteral("Color space"), pic.space, true});
    // A camera's picture without a profile of its own is sRGB when its EXIF
    // says so, as ImageIO takes it.
    if (pic.profile.isEmpty() && pic.exifSpace == 1)
        pic.profile = QStringLiteral("sRGB IEC61966-2.1");
    if (!pic.profile.isEmpty())
        rows.append({QStringLiteral("Color profile"), pic.profile, true});
    if (pic.alpha >= 0)
        rows.append({QStringLiteral("Alpha channel"), pic.alpha ? QStringLiteral("Yes") : QStringLiteral("No"), true});
    if (!pic.make.isEmpty())
        rows.append({QStringLiteral("Device make"), pic.make, true});
    if (!pic.model.isEmpty())
        rows.append({QStringLiteral("Device model"), pic.model, true});
    if (!pic.lens.isEmpty())
        rows.append({QStringLiteral("Lens model"), pic.lens, true});
    if (std::isfinite(pic.fNumber) && pic.fNumber > 0)
        rows.append({QStringLiteral("F number"), QStringLiteral("f/") + number(pic.fNumber, 2), true});
    if (std::isfinite(pic.aperture) && pic.aperture >= 0)
        rows.append({QStringLiteral("Aperture value"), number(pic.aperture, 4), true});
    if (std::isfinite(pic.exposure) && pic.exposure >= 1e-6)
        rows.append({QStringLiteral("Exposure time"),
                     pic.exposure < 1 ? QStringLiteral("1/") + QLocale(QLocale::English).toString(qRound64(1.0 / pic.exposure)) : number(pic.exposure, 1), true});
    if (pic.iso > 0)
        rows.append({QStringLiteral("ISO speed"), QLocale(QLocale::English).toString(pic.iso), true});
    if (std::isfinite(pic.focal) && pic.focal > 0)
        rows.append({QStringLiteral("Focal length"), number(pic.focal, 2) + QStringLiteral(" mm"), true});
    return rows;
}

}
