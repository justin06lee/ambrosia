#pragma once

#include "metadata.h"

#include <QFile>
#include <QFileInfo>
#include <QImageReader>
#include <QSet>
#include <QSize>
#include <QString>

#include <dirent.h>
#include <sys/stat.h>

// Off-GUI-thread probe for Finder Icon View "Show item info" and empty-folder
// artwork. Every file open (images, audio, video) checks S_ISREG first so a
// FIFO or device node named x.png can never stall Files; unreadable folders
// (opendir == nullptr) leave itemInfo blank and emptyDir false.
namespace FolderItemMeta {

struct Result {
    bool emptyDir = false;
    bool readable = true;
    QString itemInfo;
};

inline Result probe(const QString &path, bool dir, bool showHidden)
{
    Result out;
    const QByteArray native = QFile::encodeName(path);
    if (dir) {
        DIR *d = ::opendir(native.constData());
        if (!d) {
            out.readable = false;
            out.emptyDir = false;
            out.itemInfo.clear();
            return out;
        }
        int count = 0;
        while (const dirent *ent = ::readdir(d)) {
            const char *n = ent->d_name;
            if (n[0] == '.' && (n[1] == '\0' || (n[1] == '.' && n[2] == '\0')))
                continue;
            if (!showHidden && n[0] == '.')
                continue;
            ++count;
            if (count >= 100000)
                break;
        }
        ::closedir(d);
        out.emptyDir = (count == 0);
        if (count == 0)
            out.itemInfo = QStringLiteral("No items");
        else if (count == 1)
            out.itemInfo = QStringLiteral("1 item");
        else
            out.itemInfo = QStringLiteral("%1 items").arg(count);
        return out;
    }

    // Refuse FIFOs, sockets, and device nodes BEFORE handing the path to
    // QImageReader or QFile::open so a FIFO named x.png can never hang.
    struct stat st{};
    if (::stat(native.constData(), &st) != 0 || !S_ISREG(st.st_mode))
        return out;

    const QString name = QFileInfo(path).fileName();
    const QString ext = QFileInfo(name).suffix().toLower();
    static const QSet<QString> imageExts = {
        QStringLiteral("png"), QStringLiteral("jpg"), QStringLiteral("jpeg"), QStringLiteral("webp"),
        QStringLiteral("gif"), QStringLiteral("bmp"), QStringLiteral("tif"), QStringLiteral("tiff"),
        QStringLiteral("heic"), QStringLiteral("heif"), QStringLiteral("avif"), QStringLiteral("jxl"),
        QStringLiteral("ico"), QStringLiteral("svg"),
    };
    static const QSet<QString> mediaExts = {
        QStringLiteral("wav"), QStringLiteral("mp3"), QStringLiteral("m4a"), QStringLiteral("flac"),
        QStringLiteral("ogg"), QStringLiteral("opus"), QStringLiteral("aac"), QStringLiteral("aiff"),
        QStringLiteral("aif"), QStringLiteral("mp4"), QStringLiteral("mov"), QStringLiteral("m4v"),
        QStringLiteral("mkv"), QStringLiteral("webm"), QStringLiteral("avi"),
    };
    if (imageExts.contains(ext)) {
        QImageReader reader(path);
        reader.setAutoTransform(true);
        QSize sz = reader.size();
        if (reader.transformation() & QImageIOHandler::TransformationRotate90)
            sz.transpose();
        if (sz.isValid() && sz.width() > 0 && sz.height() > 0)
            out.itemInfo = QStringLiteral("%1\u2009×\u2009%2").arg(sz.width()).arg(sz.height());
    } else if (mediaExts.contains(ext)) {
        QFile f(path);
        if (f.open(QIODevice::ReadOnly)) {
            const QList<Metadata::Row> rows = Metadata::read(f, name, {});
            for (const Metadata::Row &row : rows) {
                if (row.label == QLatin1String("Duration") && !row.value.isEmpty()) {
                    out.itemInfo = row.value;
                    break;
                }
            }
        }
    }
    return out;
}

} // namespace FolderItemMeta
