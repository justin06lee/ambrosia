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
            if (hovered && isEnabled() && decoration->window()->isActive() && QCursor::pos() != m_offeredAt)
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
    if (!isHovered() || isPressed() || !deco->window()->isActive())
        return;
    m_offeredAt = QCursor::pos();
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
    const auto &t = deco->tokens();
    const QRectF r = geometry();
    const bool hovered = isEnabled() && deco->lightsHovered();
    const bool lit = isEnabled() && (deco->window()->isActive() || deco->lightsHovered());

    unsigned color = t.inactive;
    if (lit)
        color = type() == DecorationButtonType::Close ? t.close : type() == DecorationButtonType::Minimize ? t.minimize : t.zoom;

    painter->save();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setPen(Qt::NoPen);
    painter->setBrush(QColor::fromRgba(color));
    painter->drawEllipse(r);
    // Half a pixel just inside the edge: subtle deeper side rim while lit,
    // black on an inactive light.
    const unsigned rim = type() == DecorationButtonType::Close ? t.closeRim : type() == DecorationButtonType::Minimize ? t.minimizeRim : t.zoomRim;
    painter->setBrush(Qt::NoBrush);
    painter->setPen(QPen(lit ? QColor::fromRgba(rim) : QColor(0, 0, 0, deco->isDark() ? 64 : 31), 0.5));
    painter->drawEllipse(r.adjusted(0.25, 0.25, -0.25, -0.25));

    if (lit) {
        // Subtle lower-half internal glass caustic bounce (measured at 2x on macOS 27.2.1).
        QRadialGradient caustic(QPointF(r.center().x(), r.top() + r.height() * 0.78), r.width() * 0.45);
        caustic.setColorAt(0.0, QColor(255, 255, 255, 42));
        caustic.setColorAt(1.0, QColor(255, 255, 255, 0));
        painter->setPen(Qt::NoPen);
        painter->setBrush(caustic);
        painter->drawEllipse(r.adjusted(1.0, 1.0, -1.0, -1.0));

        // macOS 27.2.1 Liquid Glass traffic light specular rim: crisp 1 pt
        // bright white top & bottom meniscus arc that fades to zero at the
        // left and right sides (measured at 2x on macOS 27.2.1).
        QLinearGradient meniscus(r.topLeft(), r.bottomLeft());
        meniscus.setColorAt(0.0, QColor(255, 255, 255, 165));
        meniscus.setColorAt(0.18, QColor(255, 255, 255, 0));
        meniscus.setColorAt(0.82, QColor(255, 255, 255, 0));
        meniscus.setColorAt(1.0, QColor(255, 255, 255, 155));
        painter->setBrush(Qt::NoBrush);
        painter->setPen(QPen(QBrush(meniscus), 1.0));
        painter->drawEllipse(r.adjusted(0.5, 0.5, -0.5, -0.5));
        if (isPressed()) {
            painter->setPen(Qt::NoPen);
            painter->setBrush(QColor(0, 0, 0, 46));
            painter->drawEllipse(r);
        }
    }

    if (hovered) {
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
