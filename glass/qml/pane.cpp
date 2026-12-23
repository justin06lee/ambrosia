// SPDX-FileCopyrightText: 2026 Justin Lee
// SPDX-License-Identifier: MIT

#include "pane.h"

#include <QGuiApplication>
#include <QPointer>
#include <QQuickWindow>
#include <qpa/qplatformwindow_p.h>

#include <wayland-client.h>

extern "C" {
#include "ambrosia-glass-v1-client.h"
}

#include <algorithm>
#include <cmath>
#include <cstring>

namespace Ambrosia
{

// The protocol's materials, in its order.
static const char *const s_materials[] = {"thin", "regular", "thick", "clear", "backdrop", "regular_dark", "clear_dark", "thin_dark", "thick_dark"};
// How many of them each protocol version knows, and the version from which
// the compositor draws a material whole (the protocol's description).
static const int s_known1 = 6;
static const int s_known2 = 7;
static const uint32_t s_whole = 2;
static const uint32_t s_maxVersion = 3;
static const int s_regular = 1;

// The compositor's ambrosia_glass_manager_v1, if it has one. Found on Qt's
// own connection and its own queue: everything here runs on the GUI thread.
class GlassConnection : public QObject
{
    Q_OBJECT

public:
    static GlassConnection *self()
    {
        static GlassConnection *s_self = new GlassConnection;
        return s_self;
    }

    ambrosia_glass_manager_v1 *manager() const
    {
        return m_manager;
    }

    /// The protocol's version as bound (0 with no manager).
    uint32_t version() const
    {
        return m_manager ? m_version : 0;
    }

Q_SIGNALS:
    void managerChanged();

private:
    GlassConnection()
    {
        if (!qGuiApp) {
            return;
        }
        auto wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>();
        if (!wayland || !wayland->display()) {
            return;
        }
        static const wl_registry_listener listener = {
            .global = [](void *data, wl_registry *registry, uint32_t name, const char *interface, uint32_t version) {
                auto self = static_cast<GlassConnection *>(data);
                if (!self->m_manager && std::strcmp(interface, ambrosia_glass_manager_v1_interface.name) == 0) {
                    self->m_version = std::min(version, s_maxVersion);
                    self->m_manager = static_cast<ambrosia_glass_manager_v1 *>(wl_registry_bind(registry, name, &ambrosia_glass_manager_v1_interface, self->m_version));
                    self->m_name = name;
                    Q_EMIT self->managerChanged();
                }
            },
            .global_remove = [](void *data, wl_registry *, uint32_t name) {
                auto self = static_cast<GlassConnection *>(data);
                if (self->m_manager && self->m_name == name) {
                    // The windows let go of their glass first.
                    ambrosia_glass_manager_v1 *gone = self->m_manager;
                    self->m_manager = nullptr;
                    Q_EMIT self->managerChanged();
                    ambrosia_glass_manager_v1_destroy(gone);
                }
            },
        };
        m_registry = wl_display_get_registry(wayland->display());
        if (!m_registry) {
            return;
        }
        wl_registry_add_listener(m_registry, &listener, this);

        // That listener hears of the manager some time after the first
        // frame, and a window that leaves a hole for its glass must know
        // before it. So the compositor is asked once more on a queue of our
        // own and waited for; the manager it names is bound at once.
        static const wl_registry_listener asking = {
            .global = [](void *data, wl_registry *, uint32_t name, const char *interface, uint32_t version) {
                if (std::strcmp(interface, ambrosia_glass_manager_v1_interface.name) == 0) {
                    auto found = static_cast<uint32_t *>(data);
                    found[0] = name;
                    found[1] = version;
                }
            },
            .global_remove = [](void *, wl_registry *, uint32_t) {},
        };
        uint32_t found[2] = {0, 0};
        wl_event_queue *queue = wl_display_create_queue(wayland->display());
        auto display = queue ? static_cast<wl_display *>(wl_proxy_create_wrapper(wayland->display())) : nullptr;
        if (queue && display) {
            wl_proxy_set_queue(reinterpret_cast<wl_proxy *>(display), queue);
            wl_registry *registry = wl_display_get_registry(display);
            wl_proxy_wrapper_destroy(display);
            if (registry) {
                wl_registry_add_listener(registry, &asking, found);
                wl_display_roundtrip_queue(wayland->display(), queue);
                wl_registry_destroy(registry);
            }
        } else if (display) {
            wl_proxy_wrapper_destroy(display);
        }
        if (queue) {
            wl_event_queue_destroy(queue);
        }
        if (found[0] && !m_manager) {
            m_version = std::min(found[1], s_maxVersion);
            m_manager = static_cast<ambrosia_glass_manager_v1 *>(wl_registry_bind(m_registry, found[0], &ambrosia_glass_manager_v1_interface, m_version));
            m_name = found[0];
        }
    }

    wl_registry *m_registry = nullptr;
    ambrosia_glass_manager_v1 *m_manager = nullptr;
    uint32_t m_name = 0;
    uint32_t m_version = 0;
};

// The panes of one window, and what the compositor was last told of them.
class GlassWindow : public QObject
{
    Q_OBJECT

public:
    static GlassWindow *existing(QQuickWindow *window)
    {
        return window ? window->findChild<GlassWindow *>(QString(), Qt::FindDirectChildrenOnly) : nullptr;
    }

    static GlassWindow *of(QQuickWindow *window)
    {
        if (auto found = existing(window)) {
            return found;
        }
        return new GlassWindow(window);
    }

    void add(GlassPane *pane)
    {
        if (!m_panes.contains(pane)) {
            m_panes.append(pane);
        }
        if (m_window) {
            m_window->update();
        }
    }

    void remove(GlassPane *pane)
    {
        m_panes.removeOne(pane);
        if (m_window) {
            m_window->update();
        }
    }

private:
    // A pane as the protocol carries it (24.8 fixed point), to tell a real
    // change from one too small to send.
    struct Sent
    {
        wl_fixed_t x, y, width, height, radius, opacity, clipX, clipY, clipWidth, clipHeight;
        uint32_t material;
        bool operator==(const Sent &other) const = default;
    };

    explicit GlassWindow(QQuickWindow *window)
        : QObject(window)
        , m_window(window)
    {
        // On the GUI thread, once the frame's items are laid out and just
        // before it is drawn: what is sent here is applied with the frame.
        connect(window, &QQuickWindow::afterAnimating, this, &GlassWindow::sync);
        connect(GlassConnection::self(), &GlassConnection::managerChanged, this, [this]() {
            reset();
            if (m_window) {
                m_window->update();
            }
        });
    }

    ~GlassWindow() override
    {
        reset();
    }

    void reset()
    {
        if (m_glass) {
            ambrosia_glass_v1_destroy(m_glass);
            m_glass = nullptr;
        }
        m_sent.clear();
        m_told = false;
    }

    void sync()
    {
        ambrosia_glass_manager_v1 *manager = GlassConnection::self()->manager();
        if (!manager || !m_window) {
            return;
        }
        // The glass belongs to the window's Wayland surface, which comes
        // and goes as the window is shown and hidden.
        auto native = m_window->nativeInterface<QNativeInterface::Private::QWaylandWindow>();
        if (native != m_native) {
            reset();
            if (m_native) {
                m_native->disconnect(this);
            }
            m_native = native;
            if (native) {
                connect(native, &QNativeInterface::Private::QWaylandWindow::surfaceDestroyed, this, &GlassWindow::reset);
            }
        }
        wl_surface *surface = native ? native->surface() : nullptr;
        if (!surface) {
            reset();
            return;
        }

        QList<Sent> now;
        const auto finiteRect = [](const QRectF &r) {
            return std::isfinite(r.x()) && std::isfinite(r.y()) && std::isfinite(r.width()) && std::isfinite(r.height());
        };
        const QRectF all(0, 0, m_window->width(), m_window->height());
        for (GlassPane *pane : std::as_const(m_panes)) {
            if (!pane->isVisible() || !std::isfinite(pane->width()) || !std::isfinite(pane->height()) || pane->width() <= 0 || pane->height() <= 0) {
                continue;
            }
            qreal opacity = 1;
            QRectF clip = all;
            for (QQuickItem *item = pane; item; item = item->parentItem()) {
                opacity *= item->opacity();
                if (item != pane && item->clip()) {
                    const QRectF parentClip = item->mapRectToScene(QRectF(0, 0, item->width(), item->height()));
                    if (finiteRect(parentClip)) {
                        clip &= parentClip;
                    }
                }
            }
            const QRectF rect = pane->mapRectToScene(QRectF(0, 0, pane->width(), pane->height()));
            if (!finiteRect(rect)) {
                continue;
            }
            clip &= rect;
            if (!std::isfinite(opacity) || opacity < 0.004 || !finiteRect(clip) || clip.isEmpty()) {
                continue;
            }
            // A pane scaled by something above it has its corners scaled too.
            const qreal rawRadius = pane->radius();
            const qreal radius = (std::isfinite(rawRadius) && rect.width() > 0)
                ? std::max(0.0, rawRadius * rect.width() / pane->width())
                : 0.0;
            now.append({
                .x = wl_fixed_from_double(rect.x()),
                .y = wl_fixed_from_double(rect.y()),
                .width = wl_fixed_from_double(rect.width()),
                .height = wl_fixed_from_double(rect.height()),
                .radius = wl_fixed_from_double(radius),
                .opacity = wl_fixed_from_double(std::min(opacity, 1.0)),
                .clipX = wl_fixed_from_double(clip.x()),
                .clipY = wl_fixed_from_double(clip.y()),
                .clipWidth = wl_fixed_from_double(clip.width()),
                .clipHeight = wl_fixed_from_double(clip.height()),
                .material = uint32_t(pane->materialNumber()),
            });
        }

        if (!m_glass) {
            if (now.isEmpty()) {
                return;
            }
            m_glass = ambrosia_glass_manager_v1_get_glass(manager, surface);
            if (!m_glass) {
                return;
            }
        }
        if (m_told && now == m_sent) {
            return;
        }
        ambrosia_glass_v1_clear(m_glass);
        for (const Sent &pane : std::as_const(now)) {
            ambrosia_glass_v1_add_pane(m_glass, pane.x, pane.y, pane.width, pane.height, pane.radius, pane.material, pane.opacity,
                                       pane.clipX, pane.clipY, pane.clipWidth, pane.clipHeight);
        }
        m_sent = now;
        m_told = true;
    }

    QQuickWindow *m_window;
    QList<GlassPane *> m_panes;
    QPointer<QNativeInterface::Private::QWaylandWindow> m_native;
    ambrosia_glass_v1 *m_glass = nullptr;
    QList<Sent> m_sent;
    bool m_told = false;
};

GlassPane::GlassPane(QQuickItem *parent)
    : QQuickItem(parent)
{
    connect(GlassConnection::self(), &GlassConnection::managerChanged, this, &GlassPane::availableChanged);
}

GlassPane::~GlassPane()
{
    if (auto *gw = GlassWindow::existing(m_window)) {
        gw->remove(this);
    }
}

QString GlassPane::material() const
{
    return m_material;
}

void GlassPane::setMaterial(const QString &material)
{
    if (m_material == material) {
        return;
    }
    m_material = material;
    Q_EMIT materialChanged();
    changed();
}

qreal GlassPane::radius() const
{
    return m_radius;
}

void GlassPane::setRadius(qreal radius)
{
    if (!std::isfinite(radius) || radius < 0) {
        radius = 0;
    }
    if (m_radius == radius || qFuzzyCompare(m_radius + 1.0, radius + 1.0)) {
        return;
    }
    m_radius = radius;
    Q_EMIT radiusChanged();
    changed();
}

bool GlassPane::available() const
{
    return GlassConnection::self()->manager() != nullptr;
}

bool GlassPane::whole() const
{
    return GlassConnection::self()->version() >= s_whole;
}

int GlassPane::materialNumber() const
{
    QByteArray name = m_material.toLatin1();
    // A compositor at version 1 takes a name it doesn't know for regular:
    // it is told the material's plain name instead.
    const uint32_t ver = GlassConnection::self()->version();
    const int known = ver >= 3 ? int(std::size(s_materials)) : ver >= 2 ? s_known2 : s_known1;
    for (int pass = 0; pass < 2; ++pass) {
        for (int i = 0; i < known; ++i) {
            if (name == s_materials[i]) {
                return i;
            }
        }
        if (!name.endsWith("_dark")) {
            break;
        }
        name.chop(5);
    }
    return s_regular;
}

void GlassPane::itemChange(ItemChange change, const ItemChangeData &value)
{
    if (change == ItemSceneChange && value.window != m_window) {
        if (auto *gw = GlassWindow::existing(m_window)) {
            gw->remove(this);
        }
        m_window = value.window;
        if (m_window) {
            GlassWindow::of(m_window)->add(this);
        }
    }
    QQuickItem::itemChange(change, value);
}

void GlassPane::changed()
{
    // Nothing of a pane is drawn, so a change to it alone asks for a frame.
    if (m_window) {
        m_window->update();
    }
}

} // namespace Ambrosia

#include "pane.moc"
