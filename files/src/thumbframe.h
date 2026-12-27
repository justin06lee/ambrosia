#pragma once

#include <QColor>
#include <QFile>
#include <QFont>
#include <QFontDatabase>
#include <QImage>
#include <QPainter>
#include <QPainterPath>
#include <QPoint>
#include <QRectF>
#include <QSize>
#include <QString>

#include <algorithm>
#include <vector>

// Pure QtGui thumbnail page renderer and Finder icon-tile framer shared by
// files/src/thumbnailer.cpp and offline visual verification harnesses.
namespace ThumbFrame {

inline QImage fit(const QImage &image, int box)
{
    if (image.isNull() || (image.width() <= box && image.height() <= box))
        return image;
    return image.scaled(box, box, Qt::KeepAspectRatio, Qt::SmoothTransformation);
}

// A text file's first lines on a white 3:4 page (42×56 pt at iconSize=64,
// measured live on macOS 27.3), drawn at >= 256 tall and downscaled so the
// micro-text reads crisp and dark like Finder's preview.
inline QImage textPage(QFile &file, int box)
{
    const QByteArray head = file.read(3000);
    if (head.isEmpty() || head.contains('\0'))
        return {};
    const int height = std::max(box, 256), width = qRound(height * 3.0 / 4.0);
    QImage page(width, height, QImage::Format_ARGB32_Premultiplied);
    page.fill(Qt::white);
    QPainter painter(&page);
    painter.setRenderHint(QPainter::TextAntialiasing);
    QFont font = QFontDatabase::systemFont(QFontDatabase::FixedFont);
    font.setPixelSize(std::max(3, qRound(height / 80.0)));
    font.setWeight(QFont::DemiBold);
    font.setLetterSpacing(QFont::PercentageSpacing, 86);
    painter.setFont(font);
    painter.setPen(QColor(0x00, 0x00, 0x00));
    const qreal margin = width * 0.075, top = height * 0.055;
    const qreal step = std::max<qreal>(3.5, height / 62.0);
    painter.setClipRect(QRectF(margin, top, width - 2 * margin, height - 2 * top));
    const QString text = QString::fromUtf8(head).replace(QLatin1Char('\t'), QLatin1String("    "));
    const QStringList lines = text.split(QLatin1Char('\n'));
    qreal y = top;
    for (int i = 0; i < lines.size() && y < height - top; ++i) {
        painter.drawText(QRectF(margin, y, width - 2 * margin, step * 1.4), Qt::AlignLeft | Qt::AlignTop, lines.at(i));
        y += step;
    }
    painter.end();
    return fit(page, box);
}

// Three box blurs of r pixels (near enough a Gaussian) of an image's alpha;
// its color is black.
inline void blurAlpha(QImage &image, int r)
{
    const int w = image.width(), h = image.height();
    std::vector<int> a(size_t(w) * h), b(a.size());
    for (int y = 0; y < h; ++y) {
        const auto *line = reinterpret_cast<const QRgb *>(image.constScanLine(y));
        for (int x = 0; x < w; ++x)
            a[size_t(y) * w + x] = qAlpha(line[x]);
    }
    auto pass = [&](const std::vector<int> &from, std::vector<int> &to, int count, int length, int step, int stride) {
        for (int i = 0; i < count; ++i) {
            const size_t base = size_t(i) * stride;
            int sum = 0;
            for (int j = 0; j <= r && j < length; ++j)
                sum += from[base + size_t(j) * step];
            for (int j = 0; j < length; ++j) {
                to[base + size_t(j) * step] = sum / (2 * r + 1);
                if (j + r + 1 < length)
                    sum += from[base + size_t(j + r + 1) * step];
                if (j - r >= 0)
                    sum -= from[base + size_t(j - r) * step];
            }
        }
    };
    for (int i = 0; i < 3; ++i) {
        pass(a, b, h, w, 1, w);
        pass(b, a, w, h, w, 1);
    }
    for (int y = 0; y < h; ++y) {
        auto *line = reinterpret_cast<QRgb *>(image.scanLine(y));
        for (int x = 0; x < w; ++x)
            line[x] = qRgba(0, 0, 0, a[size_t(y) * w + x]);
    }
}

// Finder's thumbnail as an icon, box pixels square: fitted into 7/8 of it
// (56×42 pt for 4:3 photos, 42×56 pt for text pages at iconSize=64, measured
// live on macOS 27.3), corners rounded (5 pt of 64), 1 pt 25% white inner
// border, and soft all-round shadow (no hard bottom strip). Art with clear
// corners (an alpha channel) keeps its own shape, unframed.
inline QImage framed(const QImage &image, int box, bool page = false)
{
    Q_UNUSED(page);
    if (box <= 0)
        return {};
    QImage out(box, box, QImage::Format_ARGB32_Premultiplied);
    out.fill(Qt::transparent);
    if (image.isNull())
        return out;
    const int inner = box * 7 / 8;
    const QSize size = image.width() > inner || image.height() > inner ? image.size().scaled(inner, inner, Qt::KeepAspectRatio) : image.size();
    const QImage content = image.size() == size ? image : image.scaled(size, Qt::IgnoreAspectRatio, Qt::SmoothTransformation);
    const QRectF rect((box - size.width()) / 2.0, (box - size.height()) / 2.0, size.width(), size.height());
    QPainter painter(&out);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::SmoothPixmapTransform);
    bool clear = false;
    if (content.hasAlphaChannel())
        for (const QPoint corner : {QPoint(0, 0), QPoint(content.width() - 1, 0), QPoint(0, content.height() - 1),
                                    QPoint(content.width() - 1, content.height() - 1)})
            clear = clear || qAlpha(content.pixel(corner)) < 250;
    if (clear) {
        painter.drawImage(rect.topLeft(), content);
        return out;
    }
    const qreal radius = std::min(box * 10 / 128.0, std::min(rect.width(), rect.height()) / 4.0);
    // Soft all-round Gaussian shadow (+1 pt vertical offset, wide blur, no hard bottom band).
    QImage shadow(box, box, QImage::Format_ARGB32_Premultiplied);
    shadow.fill(Qt::transparent);
    {
        QPainter shade(&shadow);
        shade.setRenderHint(QPainter::Antialiasing);
        shade.setPen(Qt::NoPen);
        shade.setBrush(QColor(0, 0, 0, 62));
        shade.drawRoundedRect(rect.translated(0, box / 64.0), radius, radius);
    }
    blurAlpha(shadow, std::max(2, qRound(box / 26.0)));
    painter.drawImage(0, 0, shadow);
    const qreal stroke = std::max(1.0, box / 64.0);
    painter.setPen(QPen(QColor(0, 0, 0, 8), std::max(1.0, stroke * 0.5)));
    painter.setBrush(Qt::NoBrush);
    painter.drawRoundedRect(rect.adjusted(-0.5, -0.5, 0.5, 0.5), radius + 0.5, radius + 0.5);
    QPainterPath shape;
    shape.addRoundedRect(rect, radius, radius);
    painter.setClipPath(shape);
    painter.drawImage(rect, content);
    // 1 pt 25% white inner border (measured live on macOS 27.3 Photo.png: alpha 0.252)
    painter.setPen(QPen(QColor(255, 255, 255, 64), stroke * 2.0));
    painter.setBrush(Qt::NoBrush);
    painter.drawRoundedRect(rect, radius, radius);
    painter.setClipping(false);
    return out;
}

inline QImage lined(const QImage &image)
{
    if (image.isNull() || image.width() < 4 || image.height() < 4)
        return image;
    if (image.hasAlphaChannel())
        for (const QPoint corner : {QPoint(0, 0), QPoint(image.width() - 1, 0), QPoint(0, image.height() - 1),
                                    QPoint(image.width() - 1, image.height() - 1)})
            if (qAlpha(image.pixel(corner)) < 250)
                return image;
    QImage out = image.convertToFormat(QImage::Format_ARGB32_Premultiplied);
    QPainter painter(&out);
    painter.setPen(QPen(QColor(128, 128, 128, 110), 1));
    painter.setBrush(Qt::NoBrush);
    painter.drawRect(QRectF(0.5, 0.5, out.width() - 1, out.height() - 1));
    return out;
}

} // namespace ThumbFrame
