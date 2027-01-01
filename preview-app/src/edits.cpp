#include "edits.h"
#include "../../kit/docmeta.h"
#include "../../kit/pictureturn.h"

#include <QBuffer>
#include <QColorSpace>
#include <QCoreApplication>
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
    const QString targetPath = PictureTurn::resolveTargetPath(path);
    if (PictureTurn::hasMultipleFrames(targetPath)) {
        if (why)
            *why = PictureTurn::multiFrameMessage();
        return false;
    }
    const bool isJpeg = (formatForSave(path) == "jpeg");
    if (isJpeg && QFileInfo(targetPath).isFile() && PictureTurn::jpegHasGainMap(targetPath)) {
        if (changed) {
            if (why)
                *why = PictureTurn::hdrGainMapEditMessage();
            return false;
        }
        return PictureTurn::turnJpegOrientationTagOnly(targetPath, turns, why);
    }
    if (isJpeg && PictureTurn::inspectMotionVideoTrailer(targetPath).isUnsafe()) {
        if (why)
            *why = PictureTurn::unsafeMotionPhotoMessage();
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
            *why = QCoreApplication::translate("Ambrosia", "Not a regular file.");
        return {};
    }
    const qint64 bytes = QFileInfo(path).size();
    constexpr qint64 kMaxImageBytes = 256ll << 20;
    if (bytes <= 0) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "The file is empty.");
        return {};
    }
    if (bytes > kMaxImageBytes) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "The image file is too large to open.");
        return {};
    }
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QByteArray detectedFormat = reader.format();
    if (!detectedFormat.isEmpty())
        rememberFormat(path, detectedFormat);
    const QSize dims = reader.size();
    if (dims.isValid() && (dims.width() > 32768 || dims.height() > 32768
                           || qint64(dims.width()) * dims.height() > 200000000LL)) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Image dimensions exceed safe memory limits.");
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
        const QByteArray live = PictureTurn::detectFormatFromContent(path);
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
            *why = QCoreApplication::translate("Ambrosia", "The original file was moved or deleted, and Preview has no edited pixel copy in memory to recreate it.");
        return false;
    }
    const QByteArray format = formatForSave(path);
    if (format.isEmpty() || !QImageWriter::supportedImageFormats().contains(format)) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Preview can’t write this kind of file. Choose File ▸ Export… to save it as another kind.");
        return false;
    }
    QString readErr;
    QImage picture = read(path, &readErr);
    if (picture.isNull()) {
        if (why)
            *why = readErr.isEmpty() ? QCoreApplication::translate("Ambrosia", "The image could not be read.") : readErr;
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
    if (QFileInfo(targetPath).isFile() && PictureTurn::hasMultipleFrames(targetPath)) {
        if (why)
            *why = PictureTurn::multiFrameMessage();
        return false;
    }
    if (format == "jpeg" && QFileInfo(targetPath).isFile() && PictureTurn::jpegHasGainMap(targetPath)) {
        if (why)
            *why = PictureTurn::hdrGainMapEditMessage();
        return false;
    }
    const PictureTurn::MotionTrailerResult motionTrailer = (format == "jpeg" && QFileInfo(targetPath).isFile())
        ? PictureTurn::inspectMotionVideoTrailer(targetPath)
        : PictureTurn::MotionTrailerResult{};
    if (motionTrailer.isUnsafe()) {
        if (why)
            *why = PictureTurn::unsafeMotionPhotoMessage();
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
    if (motionTrailer.valid() && !PictureTurn::appendRangeFromFile(targetPath, motionTrailer.range, out)) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Failed to preserve motion photo video trailer.");
        out.cancelWriting();
        return false;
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
    PictureTurn::fsyncParentDir(targetPath);
    return true;
}

bool Edits::revertFromDisk(const QString &path, bool forceDrop)
{
    if (forceDrop) {
        drop(path);
        return true;
    }
    const QFileInfo fi(path);
    constexpr qint64 kMaxImageBytes = 256ll << 20;
    if (path.isEmpty() || !fi.exists() || !fi.isFile() || !fi.isReadable()
        || fi.size() <= 0 || fi.size() > kMaxImageBytes)
        return false;
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QByteArray fmt = reader.format().toLower();
    if (fmt.isEmpty())
        return false;
    const QSize dims = reader.size();
    if (dims.isValid() && (dims.isEmpty() || dims.width() > 32768 || dims.height() > 32768
                           || qint64(dims.width()) * dims.height() > 200000000LL))
        return false;
    // Reject truncated JPEGs that libjpeg would partially decode with a warning:
    // walk the JPEG segments to the main image's scan(s) and require a real
    // EOI marker (0xFF 0xD9), allowing trailing motion-photo/MPF data while
    // ignoring any EOI inside an APP1 EXIF thumbnail.
    if (fmt == "jpeg") {
        if (!dims.isValid() || dims.isEmpty())
            return false;
        QFile f(path);
        if (!f.open(QIODevice::ReadOnly) || !PictureTurn::jpegHasMainEoi(f))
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
    if (revision == 0) {
        const QFileInfo fi(path);
        constexpr qint64 kMaxImageBytes = 256ll << 20;
        if (fi.isFile() && fi.size() > kMaxImageBytes)
            return QUrl(QStringLiteral("image://edit/0/oversized"));
        return QUrl::fromLocalFile(path);
    }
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
