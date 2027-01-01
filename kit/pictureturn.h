#pragma once

#include "docmeta.h"

#include <QCoreApplication>
#include <QBuffer>
#include <QByteArray>
#include <QColorSpace>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>
#include <QImageWriter>
#include <QList>
#include <QPair>
#include <QProcess>
#include <QSaveFile>
#include <QSet>
#include <QString>
#include <QStringList>
#include <QTransform>
#include <QUuid>

#include <cerrno>
#include <cstdio>
#include <cstring>
#include <fcntl.h>
#include <unistd.h>

// Shared lossless/re-encoded picture turning and JPEG metadata helpers used by
// Preview, Files, and Photos so all three preserve symlinks, extended
// attributes, locked-file refusal, fsync durability, single ICC profiles, and
// sanitized EXIF/APP2 metadata consistently.
namespace PictureTurn
{

inline QString lockedSaveMessage()
{
    return QCoreApplication::translate("Ambrosia", "The file is locked. Unlock it before saving.");
}

inline QString multiFrameMessage()
{
    return QCoreApplication::translate("Ambrosia", "This file contains multiple pages or frames and can’t be changed without losing the others.");
}

inline QString unsafeMotionPhotoMessage()
{
    return QCoreApplication::translate("Ambrosia", "This motion photo’s embedded video couldn’t be read safely, so it wasn’t changed.");
}

inline QString hdrGainMapTurnMessage()
{
    return QCoreApplication::translate("Ambrosia", "This HDR photo has a gain map and no plain orientation tag, so it can’t be rotated without losing its HDR data.");
}

inline QString hdrGainMapEditMessage()
{
    return QCoreApplication::translate("Ambrosia", "This HDR photo has a gain map and can’t be saved with edits without losing its HDR data.");
}

inline bool tiffHasMultiplePages(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const qint64 sz = f.size();
    if (sz < 16)
        return false;
    const QByteArray hdr = f.read(16);
    if (hdr.size() < 8)
        return false;
    const bool le = (hdr[0] == 'I' && hdr[1] == 'I');
    const bool be = (hdr[0] == 'M' && hdr[1] == 'M');
    if (!le && !be)
        return false;
    auto u16 = [&](const QByteArray &b, int o) -> quint16 {
        return le ? quint16(quint8(b[o]) | (quint8(b[o + 1]) << 8))
                  : quint16((quint8(b[o]) << 8) | quint8(b[o + 1]));
    };
    auto u32 = [&](const QByteArray &b, int o) -> quint32 {
        return le ? (quint32(quint8(b[o])) | (quint32(quint8(b[o + 1])) << 8)
                     | (quint32(quint8(b[o + 2])) << 16) | (quint32(quint8(b[o + 3])) << 24))
                  : ((quint32(quint8(b[o])) << 24) | (quint32(quint8(b[o + 1])) << 16)
                     | (quint32(quint8(b[o + 2])) << 8) | quint32(quint8(b[o + 3])));
    };
    auto u64 = [&](const QByteArray &b, int o) -> quint64 {
        quint64 v = 0;
        if (le) {
            for (int i = 0; i < 8; ++i)
                v |= quint64(quint8(b[o + i])) << (i * 8);
        } else {
            for (int i = 0; i < 8; ++i)
                v = (v << 8) | quint64(quint8(b[o + i]));
        }
        return v;
    };
    const quint16 magic = u16(hdr, 2);
    if (magic == 0x002A) {
        const quint32 ifd0 = u32(hdr, 4);
        if (ifd0 < 8 || qint64(ifd0) + 2 > sz || !f.seek(ifd0))
            return false;
        const QByteArray cntBytes = f.read(2);
        if (cntBytes.size() != 2)
            return false;
        const quint16 count = u16(cntBytes, 0);
        const qint64 nextPos = qint64(ifd0) + 2 + qint64(count) * 12;
        if (nextPos + 4 > sz || !f.seek(nextPos))
            return false;
        const QByteArray nextBytes = f.read(4);
        return nextBytes.size() == 4 && u32(nextBytes, 0) != 0;
    }
    if (magic == 0x002B && hdr.size() >= 16 && u16(hdr, 4) == 8 && u16(hdr, 6) == 0) {
        const quint64 ifd0 = u64(hdr, 8);
        if (ifd0 < 16 || ifd0 > quint64(sz) - 8 || !f.seek(qint64(ifd0)))
            return false;
        const QByteArray cntBytes = f.read(8);
        if (cntBytes.size() != 8)
            return false;
        const quint64 count = u64(cntBytes, 0);
        if (count > 100000)
            return false;
        const quint64 nextPos = ifd0 + 8 + count * 20;
        if (nextPos > quint64(sz) - 8 || !f.seek(qint64(nextPos)))
            return false;
        const QByteArray nextBytes = f.read(8);
        return nextBytes.size() == 8 && u64(nextBytes, 0) != 0;
    }
    return false;
}

inline bool webpIsAnimated(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const qint64 sz = f.size();
    if (sz < 20)
        return false;
    const QByteArray hdr = f.read(12);
    if (hdr.size() != 12 || hdr.left(4) != "RIFF" || hdr.mid(8, 4) != "WEBP")
        return false;
    int anmfCount = 0;
    for (int step = 0; step < 64 && f.pos() + 8 <= sz; ++step) {
        const QByteArray ch = f.read(8);
        if (ch.size() != 8)
            break;
        const QByteArray id = ch.left(4);
        const quint32 len = quint32(quint8(ch[4])) | (quint32(quint8(ch[5])) << 8)
            | (quint32(quint8(ch[6])) << 16) | (quint32(quint8(ch[7])) << 24);
        const qint64 padded = qint64(len) + (len & 1u);
        const qint64 payloadPos = f.pos();
        if (payloadPos + qint64(len) > sz)
            break;
        if (id == "VP8X" && len >= 10) {
            const QByteArray flags = f.read(1);
            if (flags.size() == 1 && (quint8(flags[0]) & 0x02) != 0)
                return true;
        } else if (id == "ANIM") {
            return true;
        } else if (id == "ANMF") {
            if (++anmfCount >= 2)
                return true;
        }
        if (!f.seek(payloadPos + padded))
            break;
    }
    return false;
}

inline bool pngIsAnimated(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const qint64 sz = f.size();
    if (sz < 33)
        return false;
    if (f.read(8) != QByteArray("\x89PNG\r\n\x1a\n", 8))
        return false;
    for (int step = 0; step < 256 && f.pos() + 12 <= sz; ++step) {
        const QByteArray ch = f.read(8);
        if (ch.size() != 8)
            break;
        const quint32 len = (quint32(quint8(ch[0])) << 24) | (quint32(quint8(ch[1])) << 16)
            | (quint32(quint8(ch[2])) << 8) | quint32(quint8(ch[3]));
        if (len > 0x7FFFFFFFu)
            break;
        const QByteArray id = ch.mid(4, 4);
        const qint64 payloadPos = f.pos();
        const qint64 nextPos = payloadPos + qint64(len) + 4;
        if (nextPos > sz)
            break;
        if (id == "IDAT" || id == "IEND")
            return false;
        if (id == "acTL" && len == 8) {
            const QByteArray data = f.read(8);
            if (data.size() == 8) {
                const quint32 numFrames = (quint32(quint8(data[0])) << 24)
                    | (quint32(quint8(data[1])) << 16)
                    | (quint32(quint8(data[2])) << 8)
                    | quint32(quint8(data[3]));
                if (numFrames >= 1)
                    return true;
            }
        }
        if (!f.seek(nextPos))
            break;
    }
    return false;
}

inline QByteArray detectFormatFromContent(const QString &path)
{
    if (path.isEmpty() || !QFileInfo(path).isFile())
        return {};
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    return reader.format().toLower();
}

// True when a picture file contains more than one page or frame (e.g.
// multi-page TIFF, animated WebP/GIF/APNG, multi-image ICO). Formats whose
// QImageReader::imageCount() returns 0 or -1 (cannot tell) still return false
// unless their TIFF/WebP/PNG header explicitly indicates multiple pages/frames.
inline bool hasMultipleFrames(const QString &path)
{
    if (!QFileInfo(path).isFile())
        return false;
    QImageReader reader(path);
    reader.setDecideFormatFromContent(true);
    if (reader.imageCount() > 1)
        return true;
    return tiffHasMultiplePages(path) || webpIsAnimated(path) || pngIsAnimated(path);
}

inline QString resolveTargetPath(const QString &path)
{
    const QFileInfo raw(path);
    if (raw.isSymLink() && !raw.canonicalFilePath().isEmpty())
        return raw.canonicalFilePath();
    return path;
}

inline bool targetIsLocked(const QString &path)
{
    const QFileInfo raw(path);
    if (!raw.exists())
        return false;
    return DocMeta::isLocked(resolveTargetPath(path));
}

inline void fsyncParentDir(const QString &filePath)
{
    const QByteArray dirEnc = QFile::encodeName(QFileInfo(filePath).absolutePath());
    const int dirFd = ::open(dirEnc.constData(), O_RDONLY | O_DIRECTORY);
    if (dirFd >= 0) {
        ::fsync(dirFd);
        ::close(dirFd);
    }
}

namespace detail
{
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

inline quint32 readU32LE(const QByteArray &b, int off)
{
    return quint32(static_cast<quint8>(b[off]))
        | (quint32(static_cast<quint8>(b[off + 1])) << 8)
        | (quint32(static_cast<quint8>(b[off + 2])) << 16)
        | (quint32(static_cast<quint8>(b[off + 3])) << 24);
}

inline bool isIsoBmffFtyp(const QByteArray &buf, int off, qint64 avail)
{
    if (off < 0 || buf.size() < off + 16 || avail < 16)
        return false;
    const quint32 boxSize = (quint32(static_cast<quint8>(buf[off])) << 24)
        | (quint32(static_cast<quint8>(buf[off + 1])) << 16)
        | (quint32(static_cast<quint8>(buf[off + 2])) << 8)
        | quint32(static_cast<quint8>(buf[off + 3]));
    if (boxSize < 16 || qint64(boxSize) > avail || boxSize > 4096)
        return false;
    if (std::memcmp(buf.constData() + off + 4, "ftyp", 4) != 0)
        return false;
    for (int i = 0; i < 4; ++i) {
        const quint8 c = static_cast<quint8>(buf[off + 8 + i]);
        if (c < 0x20 || c > 0x7E)
            return false;
    }
    return true;
}

inline bool trailerContainsVideoSignature(QFile &f, qint64 startOff, qint64 totalSize)
{
    if (startOff < 0 || startOff >= totalSize || !f.seek(startOff))
        return false;
    constexpr qint64 chunkSize = 65536;
    constexpr int overlap = 32;
    QByteArray prev;
    qint64 fileOff = startOff;
    while (fileOff < totalSize) {
        const qint64 want = qMin<qint64>(chunkSize, totalSize - fileOff);
        const QByteArray chunk = f.read(want);
        if (chunk.isEmpty())
            break;
        const QByteArray window = prev + chunk;
        const qint64 windowStart = fileOff - prev.size();
        if (window.contains("MotionPhoto_Data"))
            return true;
        int pos = 0;
        while ((pos = window.indexOf("ftyp", pos)) >= 0) {
            if (pos >= 4) {
                const qint64 avail = totalSize - (windowStart + pos - 4);
                if (isIsoBmffFtyp(window, pos - 4, avail))
                    return true;
            }
            pos += 4;
        }
        prev = window.right(qMin<qsizetype>(overlap, window.size()));
        fileOff += chunk.size();
    }
    return false;
}
} // namespace detail

// Walk JPEG segments from `startOffset` to that image's SOS scan(s), skipping
// APP/EXIF payloads (so an embedded EXIF thumbnail's 0xFF 0xD9 never counts),
// and return the byte offset immediately after EOI (0xFF 0xD9), or -1 if
// invalid or truncated.
inline qint64 jpegStreamEndOffset(QFile &f, qint64 startOffset)
{
    if (startOffset < 0 || !f.seek(startOffset))
        return -1;
    detail::FileCursor cur(f);
    if (cur.nextByte() != 0xFF || cur.nextByte() != 0xD8)
        return -1;

    bool sawSos = false;
    int pendingMarker = -1;
    while (true) {
        int marker = pendingMarker;
        pendingMarker = -1;
        if (marker < 0) {
            if (cur.nextByte() != 0xFF)
                return -1;
            do {
                marker = cur.nextByte();
            } while (marker == 0xFF);
            if (marker < 0)
                return -1;
        }
        if (marker == 0xD9)
            return sawSos ? cur.pos() : -1;
        if (marker == 0x00)
            return -1;
        if (marker == 0x01 || marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7))
            continue;

        const int hi = cur.nextByte();
        const int lo = cur.nextByte();
        if (hi < 0 || lo < 0)
            return -1;
        const int segLen = (hi << 8) | lo;
        if (segLen < 2 || !cur.skip(segLen - 2))
            return -1;

        if (marker == 0xDA) {
            sawSos = true;
            while (true) {
                if (!cur.seekToFF())
                    return -1;
                int next;
                do {
                    next = cur.nextByte();
                } while (next == 0xFF);
                if (next < 0)
                    return -1;
                if (next == 0x00 || (next >= 0xD0 && next <= 0xD7))
                    continue;
                if (next == 0xD9)
                    return cur.pos();
                pendingMarker = next;
                break;
            }
        }
    }
}

inline qint64 jpegMainImageEndOffset(QFile &f)
{
    return jpegStreamEndOffset(f, 0);
}

inline bool jpegHasMainEoi(QFile &f)
{
    return jpegMainImageEndOffset(f) > 0;
}

// Inspect a JPEG stream's header segments (from `streamStart`, before SOS/EOI)
// for standard HDR gain-map markers:
//   - ISO 21496-1 APP2: "urn:iso:std:iso:ts:21496:-1\0" (28 bytes)
//   - Adobe/Android Ultra HDR APP1 XMP: "http://ns.adobe.com/hdr-gain-map/1.0/"
//   - Apple iPhone HDR APP1 XMP: "http://ns.apple.com/HDRGainMap/1.0/"
inline bool jpegStreamHasGainMapMarker(QFile &f, qint64 streamStart, qint64 streamLimit)
{
    if (streamStart < 0 || streamStart + 4 > streamLimit || !f.seek(streamStart))
        return false;
    const QByteArray soi = f.read(2);
    if (soi.size() != 2 || static_cast<quint8>(soi[0]) != 0xFF || static_cast<quint8>(soi[1]) != 0xD8)
        return false;

    const QByteArray isoUrn("urn:iso:std:iso:ts:21496:-1\0", 28);
    const QByteArray xmpStd("http://ns.adobe.com/xap/1.0/\0", 29);
    const QByteArray xmpExt("http://ns.adobe.com/xmp/extension/\0", 35);
    const QByteArray hdrgmNs("http://ns.adobe.com/hdr-gain-map/1.0/");
    const QByteArray appleHdrNs("http://ns.apple.com/HDRGainMap/1.0/");

    for (int step = 0; step < 256 && f.pos() + 2 <= streamLimit; ++step) {
        char b = 0;
        if (!f.getChar(&b) || static_cast<quint8>(b) != 0xFF)
            break;
        quint8 marker = 0xFF;
        while (marker == 0xFF) {
            if (!f.getChar(&b))
                return false;
            marker = static_cast<quint8>(b);
        }
        if (marker == 0xDA || marker == 0xD9 || marker == 0x00)
            break;
        if (marker == 0x01 || marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        const QByteArray lenBytes = f.read(2);
        if (lenBytes.size() != 2)
            break;
        const int segLen = (static_cast<quint8>(lenBytes[0]) << 8) | static_cast<quint8>(lenBytes[1]);
        const qint64 payloadPos = f.pos();
        const qint64 payloadLen = qint64(segLen) - 2;
        if (segLen < 2 || payloadPos + payloadLen > streamLimit)
            break;
        if (marker == 0xE2 && payloadLen >= isoUrn.size()) {
            if (f.read(isoUrn.size()) == isoUrn)
                return true;
        } else if (marker == 0xE1 && payloadLen >= xmpStd.size()) {
            const QByteArray payload = f.read(payloadLen);
            if ((payload.startsWith(xmpStd) || payload.startsWith(xmpExt))
                && (payload.contains(hdrgmNs) || payload.contains(appleHdrNs)))
                return true;
        }
        if (!f.seek(payloadPos + payloadLen))
            break;
    }
    return false;
}

// True when a JPEG file contains a secondary HDR gain-map JPEG after the
// primary image's EOI (identified by ISO 21496-1 APP2 URN or Adobe/Android
// Ultra HDR `hdrgm` XMP namespace — distinct from ordinary MPF/preview JPEGs).
inline bool jpegHasGainMap(const QString &path)
{
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly))
        return false;
    const qint64 totalSize = f.size();
    const qint64 eoiEnd = jpegMainImageEndOffset(f);
    if (eoiEnd <= 0 || eoiEnd >= totalSize)
        return false;

    qint64 cur = eoiEnd;
    for (int aux = 0; aux < 4 && cur + 4 <= totalSize; ++aux) {
        if (!f.seek(cur))
            break;
        const QByteArray sig = f.read(2);
        if (sig.size() != 2 || static_cast<quint8>(sig[0]) != 0xFF || static_cast<quint8>(sig[1]) != 0xD8)
            break;
        const qint64 auxEnd = jpegStreamEndOffset(f, cur);
        const qint64 headerLimit = (auxEnd > cur) ? auxEnd : qMin(totalSize, cur + (8ll << 20));
        if (jpegStreamHasGainMapMarker(f, cur, headerLimit))
            return true;
        if (auxEnd <= cur)
            break;
        cur = auxEnd;
    }
    return false;
}

// Turn a JPEG by updating ONLY its 2-byte EXIF orientation tag (for plain
// rotations 1, 3, 6, 8) on a staged copy, preserving gain maps, motion video
// clips, symlinks, permissions, xattrs, and fsync durability. Refuses with a
// plain message if no plain orientation tag is present.
inline bool turnJpegOrientationTagOnly(const QString &path, int quarterTurns, QString *why = nullptr)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    if (turns == 0)
        return true;
    const QFileInfo rawInfo(path);
    if (!rawInfo.isFile()) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Not a regular file.");
        return false;
    }
    const QString targetPath = resolveTargetPath(path);
    const QFileInfo targetInfo(targetPath);
    if (targetPath.isEmpty() || !targetInfo.isFile()) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Not a regular file.");
        return false;
    }
    if (DocMeta::isLocked(targetPath)) {
        if (why)
            *why = lockedSaveMessage();
        return false;
    }

    QFile rf(targetPath);
    if (!rf.open(QIODevice::ReadOnly)) {
        if (why)
            *why = rf.errorString();
        return false;
    }
    const qint64 totalSize = rf.size();
    const QByteArray soi = rf.read(2);
    if (soi.size() != 2 || static_cast<quint8>(soi[0]) != 0xFF || static_cast<quint8>(soi[1]) != 0xD8) {
        if (why)
            *why = hdrGainMapTurnMessage();
        return false;
    }

    qint64 patchOffset = -1;
    char patchBytes[2] = {0, 0};
    for (int step = 0; step < 256 && rf.pos() + 2 <= totalSize; ++step) {
        char b = 0;
        if (!rf.getChar(&b) || static_cast<quint8>(b) != 0xFF)
            break;
        quint8 marker = 0xFF;
        while (marker == 0xFF) {
            if (!rf.getChar(&b))
                break;
            marker = static_cast<quint8>(b);
        }
        if (marker == 0xFF || marker == 0xDA || marker == 0xD9 || marker == 0x00)
            break;
        if (marker == 0x01 || marker == 0xD8 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        const QByteArray lenBytes = rf.read(2);
        if (lenBytes.size() != 2)
            break;
        const int segLen = (static_cast<quint8>(lenBytes[0]) << 8) | static_cast<quint8>(lenBytes[1]);
        const qint64 payloadPos = rf.pos();
        const qint64 payloadLen = qint64(segLen) - 2;
        if (segLen < 2 || payloadPos + payloadLen > totalSize)
            break;
        if (marker == 0xE1 && payloadLen >= 14) {
            const QByteArray payload = rf.read(payloadLen);
            if (payload.size() == payloadLen && payload.startsWith(QByteArray("Exif\0\0", 6))) {
                const int tiff = 6;
                const bool little = (payload[tiff] == 'I' && payload[tiff + 1] == 'I');
                const bool big = (payload[tiff] == 'M' && payload[tiff + 1] == 'M');
                if (little || big) {
                    const auto u8 = [&](int o) -> quint8 { return static_cast<quint8>(payload.at(o)); };
                    const auto u16 = [&](int o) -> quint32 {
                        return (o + 2 > payload.size()) ? 0u
                            : little ? quint32(u8(o) | (u8(o + 1) << 8))
                                     : quint32((u8(o) << 8) | u8(o + 1));
                    };
                    const auto u32 = [&](int o) -> quint32 {
                        return (o + 4 > payload.size()) ? 0u
                            : little ? (quint32(u8(o)) | (quint32(u8(o + 1)) << 8)
                                        | (quint32(u8(o + 2)) << 16) | (quint32(u8(o + 3)) << 24))
                                     : ((quint32(u8(o)) << 24) | (quint32(u8(o + 1)) << 16)
                                        | (quint32(u8(o + 2)) << 8) | quint32(u8(o + 3)));
                    };
                    if (u16(tiff + 2) == 0x002A) {
                        const quint32 ifd0Off = u32(tiff + 4);
                        const qint64 base = qint64(tiff) + qint64(ifd0Off);
                        if (ifd0Off >= 8 && base + 2 <= payload.size()) {
                            const quint32 count = qMin<quint32>(u16(int(base)), 512);
                            for (quint32 i = 0; i < count; ++i) {
                                const qint64 entry = base + 2 + qint64(i) * 12;
                                if (entry + 12 > payload.size())
                                    break;
                                if (u16(int(entry)) != 0x0112 || u16(int(entry + 2)) != 3 || u32(int(entry + 4)) != 1)
                                    continue;
                                static const int rightwards[] = {1, 6, 3, 8};
                                int now = -1;
                                const int curVal = int(u16(int(entry + 8)));
                                for (int k = 0; k < 4; ++k) {
                                    if (curVal == rightwards[k])
                                        now = k;
                                }
                                if (now >= 0) {
                                    const int next = rightwards[(now + turns) % 4];
                                    patchOffset = payloadPos + entry + 8;
                                    patchBytes[0] = char(little ? next : 0);
                                    patchBytes[1] = char(little ? 0 : next);
                                }
                                break;
                            }
                        }
                    }
                }
                break;
            }
        }
        if (!rf.seek(payloadPos + payloadLen))
            break;
    }

    if (patchOffset < 0 || patchOffset + 2 > totalSize) {
        if (why)
            *why = hdrGainMapTurnMessage();
        return false;
    }

    const QString made = targetInfo.absolutePath() + QStringLiteral("/.amb-turn-")
        + QUuid::createUuid().toString(QUuid::Id128);
    QFile::remove(made);
    QFile wf(made);
    if (!rf.seek(0) || !wf.open(QIODevice::ReadWrite | QIODevice::Truncate)) {
        if (why)
            *why = wf.errorString().isEmpty() ? rf.errorString() : wf.errorString();
        QFile::remove(made);
        return false;
    }
    QByteArray buf(65536, Qt::Uninitialized);
    qint64 copied = 0;
    while (copied < totalSize) {
        const qint64 want = qMin<qint64>(buf.size(), totalSize - copied);
        const qint64 got = rf.read(buf.data(), want);
        if (got <= 0 || wf.write(buf.constData(), got) != got) {
            if (why)
                *why = wf.errorString().isEmpty() ? QCoreApplication::translate("Ambrosia", "Failed to copy HDR photo.") : wf.errorString();
            wf.close();
            QFile::remove(made);
            return false;
        }
        copied += got;
    }
    rf.close();
    if (!wf.seek(patchOffset) || wf.write(patchBytes, 2) != 2 || !wf.flush()) {
        if (why)
            *why = wf.errorString().isEmpty() ? QCoreApplication::translate("Ambrosia", "Failed to update orientation tag.") : wf.errorString();
        wf.close();
        QFile::remove(made);
        return false;
    }
    wf.close();

    const QByteArray madeEnc = QFile::encodeName(made);
    const QByteArray targetEnc = QFile::encodeName(targetPath);

    QFile::setPermissions(made, QFile::permissions(targetPath));
    DocMeta::copyXattrs(targetPath, made);
    int fd = ::open(madeEnc.constData(), O_RDWR);
    if (fd < 0)
        fd = ::open(madeEnc.constData(), O_RDONLY);
    if (fd < 0) {
        if (why)
            *why = QString::fromLocal8Bit(std::strerror(errno));
        QFile::remove(made);
        return false;
    }
    const int syncRc = ::fsync(fd);
    const int syncErr = errno;
    ::close(fd);
    if (syncRc != 0 && syncErr != EINVAL && syncErr != EROFS) {
        if (why)
            *why = QString::fromLocal8Bit(std::strerror(syncErr));
        QFile::remove(made);
        return false;
    }

    if (::rename(madeEnc.constData(), targetEnc.constData()) != 0) {
        if (why)
            *why = QString::fromLocal8Bit(std::strerror(errno));
        QFile::remove(made);
        return false;
    }

    fsyncParentDir(targetPath);
    return true;
}

struct MotionVideoRange {
    qint64 offset = -1;
    qint64 length = 0;
    bool valid() const { return offset > 0 && length > 0; }
};

struct MotionTrailerResult {
    enum Status { None, Valid, UnsafeVideo };
    Status status = None;
    MotionVideoRange range;
    bool valid() const { return status == Valid && range.valid(); }
    bool isUnsafe() const { return status == UnsafeVideo; }
};

// Parse a Samsung SEFT trailer `[SEF blocks...][SEFH directory][dirLen u32 LE]["SEFT"]`
// anchored at `totalSize`, starting at or after `minStart`. Every SEFH entry offset is
// measured backwards from `sefhPos`, so copying `[minBlockStart .. totalSize)` verbatim
// preserves both the video clip and the closing SEFH/SEFT directory intact.
inline MotionTrailerResult parseSamsungSeftTrailer(QFile &f, qint64 minStart, qint64 totalSize)
{
    if (totalSize - minStart < 24 || !f.seek(totalSize - 8))
        return {MotionTrailerResult::None, {}};
    const QByteArray tail = f.read(8);
    if (tail.size() != 8 || tail.mid(4, 4) != "SEFT")
        return {MotionTrailerResult::None, {}};
    const quint32 dirLen = detail::readU32LE(tail, 0);
    // Support both conventions: dirLen including the 4-byte "SEFH" magic or excluding it.
    qint64 sefhPos = -1;
    for (const qint64 cand : {totalSize - 8 - qint64(dirLen), totalSize - 12 - qint64(dirLen)}) {
        if (cand >= minStart && cand + 12 <= totalSize - 8 && f.seek(cand)) {
            if (f.read(4) == "SEFH") {
                sefhPos = cand;
                break;
            }
        }
    }
    if (sefhPos < 0)
        return {MotionTrailerResult::UnsafeVideo, {}};

    if (!f.seek(sefhPos + 4))
        return {MotionTrailerResult::UnsafeVideo, {}};
    const QByteArray hdr = f.read(8);
    if (hdr.size() != 8)
        return {MotionTrailerResult::UnsafeVideo, {}};
    const quint32 count = detail::readU32LE(hdr, 4);
    if (count == 0 || count > 256 || sefhPos + 12 + qint64(count) * 12 > totalSize - 8)
        return {MotionTrailerResult::UnsafeVideo, {}};

    const QByteArray entries = f.read(qint64(count) * 12);
    if (entries.size() != qint64(count) * 12)
        return {MotionTrailerResult::UnsafeVideo, {}};

    bool foundVideo = false;
    qint64 minBlockStart = sefhPos;
    for (quint32 i = 0; i < count; ++i) {
        const int off = int(i) * 12;
        const quint32 negOff = detail::readU32LE(entries, off + 4);
        const quint32 blockLen = detail::readU32LE(entries, off + 8);
        const qint64 blockStart = sefhPos - qint64(negOff);
        const qint64 blockEnd = blockStart + qint64(blockLen);
        if (blockStart < minStart || blockEnd > sefhPos || blockLen < 8)
            return {MotionTrailerResult::UnsafeVideo, {}};
        if (blockStart < minBlockStart)
            minBlockStart = blockStart;

        if (!f.seek(blockStart))
            return {MotionTrailerResult::UnsafeVideo, {}};
        const QByteArray blkHdr = f.read(8);
        if (blkHdr.size() != 8)
            return {MotionTrailerResult::UnsafeVideo, {}};
        const quint32 nameLen = detail::readU32LE(blkHdr, 4);
        if (nameLen > 256 || 8 + qint64(nameLen) > qint64(blockLen))
            return {MotionTrailerResult::UnsafeVideo, {}};
        const QByteArray name = f.read(qint64(nameLen));
        if (name.size() != qint64(nameLen))
            return {MotionTrailerResult::UnsafeVideo, {}};
        const qint64 dataLen = qint64(blockLen) - 8 - qint64(nameLen);
        const QByteArray dataHead = f.read(qMin<qint64>(32, dataLen));
        if (name == "MotionPhoto_Data" || detail::isIsoBmffFtyp(dataHead, 0, dataLen))
            foundVideo = true;
    }

    if (!foundVideo)
        return {MotionTrailerResult::None, {}};
    return {MotionTrailerResult::Valid, {minBlockStart, totalSize - minBlockStart}};
}

// Inspect trailing bytes after the main JPEG EOI across real motion-photo layouts:
//   1. Direct ISO BMFF MP4/MOV (`ftyp`) trailer (Google / Android Motion Photo)
//   2. Samsung SEFT (`[blocks...][SEFH][dirLen]["SEFT"]`, including non-video
//      blocks before `MotionPhoto_Data`), preserving the closing SEFH/SEFT index
//   3. Ultra HDR Motion Photo (`[Primary JPEG][Gain Map JPEG][MP4 or SEFT]`)
// Pure non-video trailing bytes return `None`. If an unreadable/corrupt layout
// still contains a video signature, returns `UnsafeVideo` so the caller refuses
// the turn rather than dropping the clip.
inline MotionTrailerResult inspectMotionVideoTrailer(const QString &srcPath)
{
    constexpr qint64 maxTrailerBytes = 256ll << 20;
    QFile f(srcPath);
    if (!f.open(QIODevice::ReadOnly))
        return {MotionTrailerResult::None, {}};
    const qint64 totalSize = f.size();
    const qint64 eoiEnd = jpegMainImageEndOffset(f);
    if (eoiEnd <= 0 || eoiEnd >= totalSize)
        return {MotionTrailerResult::None, {}};
    const qint64 trailerLen = totalSize - eoiEnd;
    if (trailerLen < 16)
        return {MotionTrailerResult::None, {}};
    if (trailerLen > maxTrailerBytes)
        return {MotionTrailerResult::UnsafeVideo, {}};

    auto matchAt = [&](qint64 start) -> MotionTrailerResult {
        const qint64 avail = totalSize - start;
        if (avail < 16 || !f.seek(start))
            return {MotionTrailerResult::None, {}};
        const QByteArray head = f.read(48);
        if (detail::isIsoBmffFtyp(head, 0, avail))
            return {MotionTrailerResult::Valid, {start, avail}};
        if (head.startsWith("MotionPhoto_Data") && detail::isIsoBmffFtyp(head, 16, avail - 16))
            return {MotionTrailerResult::Valid, {start, avail}};
        const MotionTrailerResult seft = parseSamsungSeftTrailer(f, start, totalSize);
        if (seft.status == MotionTrailerResult::Valid)
            return seft;
        return {MotionTrailerResult::None, {}};
    };

    // 1 & 2: Direct MP4 or Samsung SEFT right after the primary JPEG EOI.
    const MotionTrailerResult direct = matchAt(eoiEnd);
    if (direct.valid())
        return direct;

    // 3: Ultra HDR gain map (or auxiliary JPEG) between primary JPEG and video.
    if (f.seek(eoiEnd)) {
        const QByteArray sig = f.read(2);
        if (sig.size() == 2 && static_cast<quint8>(sig[0]) == 0xFF && static_cast<quint8>(sig[1]) == 0xD8) {
            qint64 cur = eoiEnd;
            for (int aux = 0; aux < 4 && cur < totalSize; ++aux) {
                const qint64 auxEnd = jpegStreamEndOffset(f, cur);
                if (auxEnd <= cur)
                    break;
                cur = auxEnd;
                if (cur >= totalSize)
                    return {MotionTrailerResult::None, {}};
                const MotionTrailerResult afterAux = matchAt(cur);
                if (afterAux.valid())
                    return afterAux;
                if (!f.seek(cur))
                    break;
                const QByteArray nextSig = f.read(2);
                if (nextSig.size() != 2 || static_cast<quint8>(nextSig[0]) != 0xFF
                    || static_cast<quint8>(nextSig[1]) != 0xD8)
                    break;
            }
        }
    }

    // 4: Safety net — if an unreadable/corrupt trailer still contains a video
    //    (e.g. broken SEFT directory or truncated gain map before MP4), refuse
    //    the turn instead of silently deleting the clip.
    if (detail::trailerContainsVideoSignature(f, eoiEnd, totalSize))
        return {MotionTrailerResult::UnsafeVideo, {}};

    return {MotionTrailerResult::None, {}};
}

inline MotionVideoRange findMotionVideoTrailer(const QString &srcPath)
{
    const MotionTrailerResult res = inspectMotionVideoTrailer(srcPath);
    return res.valid() ? res.range : MotionVideoRange{};
}

inline bool appendRangeFromFile(const QString &srcPath, const MotionVideoRange &range, QIODevice &dst)
{
    if (!range.valid())
        return true;
    QFile sf(srcPath);
    if (!sf.open(QIODevice::ReadOnly) || !sf.seek(range.offset))
        return false;
    QByteArray buf(65536, Qt::Uninitialized);
    qint64 remaining = range.length;
    while (remaining > 0) {
        const qint64 want = qMin<qint64>(remaining, buf.size());
        const qint64 got = sf.read(buf.data(), want);
        if (got <= 0)
            return false;
        if (dst.write(buf.constData(), got) != got)
            return false;
        remaining -= got;
    }
    return true;
}

inline void sanitizeExif(QByteArray &payload, bool resetOrientation)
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

inline bool jpegHasIccProfile(const QByteArray &data)
{
    if (data.size() < 4 || static_cast<quint8>(data[0]) != 0xFF || static_cast<quint8>(data[1]) != 0xD8)
        return false;
    int pos = 2;
    while (pos + 4 <= data.size()) {
        if (static_cast<quint8>(data[pos]) != 0xFF)
            break;
        while (pos < data.size() && static_cast<quint8>(data[pos]) == 0xFF)
            ++pos;
        if (pos >= data.size())
            break;
        const quint8 marker = static_cast<quint8>(data[pos++]);
        if (marker == 0xDA || marker == 0xD9)
            break;
        if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7))
            continue;
        if (pos + 2 > data.size())
            break;
        const int segLen = (static_cast<quint8>(data[pos]) << 8) | static_cast<quint8>(data[pos + 1]);
        if (segLen < 2 || pos + segLen > data.size())
            break;
        if (marker == 0xE2 && segLen >= 14
            && data.mid(pos + 2, 12) == QByteArray("ICC_PROFILE\0", 12))
            return true;
        pos += segLen;
    }
    return false;
}

inline QByteArray extractJpegMetadata(const QString &srcPath, bool includeIcc)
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

inline QByteArray injectJpegMetadata(const QByteArray &dst, const QByteArray &preserved)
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

// Splice sanitized metadata (reset EXIF orientation, dropped stale EXIF
// thumbnail, dropped MPF APP2, and ICC profile only when dst lacks one) from
// srcPath into dstPath atomically via QSaveFile.
inline bool spliceJpegMetadata(const QString &srcPath, const QString &dstPath)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    if (!QFileInfo(dstPath).isFile())
        return false;
    QFile df(dstPath);
    if (!df.open(QIODevice::ReadOnly) || df.size() <= 0 || df.size() > maxJpegBytes)
        return false;
    const QByteArray dst = df.read(maxJpegBytes + 1);
    df.close();
    if (dst.size() > maxJpegBytes || dst.size() < 4
        || static_cast<quint8>(dst[0]) != 0xFF || static_cast<quint8>(dst[1]) != 0xD8)
        return false;

    const QByteArray preserved = extractJpegMetadata(srcPath, !jpegHasIccProfile(dst));
    if (preserved.isEmpty())
        return true;

    const QByteArray out = injectJpegMetadata(dst, preserved);
    const QString targetDst = resolveTargetPath(dstPath);
    const DocMeta::XattrList savedXattrs = DocMeta::snapshotXattrs(targetDst);
    QSaveFile outFile(targetDst);
    if (!outFile.open(QIODevice::WriteOnly))
        return false;
    if (outFile.write(out) != out.size()) {
        outFile.cancelWriting();
        return false;
    }
    bool xattrsAppliedToFd = false;
    if (!savedXattrs.isEmpty() && outFile.handle() >= 0) {
        DocMeta::applyXattrsFd(outFile.handle(), savedXattrs);
        xattrsAppliedToFd = true;
    }
    if (!outFile.commit())
        return false;
    if (!savedXattrs.isEmpty() && !xattrsAppliedToFd)
        DocMeta::applyXattrs(targetDst, savedXattrs);
    return true;
}

inline bool sanitizeStagedLosslessJpeg(const QString &madePath)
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

// Losslessly turn an unedited JPEG via jpegtran -perfect: resolves symlinks,
// refuses locked targets, skips mirrored/flipped orientations, uses a short
// staged name, strips MPF + stale EXIF thumbnail while keeping EXIF
// orientation, preserves permissions and xattrs, and fsyncs file + parent dir.
inline bool losslessTurnJpeg(const QString &path, int quarterTurns, QString *why = nullptr)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    if (turns == 0)
        return false;
    const QFileInfo rawInfo(path);
    if (!rawInfo.isFile())
        return false;
    const QString targetPath = resolveTargetPath(path);
    if (targetPath.isEmpty())
        return false;
    const QFileInfo targetInfo(targetPath);
    if (!targetInfo.isFile())
        return false;
    if (DocMeta::isLocked(targetPath)) {
        if (why)
            *why = lockedSaveMessage();
        return false;
    }
    QImageReader kind(targetPath);
    kind.setDecideFormatFromContent(true);
    if (kind.format().toLower() != "jpeg")
        return false;
    if (jpegHasGainMap(targetPath))
        return turnJpegOrientationTagOnly(targetPath, turns, why);
    if (kind.transformation() & (QImageIOHandler::TransformationMirror | QImageIOHandler::TransformationFlip))
        return false;
    const MotionTrailerResult motionTrailer = inspectMotionVideoTrailer(targetPath);
    if (motionTrailer.isUnsafe()) {
        if (why)
            *why = unsafeMotionPhotoMessage();
        return false;
    }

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
    if (motionTrailer.valid()) {
        QFile mf(made);
        if (!mf.open(QIODevice::WriteOnly | QIODevice::Append)
            || !appendRangeFromFile(targetPath, motionTrailer.range, mf)
            || !mf.flush()) {
            QFile::remove(made);
            return false;
        }
    }

    const QByteArray madeEnc = QFile::encodeName(made);
    const QByteArray targetEnc = QFile::encodeName(targetPath);

    QFile::setPermissions(made, QFile::permissions(targetPath));
    DocMeta::copyXattrs(targetPath, made);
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
        if (why)
            *why = QString::fromLocal8Bit(std::strerror(errno));
        QFile::remove(made);
        return false;
    }

    fsyncParentDir(targetPath);
    return true;
}

// Turn a picture in place by `quarterTurns` clockwise (e.g. 3 = 90° left, 1 = 90° right).
// Refuses locked files up front without falling through, tries losslessTurnJpeg for
// JPEGs, and falls back to an atomic QSaveFile re-encode preserving symlinks,
// color space, sanitized metadata, and all extended attributes.
inline bool turnInPlace(const QString &path, int quarterTurns, const QByteArray &format,
                        int jpegQuality = 95, QString *why = nullptr)
{
    const int turns = ((quarterTurns % 4) + 4) % 4;
    if (turns == 0)
        return true;
    const QFileInfo rawInfo(path);
    if (!rawInfo.isFile()) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Not a regular file.");
        return false;
    }
    const QString targetPath = resolveTargetPath(path);
    const QFileInfo targetInfo(targetPath);
    if (targetPath.isEmpty() || !targetInfo.isFile()) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Not a regular file.");
        return false;
    }
    if (DocMeta::isLocked(targetPath)) {
        if (why)
            *why = lockedSaveMessage();
        return false;
    }
    if (hasMultipleFrames(targetPath)) {
        if (why)
            *why = multiFrameMessage();
        return false;
    }
    const QByteArray detected = detectFormatFromContent(targetPath);
    const QByteArray fmt = !detected.isEmpty() ? detected : format.toLower();
    if (fmt.isEmpty() || !QImageWriter::supportedImageFormats().contains(fmt)) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Unsupported image format.");
        return false;
    }
    if (fmt == "jpeg" && jpegHasGainMap(targetPath))
        return turnJpegOrientationTagOnly(targetPath, turns, why);
    const MotionTrailerResult motionTrailer = (fmt == "jpeg")
        ? inspectMotionVideoTrailer(targetPath)
        : MotionTrailerResult{};
    if (motionTrailer.isUnsafe()) {
        if (why)
            *why = unsafeMotionPhotoMessage();
        return false;
    }
    if (fmt == "jpeg" && losslessTurnJpeg(targetPath, turns))
        return true;

    QImageReader reader(targetPath);
    reader.setDecideFormatFromContent(true);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL)) {
        if (why)
            *why = QCoreApplication::translate("Ambrosia", "Image dimensions are too large to rotate.");
        return false;
    }
    QImage picture = reader.read();
    if (picture.isNull()) {
        if (why)
            *why = reader.errorString();
        return false;
    }
    const QColorSpace cs = picture.colorSpace();
    picture = picture.transformed(QTransform().rotate(90 * turns));
    if (cs.isValid() && !picture.colorSpace().isValid())
        picture.setColorSpace(cs);

    const QByteArray preservedJpegMeta = (fmt == "jpeg")
        ? extractJpegMetadata(targetPath, !picture.colorSpace().isValid())
        : QByteArray();
    const DocMeta::XattrList savedXattrs = DocMeta::snapshotXattrs(targetPath);

    QSaveFile out(targetPath);
    if (!out.open(QIODevice::WriteOnly)) {
        if (why)
            *why = out.errorString();
        return false;
    }
    if (fmt == "jpeg" && !preservedJpegMeta.isEmpty()) {
        QByteArray encoded;
        QBuffer buf(&encoded);
        buf.open(QIODevice::WriteOnly);
        QImageWriter writer(&buf, fmt);
        writer.setQuality(jpegQuality);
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
        QImageWriter writer(&out, fmt);
        if (fmt == "jpeg")
            writer.setQuality(jpegQuality);
        if (!writer.write(picture)) {
            if (why)
                *why = writer.errorString();
            out.cancelWriting();
            return false;
        }
    }
    if (motionTrailer.valid() && !appendRangeFromFile(targetPath, motionTrailer.range, out)) {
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
    fsyncParentDir(targetPath);
    return true;
}

} // namespace PictureTurn
