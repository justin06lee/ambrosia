#include "button.h"
#include "decoration.h"

#include <KDecoration3/DecoratedWindow>

#include <QCursor>
#include <QLinearGradient>
#include <QMouseEvent>
#include <QPainter>
#include <QPainterPath>
#include <QPolygonF>
#include <QProcess>
#include <QRadialGradient>
#include <QTimer>

namespace Ambrosia {

using namespace KDecoration3;

// A run of polygons from the tokens: each one's point count, then its x, y
// pairs; 0 ends the run.
static QPainterPath polygons(const double *run)
{
    QPainterPath path;
    for (int count; (count = int(*run++));) {
        QPolygonF polygon;
        for (int i = 0; i < count; ++i, run += 2)
            polygon << QPointF(run[0], run[1]);
        path.addPolygon(polygon);
        path.closeSubpath();
    }
    return path;
}

// How long the pointer rests on the green light before its menu comes, and
// how far under the light the menu opens.
static constexpr int lingerMs = 600;
static constexpr int menuGap = 6;

Button::Button(DecorationButtonType type, Decoration *decoration, QObject *parent)
    : DecorationButton(type, decoration, parent)
{
    setGeometry(QRectF(0, 0, Tokens::diameter, Tokens::diameter));
    // Gray and back as the window loses and gains focus.
    if (decoration && decoration->window())
        connect(decoration->window(), &DecoratedWindow::activeChanged, this, [this] { update(); });

    if (type == DecorationButtonType::Maximize) {
        // KDecoration ties the click to maximizing: ours decides first.
        disconnect(this, &DecorationButton::clicked, decoration, nullptr);
        connect(this, &DecorationButton::clicked, this, &Button::zoomOrFill, Qt::QueuedConnection);
        m_linger = new QTimer(this);
        m_linger->setSingleShot(true);
        m_linger->setInterval(lingerMs);
        connect(m_linger, &QTimer::timeout, this, &Button::offerPlaces);
        connect(this, &DecorationButton::hoveredChanged, this, [this, decoration](bool hovered) {
            if (hovered && isEnabled() && decoration && decoration->window() && decoration->window()->isActive() && QCursor::pos() != m_offeredAt)
                m_linger->start();
            else
                m_linger->stop();
        });
        connect(this, &DecorationButton::pressedChanged, m_linger, [this] { m_linger->stop(); });
    }
}

// The menu of where the window can go, under the light. KWin doesn't tell a
// frame where on the screen it is: the pointer's place there, less its place
// in the frame, is the frame's corner.
void Button::offerPlaces()
{
    auto *deco = static_cast<Decoration *>(decoration());
    if (!deco || !deco->window() || !isHovered() || isPressed() || !deco->window()->isActive())
        return;
    m_offeredAt = QCursor::pos();
    // Both geometry() and deco->pointer() are in Decoration coordinates, so
    // corner + geometry() tracks the green light accurately in both LTR and RTL.
    const QPointF corner = QPointF(m_offeredAt) - deco->pointer();
    const QPoint at = (corner + QPointF(geometry().left(), geometry().bottom() + menuGap)).toPoint();
    QProcess::startDetached(QStringLiteral("/usr/bin/ambrosia"), {QStringLiteral("window-menu"), QString::number(at.x()), QString::number(at.y())});
}

void Button::mouseReleaseEvent(QMouseEvent *event)
{
    m_option = event->modifiers().testFlag(Qt::AltModifier);
    DecorationButton::mouseReleaseEvent(event);
}

// The green light: full screen, or with Option the zoom. KWin makes a
// frame as a child of its window, and that window has `fullScreen` to set
// (the property its scripts use); a frame made any other way zooms.
void Button::zoomOrFill()
{
    auto *deco = static_cast<Decoration *>(decoration());
    if (!deco)
        return;
    QObject *window = deco->parent();
    if (m_option || !window || !window->property("fullScreen").isValid() || !window->property("fullScreenable").toBool()) {
        deco->requestToggleMaximization(Qt::LeftButton);
        return;
    }
    window->setProperty("fullScreen", !window->property("fullScreen").toBool());
}

DecorationButton *Button::create(DecorationButtonType type, KDecoration3::Decoration *decoration, QObject *parent)
{
    switch (type) {
    case DecorationButtonType::Close:
    case DecorationButtonType::Minimize:
    case DecorationButtonType::Maximize:
        return new Button(type, static_cast<Decoration *>(decoration), parent);
    default:
        return nullptr;
    }
}

void Button::paint(QPainter *painter, const QRectF &)
{
    if (!isVisible())
        return;
    auto *deco = static_cast<Decoration *>(decoration());
    if (!deco || !deco->window())
        return;
    const auto &t = deco->tokens();
    const QRectF r = geometry();
    const bool hovered = isEnabled() && deco->lightsHovered();
    const bool lit = isEnabled() && (deco->window()->isActive() || deco->lightsHovered());

    const bool dark = deco->isDark();
    QColor fill = dark ? QColor(85, 84, 84) : QColor(240, 240, 244);
    if (lit) {
        const unsigned c = type() == DecorationButtonType::Close ? t.close : type() == DecorationButtonType::Minimize ? t.minimize : t.zoom;
        fill = QColor::fromRgba(c);
    }

    painter->save();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setPen(Qt::NoPen);
    painter->setBrush(fill);
    painter->drawEllipse(r);

    // Subtle lower-half caustic dome glow on lit Liquid Glass jewel orbs.
    if (lit) {
        QRadialGradient caustic(r.center() + QPointF(0, r.height() * 0.22), r.width() * 0.48);
        caustic.setColorAt(0.0, QColor(255, 255, 255, dark ? 22 : 76));
        caustic.setColorAt(1.0, QColor(255, 255, 255, 0));
        painter->setBrush(caustic);
        painter->drawEllipse(r.adjusted(0.6, 0.6, -0.6, -0.6));
    }

    // Side & outer rim: deeper jewel rim when lit, subtle hairline when inactive.
    const unsigned rim = type() == DecorationButtonType::Close ? t.closeRim : type() == DecorationButtonType::Minimize ? t.minimizeRim : t.zoomRim;
    painter->setBrush(Qt::NoBrush);
    painter->setPen(QPen(lit ? QColor::fromRgba(rim) : QColor(0, 0, 0, dark ? 72 : 36), 0.75));
    painter->drawEllipse(r.adjusted(0.375, 0.375, -0.375, -0.375));

    // Crisp Liquid Glass top & bottom specular meniscus arc (lit orbs + Dark inactive lights).
    if (lit || dark) {
        QLinearGradient meniscus(r.topLeft(), r.bottomLeft());
        const int topA = lit ? (dark ? 155 : 175) : 112;
        const int botA = lit ? (dark ? 95 : 110) : 52;
        meniscus.setColorAt(0.0, QColor(255, 255, 255, topA));
        meniscus.setColorAt(0.28, QColor(255, 255, 255, 0));
        meniscus.setColorAt(0.72, QColor(255, 255, 255, 0));
        meniscus.setColorAt(1.0, QColor(255, 255, 255, botA));
        painter->setPen(QPen(QBrush(meniscus), 0.9));
        painter->drawEllipse(r.adjusted(0.7, 0.7, -0.7, -0.7));
    }

    if (lit && isPressed()) {
        painter->setPen(Qt::NoPen);
        painter->setBrush(QColor(0, 0, 0, 46));
        painter->drawEllipse(r);
    }

    if (hovered || (isEnabled() && deco->differentiateWithoutColor() && deco->window()->isActive())) {
        // The tokens' glyph, filled in each light's jewel-tinted dark ink.
        const double *glyph = type() == DecorationButtonType::Close ? Tokens::closeGlyph
            : type() == DecorationButtonType::Minimize               ? Tokens::minimizeGlyph
                                                                     : Tokens::zoomGlyph;
        const unsigned glyphColor = type() == DecorationButtonType::Close ? t.closeGlyph
            : type() == DecorationButtonType::Minimize                     ? t.minimizeGlyph
                                                                           : t.zoomGlyph;
        painter->translate(r.topLeft());
        painter->scale(r.width() / Tokens::diameter, r.height() / Tokens::diameter);
        painter->fillPath(polygons(glyph), QColor::fromRgba(glyphColor));
    }
    painter->restore();
}

} // namespace Ambrosia
