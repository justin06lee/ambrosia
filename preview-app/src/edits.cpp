#include "edits.h"
#include "../../kit/docmeta.h"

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
#include <QProcess>
#include <QSaveFile>
#include <QSet>
#include <QTransform>
#include <QUrl>
#include <QUuid>
#include <cerrno>
#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>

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

void sanitizeExif(QByteArray &payload, bool resetOrientation)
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
    const auto typeSize = [](quint16 t) -> int {
        switch (t) {
        case 1: case 2: case 6: case 7: return 1;
        case 3: case 8: return 2;
        case 4: case 9: case 11: case 13: return 4;
        case 5: case 10: case 12: return 8;
        default: return 0;
        }
    };
    if (u16(tiff + 2) != 0x002A)
        return;
    const quint32 ifd0Off = u32(tiff + 4);
    if (ifd0Off < 8 || qint64(tiff) + qint64(ifd0Off) + 2 > payload.size())
        return;
    const int ifd0 = tiff + static_cast<int>(ifd0Off);
    const int count0 = u16(ifd0);
    if (qint64(ifd0) + 2 + qint64(count0) * 12 > payload.size())
        return;

    // 1. Reset EXIF Orientation (tag 0x0112) to 1 on re-encode (pixels are
    //    already upright); lossless jpegtran turns keep the original tag.
    if (resetOrientation) {
        for (int i = 0; i < count0; ++i) {
            const int entry = ifd0 + 2 + i * 12;
            if (u16(entry) == 0x0112 && u16(entry + 2) == 3 && u32(entry + 4) == 1) {
                payload[entry + 8] = le ? char(1) : char(0);
                payload[entry + 9] = le ? char(0) : char(1);
                break;
            }
        }
    }

    // 2. Drop the stale EXIF thumbnail (IFD1) while keeping IFD0 + ExifIFD/GPS/Interop
    //    camera notes intact. Always clear IFD0's nextIFDOffset to 0, and truncate
    //    IFD1 + thumbnail bytes when they sit after all kept IFD0/sub-IFD data.
    const int nextIfdPos = ifd0 + 2 + count0 * 12;
    if (nextIfdPos + 4 > payload.size())
        return;
    const quint32 ifd1Off = u32(nextIfdPos);
    if (ifd1Off == 0)
        return;

    payload[nextIfdPos] = 0;
    payload[nextIfdPos + 1] = 0;
    payload[nextIfdPos + 2] = 0;
    payload[nextIfdPos + 3] = 0;

    QList<QPair<int, int>> keptRanges;
    QSet<quint32> visited;
    int keepEnd = tiff + 8;
    bool walkOk = true;
    auto recordRange = [&](int start, int end) {
        if (start < tiff || end > payload.size() || end < start) {
            walkOk = false;
            return;
        }
        keptRanges.append({start, end});
        if (end > keepEnd)
            keepEnd = end;
    };
    auto walkIfd = [&](auto &&self, quint32 relOff, int depth) -> void {
        if (!walkOk)
            return;
        if (visited.contains(relOff))
            return;
        if (depth > 3 || relOff < 8 || qint64(tiff) + qint64(relOff) + 2 > payload.size()) {
            walkOk = false;
            return;
        }
        visited.insert(relOff);
        const int base = tiff + static_cast<int>(relOff);
        const int n = u16(base);
        const qint64 tableEnd = qint64(base) + 2 + qint64(n) * 12 + 4;
        if (tableEnd > payload.size()) {
            walkOk = false;
            return;
        }
        recordRange(base, static_cast<int>(tableEnd));
        for (int i = 0; i < n && walkOk; ++i) {
            const int entry = base + 2 + i * 12;
            const quint16 tag = u16(entry);
            const quint16 type = u16(entry + 2);
            const quint32 cnt = u32(entry + 4);
            const int width = typeSize(type);
            if (width == 0) {
                walkOk = false;
                break;
            }
            const qint64 totalBytes = qint64(cnt) * width;
            if (totalBytes > 4) {
                const quint32 valOff = u32(entry + 8);
                if (qint64(tiff) + qint64(valOff) + totalBytes <= payload.size())
                    recordRange(tiff + static_cast<int>(valOff), static_cast<int>(tiff + qint64(valOff) + totalBytes));
                else {
                    walkOk = false;
                    break;
                }
            }
            if ((tag == 0x8769 || tag == 0x8825 || tag == 0xA005)
                && (type == 4 || type == 13) && cnt == 1) {
                const quint32 subOff = u32(entry + 8);
                if (subOff != 0)
                    self(self, subOff, depth + 1);
            }
        }
    };
    walkIfd(walkIfd, ifd0Off, 0);

    // If the IFD walk bailed out partway, keptRanges is incomplete: keep IFD1
    // unlinked (nextIFDOffset already zeroed) and leave the remaining bytes
    // untouched so unwalked camera notes can never be wiped.
    if (!walkOk)
        return;

    // Inspect IFD1 for a JPEG thumbnail range (0x0201 offset + 0x0202 length)
    quint32 thumbOff = 0;
    quint32 thumbLen = 0;
    if (ifd1Off >= 8 && qint64(tiff) + qint64(ifd1Off) + 2 <= payload.size()) {
        const int ifd1 = tiff + static_cast<int>(ifd1Off);
        const int count1 = u16(ifd1);
        if (qint64(ifd1) + 2 + qint64(count1) * 12 <= payload.size()) {
            for (int i = 0; i < count1; ++i) {
                const int entry = ifd1 + 2 + i * 12;
                const quint16 tag = u16(entry);
                const quint16 type = u16(entry + 2);
                const quint32 cnt = u32(entry + 4);
                if (tag == 0x0201 && type == 4 && cnt == 1)
                    thumbOff = u32(entry + 8);
                else if (tag == 0x0202 && type == 4 && cnt == 1)
                    thumbLen = u32(entry + 8);
            }
        }
    }

    const bool ifd1AfterKept = (qint64(tiff) + qint64(ifd1Off) >= keepEnd);
    const bool thumbAfterKept = (thumbLen == 0 || qint64(tiff) + qint64(thumbOff) >= keepEnd);
    if (keepEnd >= tiff + 8 && keepEnd < payload.size() && ifd1AfterKept && thumbAfterKept) {
        payload.truncate(keepEnd);
    } else if (thumbOff >= 8 && thumbLen > 0
               && qint64(tiff) + qint64(thumbOff) + qint64(thumbLen) <= payload.size()) {
        const int tStart = tiff + static_cast<int>(thumbOff);
        const int tEnd = tStart + static_cast<int>(thumbLen);
        bool overlaps = false;
        for (const auto &r : keptRanges) {
            if (tStart < r.second && tEnd > r.first) {
                overlaps = true;
                break;
            }
        }
        if (!overlaps)
            std::memset(payload.data() + tStart, 0, size_t(thumbLen));
    }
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
QString lockedSaveMessage()
{
    return QStringLiteral("The file is locked. Unlock it before saving.");
}

bool targetIsLocked(const QString &path)
{
    const QFileInfo raw(path);
    if (!raw.exists())
        return false;
    const QString target = (raw.isSymLink() && !raw.canonicalFilePath().isEmpty())
        ? raw.canonicalFilePath()
        : path;
    return DocMeta::isLocked(target);
}
bool sanitizeStagedLosslessJpeg(const QString &madePath)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    QFile rf(madePath);
    if (!rf.open(QIODevice::ReadOnly))
        return false;
    if (rf.size() <= 4 || rf.size() > maxJpegBytes)
        return true;
    const QByteArray src = rf.read(maxJpegBytes + 1);
    rf.close();
    if (src.size() > maxJpegBytes || src.size() < 4
        || static_cast<quint8>(src[0]) != 0xFF || static_cast<quint8>(src[1]) != 0xD8)
        return true;

    QByteArray out;
    out.reserve(src.size());
    out.append(src.left(2));
    bool modified = false;
    int pos = 2;
    while (pos < src.size()) {
        const int segStart = pos;
        if (static_cast<quint8>(src[pos]) != 0xFF) {
            out.append(src.mid(segStart));
            break;
        }
        while (pos < src.size() && static_cast<quint8>(src[pos]) == 0xFF)
            ++pos;
        if (pos >= src.size()) {
            out.append(src.mid(segStart));
            break;
        }
        const quint8 marker = static_cast<quint8>(src[pos++]);
        if (marker == 0xDA || marker == 0xD9) {
            out.append(src.mid(segStart));
            break;
        }
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
            out.append(src.mid(segStart, pos - segStart));
            continue;
        }
        if (pos + 2 > src.size()) {
            out.append(src.mid(segStart));
            break;
        }
        const int segLen = (static_cast<quint8>(src[pos]) << 8) | static_cast<quint8>(src[pos + 1]);
        if (segLen < 2 || pos + segLen > src.size()) {
            out.append(src.mid(segStart));
            break;
        }
        const int segEnd = pos + segLen;
        if (marker == 0xE2) {
            const QByteArray payload = src.mid(pos + 2, segLen - 2);
            if (!payload.startsWith(QByteArray("ICC_PROFILE\0", 12))) {
                modified = true;
                pos = segEnd;
                continue;
            }
            out.append(src.mid(segStart, segEnd - segStart));
        } else if (marker == 0xE1) {
            QByteArray payload = src.mid(pos + 2, segLen - 2);
            const QByteArray orig = payload;
            sanitizeExif(payload, false);
            if (payload != orig && payload.size() + 2 <= 0xFFFF) {
                modified = true;
                const int outLen = payload.size() + 2;
                out.append(char(0xFF));
                out.append(static_cast<char>(marker));
                out.append(static_cast<char>((outLen >> 8) & 0xFF));
                out.append(static_cast<char>(outLen & 0xFF));
                out.append(payload);
            } else {
                out.append(src.mid(segStart, segEnd - segStart));
            }
        } else {
            out.append(src.mid(segStart, segEnd - segStart));
        }
        pos = segEnd;
    }

    if (!modified)
        return true;
    QFile wf(madePath);
    if (!wf.open(QIODevice::WriteOnly | QIODevice::Truncate))
        return false;
    return wf.write(out) == out.size() && wf.flush();
}
}

bool Edits::savePicture(const QString &path, int quarterTurns, QString *why)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    const bool changed = has(path);
    if (!changed && turns == 0)
        return true;
    if (targetIsLocked(path)) {
        if (why)
            *why = lockedSaveMessage();
        return false;
    }
    if (!changed && losslessTurnJpeg(path, turns))
        return true;
    return writePicture(path, turns, why);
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
            if (marker == 0xE2 && !payload.startsWith(QByteArray("ICC_PROFILE\0", 12))) {
                pos += segLen;
                continue;
            }
            if (marker == 0xE1)
                sanitizeExif(payload, true);
            const int outLen = payload.size() + 2;
            if (outLen >= 2 && outLen <= 0xFFFF) {
                preserved.append(char(0xFF));
                preserved.append(static_cast<char>(marker));
                preserved.append(static_cast<char>((outLen >> 8) & 0xFF));
                preserved.append(static_cast<char>(outLen & 0xFF));
                preserved.append(payload);
            }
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

bool Edits::losslessTurnJpeg(const QString &path, int quarterTurns)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    if (turns == 0 || has(path))
        return false;
    const QFileInfo rawInfo(path);
    if (!rawInfo.isFile())
        return false;
    const QString targetPath = rawInfo.isSymLink() ? rawInfo.canonicalFilePath() : path;
    if (targetPath.isEmpty())
        return false;
    const QFileInfo targetInfo(targetPath);
    if (!targetInfo.isFile() || DocMeta::isLocked(targetPath) || formatForSave(targetPath) != "jpeg")
        return false;
    QImageReader kind(targetPath);
    if (kind.transformation() & (QImageIOHandler::TransformationMirror | QImageIOHandler::TransformationFlip))
        return false;

    // Keep the staged filename short so long UTF-8 target names (near NAME_MAX)
    // never fail with ENAMETOOLONG and silently fall through to lossy re-encode.
    const QString made = targetInfo.absolutePath() + QStringLiteral("/.amb-turn-")
        + QUuid::createUuid().toString(QUuid::Id128);
    QFile::remove(made);
    QProcess jp;
    jp.start(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), QString::number(90 * turns),
                                          QStringLiteral("-copy"), QStringLiteral("all"),
                                          QStringLiteral("-perfect"), QStringLiteral("-outfile"), made, targetPath});
    bool turned = false;
    if (jp.waitForStarted(5000)) {
        if (!jp.waitForFinished(30000)) {
            jp.kill();
            jp.waitForFinished(2000);
        } else {
            turned = jp.exitStatus() == QProcess::NormalExit && jp.exitCode() == 0 && QFileInfo(made).size() > 0;
        }
    }
    if (!turned || !sanitizeStagedLosslessJpeg(made)) {
        QFile::remove(made);
        return false;
    }

    const QByteArray madeEnc = QFile::encodeName(made);
    const QByteArray targetEnc = QFile::encodeName(targetPath);
    const QByteArray dirEnc = QFile::encodeName(targetInfo.absolutePath());

    QFile::setPermissions(made, QFile::permissions(targetPath));
    DocMeta::copyXattrs(targetPath, made);
    // Sync the staged file to disk before atomically replacing targetPath so a
    // power cut right after rename cannot leave an empty picture.
    int fd = ::open(madeEnc.constData(), O_RDWR);
    if (fd < 0)
        fd = ::open(madeEnc.constData(), O_RDONLY);
    if (fd < 0) {
        QFile::remove(made);
        return false;
    }
    const int syncRc = ::fsync(fd);
    const int syncErr = errno;
    ::close(fd);
    if (syncRc != 0 && syncErr != EINVAL && syncErr != EROFS) {
        QFile::remove(made);
        return false;
    }

    if (::rename(madeEnc.constData(), targetEnc.constData()) != 0) {
        QFile::remove(made);
        return false;
    }

    const int dirFd = ::open(dirEnc.constData(), O_RDONLY | O_DIRECTORY);
    if (dirFd >= 0) {
        ::fsync(dirFd);
        ::close(dirFd);
    }
    return true;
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
    const QString targetPath = (info.isSymLink() && !info.canonicalFilePath().isEmpty())
        ? info.canonicalFilePath()
        : path;
    if (DocMeta::isLocked(targetPath)) {
        if (why)
            *why = lockedSaveMessage();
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
