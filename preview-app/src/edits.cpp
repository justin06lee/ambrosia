#include "edits.h"

#include <QBuffer>
#include <QColorSpace>
#include <QFile>
#include <QFileInfo>
#include <QHash>
#include <QImageReader>
#include <QImageWriter>
#include <QList>
#include <QMutex>
#include <QMutexLocker>
#include <QSaveFile>
#include <QTransform>
#include <QUrl>

namespace
{
struct Store {
    QMutex lock;
    QHash<QString, QImage> pictures;
    // Original image format remembered when opened/read so Save Again can
    // recreate a deleted file in its original format.
    QHash<QString, QByteArray> formats;
    // What each was before/after its last changes, newest last; a null one is
    // the file itself.
    QHash<QString, QList<QImage>> before;
    QHash<QString, QList<QImage>> after;
    // Unmodified base for the active Adjust Color session (so repeated drags don't compound).
    QHash<QString, QImage> bases;
    QHash<QString, int> revisions;
};
Store &store()
{
    static Store kept;
    return kept;
}

void resetExifOrientation(QByteArray &payload)
{
    if (payload.size() < 14 || !payload.startsWith(QByteArray("Exif\0\0", 6)))
        return;
    const int tiff = 6;
    const auto u8 = [&](int o) -> quint8 { return static_cast<quint8>(payload.at(o)); };
    const bool le = (payload.at(tiff) == 'I' && payload.at(tiff + 1) == 'I');
    const bool be = (payload.at(tiff) == 'M' && payload.at(tiff + 1) == 'M');
    if (!le && !be)
        return;
    const auto u16 = [&](int o) -> quint16 {
        return le ? static_cast<quint16>(u8(o) | (u8(o + 1) << 8))
                  : static_cast<quint16>((u8(o) << 8) | u8(o + 1));
    };
    const auto u32 = [&](int o) -> quint32 {
        return le ? (quint32(u8(o)) | (quint32(u8(o + 1)) << 8) | (quint32(u8(o + 2)) << 16) | (quint32(u8(o + 3)) << 24))
                  : ((quint32(u8(o)) << 24) | (quint32(u8(o + 1)) << 16) | (quint32(u8(o + 2)) << 8) | quint32(u8(o + 3)));
    };
    if (u16(tiff + 2) != 0x002A)
        return;
    const quint32 ifdOff = u32(tiff + 4);
    if (ifdOff > static_cast<quint32>(payload.size() - tiff - 2))
        return;
    const int ifd = tiff + static_cast<int>(ifdOff);
    const int count = u16(ifd);
    for (int i = 0; i < count; ++i) {
        const int entry = ifd + 2 + i * 12;
        if (entry + 12 > payload.size())
            break;
        if (u16(entry) == 0x0112 && u16(entry + 2) == 3 && u32(entry + 4) == 1) {
            payload[entry + 8] = le ? char(1) : char(0);
            payload[entry + 9] = le ? char(0) : char(1);
            break;
        }
    }
}
}

QByteArray Edits::extractJpegMetadata(const QString &srcPath, bool includeIcc)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    if (!QFileInfo(srcPath).isFile())
        return {};
    QFile sf(srcPath);
    if (!sf.open(QIODevice::ReadOnly) || sf.size() <= 0 || sf.size() > maxJpegBytes)
        return {};
    const QByteArray src = sf.read(maxJpegBytes + 1);
    if (src.size() > maxJpegBytes || src.size() < 4
        || static_cast<quint8>(src[0]) != 0xFF || static_cast<quint8>(src[1]) != 0xD8)
        return {};
    QByteArray preserved;
    int pos = 2;
    while (pos + 4 <= src.size()) {
        if (static_cast<quint8>(src[pos]) != 0xFF)
            break;
        while (pos < src.size() && static_cast<quint8>(src[pos]) == 0xFF)
            ++pos;
        if (pos >= src.size())
            break;
        const quint8 marker = static_cast<quint8>(src[pos++]);
        if (marker == 0xDA || marker == 0xD9)
            break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        if (pos + 2 > src.size())
            break;
        const int segLen = (static_cast<quint8>(src[pos]) << 8) | static_cast<quint8>(src[pos + 1]);
        if (segLen < 2 || pos + segLen > src.size())
            break;
        if (marker == 0xE1 || marker == 0xED || marker == 0xFE || (includeIcc && marker == 0xE2)) {
            QByteArray payload = src.mid(pos + 2, segLen - 2);
            if (marker == 0xE1)
                resetExifOrientation(payload);
            preserved.append(char(0xFF));
            preserved.append(static_cast<char>(marker));
            preserved.append(static_cast<char>((segLen >> 8) & 0xFF));
            preserved.append(static_cast<char>(segLen & 0xFF));
            preserved.append(payload);
        }
        pos += segLen;
    }
    return preserved;
}

QByteArray Edits::injectJpegMetadata(const QByteArray &dst, const QByteArray &preserved)
{
    if (preserved.isEmpty() || dst.size() < 4
        || static_cast<quint8>(dst[0]) != 0xFF || static_cast<quint8>(dst[1]) != 0xD8)
        return dst;
    QByteArray out;
    out.reserve(dst.size() + preserved.size());
    out.append(dst.left(2));
    int dpos = 2;
    if (dpos + 4 <= dst.size() && static_cast<quint8>(dst[dpos]) == 0xFF && static_cast<quint8>(dst[dpos + 1]) == 0xE0) {
        const int len = (static_cast<quint8>(dst[dpos + 2]) << 8) | static_cast<quint8>(dst[dpos + 3]);
        if (len >= 2 && dpos + 2 + len <= dst.size()) {
            out.append(dst.mid(dpos, 2 + len));
            dpos += 2 + len;
        }
    }
    out.append(preserved);
    out.append(dst.mid(dpos));
    return out;
}

QImage Edits::read(const QString &path, QString *why)
{
    {
        QMutexLocker locker(&store().lock);
        const auto found = store().pictures.constFind(path);
        if (found != store().pictures.constEnd())
            return *found;
    }
    if (!QFileInfo(path).isFile()) {
        if (why)
            *why = QStringLiteral("Not a regular file.");
        return {};
    }
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QByteArray detectedFormat = reader.format();
    if (!detectedFormat.isEmpty())
        rememberFormat(path, detectedFormat);
    const QSize dims = reader.size();
    if (dims.isValid() && (dims.width() > 32768 || dims.height() > 32768
                           || qint64(dims.width()) * dims.height() > 200000000LL)) {
        if (why)
            *why = QStringLiteral("Image dimensions exceed safe memory limits.");
        return {};
    }
    const QImage picture = reader.read();
    if (picture.isNull() && why)
        *why = reader.errorString();
    return picture;
}

void Edits::rememberFormat(const QString &path, const QByteArray &format)
{
    if (path.isEmpty() || format.isEmpty())
        return;
    QMutexLocker locker(&store().lock);
    store().formats.insert(path, format.toLower());
}

QByteArray Edits::rememberedFormat(const QString &path)
{
    QMutexLocker locker(&store().lock);
    return store().formats.value(path);
}

QByteArray Edits::formatForSave(const QString &path)
{
    if (QFileInfo(path).isFile()) {
        const QByteArray live = QImageReader(path).format().toLower();
        if (!live.isEmpty()) {
            rememberFormat(path, live);
            return live;
        }
    }
    const QByteArray remembered = rememberedFormat(path);
    if (!remembered.isEmpty())
        return remembered;
    QByteArray ext = QFileInfo(path).suffix().toLower().toLatin1();
    if (ext == "jpg" || ext == "jpe")
        ext = "jpeg";
    else if (ext == "tif")
        ext = "tiff";
    if (!ext.isEmpty() && QImageWriter::supportedImageFormats().contains(ext))
        return ext;
    return {};
}

bool Edits::writePicture(const QString &path, int quarterTurns, QString *why)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    const bool changed = has(path);
    if (!changed && turns == 0)
        return true;
    const QFileInfo info(path);
    if (!changed && !info.isFile()) {
        if (why)
            *why = QStringLiteral("The original file was moved or deleted, and Preview has no edited pixel copy in memory to recreate it.");
        return false;
    }
    const QByteArray format = formatForSave(path);
    if (format.isEmpty() || !QImageWriter::supportedImageFormats().contains(format)) {
        if (why)
            *why = QStringLiteral("Preview can’t write this kind of file. Choose File ▸ Export… to save it as another kind.");
        return false;
    }
    QString readErr;
    QImage picture = read(path, &readErr);
    if (picture.isNull()) {
        if (why)
            *why = readErr.isEmpty() ? QStringLiteral("The image could not be read.") : readErr;
        return false;
    }
    if (turns != 0) {
        const QColorSpace cs = picture.colorSpace();
        picture = picture.transformed(QTransform().rotate(90 * turns));
        if (cs.isValid() && !picture.colorSpace().isValid())
            picture.setColorSpace(cs);
    }
    // Decide ICC preservation from the actual picture being written: when
    // picture.colorSpace() is valid Qt writes its own ICC profile, so copying
    // APP2 from the source file would create duplicate profiles.
    const QByteArray preservedJpegMeta = (format == "jpeg" && info.isFile())
        ? extractJpegMetadata(path, !picture.colorSpace().isValid())
        : QByteArray();
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly)) {
        if (why)
            *why = out.errorString();
        return false;
    }
    if (format == "jpeg" && !preservedJpegMeta.isEmpty()) {
        QByteArray encoded;
        QBuffer buf(&encoded);
        buf.open(QIODevice::WriteOnly);
        QImageWriter writer(&buf, format);
        writer.setQuality(92);
        if (!writer.write(picture)) {
            if (why)
                *why = writer.errorString();
            out.cancelWriting();
            return false;
        }
        const QByteArray finalBytes = injectJpegMetadata(encoded, preservedJpegMeta);
        if (out.write(finalBytes) != finalBytes.size()) {
            if (why)
                *why = out.errorString();
            out.cancelWriting();
            return false;
        }
    } else {
        QImageWriter writer(&out, format);
        if (format == "jpeg")
            writer.setQuality(92);
        if (!writer.write(picture)) {
            if (why)
                *why = writer.errorString();
            out.cancelWriting();
            return false;
        }
    }
    if (!out.commit()) {
        if (why)
            *why = out.errorString();
        return false;
    }
    return true;
}

bool Edits::revertFromDisk(const QString &path, bool forceDrop)
{
    if (forceDrop) {
        drop(path);
        return true;
    }
    const QFileInfo fi(path);
    if (path.isEmpty() || !fi.exists() || !fi.isFile() || !fi.isReadable() || fi.size() <= 0)
        return false;
    QImageReader reader(path);
    reader.setAutoTransform(true);
    const QByteArray fmt = reader.format().toLower();
    if (fmt.isEmpty())
        return false;
    const QSize dims = reader.size();
    if (dims.isValid() && (dims.width() > 32768 || dims.height() > 32768
                           || qint64(dims.width()) * dims.height() > 200000000LL))
        return false;
    // Reject truncated JPEGs that libjpeg would partially decode with a warning:
    // a complete JPEG stream must end with the EOI marker (0xFF 0xD9).
    if (fmt == "jpeg") {
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly))
            return false;
        const qint64 sz = f.size();
        const qint64 tailLen = qMin<qint64>(sz, 64);
        if (tailLen < 4 || !f.seek(sz - tailLen))
            return false;
        const QByteArray tail = f.read(tailLen);
        if (!tail.contains(QByteArrayLiteral("\xFF\xD9")))
            return false;
    }
    const QImage decoded = reader.read();
    if (decoded.isNull())
        return false;
    rememberFormat(path, fmt);
    drop(path);
    return true;
}

bool Edits::has(const QString &path)
{
    QMutexLocker locker(&store().lock);
    return store().pictures.contains(path);
}

void Edits::set(const QString &path, const QImage &picture)
{
    if (picture.isNull())
        return;
    QMutexLocker locker(&store().lock);
    QList<QImage> &before = store().before[path];
    before.append(store().pictures.value(path));
    if (before.size() > 20)
        before.removeFirst();
    store().after.remove(path);
    store().pictures.insert(path, picture);
    store().bases.remove(path);
    store().revisions[path] += 1;
}

void Edits::previewReplace(const QString &path, const QImage &picture)
{
    if (picture.isNull())
        return;
    QMutexLocker locker(&store().lock);
    store().pictures.insert(path, picture);
    store().revisions[path] += 1;
}

QImage Edits::readBase(const QString &path, bool resetBase)
{
    {
        QMutexLocker locker(&store().lock);
        if (!resetBase) {
            const auto found = store().bases.constFind(path);
            if (found != store().bases.constEnd())
                return *found;
        }
    }
    const QImage cur = read(path);
    if (!cur.isNull()) {
        QMutexLocker locker(&store().lock);
        store().bases.insert(path, cur);
    }
    return cur;
}

void Edits::keepBase(const QString &path, const QImage &base)
{
    QMutexLocker locker(&store().lock);
    store().bases.insert(path, base);
}

void Edits::drop(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().before.remove(path);
    store().after.remove(path);
    store().bases.remove(path);
    if (store().pictures.remove(path) > 0)
        store().revisions[path] += 1;
}

bool Edits::undo(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().bases.remove(path);
    const auto before = store().before.find(path);
    if (before == store().before.end() || before->isEmpty())
        return false;
    QList<QImage> &after = store().after[path];
    after.append(store().pictures.value(path));
    if (after.size() > 20)
        after.removeFirst();
    const QImage was = before->takeLast();
    if (was.isNull())
        store().pictures.remove(path);
    else
        store().pictures.insert(path, was);
    store().revisions[path] += 1;
    return true;
}

bool Edits::redo(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().bases.remove(path);
    const auto after = store().after.find(path);
    if (after == store().after.end() || after->isEmpty())
        return false;
    QList<QImage> &before = store().before[path];
    before.append(store().pictures.value(path));
    if (before.size() > 20)
        before.removeFirst();
    const QImage next = after->takeLast();
    if (next.isNull())
        store().pictures.remove(path);
    else
        store().pictures.insert(path, next);
    store().revisions[path] += 1;
    return true;
}

void Edits::touch(const QString &path)
{
    QMutexLocker locker(&store().lock);
    store().revisions[path] += 1;
}

int Edits::revision(const QString &path)
{
    QMutexLocker locker(&store().lock);
    return store().revisions.value(path, 0);
}

QUrl Edits::shownAs(const QString &path)
{
    const int revision = Edits::revision(path);
    if (revision == 0)
        return QUrl::fromLocalFile(path);
    return QUrl(QStringLiteral("image://edit/%1/%2").arg(revision).arg(QString::fromLatin1(path.toUtf8().toBase64(QByteArray::Base64UrlEncoding | QByteArray::OmitTrailingEquals))));
}

EditProvider::EditProvider()
    : QQuickImageProvider(QQuickImageProvider::Image)
{
}

QImage EditProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    const QString encoded = id.section(QLatin1Char('/'), 1);
    if (encoded.isEmpty())
        return {};
    const QString path = QString::fromUtf8(QByteArray::fromBase64(encoded.toLatin1(), QByteArray::Base64UrlEncoding));
    if (path.isEmpty())
        return {};
    QImage picture = Edits::read(path);
    if (size)
        *size = picture.size();
    if (picture.isNull())
        return picture;
    // As an Image's sourceSize asks of a file: one side given, the other
    // follows; never larger than the picture.
    QSize wanted = picture.size();
    if (requestedSize.width() > 0 && requestedSize.height() > 0)
        wanted.scale(requestedSize, Qt::KeepAspectRatio);
    else if (requestedSize.width() > 0)
        wanted.scale(requestedSize.width(), 1 << 24, Qt::KeepAspectRatio);
    else if (requestedSize.height() > 0)
        wanted.scale(1 << 24, requestedSize.height(), Qt::KeepAspectRatio);
    if (wanted.isValid() && (wanted.width() < picture.width() || wanted.height() < picture.height()))
        picture = picture.scaled(wanted, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    return picture;
}
