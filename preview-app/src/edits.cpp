#include "edits.h"
#include "../../kit/docmeta.h"
#include "../../kit/pictureturn.h"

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
#include <cstring>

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

struct FileCursor {
    QFile &file;
    QByteArray buf;
    qsizetype idx = 0;
    qsizetype len = 0;
    qint64 filePos = 0;

    explicit FileCursor(QFile &f) : file(f), buf(65536, Qt::Uninitialized) {}

    qint64 pos() const { return filePos + idx; }

    bool refill() {
        filePos = file.pos();
        len = file.read(buf.data(), buf.size());
        idx = 0;
        return len > 0;
    }

    int nextByte() {
        if (idx >= len && !refill())
            return -1;
        return static_cast<quint8>(buf[idx++]);
    }

    bool skip(qint64 n) {
        if (n < 0)
            return false;
        const qint64 rem = len - idx;
        if (n <= rem) {
            idx += static_cast<qsizetype>(n);
            return true;
        }
        const qint64 target = pos() + n;
        if (target > file.size() || !file.seek(target))
            return false;
        filePos = target;
        idx = 0;
        len = 0;
        return true;
    }

    bool seekToFF() {
        for (;;) {
            if (idx >= len && !refill())
                return false;
            const void *hit = std::memchr(buf.constData() + idx, 0xFF, static_cast<size_t>(len - idx));
            if (hit) {
                idx = static_cast<qsizetype>(static_cast<const char *>(hit) - buf.constData()) + 1;
                return true;
            }
            idx = len;
        }
    }
};

// Walk JPEG segments to the main image's SOS scan(s), skipping APP/EXIF
// payloads (so an embedded EXIF thumbnail's 0xFF 0xD9 never counts), and
// verify the main image stream reaches a real EOI marker (0xFF 0xD9) even
// when trailing data (motion photo, MPF, Samsung trailer) follows it.
bool jpegHasMainEoi(QFile &f)
{
    if (!f.seek(0))
        return false;
    FileCursor cur(f);
    if (cur.nextByte() != 0xFF || cur.nextByte() != 0xD8)
        return false;

    bool sawSos = false;
    int pendingMarker = -1;
    while (true) {
        int marker = pendingMarker;
        pendingMarker = -1;
        if (marker < 0) {
            if (cur.nextByte() != 0xFF)
                return false;
            do {
                marker = cur.nextByte();
            } while (marker == 0xFF);
            if (marker < 0)
                return false;
        }
        if (marker == 0xD9)
            return sawSos;
        if (marker == 0x00)
            return false;
        if (marker == 0x01 || marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7))
            continue;

        const int hi = cur.nextByte();
        const int lo = cur.nextByte();
        if (hi < 0 || lo < 0)
            return false;
        const int segLen = (hi << 8) | lo;
        if (segLen < 2 || !cur.skip(segLen - 2))
            return false;

        if (marker == 0xDA) {
            sawSos = true;
            while (true) {
                if (!cur.seekToFF())
                    return false;
                int next;
                do {
                    next = cur.nextByte();
                } while (next == 0xFF);
                if (next < 0)
                    return false;
                if (next == 0x00 || (next >= 0xD0 && next <= 0xD7))
                    continue;
                if (next == 0xD9)
                    return true;
                pendingMarker = next;
                break;
            }
        }
    }
}
}

bool Edits::savePicture(const QString &path, int quarterTurns, QString *why)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    const bool changed = has(path);
    if (!changed && turns == 0)
        return true;
    if (PictureTurn::targetIsLocked(path)) {
        if (why)
            *why = PictureTurn::lockedSaveMessage();
        return false;
    }
    if (!changed && losslessTurnJpeg(path, turns))
        return true;
    return writePicture(path, turns, why);
}

QByteArray Edits::extractJpegMetadata(const QString &srcPath, bool includeIcc)
{
    return PictureTurn::extractJpegMetadata(srcPath, includeIcc);
}

QByteArray Edits::injectJpegMetadata(const QByteArray &dst, const QByteArray &preserved)
{
    return PictureTurn::injectJpegMetadata(dst, preserved);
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

bool Edits::losslessTurnJpeg(const QString &path, int quarterTurns)
{
    if (has(path))
        return false;
    return PictureTurn::losslessTurnJpeg(path, quarterTurns);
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
    const QString targetPath = PictureTurn::resolveTargetPath(path);
    if (DocMeta::isLocked(targetPath)) {
        if (why)
            *why = PictureTurn::lockedSaveMessage();
        return false;
    }
    const DocMeta::XattrList savedXattrs = QFileInfo(targetPath).isFile()
        ? DocMeta::snapshotXattrs(targetPath)
        : DocMeta::XattrList{};
    QSaveFile out(targetPath);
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
    bool xattrsAppliedToFd = false;
    if (!savedXattrs.isEmpty() && out.handle() >= 0) {
        DocMeta::applyXattrsFd(out.handle(), savedXattrs);
        xattrsAppliedToFd = true;
    }
    if (!out.commit()) {
        if (why)
            *why = out.errorString();
        return false;
    }
    if (!savedXattrs.isEmpty() && !xattrsAppliedToFd)
        DocMeta::applyXattrs(targetPath, savedXattrs);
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
    // walk the JPEG segments to the main image's scan(s) and require a real
    // EOI marker (0xFF 0xD9), allowing trailing motion-photo/MPF data while
    // ignoring any EOI inside an APP1 EXIF thumbnail.
    if (fmt == "jpeg") {
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly) || !jpegHasMainEoi(f))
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
