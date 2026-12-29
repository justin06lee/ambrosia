#include "shadow.h"
#include "../../kit/kwin_compat.h"

#ifdef KIT_HAS_KWINDOWSHADOW
#include <QImage>
#include <QPainter>
#include <QPainterPath>
#include <QQuickWindow>
#include <algorithm>
#include <cmath>

namespace {
constexpr int kPad = 28;
constexpr int kOffsetY = 8;

QImage drawShadowSheet(int radius) {
    const int box = 48;
    const int w = box + 2 * kPad;
    const int h = box + 2 * kPad;
    QImage img(w, h, QImage::Format_ARGB32_Premultiplied);
    img.fill(Qt::transparent);
    QPainter p(&img);
    p.setRenderHint(QPainter::Antialiasing, true);
    for (int i = 0; i < 16; ++i) {
        const qreal t = qreal(i) / 15.0;
        const qreal spread = (1.0 - t) * 18.0;
        const int alpha = int(std::round(std::pow(t, 2.2) * 18.0));
        if (alpha <= 0) continue;
        p.setPen(Qt::NoPen);
        p.setBrush(QColor(0, 0, 0, alpha));
        const QRectF r(kPad - spread, kPad + kOffsetY - spread, box + 2 * spread, box + 2 * spread);
        p.drawRoundedRect(r, radius + spread, radius + spread);
    }
    p.setCompositionMode(QPainter::CompositionMode_Clear);
    p.setBrush(Qt::transparent);
    p.drawRoundedRect(QRectF(kPad, kPad, box, box), radius, radius);
    return img;
}
}

KWindowShadow *makeShadow(QQuickWindow *window, int radius, qreal /*dpr*/) {
    radius = std::clamp(radius, 0, 23);
    auto *shadow = new KWindowShadow(window);
    if (!window) return shadow;
    const QImage sheet = drawShadowSheet(radius);
    if (sheet.isNull()) return shadow;
    const int w = sheet.width();
    const int h = sheet.height();
    const int edge = kPad + radius;
    const int midW = w - 2 * edge;
    const int midH = h - 2 * edge;
    if (midW <= 0 || midH <= 0) return shadow;

    auto makeTile = [&](const QRect &rect) {
        auto tile = KWindowShadowTile::Ptr::create();
        tile->setImage(sheet.copy(rect));
        return tile;
    };

    shadow->setWindow(window);
    shadow->setPadding(MessagesShadow::margins());
    shadow->setTopLeftTile(makeTile(QRect(0, 0, edge, edge)));
    shadow->setTopTile(makeTile(QRect(edge, 0, midW, edge)));
    shadow->setTopRightTile(makeTile(QRect(w - edge, 0, edge, edge)));
    shadow->setLeftTile(makeTile(QRect(0, edge, edge, midH)));
    shadow->setRightTile(makeTile(QRect(w - edge, edge, edge, midH)));
    shadow->setBottomLeftTile(makeTile(QRect(0, h - edge, edge, edge)));
    shadow->setBottomTile(makeTile(QRect(edge, h - edge, midW, edge)));
    shadow->setBottomRightTile(makeTile(QRect(w - edge, h - edge, edge, edge)));
    return shadow;
}

namespace MessagesShadow {

QMargins margins() {
    return QMargins(kPad, kPad - kOffsetY, kPad, kPad + kOffsetY);
}

void install(QQuickWindow *window, int radius) {
    if (!window) return;
    if (auto *shadow = makeShadow(window, radius, window->devicePixelRatio()))
        shadow->create();
}

}
#else
KWindowShadow *makeShadow(QQuickWindow *, int, qreal) { return nullptr; }
namespace MessagesShadow {
QMargins margins() { return QMargins(28, 20, 28, 36); }
void install(QQuickWindow *, int) {}
}
#endif
