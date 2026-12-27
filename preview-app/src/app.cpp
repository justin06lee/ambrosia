#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "../../kit/placing.h"
#include "../../kit/recents.h"
#include "../../kit/resume.h"
#include "../../kit/alert.h"
#include "../../kit/share.h"
#include "../../kit/livetext.h"
#include "../../kit/wallpaper.h"
#include "edits.h"
#include "info.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QBuffer>
#include <QClipboard>
#include <QColorSpace>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QImageWriter>
#include <QPdfDocument>
#include <QSaveFile>
#include <QMimeData>
#include <QMimeDatabase>
#include <QPageLayout>
#include <QPageSize>
#include <QPainter>
#include <QPainterPath>
#include <QPolygonF>
#include <QPdfWriter>
#include <QPalette>
#include <QProcess>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTemporaryFile>
#include <QThreadPool>
#include <QTimer>
#include <QTransform>
#include <QUuid>
#include <QVector>

#include <cmath>
#include <cstdint>
#include <cstdio>
#include <vector>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    if (QClipboard *cb = QGuiApplication::clipboard())
        connect(cb, &QClipboard::dataChanged, this, &App::clipboardChanged);
}

App *App::create(QQmlEngine *engine, QJSEngine *)
{
    // Kept for what is raised from here (the alert of a failed export).
    s_instance->m_engine = engine;
    return s_instance;
}

bool App::dark() const
{
    if (!m_options.appearance.isEmpty())
        return m_options.appearance == QLatin1String("dark");
    return QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
}

QColor App::accent() const
{
    if (!m_options.appearance.isEmpty())
        return {};
    return QGuiApplication::palette().color(QPalette::Active, QPalette::Highlight);
}

QString App::highlightColor() const
{
    if (!m_options.appearance.isEmpty())
        return QStringLiteral("auto");
    return kitHighlightColor();
}

bool App::differentiateWithoutColor() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitDifferentiateWithoutColor();
}

bool App::reduceMotion() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceMotion();
}

bool App::increaseContrast() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitIncreaseContrast();
}

bool App::showBorders() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitShowBorders();
}

bool App::reduceTransparency() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceTransparency();
}

bool App::wallpaperTint() const
{
    return kitWallpaperTint();
}

QString App::wallpaperColor() const
{
    return kitWallpaperColor(dark());
}

bool App::showWindowTitleIcons() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitShowWindowTitleIcons();
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Preview: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (!window || m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // A second and a half later the pages have been drawn (they are drawn
    // off the main thread) and a search has gone through them.
    QTimer::singleShot(1500, window, [this, window] {
        window->grabWindow().save(m_options.grab);
        QGuiApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    if (!window)
        return;
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
}

void App::copy(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

bool App::clipboardHasImage() const
{
    const QClipboard *cb = QGuiApplication::clipboard();
    return cb && !cb->image().isNull();
}

bool App::newFromClipboard()
{
    const QClipboard *cb = QGuiApplication::clipboard();
    if (!cb)
        return false;
    const QImage img = cb->image();
    if (img.isNull())
        return false;
    QString tmpBase = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    if (tmpBase.isEmpty())
        tmpBase = QDir::tempPath();
    const QString dir = tmpBase + QStringLiteral("/ambrosia-preview-clipboard");
    if (!QDir().mkpath(dir))
        return false;
    QFile::setPermissions(dir, QFile::ReadOwner | QFile::WriteOwner | QFile::ExeOwner);
    QString path = dir + QStringLiteral("/Untitled.png");
    for (int n = 2; QFileInfo::exists(path) && n < 10000; ++n)
        path = QStringLiteral("%1/Untitled %2.png").arg(dir).arg(n);
    if (QFileInfo::exists(path) || !img.save(path, "PNG"))
        return false;
    Q_EMIT openRequested({QUrl::fromLocalFile(path).toString()});
    return true;
}

namespace
{
QPainterPath buildSelectionPath(const QRect &chosen, const QString &shape, const QVariantList &points)
{
    QPainterPath path;
    if (shape == QLatin1String("ellipse")) {
        path.addEllipse(QRectF(chosen));
    } else if (shape == QLatin1String("lasso") && points.size() >= 6) {
        QPolygonF poly;
        poly.reserve(points.size() / 2);
        for (int i = 0; i + 1 < points.size(); i += 2)
            poly.append(QPointF(points.at(i).toDouble(), points.at(i + 1).toDouble()));
        path.addPolygon(poly);
        path.closeSubpath();
    } else {
        path.addRect(QRectF(chosen));
    }
    return path;
}

QImage cropWithPath(const QImage &picture, const QRect &chosen, const QString &shape, const QVariantList &points)
{
    if (chosen.isEmpty())
        return {};
    if (shape != QLatin1String("ellipse") && shape != QLatin1String("lasso"))
        return picture.copy(chosen);
    const QPainterPath path = buildSelectionPath(chosen, shape, points);
    if (path.isEmpty())
        return picture.copy(chosen);
    QImage out(chosen.size(), QImage::Format_ARGB32);
    out.fill(Qt::transparent);
    out.setColorSpace(picture.colorSpace());
    out.setDotsPerMeterX(picture.dotsPerMeterX());
    out.setDotsPerMeterY(picture.dotsPerMeterY());
    QPainter p(&out);
    p.setRenderHint(QPainter::Antialiasing, true);
    p.setClipPath(path.translated(-chosen.topLeft()));
    p.drawImage(0, 0, picture.copy(chosen));
    p.end();
    return out;
}

QImage clearWithPath(const QImage &picture, const QRect &chosen, bool inverted, const QString &shape, const QVariantList &points)
{
    if (chosen.isEmpty())
        return {};
    const QPainterPath sel = buildSelectionPath(chosen, shape, points);
    if (sel.isEmpty())
        return {};
    QImage out = picture.convertToFormat(QImage::Format_ARGB32);
    out.setColorSpace(picture.colorSpace());
    out.setDotsPerMeterX(picture.dotsPerMeterX());
    out.setDotsPerMeterY(picture.dotsPerMeterY());
    QPainter p(&out);
    p.setRenderHint(QPainter::Antialiasing, shape != QLatin1String("rect"));
    p.setCompositionMode(QPainter::CompositionMode_Clear);
    if (!inverted) {
        p.fillPath(sel, Qt::transparent);
    } else {
        QPainterPath full;
        full.addRect(QRectF(out.rect()));
        p.fillPath(full.subtracted(sel), Qt::transparent);
    }
    p.end();
    return out;
}
} // namespace

void App::copyPicture(const QUrl &file, int quarterTurns, const QRectF &part, bool inverted, const QString &shape, const QVariantList &points)
{
    QImage picture = Edits::read(file.toLocalFile());
    if (picture.isNull())
        return;
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QRect chosen = part.toAlignedRect().intersected(picture.rect());
    if (!part.isEmpty() && !chosen.isEmpty()) {
        if (!inverted)
            picture = cropWithPath(picture, chosen, shape, points);
        else
            picture = clearWithPath(picture, chosen, false, shape, points);
    }
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setImage(picture);
}

bool App::clearSelection(const QUrl &file, int quarterTurns, const QRectF &part, bool inverted, const QString &shape, const QVariantList &points)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        const QRect chosen = part.toAlignedRect().intersected(picture.rect());
        return clearWithPath(picture, chosen, inverted, shape, points);
    });
}

namespace
{
QImage applyInstantAlpha(const QImage &picture, int seedX, int seedY, int tolerance)
{
    if (picture.isNull())
        return {};
    const int w = picture.width(), h = picture.height();
    if (seedX < 0 || seedY < 0 || seedX >= w || seedY >= h)
        return {};

    QImage out = picture.convertToFormat(QImage::Format_ARGB32);
    out.setColorSpace(picture.colorSpace());
    out.setDotsPerMeterX(picture.dotsPerMeterX());
    out.setDotsPerMeterY(picture.dotsPerMeterY());

    const QRgb seed = out.pixel(seedX, seedY);
    if (qAlpha(seed) == 0)
        return {};
    const int sr = qRed(seed), sg = qGreen(seed), sb = qBlue(seed);
    const int tol = qBound(1, tolerance, 255);
    // Max RGB Euclidean distance is sqrt(3 * 255^2) ~= 441.67; map tol [1..255] linearly.
    const double maxDist = double(tol) * 1.73205;
    const double maxDistSq = maxDist * maxDist;
    const double featherDist = maxDist * 1.18;
    const double featherDistSq = featherDist * featherDist;

    std::vector<uint8_t> visited(size_t(w) * size_t(h), 0);
    std::vector<int> queue;
    queue.reserve(size_t(w) * size_t(h) / 8);

    const int start = seedY * w + seedX;
    visited[start] = 1;
    queue.push_back(start);

    size_t head = 0;
    int removed = 0;
    const int dx[4] = { 1, -1, 0, 0 };
    const int dy[4] = { 0, 0, 1, -1 };

    while (head < queue.size()) {
        const int idx = queue[head++];
        const int x = idx % w;
        const int y = idx / w;
        QRgb *row = reinterpret_cast<QRgb *>(out.scanLine(y));
        row[x] = qRgba(0, 0, 0, 0);
        ++removed;

        for (int k = 0; k < 4; ++k) {
            const int nx = x + dx[k];
            const int ny = y + dy[k];
            if (nx < 0 || ny < 0 || nx >= w || ny >= h)
                continue;
            const int nidx = ny * w + nx;
            if (visited[nidx])
                continue;
            QRgb *nrow = reinterpret_cast<QRgb *>(out.scanLine(ny));
            const QRgb px = nrow[nx];
            if (qAlpha(px) == 0) {
                visited[nidx] = 1;
                continue;
            }
            const double dr = double(qRed(px) - sr);
            const double dg = double(qGreen(px) - sg);
            const double db = double(qBlue(px) - sb);
            const double d2 = dr * dr + dg * dg + db * db;
            if (d2 <= maxDistSq) {
                visited[nidx] = 1;
                queue.push_back(nidx);
            } else if (d2 <= featherDistSq) {
                visited[nidx] = 1;
                const double t = (std::sqrt(d2) - maxDist) / qMax(1.0, featherDist - maxDist);
                const int newAlpha = qBound(0, int(std::lround(qAlpha(px) * t)), 255);
                nrow[nx] = qRgba(qRed(px), qGreen(px), qBlue(px), newAlpha);
            }
        }
    }
    return removed > 0 ? out : QImage();
}
}

bool App::instantAlpha(const QUrl &file, int quarterTurns, int seedX, int seedY, int tolerance)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        return applyInstantAlpha(picture, seedX, seedY, tolerance);
    });
}

// One of Tools' changes: the picture as it stands, turned as it shows,
// changed, and kept as the changed one.
bool App::change(const QUrl &file, int quarterTurns, const std::function<QImage(const QImage &)> &how)
{
    const QString path = file.toLocalFile();
    QImage picture = Edits::read(path);
    if (picture.isNull())
        return false;
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QImage changed = how(picture);
    if (changed.isNull())
        return false;
    Edits::set(path, changed);
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

bool App::crop(const QUrl &file, int quarterTurns, const QRectF &part, const QString &shape, const QVariantList &points)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        const QRect chosen = part.toAlignedRect().intersected(picture.rect());
        return cropWithPath(picture, chosen, shape, points);
    });
}

bool App::resize(const QUrl &file, int quarterTurns, int width, int height, double dpi, bool resample)
{
    if (resample && (width < 1 || height < 1 || width > 30000 || height > 30000))
        return false;
    return change(file, quarterTurns, [&](const QImage &picture) {
        QImage sized = resample
            ? picture.scaled(width, height, Qt::IgnoreAspectRatio, Qt::SmoothTransformation)
            : picture.copy();
        sized.setColorSpace(picture.colorSpace());
        if (dpi > 0.0) {
            const int dpm = qMax(1, qRound(dpi / 0.0254));
            sized.setDotsPerMeterX(dpm);
            sized.setDotsPerMeterY(dpm);
        } else {
            sized.setDotsPerMeterX(picture.dotsPerMeterX());
            sized.setDotsPerMeterY(picture.dotsPerMeterY());
        }
        return sized;
    });
}

int App::imageDpi(const QUrl &file) const
{
    const QImage picture = Edits::read(file.toLocalFile());
    if (picture.isNull() || picture.dotsPerMeterX() <= 0)
        return 72;
    return qMax(1, qRound(picture.dotsPerMeterX() * 0.0254));
}

qint64 App::fileSize(const QUrl &file) const
{
    if (!file.isLocalFile())
        return 0;
    const QFileInfo fi(file.toLocalFile());
    return fi.exists() ? fi.size() : 0;
}

QString App::fileStamp(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (path.isEmpty())
        return {};
    const QFileInfo fi(path);
    if (!fi.exists())
        return QStringLiteral("missing");
    QCryptographicHash hash(QCryptographicHash::Sha256);
    if (fi.isFile() && fi.size() <= (32 << 20)) {
        QFile f(path);
        if (f.open(QIODevice::ReadOnly))
            hash.addData(f.read(32 << 20));
    }
    return QStringLiteral("%1:%2:%3")
        .arg(fi.lastModified().toMSecsSinceEpoch())
        .arg(fi.size())
        .arg(QString::fromLatin1(hash.result().toHex().left(16)));
}

bool App::flip(const QUrl &file, int quarterTurns, bool sideways)
{
    return change(file, quarterTurns, [&](const QImage &picture) {
        return picture.transformed(QTransform().scale(sideways ? -1 : 1, sideways ? 1 : -1));
    });
}

namespace {
QImage extractSubjectCutout(const QImage &src)
{
    QImage img = src.convertToFormat(QImage::Format_ARGB32);
    img.setDotsPerMeterX(src.dotsPerMeterX());
    img.setDotsPerMeterY(src.dotsPerMeterY());
    if (src.colorSpace().isValid())
        img.setColorSpace(src.colorSpace());
    const int w = img.width(), h = img.height();
    if (w < 2 || h < 2)
        return img;

    double sumR = 0, sumG = 0, sumB = 0;
    int borderCount = 0;
    auto samplePixel = [&](int x, int y) {
        const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
        if (qAlpha(px) < 16)
            return;
        sumR += qRed(px);
        sumG += qGreen(px);
        sumB += qBlue(px);
        ++borderCount;
    };
    const int stepX = qMax(1, w / 64), stepY = qMax(1, h / 64);
    for (int x = 0; x < w; x += stepX) {
        samplePixel(x, 0);
        samplePixel(x, h - 1);
    }
    for (int y = 0; y < h; y += stepY) {
        samplePixel(0, y);
        samplePixel(w - 1, y);
    }
    if (borderCount == 0)
        return img;
    const double bgR = sumR / borderCount, bgG = sumG / borderCount, bgB = sumB / borderCount;

    auto colorDistSq = [](int r1, int g1, int b1, double r2, double g2, double b2) {
        const double dr = r1 - r2, dg = g1 - g2, db = b1 - b2;
        return 0.299 * dr * dr + 0.587 * dg * dg + 0.114 * db * db;
    };

    const double hardThreshSq = 38.0 * 38.0;
    const double stepThreshSq = 20.0 * 20.0;
    QVector<quint8> bg(w * h, 0);
    QVector<int> queue;
    queue.reserve(w * 4 + h * 4);

    auto trySeed = [&](int x, int y) {
        const int idx = y * w + x;
        if (bg[idx])
            return;
        const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
        if (qAlpha(px) < 16 || colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB) <= hardThreshSq) {
            bg[idx] = 1;
            queue.append(idx);
        }
    };
    for (int x = 0; x < w; ++x) {
        trySeed(x, 0);
        trySeed(x, h - 1);
    }
    for (int y = 1; y < h - 1; ++y) {
        trySeed(0, y);
        trySeed(w - 1, y);
    }

    const int dx[4] = {-1, 1, 0, 0};
    const int dy[4] = {0, 0, -1, 1};
    for (int head = 0; head < queue.size(); ++head) {
        const int cur = queue[head];
        const int cx = cur % w, cy = cur / w;
        const QRgb cpx = reinterpret_cast<const QRgb *>(img.constScanLine(cy))[cx];
        const int cr = qRed(cpx), cg = qGreen(cpx), cb = qBlue(cpx);
        for (int k = 0; k < 4; ++k) {
            const int nx = cx + dx[k], ny = cy + dy[k];
            if (nx < 0 || nx >= w || ny < 0 || ny >= h)
                continue;
            const int nidx = ny * w + nx;
            if (bg[nidx])
                continue;
            const QRgb npx = reinterpret_cast<const QRgb *>(img.constScanLine(ny))[nx];
            if (qAlpha(npx) < 16
                || (colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), bgR, bgG, bgB) <= hardThreshSq
                    && colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), cr, cg, cb) <= stepThreshSq)) {
                bg[nidx] = 1;
                queue.append(nidx);
            }
        }
    }

    const double softMaxSq = 58.0 * 58.0;
    for (int y = 0; y < h; ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const int idx = y * w + x;
            if (bg[idx]) {
                line[x] = qRgba(0, 0, 0, 0);
                continue;
            }
            bool touchesBg = false;
            for (int k = 0; k < 4; ++k) {
                const int nx = x + dx[k], ny = y + dy[k];
                if (nx >= 0 && nx < w && ny >= 0 && ny < h && bg[ny * w + nx]) {
                    touchesBg = true;
                    break;
                }
            }
            if (touchesBg) {
                const QRgb px = line[x];
                const double d2 = colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB);
                if (d2 < softMaxSq) {
                    const double frac = qBound(0.0, (d2 - hardThreshSq) / (softMaxSq - hardThreshSq), 1.0);
                    line[x] = qRgba(qRed(px), qGreen(px), qBlue(px), int(qAlpha(px) * frac));
                }
            }
        }
    }
    return img;
}
} // namespace

bool App::removeBackground(const QUrl &file, int quarterTurns)
{
    return change(file, quarterTurns, [](const QImage &src) {
        return extractSubjectCutout(src);
    });
}

bool App::copySubject(const QUrl &file, int quarterTurns)
{
    QImage src = Edits::read(file.toLocalFile());
    if (src.isNull())
        return false;
    if (quarterTurns % 4 != 0)
        src = src.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    QImage cutout = extractSubjectCutout(src);
    if (cutout.isNull())
        return false;

    const int w = cutout.width(), h = cutout.height();
    int minX = w, minY = h, maxX = -1, maxY = -1;
    for (int y = 0; y < h; ++y) {
        const QRgb *line = reinterpret_cast<const QRgb *>(cutout.constScanLine(y));
        for (int x = 0; x < w; ++x) {
            if (qAlpha(line[x]) > 8) {
                if (x < minX) minX = x;
                if (x > maxX) maxX = x;
                if (y < minY) minY = y;
                if (y > maxY) maxY = y;
            }
        }
    }
    if (maxX >= minX && maxY >= minY)
        cutout = cutout.copy(minX, minY, maxX - minX + 1, maxY - minY + 1);

    auto *mime = new QMimeData;
    mime->setImageData(cutout);
    QByteArray png;
    QBuffer buf(&png);
    if (buf.open(QIODevice::WriteOnly) && cutout.save(&buf, "PNG"))
        mime->setData(QStringLiteral("image/png"), png);
    if (QClipboard *cb = QGuiApplication::clipboard()) {
        cb->setMimeData(mime);
        return true;
    }
    delete mime;
    return false;
}

QString App::copyLiveText(const QUrl &file, int quarterTurns)
{
    QImage src = Edits::read(file.toLocalFile());
    if (src.isNull())
        return {};
    if (quarterTurns % 4 != 0)
        src = src.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QString text = kitExtractLiveText(src);
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
    return text;
}

namespace {
QImage applyColorAdjustments(const QImage &source, const QVariantMap &params)
{
    QImage img = source.convertToFormat(QImage::Format_ARGB32);
    img.setDotsPerMeterX(source.dotsPerMeterX());
    img.setDotsPerMeterY(source.dotsPerMeterY());
    img.setColorSpace(source.colorSpace());

    const auto num = [&](const char *k, double def) {
        const auto it = params.constFind(QLatin1String(k));
        return it == params.constEnd() ? def : it.value().toDouble();
    };
    const double exposure = qBound(-2.0, num("exposure", 0.0), 2.0);
    const double contrast = qBound(-1.0, num("contrast", 0.0), 1.0);
    const double highlights = qBound(-1.0, num("highlights", -1.0), -0.3);
    const double shadows = qBound(0.0, num("shadows", 0.0), 1.0);
    const double saturation = qBound(0.0, num("saturation", 1.0), 2.0);
    const double temperature = qBound(3500.0, num("temperature", 5000.0), 6500.0);
    const double tint = qBound(-150.0, num("tint", 0.0), 150.0);
    const double sepia = qBound(0.0, num("sepia", 0.0), 1.0);
    const double sharpness = qBound(-1.0, num("sharpness", 0.0), 1.0);
    const double levelLow = qBound(0.0, num("levelLow", 0.0), 0.95);
    const double levelHigh = qBound(levelLow + 0.02, num("levelHigh", 1.0), 1.0);
    const double levelMid = qBound(0.05, num("levelMid", 0.5), 0.95);

    const double expGain = std::pow(2.0, exposure * 0.85);
    const double conGain = 1.0 + contrast * 0.9;
    const double hlPull = (highlights + 1.0) / 0.7; // 0..1
    const double tempShift = (temperature - 5000.0) / 1500.0; // -1..1
    const double tintShift = tint / 150.0; // -1..1
    const double gamma = std::log(0.5) / std::log(levelMid);
    const double lvlSpan = levelHigh - levelLow;

    const int w = img.width(), h = img.height();
    for (int y = 0; y < h; ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const QRgb px = line[x];
            double r = qRed(px) / 255.0;
            double g = qGreen(px) / 255.0;
            double b = qBlue(px) / 255.0;

            // Levels (black point, white point, midtone gamma)
            if (levelLow > 0.0005 || levelHigh < 0.9995 || std::abs(levelMid - 0.5) > 0.001) {
                r = std::pow(qBound(0.0, (r - levelLow) / lvlSpan, 1.0), gamma);
                g = std::pow(qBound(0.0, (g - levelLow) / lvlSpan, 1.0), gamma);
                b = std::pow(qBound(0.0, (b - levelLow) / lvlSpan, 1.0), gamma);
            }
            // Exposure
            if (std::abs(exposure) > 0.001) {
                r *= expGain;
                g *= expGain;
                b *= expGain;
            }
            // Highlights & Shadows
            if (hlPull > 0.001 || shadows > 0.001) {
                const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
                double delta = 0.0;
                if (hlPull > 0.001 && luma > 0.5)
                    delta -= hlPull * 0.35 * (luma - 0.5) * 2.0;
                if (shadows > 0.001 && luma < 0.5)
                    delta += shadows * 0.35 * (0.5 - luma) * 2.0;
                r += delta;
                g += delta;
                b += delta;
            }
            // Contrast around 0.5 pivot
            if (std::abs(contrast) > 0.001) {
                r = (r - 0.5) * conGain + 0.5;
                g = (g - 0.5) * conGain + 0.5;
                b = (b - 0.5) * conGain + 0.5;
            }
            // Temperature & Tint white balance
            if (std::abs(tempShift) > 0.001) {
                r *= (1.0 + tempShift * 0.16);
                b *= (1.0 - tempShift * 0.16);
            }
            if (std::abs(tintShift) > 0.001) {
                g *= (1.0 - tintShift * 0.14);
                r *= (1.0 + tintShift * 0.05);
                b *= (1.0 + tintShift * 0.05);
            }
            // Saturation
            if (std::abs(saturation - 1.0) > 0.001) {
                const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
                r = luma + (r - luma) * saturation;
                g = luma + (g - luma) * saturation;
                b = luma + (b - luma) * saturation;
            }
            // Sepia tone blend
            if (sepia > 0.001) {
                const double sr = r * 0.393 + g * 0.769 + b * 0.189;
                const double sg = r * 0.349 + g * 0.686 + b * 0.168;
                const double sb = r * 0.272 + g * 0.534 + b * 0.131;
                r = r + (sr - r) * sepia;
                g = g + (sg - g) * sepia;
                b = b + (sb - b) * sepia;
            }
            line[x] = qRgba(int(std::lround(qBound(0.0, r, 1.0) * 255.0)),
                            int(std::lround(qBound(0.0, g, 1.0) * 255.0)),
                            int(std::lround(qBound(0.0, b, 1.0) * 255.0)),
                            qAlpha(px));
        }
    }

    // 3x3 unsharp mask (sharpness > 0) or soft blur (sharpness < 0)
    if (std::abs(sharpness) > 0.01 && w >= 3 && h >= 3) {
        const QImage copy = img.copy();
        const double amt = sharpness * 0.85;
        for (int y = 1; y < h - 1; ++y) {
            const QRgb *prev = reinterpret_cast<const QRgb *>(copy.constScanLine(y - 1));
            const QRgb *curr = reinterpret_cast<const QRgb *>(copy.constScanLine(y));
            const QRgb *next = reinterpret_cast<const QRgb *>(copy.constScanLine(y + 1));
            QRgb *dst = reinterpret_cast<QRgb *>(img.scanLine(y));
            for (int x = 1; x < w - 1; ++x) {
                auto ch = [&](int (*fn)(QRgb)) {
                    const double avg = (fn(prev[x - 1]) + fn(prev[x]) + fn(prev[x + 1])
                                      + fn(curr[x - 1]) + fn(curr[x]) + fn(curr[x + 1])
                                      + fn(next[x - 1]) + fn(next[x]) + fn(next[x + 1])) / 9.0;
                    const double c = fn(curr[x]);
                    return qBound(0, int(std::lround(c + (c - avg) * amt)), 255);
                };
                dst[x] = qRgba(ch(qRed), ch(qGreen), ch(qBlue), qAlpha(curr[x]));
            }
        }
    }
    return img;
}
} // namespace

bool App::adjustColor(const QUrl &file, int quarterTurns, const QVariantMap &params, bool commitStep)
{
    const QString path = file.toLocalFile();
    QImage base = Edits::readBase(path, commitStep);
    if (base.isNull())
        return false;
    if (quarterTurns % 4 != 0)
        base = base.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    const QImage adjusted = applyColorAdjustments(base, params);
    if (adjusted.isNull())
        return false;
    if (commitStep) {
        Edits::set(path, adjusted);
        // Preserve the unmodified pre-session base so repeated drags never compound.
        Edits::keepBase(path, base);
    } else {
        Edits::previewReplace(path, adjusted);
    }
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

QVariantMap App::colorHistogram(const QUrl &file) const
{
    const QString path = file.toLocalFile();
    const QImage src = Edits::read(path);
    if (src.isNull())
        return {};
    // Downscale large images to <= 256px for instant sub-millisecond histogram updates.
    const QImage small = (src.width() > 256 || src.height() > 256)
        ? src.scaled(256, 256, Qt::KeepAspectRatio, Qt::FastTransformation).convertToFormat(QImage::Format_ARGB32)
        : src.convertToFormat(QImage::Format_ARGB32);
    constexpr int Bins = 64;
    double r[Bins] = {}, g[Bins] = {}, b[Bins] = {};
    double peak = 1.0;
    for (int y = 0; y < small.height(); ++y) {
        const QRgb *line = reinterpret_cast<const QRgb *>(small.constScanLine(y));
        for (int x = 0; x < small.width(); ++x) {
            const QRgb px = line[x];
            if (qAlpha(px) == 0)
                continue;
            const int ri = qRed(px) >> 2, gi = qGreen(px) >> 2, bi = qBlue(px) >> 2;
            r[ri] += 1.0; g[gi] += 1.0; b[bi] += 1.0;
            peak = std::max({peak, r[ri], g[gi], b[bi]});
        }
    }
    QVariantList rv, gv, bv;
    rv.reserve(Bins); gv.reserve(Bins); bv.reserve(Bins);
    for (int i = 0; i < Bins; ++i) {
        rv.append(r[i] / peak);
        gv.append(g[i] / peak);
        bv.append(b[i] / peak);
    }
    return {{QStringLiteral("r"), rv}, {QStringLiteral("g"), gv}, {QStringLiteral("b"), bv}};
}

namespace {
QColorSpace colorSpaceForProfile(const QString &name, bool *wantGray = nullptr)
{
    if (wantGray)
        *wantGray = false;
    const QString key = name.trimmed();
    QColorSpace cs;
    if (key.isEmpty() || key == QLatin1String("Existing Profile in Image"))
        return {};
    if (key.startsWith(QLatin1String("sRGB"))) {
        cs = QColorSpace(QColorSpace::SRgb);
    } else if (key.startsWith(QLatin1String("Display P3"))) {
        cs = QColorSpace(QColorSpace::DisplayP3);
    } else if (key.startsWith(QLatin1String("Adobe RGB"))) {
        cs = QColorSpace(QColorSpace::AdobeRgb);
    } else if (key.startsWith(QLatin1String("ACES CG"))) {
        // ACEScg AP1 wide-gamut primaries (spectral-locus clamped for Qt QColorSpace validation) + D60, linear
        cs = QColorSpace(QPointF(0.32168, 0.33767),
                         QPointF(0.708, 0.292),
                         QPointF(0.165, 0.830),
                         QPointF(0.128, 0.044),
                         QColorSpace::TransferFunction::Linear);
    } else if (key.startsWith(QLatin1String("Generic RGB"))) {
        cs = QColorSpace(QColorSpace::Primaries::SRgb, QColorSpace::TransferFunction::Gamma, 1.8f);
    } else if (key.startsWith(QLatin1String("Generic Gray"))) {
        if (wantGray)
            *wantGray = true;
        cs = QColorSpace(QPointF(0.3127, 0.3290), QColorSpace::TransferFunction::Gamma, 2.2f);
    } else if (key.startsWith(QLatin1String("ITU-R BT.2020"))) {
        cs = QColorSpace(QColorSpace::Bt2020);
    } else if (key.startsWith(QLatin1String("Generic CMYK"))) {
        // Tag RGB representation with wide AdobeRGB gamut while keeping the requested profile description.
        cs = QColorSpace(QColorSpace::AdobeRgb);
    } else {
        cs = QColorSpace(QColorSpace::SRgb);
    }
    if (cs.isValid())
        cs.setDescription(key);
    return cs;
}
} // namespace

bool App::assignProfile(const QUrl &file, int quarterTurns, const QString &profileName)
{
    bool wantGray = false;
    const QColorSpace target = colorSpaceForProfile(profileName, &wantGray);
    if (!target.isValid())
        return false;
    return change(file, quarterTurns, [&](const QImage &picture) {
        QImage out = wantGray ? picture.convertToFormat(QImage::Format_Grayscale8) : picture.copy();
        out.setDotsPerMeterX(picture.dotsPerMeterX());
        out.setDotsPerMeterY(picture.dotsPerMeterY());
        // Assigning a profile re-tags the pixel interpretation (like macOS Preview Tools ▸ Assign Profile…)
        // and embeds the ICC profile on Save/Export.
        out.setColorSpace(target);
        return out;
    });
}

QString App::colorProfile(const QUrl &file) const
{
    const QImage picture = Edits::read(file.toLocalFile());
    if (picture.isNull() || !picture.colorSpace().isValid())
        return QStringLiteral("Existing Profile in Image");
    const QString desc = picture.colorSpace().description().trimmed();
    return desc.isEmpty() ? QStringLiteral("Existing Profile in Image") : desc;
}

bool App::draw(const QUrl &file, int quarterTurns, const QVariantList &marks, const QString &family)
{
    if (marks.isEmpty())
        return false;
    return change(file, quarterTurns, [&](const QImage &picture) {
        // (A painter needs a picture of whole colors: one of a palette,
        // or of grays alone, becomes one.)
        QImage drawn = picture.convertToFormat(picture.hasAlphaChannel() ? QImage::Format_ARGB32_Premultiplied : QImage::Format_RGB32);
        drawn.setDotsPerMeterX(picture.dotsPerMeterX());
        drawn.setDotsPerMeterY(picture.dotsPerMeterY());
        drawn.setColorSpace(picture.colorSpace());
        QPainter painter(&drawn);
        painter.setRenderHints(QPainter::Antialiasing | QPainter::TextAntialiasing | QPainter::SmoothPixmapTransform);
        for (const QVariant &each : marks) {
            const QVariantMap mark = each.toMap();
            const QString kind = mark.value(QStringLiteral("kind")).toString();
            const QColor color(mark.value(QStringLiteral("color")).toString());
            const qreal width = mark.value(QStringLiteral("width")).toDouble();
            const QString dash = mark.value(QStringLiteral("dash"), QStringLiteral("solid")).toString();
            const auto number = [&mark](const char *key) { return mark.value(QLatin1String(key)).toDouble(); };
            QPen pen(color, width, Qt::SolidLine, Qt::RoundCap, kind == QLatin1String("rect") ? Qt::MiterJoin : Qt::RoundJoin);
            if (dash == QLatin1String("dashed")) {
                pen.setStyle(Qt::CustomDashLine);
                pen.setDashPattern({4.0, 3.0});
            } else if (dash == QLatin1String("dotted")) {
                pen.setStyle(Qt::CustomDashLine);
                pen.setDashPattern({1.0, 3.0});
            }
            painter.setPen(pen);
            painter.setBrush(Qt::NoBrush);
            if (kind == QLatin1String("line") || kind == QLatin1String("arrow")) {
                const QString ends = mark.contains(QStringLiteral("ends"))
                    ? mark.value(QStringLiteral("ends")).toString()
                    : (kind == QLatin1String("arrow") ? QStringLiteral("end") : QStringLiteral("none"));
                const QPointF from(number("x1"), number("y1")), tip(number("x2"), number("y2"));
                const qreal length = qMax(1.0, std::hypot(tip.x() - from.x(), tip.y() - from.y()));
                const QPointF unit = (tip - from) / length;
                const qreal reach = qMin(width * 4 + 6, length), half = reach * 0.45;
                const QPointF across(-unit.y(), unit.x());
                const bool headEnd = (ends == QLatin1String("end") || ends == QLatin1String("both"));
                const bool headStart = (ends == QLatin1String("both"));
                const QPointF p0 = headStart ? from + unit * reach * 0.8 : from;
                const QPointF p1 = headEnd ? tip - unit * reach * 0.8 : tip;
                painter.drawLine(p0, p1);
                if (headEnd || headStart) {
                    painter.setPen(Qt::NoPen);
                    painter.setBrush(color);
                    if (headEnd) {
                        const QPointF back = tip - unit * reach;
                        painter.drawPolygon(QPolygonF({tip, back + across * half, back - across * half}));
                    }
                    if (headStart) {
                        const QPointF back = from + unit * reach;
                        painter.drawPolygon(QPolygonF({from, back - across * half, back + across * half}));
                    }
                }
            } else if (kind == QLatin1String("rect") || kind == QLatin1String("round") || kind == QLatin1String("oval")
                       || kind == QLatin1String("star") || kind == QLatin1String("polygon") || kind == QLatin1String("bubble")) {
                const QRectF box(number("x"), number("y"), number("w"), number("h"));
                const QString fill = mark.value(QStringLiteral("fill")).toString();
                if (!fill.isEmpty())
                    painter.setBrush(QColor(fill));
                if (kind == QLatin1String("oval")) {
                    painter.drawEllipse(box);
                } else if (kind == QLatin1String("round")) {
                    const qreal radius = qMin(box.width(), box.height()) * 0.2;
                    painter.drawRoundedRect(box, radius, radius);
                } else if (kind == QLatin1String("star")) {
                    QPolygonF poly;
                    constexpr double kPi = 3.14159265358979323846;
                    const QPointF c = box.center();
                    const qreal rx = box.width() * 0.5, ry = box.height() * 0.5;
                    for (int i = 0; i < 10; ++i) {
                        const qreal ang = -kPi / 2.0 + (i * kPi) / 5.0;
                        const qreal s = (i % 2 == 0) ? 1.0 : 0.4;
                        poly << QPointF(c.x() + std::cos(ang) * rx * s, c.y() + std::sin(ang) * ry * s);
                    }
                    painter.drawPolygon(poly);
                } else if (kind == QLatin1String("polygon")) {
                    QPolygonF poly;
                    constexpr double kPi = 3.14159265358979323846;
                    const QPointF c = box.center();
                    const qreal rx = box.width() * 0.5, ry = box.height() * 0.5;
                    for (int i = 0; i < 6; ++i) {
                        const qreal ang = -kPi / 2.0 + (i * kPi) / 3.0;
                        poly << QPointF(c.x() + std::cos(ang) * rx, c.y() + std::sin(ang) * ry);
                    }
                    painter.drawPolygon(poly);
                } else if (kind == QLatin1String("bubble")) {
                    const qreal bodyH = box.height() * 0.78;
                    const qreal r = qMin(box.width(), bodyH) * 0.18;
                    const qreal x0 = box.left(), y0 = box.top(), x1 = box.right(), y1 = box.top() + bodyH;
                    QPainterPath path;
                    path.moveTo(x0 + r, y0);
                    path.lineTo(x1 - r, y0);
                    path.quadTo(x1, y0, x1, y0 + r);
                    path.lineTo(x1, y1 - r);
                    path.quadTo(x1, y1, x1 - r, y1);
                    path.lineTo(x0 + box.width() * 0.38, y1);
                    path.lineTo(x0 + box.width() * 0.14, box.bottom());
                    path.lineTo(x0 + box.width() * 0.22, y1);
                    path.lineTo(x0 + r, y1);
                    path.quadTo(x0, y1, x0, y1 - r);
                    path.lineTo(x0, y0 + r);
                    path.quadTo(x0, y0, x0 + r, y0);
                    path.closeSubpath();
                    painter.drawPath(path);
                } else {
                    painter.drawRect(box);
                }
            } else if (kind == QLatin1String("mask")) {
                const QRectF box(number("x"), number("y"), number("w"), number("h"));
                QPainterPath outer;
                outer.addRect(drawn.rect());
                QPainterPath hole;
                hole.addRect(box);
                painter.setPen(Qt::NoPen);
                painter.setBrush(QColor(0, 0, 0, 115));
                painter.drawPath(outer.subtracted(hole));
                painter.setPen(QPen(Qt::white, 1.5));
                painter.setBrush(Qt::NoBrush);
                painter.drawRect(box);
            } else if (kind == QLatin1String("loupe")) {
                const QRectF box(number("x"), number("y"), number("w"), number("h"));
                const qreal factor = qBound(1.25, mark.value(QStringLiteral("zoom"), 2.0).toDouble(), 4.0);
                const QRectF src(box.center().x() - box.width() / (2.0 * factor),
                                 box.center().y() - box.height() / (2.0 * factor),
                                 box.width() / factor,
                                 box.height() / factor);
                painter.save();
                QPainterPath clip;
                clip.addEllipse(box);
                painter.setClipPath(clip);
                painter.drawImage(box, picture, src);
                painter.restore();
                painter.setPen(QPen(color, width));
                painter.setBrush(Qt::NoBrush);
                painter.drawEllipse(box);
            } else if (kind == QLatin1String("signature")) {
                const QRectF box(number("x"), number("y"), number("w"), number("h"));
                const QVariantList strokes = mark.value(QStringLiteral("strokes")).toList();
                for (const QVariant &sv : strokes) {
                    const QVariantList pts = sv.toList();
                    const int count = pts.size() / 2;
                    if (count < 1)
                        continue;
                    auto pt = [&](int idx) {
                        return QPointF(box.left() + pts.value(2 * idx).toDouble() * box.width(),
                                       box.top() + pts.value(2 * idx + 1).toDouble() * box.height());
                    };
                    QPainterPath path(pt(0));
                    if (count == 1)
                        path.lineTo(pt(0) + QPointF(0.01, 0));
                    for (int n = 1; n + 1 < count; ++n)
                        path.quadTo(pt(n), (pt(n) + pt(n + 1)) / 2.0);
                    if (count > 1)
                        path.lineTo(pt(count - 1));
                    painter.drawPath(path);
                }
            } else if (kind == QLatin1String("sketch")) {
                // Through its points' midpoints, as markup.mjs outline().
                const QVariantList points = mark.value(QStringLiteral("points")).toList();
                const auto at = [&points](int n) { return QPointF(points.value(2 * n).toDouble(), points.value(2 * n + 1).toDouble()); };
                const int count = points.size() / 2;
                if (count < 1)
                    continue;
                QPainterPath path(at(0));
                if (count == 1)
                    path.lineTo(at(0) + QPointF(0.01, 0));
                for (int n = 1; n + 1 < count; ++n)
                    path.quadTo(at(n), (at(n) + at(n + 1)) / 2);
                if (count > 1)
                    path.lineTo(at(count - 1));
                painter.drawPath(path);
            } else if (kind == QLatin1String("text")) {
                const QString fontKind = mark.value(QStringLiteral("font"), QStringLiteral("sans")).toString();
                QFont font(fontKind == QLatin1String("serif") ? QStringLiteral("Georgia")
                         : fontKind == QLatin1String("mono")  ? QStringLiteral("monospace")
                         : family);
                font.setPixelSize(qMax(1, qRound(number("size"))));
                font.setBold(mark.value(QStringLiteral("bold"), false).toBool());
                font.setItalic(mark.value(QStringLiteral("italic"), false).toBool());
                font.setUnderline(mark.value(QStringLiteral("underline"), false).toBool());
                painter.setFont(font);
                QTextOption wrap;
                wrap.setWrapMode(QTextOption::WrapAtWordBoundaryOrAnywhere);
                const QString align = mark.value(QStringLiteral("align"), QStringLiteral("left")).toString();
                wrap.setAlignment(align == QLatin1String("center")  ? Qt::AlignHCenter
                                : align == QLatin1String("right")   ? Qt::AlignRight
                                : align == QLatin1String("justify") ? Qt::AlignJustify
                                : Qt::AlignLeft);
                painter.drawText(QRectF(number("x"), number("y"), number("w"), 1e6), mark.value(QStringLiteral("text")).toString(), wrap);
            }
        }
        painter.end();
        return drawn;
    });
}

bool App::edited(const QUrl &file) const
{
    return Edits::has(file.toLocalFile());
}

QUrl App::shownAs(const QUrl &file) const
{
    return file.isLocalFile() ? Edits::shownAs(file.toLocalFile()) : file;
}

bool App::undo(const QUrl &file)
{
    if (!Edits::undo(file.toLocalFile()))
        return false;
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

bool App::redo(const QUrl &file)
{
    if (!Edits::redo(file.toLocalFile()))
        return false;
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

bool App::revert(const QUrl &file, bool forceDrop)
{
    const QString path = file.toLocalFile();
    if (!forceDrop) {
        const QFileInfo fi(path);
        if (path.isEmpty() || !fi.exists() || !fi.isFile() || !fi.isReadable())
            return false;
        QImageReader reader(path);
        reader.setAutoTransform(true);
        if (!reader.canRead())
            return false;
    }
    Edits::drop(path);
    ++m_revision;
    Q_EMIT pictureChanged();
    return true;
}

namespace {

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

QByteArray extractJpegMetadata(const QString &srcPath, bool includeIcc)
{
    constexpr qint64 maxJpegBytes = 128ll << 20;
    if (!QFileInfo(srcPath).isFile())
        return {};
    QFile sf(srcPath);
    if (!sf.open(QIODevice::ReadOnly) || sf.size() <= 0 || sf.size() > maxJpegBytes)
        return {};
    const QByteArray src = sf.read(maxJpegBytes + 1);
    if (src.size() > maxJpegBytes || src.size() < 4 || static_cast<quint8>(src[0]) != 0xFF || static_cast<quint8>(src[1]) != 0xD8)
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

QByteArray injectJpegMetadata(const QByteArray &dst, const QByteArray &preserved)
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

} // namespace

bool App::save(const QUrl &file, int quarterTurns)
{
    const QString path = file.toLocalFile();
    const int turns = ((quarterTurns % 4) + 4) % 4;
    const bool changed = Edits::has(path);
    if (!changed && turns == 0)
        return true;
    auto fail = [&](const QString &why) {
        const QString heading = QStringLiteral("The document “%1” could not be saved.").arg(QFileInfo(path).fileName());
        if (!kitAlert(m_engine, QStringLiteral("Preview"), {{QStringLiteral("icon"), QStringLiteral("org.ambrosia.preview")}, {QStringLiteral("heading"), heading}, {QStringLiteral("detail"), why}}))
            qWarning("Preview: %s %s", qPrintable(heading), qPrintable(why));
        return false;
    };
    auto done = [&] {
        Edits::drop(path);
        Edits::touch(path);
        ++m_revision;
        Q_EMIT pictureChanged();
        return true;
    };
    QImageReader kind(path);
    const QByteArray format = kind.format();
    const QFileInfo info(path);
    // A JPEG that was only turned: its compressed blocks turned as they
    // are, nothing unpacked and the camera's notes kept. Not one a camera
    // marked mirrored (the turn would go the other way), nor one whose
    // sides aren't whole blocks (jpegtran says no: -perfect).
    if (!changed && format == "jpeg" && !(kind.transformation() & (QImageIOHandler::TransformationMirror | QImageIOHandler::TransformationFlip))) {
        const QString made = info.absolutePath() + QStringLiteral("/.") + info.fileName()
            + QStringLiteral(".turning-") + QUuid::createUuid().toString(QUuid::Id128);
        QFile::remove(made);
        QProcess jp;
        jp.start(QStringLiteral("jpegtran"), {QStringLiteral("-rotate"), QString::number(90 * turns), QStringLiteral("-copy"), QStringLiteral("all"),
                                              QStringLiteral("-perfect"), QStringLiteral("-outfile"), made, path});
        bool turned = false;
        if (jp.waitForStarted(5000)) {
            if (!jp.waitForFinished(30000)) {
                jp.kill();
                jp.waitForFinished(2000);
            } else {
                turned = jp.exitStatus() == QProcess::NormalExit && jp.exitCode() == 0 && QFileInfo(made).size() > 0;
            }
        }
        if (turned) {
            QFile::setPermissions(made, QFile::permissions(path));
            if (::rename(QFile::encodeName(made).constData(), QFile::encodeName(path).constData()) == 0)
                return done();
        }
        QFile::remove(made);
    }
    if (!QImageWriter::supportedImageFormats().contains(format))
        return fail(QStringLiteral("Preview can’t write this kind of file. Choose File ▸ Export… to save it as another kind."));
    QString why;
    QImage picture = Edits::read(path, &why);
    if (picture.isNull())
        return fail(why);
    if (turns != 0)
        picture = picture.transformed(QTransform().rotate(90 * turns));
    const QByteArray preservedMeta = (format == "jpeg")
        ? extractJpegMetadata(path, !picture.colorSpace().isValid())
        : QByteArray();
    QSaveFile out(path);
    if (!out.open(QIODevice::WriteOnly))
        return fail(out.errorString());
    if (format == "jpeg" && !preservedMeta.isEmpty()) {
        QByteArray encoded;
        QBuffer buf(&encoded);
        buf.open(QIODevice::WriteOnly);
        QImageWriter writer(&buf, format);
        writer.setQuality(92);
        if (!writer.write(picture)) {
            const QString said = writer.errorString();
            out.cancelWriting();
            return fail(said);
        }
        const QByteArray finalBytes = injectJpegMetadata(encoded, preservedMeta);
        if (out.write(finalBytes) != finalBytes.size()) {
            const QString said = out.errorString();
            out.cancelWriting();
            return fail(said);
        }
    } else {
        QImageWriter writer(&out, format);
        if (format == "jpeg")
            writer.setQuality(92);
        if (!writer.write(picture)) {
            const QString said = writer.errorString();
            out.cancelWriting();
            return fail(said);
        }
    }
    if (!out.commit())
        return fail(out.errorString());
    return done();
}

bool App::isPdf(const QUrl &file) const
{
    return QMimeDatabase().mimeTypeForFile(file.toLocalFile()).inherits(QStringLiteral("application/pdf"));
}

bool App::picturesPdf(const QVariantList &files, const QUrl &target, const QSizeF &paper) const
{
    const QString dest = target.toLocalFile();
    if (files.isEmpty() || paper.isEmpty() || dest.isEmpty()
        || !std::isfinite(paper.width()) || !std::isfinite(paper.height())
        || paper.width() > 14400 || paper.height() > 14400)
        return false;
    const bool sideways = paper.width() > paper.height();
    const QString tmpDest = dest + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    {
    QPdfWriter writer(tmpDest);
    writer.setCreator(QStringLiteral("Preview"));
    writer.setResolution(300);
    writer.setPageSize(QPageSize(sideways ? paper.transposed() : paper, QPageSize::Point, QString(), QPageSize::ExactMatch));
    writer.setPageOrientation(sideways ? QPageLayout::Landscape : QPageLayout::Portrait);
    writer.setPageMargins(QMarginsF(18, 18, 18, 18), QPageLayout::Point);
    QPainter painter;
    bool first = true;
    for (const QVariant &each : files) {
        const QImage picture = Edits::read(each.toUrl().toLocalFile());
        if (picture.isNull())
            continue;
        if (first) {
            if (!painter.begin(&writer)) {
                QFile::remove(tmpDest);
                return false;
            }
            painter.setRenderHint(QPainter::SmoothPixmapTransform);
        } else {
            writer.newPage();
        }
        first = false;
        const QRectF page(0, 0, writer.width(), writer.height());
        const QSizeF fitted = QSizeF(picture.size()).scaled(page.size(), Qt::KeepAspectRatio);
        painter.drawImage(QRectF(QPointF((page.width() - fitted.width()) / 2, (page.height() - fitted.height()) / 2), fitted), picture);
    }
    if (first) {
        QFile::remove(tmpDest);
        return false;
    }
    painter.end();
    }
    if (std::rename(QFile::encodeName(tmpDest).constData(), QFile::encodeName(dest).constData()) != 0) {
        QFile::remove(tmpDest);
        return false;
    }
    return true;
}

QStringList App::exportFormats() const
{
    QStringList formats;
    const QList<QByteArray> known = QImageWriter::supportedImageFormats();
    for (const char *format : {"jpeg", "png", "tiff"}) {
        if (known.contains(format))
            formats << QString::fromLatin1(format);
    }
    return formats;
}

namespace {
// What Export writes: the picture as it is shown, or the PDF's page drawn
// at `dpi` to the inch. Null with the reason in `why`.
QImage exportPicture(const QString &from, bool fromPdf, int page, int quarterTurns, int dpi, QString *why)
{
    QImage picture;
    if (fromPdf) {
        QPdfDocument document;
        if (document.load(from) != QPdfDocument::Error::None || page < 0 || page >= document.pageCount()) {
            *why = QStringLiteral("The PDF couldn’t be read.");
            return {};
        }
        const QSizeF points = document.pagePointSize(page);
        const QSize pixels = (points * dpi / 72.0).toSize();
        const QImage drawn = document.render(page, pixels);
        if (drawn.isNull()) {
            *why = QStringLiteral("The page couldn’t be drawn.");
            return {};
        }
        // A page is paper: white under what it leaves bare.
        picture = QImage(pixels, QImage::Format_RGB32);
        picture.fill(Qt::white);
        QPainter painter(&picture);
        painter.drawImage(0, 0, drawn);
        painter.end();
        picture.setDotsPerMeterX(qRound(dpi / 0.0254));
        picture.setDotsPerMeterY(qRound(dpi / 0.0254));
    } else {
        picture = Edits::read(from, why);
        if (picture.isNull())
            return {};
    }
    if (quarterTurns % 4 != 0)
        picture = picture.transformed(QTransform().rotate(90 * (quarterTurns % 4)));
    return picture;
}

QImage applyQuartzFilter(const QImage &source, const QString &filter)
{
    if (source.isNull() || filter.isEmpty() || filter == QLatin1String("none"))
        return source;
    if (filter == QLatin1String("reduce")) {
        const int longest = qMax(source.width(), source.height());
        if (longest <= 1600)
            return source;
        const QSize target = source.size().scaled(1600, 1600, Qt::KeepAspectRatio);
        QImage small = source.scaled(target, Qt::KeepAspectRatio, Qt::SmoothTransformation);
        small.setColorSpace(source.colorSpace());
        small.setDotsPerMeterX(source.dotsPerMeterX());
        small.setDotsPerMeterY(source.dotsPerMeterY());
        return small;
    }
    QImage out = source.convertToFormat(QImage::Format_ARGB32);
    out.setColorSpace(source.colorSpace());
    out.setDotsPerMeterX(source.dotsPerMeterX());
    out.setDotsPerMeterY(source.dotsPerMeterY());
    const int w = out.width(), h = out.height();
    for (int y = 0; y < h; ++y) {
        QRgb *line = reinterpret_cast<QRgb *>(out.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const QRgb px = line[x];
            const int r = qRed(px), g = qGreen(px), b = qBlue(px), a = qAlpha(px);
            if (filter == QLatin1String("gray")) {
                const int v = qBound(0, int(std::lround(0.2126 * r + 0.7152 * g + 0.0722 * b)), 255);
                line[x] = qRgba(v, v, v, a);
            } else if (filter == QLatin1String("bw")) {
                const double luma = 0.2126 * r + 0.7152 * g + 0.0722 * b;
                const int v = luma >= 128.0 ? 255 : 0;
                line[x] = qRgba(v, v, v, a);
            } else if (filter == QLatin1String("sepia")) {
                const int sr = qBound(0, int(std::lround(r * 0.393 + g * 0.769 + b * 0.189)), 255);
                const int sg = qBound(0, int(std::lround(r * 0.349 + g * 0.686 + b * 0.168)), 255);
                const int sb = qBound(0, int(std::lround(r * 0.272 + g * 0.534 + b * 0.131)), 255);
                line[x] = qRgba(sr, sg, sb, a);
            } else if (filter == QLatin1String("lighter") || filter == QLatin1String("darker")) {
                const double gamma = filter == QLatin1String("lighter") ? 0.72 : 1.38;
                const int nr = qBound(0, int(std::lround(std::pow(r / 255.0, gamma) * 255.0)), 255);
                const int ng = qBound(0, int(std::lround(std::pow(g / 255.0, gamma) * 255.0)), 255);
                const int nb = qBound(0, int(std::lround(std::pow(b / 255.0, gamma) * 255.0)), 255);
                line[x] = qRgba(nr, ng, nb, a);
            }
        }
    }
    return out;
}

// The picture written as a jpeg, png or tiff, by what the Export sheet
// chose: `quality` (0 to 1, a JPEG's), `alpha` (false: a PNG or TIFF with
// nothing see-through), `compression` ("lzw", a TIFF's), and `quartzFilter`.
bool writePicture(QIODevice *to, QImage picture, const QString &format, const QVariantMap &options, QString *why)
{
    const QString filter = options.value(QStringLiteral("quartzFilter"), QStringLiteral("none")).toString();
    picture = applyQuartzFilter(picture, filter);
    const bool flat = format == QLatin1String("jpeg") || !options.value(QStringLiteral("alpha"), true).toBool();
    if (flat && picture.hasAlphaChannel()) {
        // No see-through: white under it, as a Mac's.
        QImage ground(picture.size(), QImage::Format_RGB32);
        ground.fill(Qt::white);
        QPainter painter(&ground);
        painter.drawImage(0, 0, picture);
        painter.end();
        ground.setDotsPerMeterX(picture.dotsPerMeterX());
        ground.setDotsPerMeterY(picture.dotsPerMeterY());
        ground.setColorSpace(picture.colorSpace());
        picture = ground;
    }
    QImageWriter writer(to, format.toLatin1());
    if (format == QLatin1String("jpeg")) {
        double q = options.value(QStringLiteral("quality"), 0.85).toDouble();
        if (filter == QLatin1String("reduce"))
            q = qMin(q, 0.55);
        writer.setQuality(qBound(0, qRound(q * 100), 100));
    } else if (format == QLatin1String("tiff"))
        writer.setCompression(options.value(QStringLiteral("compression")).toString() == QLatin1String("lzw") ? 1 : 0);
    if (!writer.write(picture)) {
        *why = writer.errorString();
        return false;
    }
    return true;
}

int exportDpi(const QVariantMap &options)
{
    double val = options.value(QStringLiteral("resolution"), 150).toDouble();
    if (options.value(QStringLiteral("resUnit")).toString() == QLatin1String("cm"))
        val *= 2.54;
    return qBound(18, qRound(val), 1200);
}

bool encryptPdfInPlace(const QString &pdfPath, const QString &password, QString *why)
{
    const QFileInfo origInfo(pdfPath);
    const QString tmp = pdfPath + QStringLiteral(".enc.tmp");
    QFile::remove(tmp);
    auto commitAtomic = [&]() -> bool {
        if (QFileInfo(tmp).size() <= 0)
            return false;
        QFile::setPermissions(tmp, origInfo.permissions());
        return std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(pdfPath).constData()) == 0;
    };
    const QString absPdfPath = QFileInfo(pdfPath).absoluteFilePath();
    auto privateArgBase = []() -> QString {
        QString base = QStandardPaths::writableLocation(QStandardPaths::RuntimeLocation);
        if (base.isEmpty()) {
            base = QStandardPaths::writableLocation(QStandardPaths::GenericCacheLocation);
            if (base.isEmpty())
                return QDir::tempPath();
            base += QStringLiteral("/ambrosia");
            QDir().mkpath(base);
        }
        return base;
    };
    QString cleanPass = password;
    cleanPass.remove(QLatin1Char('\r'));
    cleanPass.remove(QLatin1Char('\n'));

    const QString qpdf = QStandardPaths::findExecutable(QStringLiteral("qpdf"));
    if (!qpdf.isEmpty()) {
        QTemporaryFile argFile(privateArgBase() + QStringLiteral("/ambrosia-qpdf-XXXXXX.args"));
        if (argFile.open()) {
            argFile.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            // Pass credentials via 0600 @argfile in private RuntimeLocation so the password is never exposed in /proc/pid/cmdline.
            const QByteArray body = QByteArrayLiteral("--encrypt\n")
                + cleanPass.toUtf8() + '\n'
                + cleanPass.toUtf8() + QByteArrayLiteral("\n256\n--\n");
            const bool wrote = (argFile.write(body) == body.size()) && argFile.flush();
            const QString argPath = argFile.fileName();
            argFile.close();
            if (wrote) {
                QProcess proc;
                proc.start(qpdf, {QStringLiteral("@") + argPath, absPdfPath, tmp});
                const bool done = proc.waitForFinished(30000);
                if (!done) {
                    proc.kill();
                    proc.waitForFinished(1000);
                }
                // qpdf manual: exit 0 = ok, exit 3 = ok with warnings (output written), exit 2 = error.
                const bool qpdfOk = done && proc.exitStatus() == QProcess::NormalExit
                    && (proc.exitCode() == 0 || proc.exitCode() == 3)
                    && QFileInfo(tmp).size() > 0;
                if (qpdfOk && commitAtomic())
                    return true;
                QFile::remove(tmp);
            }
        }
    }
    const QString gs = QStandardPaths::findExecutable(QStringLiteral("gs"));
    if (!gs.isEmpty()) {
        QTemporaryFile argFile(privateArgBase() + QStringLiteral("/ambrosia-gs-XXXXXX.args"));
        if (argFile.open()) {
            argFile.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
            // Pass credentials via 0600 @argfile in private RuntimeLocation + -dSAFER (never expose password in /proc/pid/cmdline).
            const QByteArray body = QByteArrayLiteral("-sUserPassword=") + cleanPass.toUtf8() + '\n'
                + QByteArrayLiteral("-sOwnerPassword=") + cleanPass.toUtf8() + '\n';
            const bool wrote = (argFile.write(body) == body.size()) && argFile.flush();
            const QString argPath = argFile.fileName();
            argFile.close();
            if (wrote) {
                QProcess proc;
                proc.start(gs, {QStringLiteral("-q"), QStringLiteral("-dSAFER"), QStringLiteral("-dNOPAUSE"),
                                QStringLiteral("-dBATCH"), QStringLiteral("-sDEVICE=pdfwrite"),
                                QStringLiteral("@") + argPath,
                                QStringLiteral("-sOutputFile=") + tmp,
                                QStringLiteral("-f"), absPdfPath});
                const bool done = proc.waitForFinished(30000);
                if (!done) {
                    proc.kill();
                    proc.waitForFinished(1000);
                }
                if (done && proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0
                    && QFileInfo(tmp).size() > 0 && commitAtomic())
                    return true;
                QFile::remove(tmp);
            }
        }
    }
    if (why)
        *why = QStringLiteral("PDF encryption requires qpdf or Ghostscript (gs).");
    return false;
}
}

bool App::exportAs(const QUrl &source, int page, int quarterTurns, const QUrl &target, const QString &format, const QVariantMap &options)
{
    const QString from = source.toLocalFile(), to = target.toLocalFile();
    auto fail = [&](const QString &why) {
        const QString heading = QStringLiteral("The document “%1” could not be exported.").arg(QFileInfo(from).fileName());
        if (!kitAlert(m_engine, QStringLiteral("Preview"), {{QStringLiteral("icon"), QStringLiteral("org.ambrosia.preview")}, {QStringLiteral("heading"), heading}, {QStringLiteral("detail"), why}}))
            qWarning("Preview: %s %s", qPrintable(heading), qPrintable(why));
        return false;
    };
    const bool fromPdf = isPdf(source);
    const QString filter = options.value(QStringLiteral("quartzFilter"), QStringLiteral("none")).toString();
    const bool wantEncrypt = format == QLatin1String("pdf") && options.value(QStringLiteral("encrypt"), false).toBool();
    const QString password = options.value(QStringLiteral("password")).toString();
    const QString verify = options.value(QStringLiteral("verify")).toString();
    if (wantEncrypt) {
        if (password.isEmpty())
            return fail(QStringLiteral("Enter a password to encrypt this PDF."));
        if (password != verify)
            return fail(QStringLiteral("The passwords do not match."));
    }
    auto maybeEncrypt = [&]() -> bool {
        if (!wantEncrypt)
            return true;
        QString encWhy;
        if (!encryptPdfInPlace(to, password, &encWhy))
            return fail(encWhy);
        return true;
    };
    if (fromPdf && format == QLatin1String("pdf")) {
        if (filter.isEmpty() || filter == QLatin1String("none")) {
            if (QFileInfo(from) != QFileInfo(to)) {
                const QString tmp = to + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
                QFile::remove(tmp);
                const bool copied = QFile::copy(from, tmp) && QFileInfo(tmp).size() > 0
                    && std::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(to).constData()) == 0;
                if (!copied) {
                    QFile::remove(tmp);
                    return fail(QStringLiteral("The file couldn’t be written there."));
                }
            }
            return maybeEncrypt();
        }
        // Apply Quartz Filter across every page of the exported PDF.
        QPdfDocument doc;
        if (doc.load(from) != QPdfDocument::Error::None || doc.pageCount() < 1)
            return fail(QStringLiteral("The PDF couldn’t be read."));
        const int renderDpi = filter == QLatin1String("reduce") ? 110 : 180;
        const QString tmpPdf = to + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        {
        QPdfWriter writer(tmpPdf);
        writer.setCreator(QStringLiteral("Preview"));
        writer.setResolution(renderDpi);
        QPainter painter;
        for (int i = 0; i < doc.pageCount(); ++i) {
            const QSizeF pts = doc.pagePointSize(i);
            writer.setPageSize(QPageSize(pts, QPageSize::Point, QString(), QPageSize::ExactMatch));
            writer.setPageMargins(QMarginsF(0, 0, 0, 0), QPageLayout::Point);
            if (i == 0) {
                if (!painter.begin(&writer)) {
                    QFile::remove(tmpPdf);
                    return fail(QStringLiteral("The file couldn’t be written there."));
                }
                painter.setRenderHint(QPainter::SmoothPixmapTransform);
            } else {
                writer.newPage();
            }
            const QSize px = (pts * renderDpi / 72.0).toSize();
            QImage rendered = doc.render(i, px);
            if (rendered.isNull())
                continue;
            QImage pageImg(px, QImage::Format_RGB32);
            pageImg.fill(Qt::white);
            {
                QPainter gp(&pageImg);
                gp.drawImage(0, 0, rendered);
            }
            pageImg = applyQuartzFilter(pageImg, filter);
            painter.drawImage(QRectF(0, 0, writer.width(), writer.height()), pageImg);
        }
        if (painter.isActive())
            painter.end();
        }
        doc.close();
        if (std::rename(QFile::encodeName(tmpPdf).constData(), QFile::encodeName(to).constData()) != 0) {
            QFile::remove(tmpPdf);
            return fail(QStringLiteral("The file couldn’t be written there."));
        }
        return maybeEncrypt();
    }
    QString why;
    const QImage picture = exportPicture(from, fromPdf, page, quarterTurns, exportDpi(options), &why);
    if (picture.isNull())
        return fail(why);

    if (format == QLatin1String("pdf")) {
        const QImage filtered = applyQuartzFilter(picture, filter);
        // One page the picture's own size: a point a pixel unless the
        // picture says how many it has to the inch.
        const qreal dpi = filtered.dotsPerMeterX() > 0 ? filtered.dotsPerMeterX() * 0.0254 : 72.0;
        const qreal scale = dpi > 20 && dpi < 2400 ? 72.0 / dpi : 1.0;
        const QSizeF points = QSizeF(filtered.size()) * scale;
        const QString tmpPdf = to + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        {
        QPdfWriter writer(tmpPdf);
        writer.setCreator(QStringLiteral("Preview"));
        writer.setResolution(300);
        writer.setPageSize(QPageSize(points, QPageSize::Point, QString(), QPageSize::ExactMatch));
        writer.setPageMargins(QMarginsF(0, 0, 0, 0), QPageLayout::Point);
        QPainter painter;
        if (!painter.begin(&writer)) {
            QFile::remove(tmpPdf);
            return fail(QStringLiteral("The file couldn’t be written there."));
        }
        painter.setRenderHint(QPainter::SmoothPixmapTransform);
        painter.drawImage(QRectF(0, 0, writer.width(), writer.height()), filtered);
        painter.end();
        }
        if (std::rename(QFile::encodeName(tmpPdf).constData(), QFile::encodeName(to).constData()) != 0) {
            QFile::remove(tmpPdf);
            return fail(QStringLiteral("The file couldn’t be written there."));
        }
        return maybeEncrypt();
    }
    const QByteArray preservedMeta = (!fromPdf && format == QLatin1String("jpeg"))
        ? extractJpegMetadata(from, !picture.colorSpace().isValid())
        : QByteArray();
    QSaveFile file(to);
    if (!file.open(QIODevice::WriteOnly))
        return fail(file.errorString());
    if (format == QLatin1String("jpeg") && !preservedMeta.isEmpty()) {
        QByteArray encoded;
        QBuffer buf(&encoded);
        buf.open(QIODevice::WriteOnly);
        if (!writePicture(&buf, picture, format, options, &why)) {
            file.cancelWriting();
            return fail(why);
        }
        const QByteArray finalBytes = injectJpegMetadata(encoded, preservedMeta);
        if (file.write(finalBytes) != finalBytes.size()) {
            const QString err = file.errorString();
            file.cancelWriting();
            return fail(err);
        }
    } else if (!writePicture(&file, picture, format, options, &why)) {
        file.cancelWriting();
        return fail(why);
    }
    return file.commit() ? true : fail(file.errorString());
}

bool App::hasAlpha(const QUrl &file) const
{
    const QString local = file.toLocalFile();
    if (Edits::has(local))
        return Edits::read(local).hasAlphaChannel();
    if (!QFileInfo(local).isFile())
        return false;
    QImageReader reader(local);
    const QImage::Format format = reader.imageFormat();
    if (format != QImage::Format_Invalid)
        return QImage(1, 1, format).hasAlphaChannel();
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return false;
    // A kind that can't say without being read.
    return reader.read().hasAlphaChannel();
}

// The size Export's file would have: the picture is read (or the page
// drawn) once for the sheet and kept while only the choices change, and
// written into memory on another thread; the newest asking is the one
// that is answered for.
int App::measureExport(const QUrl &source, int page, int quarterTurns, const QString &format, const QVariantMap &options)
{
    const int asked = ++m_measure;
    if (format == QLatin1String("pdf"))
        return asked;
    const QString from = source.toLocalFile();
    const bool fromPdf = isPdf(source);
    const int dpi = exportDpi(options);
    const QString key = QStringLiteral("%1|%2|%3|%4|%5").arg(from).arg(page).arg(quarterTurns).arg(fromPdf ? dpi : 0).arg(Edits::revision(from));
    auto held = m_measured;
    QThreadPool::globalInstance()->start([this, asked, from, fromPdf, page, quarterTurns, dpi, key, format, options, held]() {
        QImage picture;
        {
            QMutexLocker lock(&held->lock);
            // Asked again while this one waited: nothing to work out.
            if (asked != m_measure.load())
                return;
            if (held->key != key) {
                QString why;
                held->picture = exportPicture(from, fromPdf, page, quarterTurns, dpi, &why);
                held->key = key;
            }
            picture = held->picture;
        }
        qint64 bytes = -1;
        if (!picture.isNull()) {
            QBuffer buffer;
            buffer.open(QIODevice::WriteOnly);
            QString why;
            if (writePicture(&buffer, picture, format, options, &why))
                bytes = buffer.size();
        }
        QMetaObject::invokeMethod(this, [this, asked, bytes]() {
            if (asked == m_measure)
                Q_EMIT exportMeasured(asked, bytes);
        }, Qt::QueuedConnection);
    });
    return asked;
}

void App::forgetExport()
{
    ++m_measure;
    auto held = m_measured;
    QThreadPool::globalInstance()->start([held]() {
        QMutexLocker lock(&held->lock);
        held->picture = QImage();
        held->key.clear();
    });
}

QSize App::imageSize(const QUrl &file) const
{
    const QString local = file.toLocalFile();
    if (Edits::has(local))
        return Edits::read(local).size();
    if (!QFileInfo(local).isFile())
        return {};
    QImageReader reader(local);
    reader.setAutoTransform(true);
    QSize size = reader.size();
    if (!size.isValid()) {
        // A format that can't say without being read (guarded against giant payloads).
        if (QFileInfo(local).size() > 64 * 1024 * 1024)
            return {};
        size = reader.read().size();
        return size;
    }
    if (reader.transformation() & QImageIOHandler::TransformationRotate90)
        size.transpose();
    return size;
}

QVariantList App::info(const QUrl &file) const
{
    return Info::picture(file.toLocalFile());
}

QVariantList App::moreInfo(const QUrl &file) const
{
    return Info::pictureMore(file.toLocalFile());
}

QString App::name(const QUrl &file) const
{
    return file.fileName();
}

QString App::frameFor(const QString &file) const
{
    return file.isEmpty() || !m_options.grab.isEmpty() ? QString() : kitFrameName(file);
}

bool App::leaving() const
{
    return m_options.grab.isEmpty() && kitKeeping();
}

void App::keep(const QStringList &files) const
{
    kitKeepWindow(QStringLiteral("preview"), files);
}

QVariantList App::takeKept() const
{
    QVariantList windows;
    if (!m_options.grab.isEmpty())
        return windows;
    const QList<QStringList> kept = kitTakeKept(QStringLiteral("preview"));
    for (const QStringList &files : kept)
        windows.append(QVariant(files));
    return windows;
}

QVariantList App::recents() const
{
    return kitRecentRows(QStringLiteral("preview"));
}

// (The first of them ends up first in the menu; ten are kept.)
void App::noteRecent(const QStringList &files)
{
    if (!m_options.grab.isEmpty())
        return;
    QString corruptPath;
    bool ok = true;
    for (int i = qMin<int>(files.size(), 10) - 1; i >= 0; --i) {
        if (!kitNoteRecent(QStringLiteral("preview"), QUrl(files.at(i)), &corruptPath)) {
            ok = false;
            break;
        }
    }
    if (!ok) {
        if (!m_recentsCorruptWarned) {
            m_recentsCorruptWarned = true;
            Q_EMIT recentsCorrupt(corruptPath);
        }
        return;
    }
    Q_EMIT recentsChanged();
}

void App::clearRecents()
{
    m_recentsCorruptWarned = false;
    kitClearRecents(QStringLiteral("preview"));
    Q_EMIT recentsChanged();
}

void App::chooseFiles()
{
    if (m_choosing)
        return;
    m_choosing = true;
    QStringList patterns{QStringLiteral("*.pdf")};
    const QList<QByteArray> formats = QImageReader::supportedImageFormats();
    for (const QByteArray &format : formats) {
        if (format != "pdf")
            patterns << QStringLiteral("*.") + QString::fromLatin1(format);
    }
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Open"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Pictures and PDFs (%1)").arg(patterns.join(QLatin1Char(' '))));
    const QStringList pictures = QStandardPaths::standardLocations(QStandardPaths::PicturesLocation);
    if (!pictures.isEmpty())
        dialog->setDirectory(pictures.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        QStringList chosen;
        if (result == QDialog::Accepted) {
            const QList<QUrl> urls = dialog->selectedUrls();
            for (const QUrl &url : urls)
                chosen << url.toString();
        }
        if (chosen.isEmpty())
            Q_EMIT chooseCancelled();
        else
            Q_EMIT openRequested(chosen);
    });
    dialog->open();
}

QString App::relocate(const QUrl &from, const QUrl &to) const
{
    const QString src = from.isLocalFile() ? from.toLocalFile() : from.toString();
    const QString dst = to.isLocalFile() ? to.toLocalFile() : to.toString();
    if (src.isEmpty() || dst.isEmpty())
        return QStringLiteral("Invalid path.");
    const QFileInfo srcInfo(src);
    const QFileInfo dstInfo(dst);
    if (QDir::cleanPath(srcInfo.absoluteFilePath()) == QDir::cleanPath(dstInfo.absoluteFilePath()))
        return {};
    if (!srcInfo.exists())
        return QStringLiteral("The original file could not be found.");
    if (dstInfo.exists() && !srcInfo.canonicalFilePath().isEmpty()
        && srcInfo.canonicalFilePath() == dstInfo.canonicalFilePath())
        return {};

    // Stage any existing destination aside before moving so cross-device copy
    // or permission failure can never destroy the existing file.
    QString backup;
    const bool dstWasDir = dstInfo.exists() && dstInfo.isDir();
    if (dstInfo.exists()) {
        backup = dst + QStringLiteral(".ambrosia-replace-") + QUuid::createUuid().toString(QUuid::Id128);
        if (!QFile::rename(dst, backup))
            return QStringLiteral("Could not replace existing file.");
    }

    auto cleanupBackup = [&]() {
        if (backup.isEmpty())
            return;
        if (dstWasDir)
            QDir(backup).removeRecursively();
        else
            QFile::remove(backup);
    };
    auto restoreBackup = [&]() {
        if (!backup.isEmpty() && !QFileInfo::exists(dst))
            QFile::rename(backup, dst);
    };

    if (QFile::rename(src, dst)) {
        cleanupBackup();
        return {};
    }
    if (srcInfo.isFile()) {
        const QString tmp = dst + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
        if (QFile::copy(src, tmp) && (QFileInfo(tmp).size() > 0 || srcInfo.size() == 0) && QFile::rename(tmp, dst)) {
            QFile::remove(src);
            cleanupBackup();
            return {};
        }
        QFile::remove(tmp);
    }
    restoreBackup();
    return QStringLiteral("The document could not be moved or renamed.");
}

QUrl App::duplicateFile(const QUrl &source) const
{
    const QString src = source.isLocalFile() ? source.toLocalFile() : source.toString();
    const QFileInfo fi(src);
    if (!fi.exists() || !fi.isFile())
        return {};
    const QString dir = fi.absolutePath();
    const QString base = fi.completeBaseName();
    const QString ext = fi.suffix().isEmpty() ? QString() : (QLatin1Char('.') + fi.suffix());
    QString dst = dir + QLatin1Char('/') + base + QStringLiteral(" copy") + ext;
    for (int n = 2; QFileInfo::exists(dst) && n < 10000; ++n)
        dst = dir + QLatin1Char('/') + base + QStringLiteral(" copy ") + QString::number(n) + ext;
    if (QFileInfo::exists(dst))
        return {};
    const QString tmp = dst + QStringLiteral(".ambrosia-tmp-") + QUuid::createUuid().toString(QUuid::Id128);
    if (!QFile::copy(src, tmp)) {
        QFile::remove(tmp);
        return {};
    }
    if (::rename(QFile::encodeName(tmp).constData(), QFile::encodeName(dst).constData()) != 0) {
        QFile::remove(tmp);
        return {};
    }
    return QUrl::fromLocalFile(dst);
}

bool App::moveToTrash(const QUrl &file) const
{
    const QString src = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (src.isEmpty() || !QFileInfo::exists(src))
        return false;
    return QFile::moveToTrash(src);
}

void App::reveal(const QUrl &file) const
{
    kitRevealInFiles(file.isLocalFile() ? file.toLocalFile() : file.toString(), false);
}

bool App::setDesktopPicture(const QUrl &file) const
{
    return kitSetDesktopPicture(file);
}

void App::share(const QString &target, const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    if (!path.isEmpty())
        kitShareFiles(target, {path});
}

void App::takeScreenshot(const QString &mode) const
{
    if (mode != QLatin1String("region") && mode != QLatin1String("window") && mode != QLatin1String("screen"))
        return;
    QProcess::startDetached(QStringLiteral("ambrosia"), {QStringLiteral("screenshot"), mode});
}

QStringList App::urls(const QStringList &arguments)
{
    QStringList urls;
    for (const QString &argument : arguments) {
        const QUrl given(argument);
        if (given.isValid() && !given.scheme().isEmpty() && given.scheme().size() > 1)
            urls << given.toString();
        else
            urls << QUrl::fromLocalFile(QFileInfo(argument).absoluteFilePath()).toString();
    }
    return urls;
}

void App::Open(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    if (files.isEmpty())
        chooseFiles();
    else
        Q_EMIT openRequested(files);
}

void App::OpenMarkup(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    if (files.isEmpty())
        chooseFiles();
    else
        Q_EMIT openMarkupRequested(files);
}
