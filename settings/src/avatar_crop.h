#pragma once

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>
#include <QSaveFile>
#include <QString>

#include <algorithm>
#include <cmath>

namespace ambrosia::avatar
{
// Crops the centered square of sourcePath zoomed by (1.0 + clamp(zoom, 0..1) * 1.5),
// matching AvatarCropEditorSheet's live preview, scales to outSize×outSize, and saves
// atomically as a PNG at destPath (mode 0600). Returns true on success.
inline bool cropAvatarImage(const QString &sourcePath, double zoom, const QString &destPath, int outSize = 256)
{
    const QFileInfo fi(sourcePath);
    if (!fi.exists() || !fi.isFile() || fi.isSymLink() && !QFileInfo(fi.canonicalFilePath()).isFile())
        return false;

    QImageReader reader(sourcePath);
    reader.setAutoTransform(true);
    const QSize sz = reader.size();
    if (sz.isValid() && (sz.width() <= 0 || sz.height() <= 0 || sz.width() > 16384 || sz.height() > 16384))
        return false;

    const QImage img = reader.read();
    if (img.isNull() || img.width() <= 0 || img.height() <= 0)
        return false;

    const double clampedZoom = std::clamp(zoom, 0.0, 1.0);
    const double scale = 1.0 + clampedZoom * 1.5;
    const double baseSide = static_cast<double>(std::min(img.width(), img.height()));
    const int cropSide = std::max(1, static_cast<int>(std::lround(baseSide / scale)));
    const int cx = std::max(0, (img.width() - cropSide) / 2);
    const int cy = std::max(0, (img.height() - cropSide) / 2);

    const QImage cropped = img.copy(cx, cy, cropSide, cropSide)
                               .scaled(outSize, outSize, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    if (cropped.isNull())
        return false;

    const QFileInfo dstInfo(destPath);
    QDir().mkpath(dstInfo.absolutePath());
    QSaveFile out(destPath);
    if (!out.open(QIODevice::WriteOnly))
        return false;
    out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    if (!cropped.save(&out, "PNG")) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}
}
