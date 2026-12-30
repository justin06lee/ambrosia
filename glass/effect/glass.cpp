/*
    SPDX-FileCopyrightText: 2010 Fredrik Höglund <fredrik@kde.org>
    SPDX-FileCopyrightText: 2011 Philipp Knechtges <philipp-dev@knechtges.com>
    SPDX-FileCopyrightText: 2018 Alex Nemeth <alex.nemeth329@gmail.com>
    SPDX-FileCopyrightText: 2026 Justin Lee

    SPDX-License-Identifier: GPL-2.0-or-later
*/

// Forked from KWin 6.8's blur effect (src/plugins/blur/blur.cpp). What is
// ours: a window's blur is a list of sheets, each with its own material
// (blur, saturation), outline and opacity, where KWin has one region and one
// setting for everything; the sheets come from ambrosia_glass_v1 (protocol.h)
// where a surface speaks it; a pane's rim bends what shows through it; the
// grain is drawn in the last pass.

#include "glass.h"
#include "protocol.h"
#include "tokens.h"

#include "core/inputdevice.h"
#include "core/rendertarget.h"
#include "core/renderviewport.h"
#include "effect/effecthandler.h"
#include "input.h"
#include "input_event.h"
#include "opengl/glplatform.h"
#include "scene/backgroundeffectitem.h"
#include "scene/decorationitem.h"
#include "scene/scene.h"
#include "scene/surfaceitem.h"
#include "scene/windowitem.h"
#include "wayland/backgroundeffect_v1.h"
#include "wayland/clientconnection.h"
#include "wayland/display.h"
#include "wayland/layershell_v1.h"
#include "wayland/seat.h"
#include "wayland/surface.h"
#include "wayland_server.h"
#include "window.h"
#include "workspace.h"

#include <QCoreApplication>

#if KWIN_BUILD_X11
#include "utils/xcbutils.h"
#include "x11window.h"
#endif

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QJsonDocument>
#include <QJsonObject>
#include <QKeyEvent>
#include <QAction>
#include <QStandardPaths>
#include <QLoggingCategory>
#include <QMatrix4x4>
#include <QPointer>
#include <QTimer>
#include <QWindow>
#include <KGlobalAccel>
#include <cmath>
#include <fcntl.h>
#include <string_view>
#include <sys/stat.h>
#include <unistd.h>

#include <KDecoration3/Decoration>

Q_LOGGING_CATEGORY(AMBROSIA_GLASS, "ambrosia_glass", QtWarningMsg)

using namespace KWin;

namespace Ambrosia
{

class SearchKeyFilter : public KWin::InputEventFilter
{
public:
    explicit SearchKeyFilter(GlassEffect *effect)
        : KWin::InputEventFilter(KWin::InputFilterOrder::TabBox)
        , m_effect(effect)
    {
    }

    bool keyboardKey(KWin::KeyboardKeyEvent *event) override
    {
        return m_effect && m_effect->handleSearchKey(event);
    }

    bool pointerButton(KWin::PointerButtonEvent *event) override
    {
        return m_effect && m_effect->handleSearchPointerButton(event);
    }

private:
    GlassEffect *m_effect;
};

static const QByteArray s_blurAtomName = QByteArrayLiteral("_KDE_NET_WM_BLUR_BEHIND_REGION");
static const QString s_blur = QStringLiteral("blur");

static const char s_ownPane[] = "ambrosia_glass_pane";

/// The pane one of KWin's own windows names: x, y, width, height, radius,
/// material's name, and optionally whether it is drawn whole (decoration/qml's
/// BlurBehind writes it).
static std::optional<Pane> ownPane(const QWindow *window)
{
    if (!window) {
        return std::nullopt;
    }
    const QVariantList named = window->property(s_ownPane).toList();
    if (named.size() != 6 && named.size() != 7) {
        return std::nullopt;
    }
    const qreal x = named[0].toReal();
    const qreal y = named[1].toReal();
    const qreal w = named[2].toReal();
    const qreal h = named[3].toReal();
    const qreal r = named[4].toReal();
    if (!std::isfinite(x) || !std::isfinite(y) || !std::isfinite(w) || !std::isfinite(h) || !std::isfinite(r) || w <= 0 || h <= 0) {
        return std::nullopt;
    }
    Pane pane;
    pane.rect = RectF(x, y, w, h);
    pane.clip = pane.rect;
    pane.radius = std::clamp(r, 0.0, std::min(pane.rect.width(), pane.rect.height()) / 2);
    pane.material = Tokens::fallbackMaterial;
    const QByteArray material = named[5].toString().toLatin1();
    for (int i = 0; i < Tokens::materialCount; ++i) {
        if (material == Tokens::materials[i].name) {
            pane.material = i;
        }
    }
    pane.whole = named.size() >= 7 ? named[6].toBool() : false;
    return pane;
}

static QMatrix4x4 saturationMatrix(qreal saturation)
{
    if (qFuzzyCompare(saturation, 1.0)) {
        return QMatrix4x4();
    }
    const qreal rval = (1.0 - saturation) * 0.2126;
    const qreal gval = (1.0 - saturation) * 0.7152;
    const qreal bval = (1.0 - saturation) * 0.0722;

    return QMatrix4x4(rval + saturation, rval, rval, 0.0,
                      gval, gval + saturation, gval, 0.0,
                      bval, bval, bval + saturation, 0.0,
                      0.0, 0.0, 0.0, 1.0);
}

GlassEffect::GlassEffect()
{
    const QString shaders = QStringLiteral(":/effects/ambrosia_glass/shaders/");

    m_onscreenPass.shader = ShaderManager::instance()->generateShaderFromFile(ShaderTrait::MapTexture,
                                                                              shaders + QStringLiteral("onscreen.vert"),
                                                                              shaders + QStringLiteral("onscreen.frag"));
    if (!m_onscreenPass.shader) {
        qCWarning(AMBROSIA_GLASS) << "Failed to load onscreen pass shader";
        return;
    } else {
        m_onscreenPass.mvpMatrixLocation = m_onscreenPass.shader->uniformLocation("modelViewProjectionMatrix");
        m_onscreenPass.colorMatrixLocation = m_onscreenPass.shader->uniformLocation("colorMatrix");
        m_onscreenPass.offsetLocation = m_onscreenPass.shader->uniformLocation("offset");
        m_onscreenPass.halfpixelLocation = m_onscreenPass.shader->uniformLocation("halfpixel");
        m_onscreenPass.boxLocation = m_onscreenPass.shader->uniformLocation("box");
        m_onscreenPass.cornerRadiusLocation = m_onscreenPass.shader->uniformLocation("cornerRadius");
        m_onscreenPass.opacityLocation = m_onscreenPass.shader->uniformLocation("opacity");
        m_onscreenPass.noiseLocation = m_onscreenPass.shader->uniformLocation("noise");
        m_onscreenPass.lensLocation = m_onscreenPass.shader->uniformLocation("lens");
        m_onscreenPass.toneLocation = m_onscreenPass.shader->uniformLocation("tone");
        m_onscreenPass.lightLocation = m_onscreenPass.shader->uniformLocation("light");
        m_onscreenPass.texelLocation = m_onscreenPass.shader->uniformLocation("texel");
        m_onscreenPass.texUnitLocation = m_onscreenPass.shader->uniformLocation("texUnit");
        m_onscreenPass.rimLocation = m_onscreenPass.shader->uniformLocation("rim");
        m_onscreenPass.scaleLocation = m_onscreenPass.shader->uniformLocation("scale");
    }

    m_downsamplePass.shader = ShaderManager::instance()->generateShaderFromFile(ShaderTrait::MapTexture,
                                                                                shaders + QStringLiteral("vertex.vert"),
                                                                                shaders + QStringLiteral("downsample.frag"));
    if (!m_downsamplePass.shader) {
        qCWarning(AMBROSIA_GLASS) << "Failed to load downsampling pass shader";
        return;
    } else {
        m_downsamplePass.mvpMatrixLocation = m_downsamplePass.shader->uniformLocation("modelViewProjectionMatrix");
        m_downsamplePass.offsetLocation = m_downsamplePass.shader->uniformLocation("offset");
        m_downsamplePass.halfpixelLocation = m_downsamplePass.shader->uniformLocation("halfpixel");
    }

    m_upsamplePass.shader = ShaderManager::instance()->generateShaderFromFile(ShaderTrait::MapTexture,
                                                                              shaders + QStringLiteral("vertex.vert"),
                                                                              shaders + QStringLiteral("upsample.frag"));
    if (!m_upsamplePass.shader) {
        qCWarning(AMBROSIA_GLASS) << "Failed to load upsampling pass shader";
        return;
    } else {
        m_upsamplePass.mvpMatrixLocation = m_upsamplePass.shader->uniformLocation("modelViewProjectionMatrix");
        m_upsamplePass.offsetLocation = m_upsamplePass.shader->uniformLocation("offset");
        m_upsamplePass.halfpixelLocation = m_upsamplePass.shader->uniformLocation("halfpixel");
    }

    for (const Tokens::Material &material : Tokens::materials) {
        m_colorMatrices.append(saturationMatrix(material.saturation));
    }

#if KWIN_BUILD_X11
    if (effects->xcbConnection()) {
        net_wm_blur_region = effects->announceSupportProperty(s_blurAtomName, this);
    }
#endif

    if (waylandServer() && waylandServer()->backgroundEffectManager()) {
        waylandServer()->backgroundEffectManager()->addBlurCapability();
    }

    connect(GlassProtocol::self(), &GlassProtocol::changed, this, [this](SurfaceInterface *surface) {
        if (EffectWindow *w = effects->findWindow(surface)) {
            updateWindow(w);
        }
    });

    connect(effects, &EffectsHandler::windowAdded, this, &GlassEffect::slotWindowAdded);
    connect(effects, &EffectsHandler::windowDeleted, this, &GlassEffect::slotWindowDeleted);
    connect(effects, &EffectsHandler::viewRemoved, this, &GlassEffect::slotViewRemoved);

    // macOS invariant (Round AER): the active normal/dialog window is always
    // raised to the front of its layer so active and front never disagree.
    if (workspace()) {
        connect(workspace(), &Workspace::windowActivated, this, [](Window *w) {
            if (!w || w->isDeleted() || w->isDesktop() || w->isDock() || w->isPopupWindow()) {
                return;
            }
            if (w->isNormalWindow() || w->isDialog()) {
                workspace()->raiseWindow(w);
            }
        });
    }

    // Track zwlr_layer_surface_v1 scopes so Spotlight ("ambrosia-search") is
    // identified by its exact Wayland layer-shell namespace (never matching
    // Launchpad, Welcome, or Installer by geometry) and track the shell's PID
    // so a hung or killed shell never swallows typing.
    auto bindLayerShell = [this]() {
        LayerShellV1Interface *layerShell = nullptr;
        if (workspace()) {
            layerShell = workspace()->findChild<LayerShellV1Interface *>();
        }
        if (!layerShell && QCoreApplication::instance()) {
            layerShell = QCoreApplication::instance()->findChild<LayerShellV1Interface *>();
        }
        if (!layerShell && waylandServer()) {
            layerShell = waylandServer()->findChild<LayerShellV1Interface *>();
            if (!layerShell && waylandServer()->display()) {
                layerShell = waylandServer()->display()->findChild<LayerShellV1Interface *>();
            }
        }
        if (layerShell) {
            connect(layerShell, &LayerShellV1Interface::surfaceCreated, this, &GlassEffect::trackLayerSurface, Qt::UniqueConnection);
            const auto existing = layerShell->findChildren<LayerSurfaceV1Interface *>();
            for (LayerSurfaceV1Interface *ls : existing) {
                trackLayerSurface(ls);
            }
        }
    };
    bindLayerShell();
    QTimer::singleShot(0, this, bindLayerShell);

    // Handle Spotlight (Meta+Space) synchronously inside KWin's input chain
    // (zero D-Bus/systemd launch delay, zero keyboard grab blocking wl_keyboard.enter)
    // and capture early keystrokes until Search.qml actually holds Wayland keyboard
    // focus so keys typed while Spotlight opens are neither dropped nor leaked.
    // Watchdog runs every 200 ms: extends up to 6 s while the shell shows real
    // progress (CPU ticks advancing, runnable, or search.ack written by its Qt
    // main thread), and releases within ~1.2 s (dropping buffered Spotlight keys
    // instead of leaking them into the background app) if the shell is deadlocked,
    // or in 0 ms if stopped/killed.
    m_searchCaptureTimer.setSingleShot(false);
    m_searchCaptureTimer.setInterval(200);
    connect(&m_searchCaptureTimer, &QTimer::timeout, this, &GlassEffect::onSearchWatchdogTick);
    if (waylandServer() && waylandServer()->seat()) {
        connect(waylandServer()->seat(), &SeatInterface::focusedKeyboardSurfaceAboutToChange, this, [this](SurfaceInterface *nextSurface) {
            if (!m_searchCapturing) {
                return;
            }
            if (nextSurface && (m_searchSurfaces.contains(nextSurface) || isSearchWindow(effects->findWindow(nextSurface)))) {
                flushPendingSearchCmds();
                endSearchCapture();
            } else if (nextSurface && nextSurface != m_captureStartSurface) {
                endSearchCapture();
            }
        });
    }
    m_searchAction = new QAction(this);
    m_searchAction->setObjectName(QStringLiteral("Ambrosia Spotlight"));
    m_searchAction->setText(QStringLiteral("Spotlight Search"));
    m_searchAction->setProperty("componentName", QStringLiteral("kwin"));
    KGlobalAccel::self()->setDefaultShortcut(m_searchAction, QList<QKeySequence>{ Qt::META | Qt::Key_Space });
    KGlobalAccel::self()->setShortcut(m_searchAction, QList<QKeySequence>{ Qt::META | Qt::Key_Space });
    m_searchShortcuts = KGlobalAccel::self()->shortcut(m_searchAction);
    if (m_searchShortcuts.isEmpty()) {
        m_searchShortcuts = QList<QKeySequence>{ Qt::META | Qt::Key_Space };
    }
    connect(KGlobalAccel::self(), &KGlobalAccel::globalShortcutChanged, this, [this](QAction *action, const QKeySequence &seq) {
        if (action == m_searchAction) {
            m_searchShortcuts = seq.isEmpty() ? QList<QKeySequence>{} : QList<QKeySequence>{ seq };
        }
    });
    connect(m_searchAction, &QAction::triggered, this, &GlassEffect::triggerSearch);
    m_inputSwitchAction = new QAction(this);
    m_inputSwitchAction->setObjectName(QStringLiteral("Ambrosia Input Switch"));
    m_inputSwitchAction->setText(QStringLiteral("Switch Input Source"));
    m_inputSwitchAction->setProperty("componentName", QStringLiteral("kwin"));
    const QList<QKeySequence> defaultInputSwitch{ Qt::CTRL | Qt::Key_Space, Qt::Key_Hangul };
    KGlobalAccel::self()->setDefaultShortcut(m_inputSwitchAction, defaultInputSwitch);
    KGlobalAccel::self()->setShortcut(m_inputSwitchAction, defaultInputSwitch);
    m_inputSwitchShortcuts = KGlobalAccel::self()->shortcut(m_inputSwitchAction);
    if (m_inputSwitchShortcuts.isEmpty()) {
        m_inputSwitchShortcuts = defaultInputSwitch;
    }
    connect(KGlobalAccel::self(), &KGlobalAccel::globalShortcutChanged, this, [this](QAction *action, const QKeySequence &seq) {
        if (action == m_inputSwitchAction) {
            m_inputSwitchShortcuts = seq.isEmpty() ? QList<QKeySequence>{} : QList<QKeySequence>{ seq };
        }
    });
    connect(m_inputSwitchAction, &QAction::triggered, this, []() {
        sendShellFifo(QByteArrayLiteral("inputSwitch\n"));
    });
    if (KWin::input()) {
        m_searchKeyFilter = std::make_unique<SearchKeyFilter>(this);
        KWin::input()->installInputEventFilter(m_searchKeyFilter.get());
    }
#if KWIN_BUILD_X11
    connect(effects, &EffectsHandler::propertyNotify, this, &GlassEffect::slotPropertyNotify);
    connect(effects, &EffectsHandler::xcbConnectionChanged, this, [this]() {
        net_wm_blur_region = effects->announceSupportProperty(s_blurAtomName, this);
    });
#endif

    const auto stackingOrder = effects->stackingOrder();
    for (EffectWindow *window : stackingOrder) {
        slotWindowAdded(window);
    }

    const QString cfgBase = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    const QString cfgDir = (cfgBase.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : cfgBase) + QStringLiteral("/ambrosia");
    QDir().mkpath(cfgDir);
    m_settingsPath = cfgDir + QStringLiteral("/settings.json");
    if (QFileInfo(cfgDir).isDir())
        m_settingsWatcher.addPath(cfgDir);
    if (QFileInfo(m_settingsPath).isFile())
        m_settingsWatcher.addPath(m_settingsPath);
    connect(&m_settingsWatcher, &QFileSystemWatcher::fileChanged, this, &GlassEffect::readGlassTint);
    connect(&m_settingsWatcher, &QFileSystemWatcher::directoryChanged, this, &GlassEffect::readGlassTint);
    readGlassTint();

    m_valid = true;
    GlassProtocol::self()->announce(true);
    retireBlur();
    effects->addRepaintFull();
}

GlassEffect::~GlassEffect()
{
    endSearchCapture();
    m_searchKeyFilter.reset();
    if (m_valid) {
        GlassProtocol::self()->announce(false);
        if (waylandServer() && waylandServer()->backgroundEffectManager()) {
            waylandServer()->backgroundEffectManager()->removeBlurCapability();
        }
    }
}

void GlassEffect::retireBlur()
{
    // KWin's blur and this one would each draw behind every pane. Ours
    // takes its place only once it is up and drawing, so a session can leave
    // KWin's switched on for the day ours can't be loaded (a KWin newer
    // than the one this was built for, shaders a card won't take).
    if (!m_valid || m_retiring || !effects->isEffectLoaded(s_blur)) {
        return;
    }
    m_retiring = true;
    // Not from inside a paint pass or the loader's own loop.
    QTimer::singleShot(0, this, [this]() {
        m_retiring = false;
        if (effects->isEffectLoaded(s_blur)) {
            effects->unloadEffect(s_blur);
            // KWin keeps "blur can be had" as one flag, which its blur
            // took down as it left: apps that ask only where it is up
            // (KDE's) would stop asking. Up again, before anyone is told.
            if (waylandServer() && waylandServer()->backgroundEffectManager()) {
                waylandServer()->backgroundEffectManager()->addBlurCapability();
            }
            effects->addRepaintFull();
        }
    });
}

void GlassEffect::readGlassTint()
{
    const QFileInfo fi(m_settingsPath);
    if (fi.exists() && !m_settingsWatcher.files().contains(m_settingsPath))
        m_settingsWatcher.addPath(m_settingsPath);
    const qint64 mt = fi.exists() ? fi.lastModified().toMSecsSinceEpoch() : -1;
    const qint64 sz = fi.exists() ? fi.size() : -1;
    if (mt == m_lastSettingsMtime && sz == m_lastSettingsSize)
        return;
    m_lastSettingsMtime = mt;
    m_lastSettingsSize = sz;

    float next = 0.5f;
    bool nextReduceTransparency = false;
    if (fi.exists() && fi.isFile() && fi.size() <= 1048576) {
        QFile file(m_settingsPath);
        if (!file.open(QIODevice::ReadOnly)) {
            m_lastSettingsMtime = -1;
            return;
        }
        QJsonParseError err{};
        const QJsonDocument doc = QJsonDocument::fromJson(file.read(1024 * 1024), &err);
        if (err.error != QJsonParseError::NoError || !doc.isObject()) {
            m_lastSettingsMtime = -1;
            return;
        }
        const QJsonObject obj = doc.object();
        const QJsonValue v = obj.value(QStringLiteral("glassTint"));
        if (v.isDouble() && std::isfinite(v.toDouble()))
            next = std::clamp(float(v.toDouble()), 0.0f, 1.0f);
        nextReduceTransparency = obj.value(QStringLiteral("reduceTransparency")).toBool(false);
    }
    if (std::abs(next - m_glassTint) > 0.001f || nextReduceTransparency != m_reduceTransparency) {
        m_glassTint = next;
        m_reduceTransparency = nextReduceTransparency;
        effects->addRepaintFull();
    }
}

void GlassEffect::reconfigure(ReconfigureFlags flags)
{
    Q_UNUSED(flags);
    // KWin loads its blur again when it reads its settings again.
    readGlassTint();
    retireBlur();
    effects->addRepaintFull();
}

void GlassEffect::updateWindow(EffectWindow *w)
{
    if (!w) {
        return;
    }
    std::optional<RegionF> content;
    std::optional<RegionF> frame;

#if KWIN_BUILD_X11
    if (net_wm_blur_region != XCB_ATOM_NONE) {
        if (const auto x11Window = qobject_cast<X11Window *>(w->window())) {
            Xcb::Property wmBlurRegionProperty(false, x11Window->window(), net_wm_blur_region, XCB_ATOM_CARDINAL, 0, 32768);
            if (const auto cardinals = wmBlurRegionProperty.array<uint32_t>()) {
                if (cardinals->size() == 0 || cardinals->size() == 1) {
                    // It means blur background behind whole window.
                    content = RegionF();
                } else if (cardinals->size() % 4 == 0) {
                    RegionF region;
                    for (uint i = 0; i < cardinals->size();) {
                        const int x = (*cardinals)[i++];
                        const int y = (*cardinals)[i++];
                        const int w = (*cardinals)[i++];
                        const int h = (*cardinals)[i++];
                        region += Xcb::fromXNative(Rect(x, y, w, h));
                    }
                    content = region;
                }
            }
        }
    }
#endif

    SurfaceInterface *surface = w->surface();
    if (surface && !surface->blurRegion().isEmpty()) {
        content = surface->blurRegion();
    }

    std::optional<Pane> own;
    if (auto internal = w->internalWindow()) {
        const auto property = internal->property("kwin_blur");
        if (property.isValid()) {
            content = property.value<RegionF>();
        }
        own = ownPane(internal);
    }

    if (w->decorationHasAlpha() && decorationSupportsBlurBehind(w)) {
        frame = decorationBlurRegion(w);
    }

    const bool paned = surface && GlassProtocol::self()->has(surface);
    if (!paned && !own.has_value() && !content.has_value() && !frame.has_value()) {
        forget(w);
        return;
    }

    WindowGlass &glass = m_windows[w];
    glass.content = content;
    glass.frame = frame;
    glass.own = own;
    layOut(w, glass);
}

void GlassEffect::layOut(EffectWindow *w, WindowGlass &glass)
{
    struct Spec
    {
        RectF rect;
        RegionF shape;
        bool pane;
        RectF box;
        qreal radius;
        int material;
        qreal opacity;
        bool whole;
    };
    QList<Spec> specs;

    SurfaceInterface *surface = w->surface();
    const RectF contents = w->contentsRect();
    // A menu of an app that only asks for a blur is as dense as ours. A
    // Wayland menu doesn't say what it is: a popup with a blur behind it is
    // taken for one.
    const int material = (w->isPopupWindow() || w->isPopupMenu() || w->isDropdownMenu() || w->isComboBox()) ? Tokens::menuMaterial : Tokens::fallbackMaterial;

    const bool paned = surface && GlassProtocol::self()->has(surface);
    if (paned || glass.own.has_value()) {
        // Panes are in the surface's coordinates: inside a frame, the contents'.
        const QPointF origin = w->decoration() ? contents.topLeft() : QPointF();
        const QList<Pane> panes = paned ? GlassProtocol::self()->panes(surface) : QList<Pane>{*glass.own};
        for (const Pane &pane : panes) {
            const RectF box = pane.rect.translated(origin);
            const RectF rect = box & pane.clip.translated(origin) & contents;
            if (rect.isEmpty() || pane.opacity <= 0) {
                continue;
            }
            specs.append({rect, RegionF(rect), true, box, pane.radius, pane.material, pane.opacity, pane.whole});
        }
        if (glass.frame.has_value() && !glass.frame->isEmpty()) {
            specs.append({glass.frame->boundingRect(), *glass.frame, false, RectF(), 0, material, 1, false});
        }
    } else {
        const RegionF region = blurRegion(w, glass);
        if (!region.isEmpty()) {
            specs.append({region.boundingRect(), region, false, RectF(), 0, material, 1, false});
        }
    }

    const QPointF pos = w->pos();
    if (size_t(specs.size()) < glass.sheets.size()) {
        for (size_t i = specs.size(); i < glass.sheets.size(); ++i) {
            effects->addRepaint(glass.sheets[i].rect.translated(pos));
        }
        effects->makeOpenGLContextCurrent();
    }
    glass.sheets.resize(specs.size());

    for (int i = 0; i < specs.size(); ++i) {
        const Spec &spec = specs[i];
        Sheet &sheet = glass.sheets[i];
        const bool same = sheet.item && sheet.rect == spec.rect && sheet.shape == spec.shape && sheet.pane == spec.pane && sheet.box == spec.box
            && sheet.radius == spec.radius && sheet.material == spec.material && sheet.opacity == spec.opacity && sheet.whole == spec.whole;
        if (same) {
            continue;
        }
        if (sheet.item) {
            effects->addRepaint(sheet.rect.translated(pos));
        }
        sheet.rect = spec.rect;
        sheet.shape = spec.shape;
        sheet.pane = spec.pane;
        sheet.box = spec.box;
        sheet.radius = spec.radius;
        sheet.material = spec.material;
        sheet.opacity = spec.opacity;
        sheet.whole = spec.whole;
        if (!sheet.item) {
            sheet.item = std::make_unique<BackgroundEffectItem>(w->windowItem());
        }
        sheet.item->setPixelsToExpandRepaintsBelowOpaqueRegions(Tokens::materials[sheet.material].expand);
        sheet.item->setEffectBoundingRect(sheet.rect);
        effects->addRepaint(sheet.rect.translated(pos));
    }
}

void GlassEffect::forget(EffectWindow *w)
{
    if (auto it = m_windows.find(w); it != m_windows.end()) {
        effects->makeOpenGLContextCurrent();
        m_windows.erase(it);
    }
}

void GlassEffect::slotWindowAdded(EffectWindow *w)
{
    if (!w) {
        return;
    }
    SurfaceInterface *surf = w->surface();

    if (surf) {
        windowBlurChangedConnections[w] = connect(surf, &SurfaceInterface::blurChanged, this, [this, w]() {
            if (w) {
                updateWindow(w);
            }
        });
    }
    if (auto internal = w->internalWindow()) {
        internal->installEventFilter(this);
    }

    setupDecorationConnections(w);
    connect(w, &EffectWindow::windowDecorationChanged, this, [this, w]() {
        setupDecorationConnections(w);
        updateWindow(w);
    });
    // A region that is "all of the window" follows the window's size.
    connect(w, &EffectWindow::windowFrameGeometryChanged, this, [this, w]() {
        if (auto it = m_windows.find(w); it != m_windows.end()) {
            layOut(w, it->second);
        }
    });

    updateWindow(w);
}

void GlassEffect::slotWindowDeleted(EffectWindow *w)
{
    forget(w);
    if (auto it = windowBlurChangedConnections.find(w); it != windowBlurChangedConnections.end()) {
        disconnect(*it);
        windowBlurChangedConnections.erase(it);
    }
    if (auto it = windowDecorationConnections.find(w); it != windowDecorationConnections.end()) {
        disconnect(*it);
        windowDecorationConnections.erase(it);
    }
}

void GlassEffect::slotViewRemoved(KWin::RenderView *view)
{
    for (auto &[window, glass] : m_windows) {
        for (Sheet &sheet : glass.sheets) {
            if (auto it = sheet.render.find(view); it != sheet.render.end()) {
                effects->makeOpenGLContextCurrent();
                sheet.render.erase(it);
            }
        }
    }
}

#if KWIN_BUILD_X11
void GlassEffect::slotPropertyNotify(EffectWindow *w, long atom)
{
    if (w && atom == net_wm_blur_region && net_wm_blur_region != XCB_ATOM_NONE) {
        updateWindow(w);
    }
}
#endif

void GlassEffect::setupDecorationConnections(EffectWindow *w)
{
    if (auto it = windowDecorationConnections.find(w); it != windowDecorationConnections.end()) {
        disconnect(*it);
        windowDecorationConnections.erase(it);
    }
    if (!w->decoration()) {
        return;
    }

    windowDecorationConnections[w] = connect(w->decoration(), &KDecoration3::Decoration::blurRegionChanged, this, [this, w]() {
        updateWindow(w);
    });
}

bool GlassEffect::eventFilter(QObject *watched, QEvent *event)
{
    auto internal = qobject_cast<QWindow *>(watched);
    if (internal && event->type() == QEvent::DynamicPropertyChange) {
        QDynamicPropertyChangeEvent *pe = static_cast<QDynamicPropertyChangeEvent *>(event);
        if (pe->propertyName() == "kwin_blur" || pe->propertyName() == s_ownPane) {
            if (auto w = effects->findWindow(internal)) {
                updateWindow(w);
            }
        }
    }
    return false;
}

bool GlassEffect::supported()
{
    return effects->isOpenGLCompositing();
}

bool GlassEffect::decorationSupportsBlurBehind(const EffectWindow *w) const
{
    return w->decoration() && !w->decoration()->blurRegion().isNull();
}

RegionF GlassEffect::decorationBlurRegion(const EffectWindow *w) const
{
    if (!decorationSupportsBlurBehind(w)) {
        return RegionF();
    }

    RegionF decorationRegion = RegionF(w->decoration()->rect()) - w->contentsRect();
    //! we return only blurred regions that belong to decoration region
    return decorationRegion.intersected(RegionF(w->decoration()->blurRegion()));
}

RegionF GlassEffect::blurRegion(EffectWindow *w, const WindowGlass &glass) const
{
    RegionF region;

    const std::optional<RegionF> &content = glass.content;
    const std::optional<RegionF> &frame = glass.frame;
    if (content.has_value()) {
        if (content->isEmpty()) {
            // An empty region means that the blur effect should be enabled
            // for the whole window.
            region = w->contentsRect();
        } else if (w->decoration()) {
            region = content->translated(w->contentsRect().topLeft()) & w->contentsRect();
        } else {
            region = *content & w->contentsRect();
        }
        if (frame.has_value()) {
            region += frame.value();
        }
    } else if (frame.has_value()) {
        region = frame.value();
    }

    return region;
}

void GlassEffect::prePaintScreen(ScreenPrePaintData &data)
{
    m_currentView = data.view;
    retireBlur();

    effects->prePaintScreen(data);
}

bool GlassEffect::shouldBlur(const EffectWindow *w, int mask, const WindowPaintData &data) const
{
    if (m_reduceTransparency) {
        return false;
    }

    if (effects->activeFullScreenEffect() && !w->data(WindowForceBlurRole).toBool()) {
        return false;
    }

    if (w->isDesktop()) {
        return false;
    }

    bool scaled = !qFuzzyCompare(data.xScale(), 1.0) && !qFuzzyCompare(data.yScale(), 1.0);
    bool translated = data.xTranslation() || data.yTranslation();

    if ((scaled || (translated || (mask & PAINT_WINDOW_TRANSFORMED))) && !w->data(WindowForceBlurRole).toBool()) {
        return false;
    }

    return true;
}

bool GlassEffect::drawWindow(const RenderTarget &renderTarget, const RenderViewport &viewport, EffectWindow *w, int mask, const Region &deviceRegion, WindowPaintData &data)
{
    if (auto it = m_windows.find(w); it != m_windows.end() && shouldBlur(w, mask, data)) {
        for (Sheet &sheet : it->second.sheets) {
            drawSheet(sheet, renderTarget, viewport, w, deviceRegion, data);
        }
    }

    // Draw the window over the blurred area
    return effects->drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);
}

void GlassEffect::drawSheet(Sheet &sheet, const RenderTarget &renderTarget, const RenderViewport &viewport, EffectWindow *w, const Region &deviceRegion, WindowPaintData &data)
{
    if (sheet.material < 0 || sheet.material >= Tokens::materialCount) {
        return;
    }
    const Tokens::Material &material = Tokens::materials[sheet.material];
    const size_t iterationCount = material.iterations;
    if (iterationCount == 0) {
        return;
    }
    GlassRender &renderInfo = sheet.render[m_currentView];

    // Compute the effective blur shape. Note that if the window is transformed, so will be the blur shape.
    RegionF blurShape = sheet.shape;
    if (data.xScale() != 1 || data.yScale() != 1) {
        blurShape.scale(data.xScale(), data.yScale());
    }
    if (data.xTranslation() || data.yTranslation()) {
        blurShape.translate(data.xTranslation(), data.yTranslation());
    }

    blurShape.translate(w->pos());

    // A pane may lie between pixels: its outline is drawn smooth, over
    // every pixel it touches.
    const Rect backgroundRect = sheet.pane ? blurShape.boundingRect().roundedOut() : blurShape.boundingRect().rounded();
    if (backgroundRect.isEmpty()) {
        return;
    }
    const Rect scaledBackgroundRect = backgroundRect.scaled(viewport.scale()).rounded();
    if (scaledBackgroundRect.isEmpty()) {
        return;
    }
    const Rect deviceBackgroundRect = viewport.mapToDeviceCoordinates(backgroundRect).rounded();
    const auto opacity = w->opacity() * data.opacity() * sheet.opacity;

    const auto toDevice = [&](const RectF &shapeRect) -> RectF {
        const RectF scaled = shapeRect.translated(-backgroundRect.topLeft()).scaled(viewport.scale());
        return sheet.pane ? RectF(scaled.roundedOut()) : RectF(scaled.rounded());
    };

    // Get the effective shape that will be actually blurred. It's possible that all of it will be clipped.
    QList<RectF> effectiveShape;
    effectiveShape.reserve(blurShape.rects().size());
    if (deviceRegion != Region::infinite()) {
        for (const Rect &clipRect : deviceRegion.rects()) {
            const RectF deviceClipRect = clipRect.translated(-deviceBackgroundRect.topLeft());
            for (const RectF &shapeRect : blurShape.rects()) {
                if (const RectF intersected = deviceClipRect.intersected(toDevice(shapeRect)); !intersected.isEmpty()) {
                    effectiveShape.append(intersected);
                }
            }
        }
    } else {
        for (const RectF &rect : blurShape.rects()) {
            effectiveShape.append(toDevice(rect));
        }
    }
    if (effectiveShape.isEmpty()) {
        return;
    }

    // Maybe reallocate offscreen render targets. Keep in mind that the first one contains
    // original background behind the window, it's not blurred.
    GLenum textureFormat = GL_RGBA8;
    if (renderTarget.texture()) {
        textureFormat = renderTarget.texture()->internalFormat();
    }

    if (renderInfo.textures.empty() || renderInfo.framebuffers.size() != (iterationCount + 1) || renderInfo.textures[0]->size() != backgroundRect.size() || renderInfo.textures[0]->internalFormat() != textureFormat) {
        renderInfo.framebuffers.clear();
        renderInfo.textures.clear();

        glClearColor(0, 0, 0, 0);
        for (size_t i = 0; i <= iterationCount; ++i) {
            // A small pane halved a few times still has a pixel to blur in.
            const QSize size(std::max(1, backgroundRect.width() >> i), std::max(1, backgroundRect.height() >> i));
            auto texture = GLTexture::allocate(textureFormat, size);
            if (!texture) {
                qCWarning(AMBROSIA_GLASS) << "Failed to allocate an offscreen texture";
                renderInfo.framebuffers.clear();
                renderInfo.textures.clear();
                return;
            }
            texture->setFilter(GL_LINEAR);
            texture->setWrapMode(GL_CLAMP_TO_EDGE);

            auto framebuffer = std::make_unique<GLFramebuffer>(texture.get());
            if (!framebuffer->valid()) {
                qCWarning(AMBROSIA_GLASS) << "Failed to create an offscreen framebuffer";
                renderInfo.framebuffers.clear();
                renderInfo.textures.clear();
                return;
            }
            EglContext::currentContext()->pushFramebuffer(framebuffer.get());
            glClear(GL_COLOR_BUFFER_BIT);
            EglContext::currentContext()->popFramebuffer();
            renderInfo.textures.push_back(std::move(texture));
            renderInfo.framebuffers.push_back(std::move(framebuffer));
        }
    }

    // Fetch the pixels behind the shape that is going to be blurred.
    const Region dirtyRegion = viewport.mapFromDeviceCoordinatesContained(deviceRegion) & backgroundRect;
    for (const Rect &dirtyRect : dirtyRegion.rects()) {
        renderInfo.framebuffers[0]->blitFromRenderTarget(renderTarget, viewport, dirtyRect, dirtyRect.translated(-backgroundRect.topLeft()));
    }

    // Upload the geometry: the first 6 vertices are used when downsampling and upsampling offscreen,
    // the remaining vertices are used when rendering on the screen.
    GLVertexBuffer *vbo = GLVertexBuffer::streamingBuffer();
    vbo->reset();
    vbo->setAttribLayout(std::span(GLVertexBuffer::GLVertex2DLayout), sizeof(GLVertex2D));

    const int vertexCount = effectiveShape.size() * 6;
    if (auto result = vbo->map<GLVertex2D>(6 + vertexCount)) {
        auto map = *result;

        size_t vboIndex = 0;

        // The geometry that will be blurred offscreen, in logical pixels.
        {
            const RectF localRect = RectF(0, 0, backgroundRect.width(), backgroundRect.height());

            const float x0 = localRect.left();
            const float y0 = localRect.top();
            const float x1 = localRect.right();
            const float y1 = localRect.bottom();

            const float u0 = x0 / backgroundRect.width();
            const float v0 = 1.0f - y0 / backgroundRect.height();
            const float u1 = x1 / backgroundRect.width();
            const float v1 = 1.0f - y1 / backgroundRect.height();

            // first triangle
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y0),
                .texcoord = QVector2D(u0, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y1),
                .texcoord = QVector2D(u1, v1),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y1),
                .texcoord = QVector2D(u0, v1),
            };

            // second triangle
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y0),
                .texcoord = QVector2D(u0, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y0),
                .texcoord = QVector2D(u1, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y1),
                .texcoord = QVector2D(u1, v1),
            };
        }

        // The geometry that will be painted on screen, in device pixels.
        for (const RectF &rect : effectiveShape) {
            const float x0 = rect.left();
            const float y0 = rect.top();
            const float x1 = rect.right();
            const float y1 = rect.bottom();

            const float u0 = x0 / scaledBackgroundRect.width();
            const float v0 = 1.0f - y0 / scaledBackgroundRect.height();
            const float u1 = x1 / scaledBackgroundRect.width();
            const float v1 = 1.0f - y1 / scaledBackgroundRect.height();

            // first triangle
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y0),
                .texcoord = QVector2D(u0, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y1),
                .texcoord = QVector2D(u1, v1),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y1),
                .texcoord = QVector2D(u0, v1),
            };

            // second triangle
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x0, y0),
                .texcoord = QVector2D(u0, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y0),
                .texcoord = QVector2D(u1, v0),
            };
            map[vboIndex++] = GLVertex2D{
                .position = QVector2D(x1, y1),
                .texcoord = QVector2D(u1, v1),
            };
        }

        vbo->unmap();
    } else {
        qCWarning(AMBROSIA_GLASS) << "Failed to map vertex buffer";
        return;
    }

    vbo->bindArrays();

    // The downsample pass of the dual Kawase algorithm: the background will be scaled down 50% every iteration.
    {
        ShaderManager::instance()->pushShader(m_downsamplePass.shader.get());

        QMatrix4x4 projectionMatrix;
        projectionMatrix.ortho(QRectF(0.0, 0.0, backgroundRect.width(), backgroundRect.height()));

        m_downsamplePass.shader->setUniform(m_downsamplePass.mvpMatrixLocation, projectionMatrix);
        m_downsamplePass.shader->setUniform(m_downsamplePass.offsetLocation, material.offset);

        for (size_t i = 1; i < renderInfo.framebuffers.size(); ++i) {
            const auto &read = renderInfo.framebuffers[i - 1];
            const auto &draw = renderInfo.framebuffers[i];

            const QVector2D halfpixel(0.5 / read->colorAttachment()->width(),
                                      0.5 / read->colorAttachment()->height());
            m_downsamplePass.shader->setUniform(m_downsamplePass.halfpixelLocation, halfpixel);

            read->colorAttachment()->bind();

            GLFramebuffer::pushFramebuffer(draw.get());
            vbo->draw(GL_TRIANGLES, 0, 6);
        }

        ShaderManager::instance()->popShader();
    }

    // The upsample pass of the dual Kawase algorithm: the background will be scaled up 200% every iteration.
    {
        ShaderManager::instance()->pushShader(m_upsamplePass.shader.get());

        QMatrix4x4 projectionMatrix;
        projectionMatrix.ortho(QRectF(0.0, 0.0, backgroundRect.width(), backgroundRect.height()));

        m_upsamplePass.shader->setUniform(m_upsamplePass.mvpMatrixLocation, projectionMatrix);
        m_upsamplePass.shader->setUniform(m_upsamplePass.offsetLocation, material.offset);

        for (size_t i = renderInfo.framebuffers.size() - 1; i > 1; --i) {
            GLFramebuffer::popFramebuffer();
            const auto &read = renderInfo.framebuffers[i];

            const QVector2D halfpixel(0.5 / read->colorAttachment()->width(),
                                      0.5 / read->colorAttachment()->height());
            m_upsamplePass.shader->setUniform(m_upsamplePass.halfpixelLocation, halfpixel);

            read->colorAttachment()->bind();

            vbo->draw(GL_TRIANGLES, 0, 6);
        }

        ShaderManager::instance()->popShader();
    }

    const float modulation = opacity * opacity;

    // The last pass: back onto the screen, inside the sheet's outline.
    {
        ShaderManager::instance()->pushShader(m_onscreenPass.shader.get());

        QMatrix4x4 projectionMatrix = viewport.projectionMatrix();
        projectionMatrix.translate(scaledBackgroundRect.x(), scaledBackgroundRect.y());

        if (renderInfo.framebuffers.size() < 2) {
            ShaderManager::instance()->popShader();
            vbo->unbindArrays();
            return;
        }
        GLFramebuffer::popFramebuffer();
        const auto &read = renderInfo.framebuffers[1];

        const QVector2D halfpixel(0.5 / read->colorAttachment()->width(),
                                  0.5 / read->colorAttachment()->height());

        // The outline, in device pixels from the background's corner:
        // a pane's own, the window's where it has rounded corners, or none
        // (a box far wider than anything drawn).
        QVector4D box(0, 0, 1.0e6, 1.0e6);
        QVector4D corners;
        // Only a pane is a lens: another app's blur is a blur.
        QVector4D lens;
        // A pane is drawn by its material's law: whole where its owner lays
        // no tint over it, else the law as it comes out under that tint.
        // The knee goes by the pane's smaller side as designed (not as an
        // animation has it scaled). Another app's blur is as it is.
        const bool isBackdrop = std::string_view(material.name) == "backdrop";
        const bool isClear = std::string_view(material.name).starts_with("clear");
        const bool isDark = std::string_view(material.name).ends_with("_dark");
        QVector3D tone(1, 0, 0);
        if (sheet.pane) {
            const Tokens::Law &law = sheet.whole ? material.whole : material.tinted;
            const float side = std::min(sheet.box.width(), sheet.box.height());
            const float along = std::clamp((side - Tokens::toneSmall) / (Tokens::toneLarge - Tokens::toneSmall), 0.0f, 1.0f);
            float gain = law.gain;
            float knee = law.kneeSmall + (law.kneeLarge - law.kneeSmall) * along;
            float lift = law.lift;
            // macOS 27.3 Golden Gate NSGlassTintAmount (0.0 Clear .. 0.5 Default .. 1.0 Tinted):
            // empirically fitted to NSGlassEffectView (exact identity at 0.5; modulates regular/thin/thick
            // at full strength and clear at 0.75x so Spotlight, Menus, Notifications & Dock respond live).
            if (!isBackdrop && std::abs(m_glassTint - 0.5f) > 0.001f) {
                const float w = isClear ? 0.75f : 1.0f;
                if (!isDark) {
                    if (m_glassTint < 0.5f) {
                        const float s = (0.5f - m_glassTint) * 2.0f * w;
                        gain *= (1.0f + 0.286f * s);
                        lift = std::max(0.0f, lift - 0.122f * s);
                    } else {
                        const float s = (m_glassTint - 0.5f) * 2.0f * w;
                        gain *= (1.0f - 0.388f * s);
                        lift = std::min(0.95f, lift + 0.168f * s);
                    }
                } else {
                    if (m_glassTint < 0.5f) {
                        const float s = (0.5f - m_glassTint) * 2.0f * w;
                        knee *= (1.0f - 0.10f * s);
                    } else {
                        const float s = (m_glassTint - 0.5f) * 2.0f * w;
                        gain *= (1.0f - 0.39f * s);
                        knee *= (1.0f - 0.39f * s);
                        lift = std::min(0.45f, lift + 0.024f * s);
                    }
                }
            }
            tone = QVector3D(gain, knee, lift);
        }
        if (sheet.pane) {
            // The design's lens, in this view's pixels (the shader fits
            // it to the pane's corner and size). Backdrop is blur-only, no lens.
            // Live macOS 27.2.1 ⌘Tab & Dock (clear) use a shallower ~12-pt lip
            // bevel (~0.30x of NSGlassEffectView's 43-pt bevel).
            const qreal scale = viewport.scale() * std::min(data.xScale(), data.yScale());
            const qreal bevelScale = isClear ? 0.30 : 1.0;
            if (!isBackdrop) {
                lens = QVector4D(Tokens::lens.bevel * scale * bevelScale, Tokens::lens.depth * scale * bevelScale, Tokens::lens.index, Tokens::lens.whole * scale);
            }

            const RectF outline = RectF{
                w->pos().x() + sheet.box.x() * data.xScale() + data.xTranslation(),
                w->pos().y() + sheet.box.y() * data.yScale() + data.yTranslation(),
                sheet.box.width() * data.xScale(),
                sheet.box.height() * data.yScale(),
            };
            const RectF nativeBox = outline.scaled(viewport.scale()).translated(-scaledBackgroundRect.topLeft());
            const float radius = sheet.radius * viewport.scale() * std::min(data.xScale(), data.yScale());
            box = QVector4D(nativeBox.x() + nativeBox.width() * 0.5, nativeBox.y() + nativeBox.height() * 0.5, nativeBox.width() * 0.5, nativeBox.height() * 0.5);
            corners = QVector4D(radius, radius, radius, radius);
        } else if (w->window()) {
            if (const BorderRadius cornerRadius = w->window()->borderRadius(); !cornerRadius.isNull()) {
                const RectF transformedRect = RectF{
                    w->frameGeometry().x() + data.xTranslation(),
                    w->frameGeometry().y() + data.yTranslation(),
                    w->frameGeometry().width() * data.xScale(),
                    w->frameGeometry().height() * data.yScale(),
                };
                const RectF nativeBox = transformedRect
                                            .scaled(viewport.scale())
                                            .rounded()
                                            .translated(-scaledBackgroundRect.topLeft());
                box = QVector4D(nativeBox.horizontalCenter(), nativeBox.verticalCenter(), nativeBox.width() * 0.5, nativeBox.height() * 0.5);
                corners = cornerRadius.scaled(viewport.scale()).rounded().toVector();
            }
        }

        const float paneScale = float(viewport.scale() * std::min(data.xScale(), data.yScale()));
        // Rim optical parameters measured on macOS 27.3 Golden Gate (Dock, ⌘Tab, NSGlassEffectView):
        // x: specular rim strength (stronger on clear Dock/⌘Tab, gentler on regular cards),
        // y: light-mode specular lift (0.26 clear -> +48/255 on black, +41 on mid, +19 on white),
        // z: dark appearance flag, w: side cut-glass edge darkening.
        const QVector4D rim = (sheet.pane && sheet.whole && !isBackdrop)
            ? QVector4D(isClear ? 0.80f : 0.62f, isClear ? 0.26f : 0.16f, isDark ? 1.0f : 0.0f, 0.35f)
            : QVector4D(0.0f, 0.0f, isDark ? 1.0f : 0.0f, 0.0f);

        m_onscreenPass.shader->setUniform(m_onscreenPass.mvpMatrixLocation, projectionMatrix);
        m_onscreenPass.shader->setUniform(m_onscreenPass.colorMatrixLocation, m_colorMatrices[sheet.material]);
        m_onscreenPass.shader->setUniform(m_onscreenPass.halfpixelLocation, halfpixel);
        m_onscreenPass.shader->setUniform(m_onscreenPass.offsetLocation, material.offset);
        m_onscreenPass.shader->setUniform(m_onscreenPass.boxLocation, box);
        m_onscreenPass.shader->setUniform(m_onscreenPass.cornerRadiusLocation, corners);
        m_onscreenPass.shader->setUniform(m_onscreenPass.opacityLocation, modulation);
        m_onscreenPass.shader->setUniform(m_onscreenPass.noiseLocation, Tokens::noise);
        m_onscreenPass.shader->setUniform(m_onscreenPass.lensLocation, lens);
        m_onscreenPass.shader->setUniform(m_onscreenPass.toneLocation, tone);
        m_onscreenPass.shader->setUniform(m_onscreenPass.lightLocation, QVector3D(Tokens::light.x, Tokens::light.y, Tokens::light.strength));
        m_onscreenPass.shader->setUniform(m_onscreenPass.texelLocation, QVector2D(1.0 / scaledBackgroundRect.width(), 1.0 / scaledBackgroundRect.height()));
        m_onscreenPass.shader->setUniform(m_onscreenPass.texUnitLocation, 0);
        m_onscreenPass.shader->setUniform(m_onscreenPass.rimLocation, rim);
        m_onscreenPass.shader->setUniform(m_onscreenPass.scaleLocation, paneScale);

        read->colorAttachment()->bind();

        glEnable(GL_BLEND);
        glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);

        vbo->draw(GL_TRIANGLES, 6, vertexCount);

        glDisable(GL_BLEND);

        ShaderManager::instance()->popShader();
    }

    vbo->unbindArrays();
}

void GlassEffect::trackLayerSurface(KWin::LayerSurfaceV1Interface *layerSurface)
{
    if (!layerSurface) {
        return;
    }
    const QString scope = layerSurface->scope();
    SurfaceInterface *surf = layerSurface->surface();
    if (!surf) {
        return;
    }
    if (scope == QLatin1String("ambrosia-search")) {
        m_searchSurfaces.insert(surf);
        connect(layerSurface, &QObject::destroyed, this, [this, surf]() {
            m_searchSurfaces.remove(surf);
        });
        connect(surf, &QObject::destroyed, this, [this, surf]() {
            m_searchSurfaces.remove(surf);
        });
    }
    if (scope.startsWith(QLatin1String("ambrosia-")) || scope == QLatin1String("dock")) {
        if (ClientConnection *client = surf->client()) {
            const pid_t pid = client->processId();
            if (pid > 0) {
                m_shellPid = pid;
                m_shellDisconnected = false;
                connect(client, &QObject::destroyed, this, [this, pid]() {
                    if (m_shellPid == pid) {
                        m_shellPid = 0;
                        m_shellDisconnected = true;
                        endSearchCapture();
                    }
                });
            }
        }
    }
}

bool GlassEffect::readShellProcState(char &state, quint64 &cpuTicks) const
{
    state = '?';
    cpuTicks = 0;
    if (m_shellDisconnected || m_shellPid <= 0) {
        return false;
    }
    // Read the Qt main thread's stat (/proc/<pid>/task/<pid>/stat) so background
    // PipeWire/render threads cannot mask a deadlocked/sleeping main thread.
    const qint64 pid = static_cast<qint64>(m_shellPid);
    QFile statFile(QStringLiteral("/proc/%1/task/%1/stat").arg(pid));
    if (!statFile.open(QIODevice::ReadOnly)) {
        statFile.setFileName(QStringLiteral("/proc/%1/stat").arg(pid));
        if (!statFile.open(QIODevice::ReadOnly)) {
            return false;
        }
    }
    const QByteArray raw = statFile.read(1024);
    const qsizetype closeParen = raw.lastIndexOf(')');
    if (closeParen < 0 || closeParen + 2 >= raw.size()) {
        return false;
    }
    state = raw.at(closeParen + 2);
    // Fields after ") ": 0=state, 1=ppid, ..., 11=utime, 12=stime
    const QList<QByteArray> fields = raw.mid(closeParen + 2).split(' ');
    if (fields.size() > 12) {
        bool okU = false, okS = false;
        const quint64 utime = fields[11].toULongLong(&okU);
        const quint64 stime = fields[12].toULongLong(&okS);
        if (okU && okS) {
            cpuTicks = utime + stime;
        }
    }
    return true;
}

bool GlassEffect::isShellAlive() const
{
    char state = '?';
    quint64 ticks = 0;
    if (!readShellProcState(state, ticks)) {
        return false;
    }
    // Reject stopped (SIGSTOP/SIGTSTP: 'T', tracing stop: 't'), zombie ('Z'),
    // and dead ('X'/'x') processes immediately so a hung/killed shell never
    // swallows keystrokes.
    return state != 'T' && state != 't' && state != 'Z' && state != 'X' && state != 'x';
}

bool GlassEffect::hasSearchAck(quint64 seq) const
{
    const QByteArray rt = qgetenv("XDG_RUNTIME_DIR");
    if (rt.isEmpty() || seq == 0) {
        return false;
    }
    const QByteArray path = rt + "/ambrosia-search.ack";
    struct stat st;
    if (::lstat(path.constData(), &st) != 0 || !S_ISREG(st.st_mode) || st.st_uid != ::getuid() || st.st_size > 256) {
        return false;
    }
    const int fd = ::open(path.constData(), O_RDONLY | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) {
        return false;
    }
    char buf[128];
    const ssize_t n = ::read(fd, buf, sizeof(buf) - 1);
    ::close(fd);
    if (n <= 0) {
        return false;
    }
    buf[n] = '\0';
    const QByteArray got = QByteArray(buf, static_cast<qsizetype>(n)).trimmed();
    const QByteArray expectAck = QByteArrayLiteral("ack:") + QByteArray::number(seq);
    return got == expectAck;
}

bool GlassEffect::isSearchWindow(const KWin::EffectWindow *w) const
{
    if (!w || w->isDesktop() || w->isDock() || w->isPopupWindow()) {
        return false;
    }
    if (SurfaceInterface *surf = w->surface()) {
        if (m_searchSurfaces.contains(surf)) {
            return true;
        }
    }
    if (w->caption() == QLatin1String("ambrosia-search")
        || w->windowRole() == QLatin1String("ambrosia-search")
        || w->windowClass().contains(QLatin1String("ambrosia-search"), Qt::CaseInsensitive)) {
        return true;
    }
    return false;
}

bool GlassEffect::isSearchFocused() const
{
    if (waylandServer() && waylandServer()->seat()) {
        if (SurfaceInterface *surf = waylandServer()->seat()->focusedKeyboardSurface()) {
            if (m_searchSurfaces.contains(surf)) {
                return true;
            }
            if (EffectWindow *fw = effects->findWindow(surf)) {
                return isSearchWindow(fw);
            }
            return false;
        }
    }
    return isSearchWindow(effects->activeWindow());
}

bool GlassEffect::sendShellFifo(const QByteArray &line)
{
    if (line.isEmpty() || line.size() > 1024 || !line.endsWith('\n')) {
        return false;
    }
    const QByteArray rt = qgetenv("XDG_RUNTIME_DIR");
    if (rt.isEmpty()) {
        return false;
    }
    const QByteArray path = rt + "/ambrosia-shell.cmd";
    struct stat st;
    if (::lstat(path.constData(), &st) != 0) {
        return false;
    }
    if (!S_ISFIFO(st.st_mode) || st.st_uid != ::getuid()) {
        return false;
    }
    const int fd = ::open(path.constData(), O_WRONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0) {
        return false;
    }
    const ssize_t n = ::write(fd, line.constData(), static_cast<size_t>(line.size()));
    ::close(fd);
    return n == line.size();
}

void GlassEffect::flushPendingSearchCmds()
{
    if (m_pendingSearchCmds.isEmpty()) {
        return;
    }
    const QList<QByteArray> queued = m_pendingSearchCmds;
    m_pendingSearchCmds.clear();
    for (const QByteArray &cmd : queued) {
        if (!sendShellFifo(cmd)) {
            break;
        }
    }
}

void GlassEffect::endSearchCapture()
{
    m_searchCaptureTimer.stop();
    m_searchCapturing = false;
    m_searchSubmitted = false;
    m_pendingSearchCmds.clear();
    m_captureStartSurface = nullptr;
}

void GlassEffect::onSearchWatchdogTick()
{
    if (!m_searchCapturing) {
        m_searchCaptureTimer.stop();
        return;
    }
    if (isSearchFocused()) {
        flushPendingSearchCmds();
        endSearchCapture();
        return;
    }
    char state = '?';
    quint64 cpuTicks = 0;
    if (!readShellProcState(state, cpuTicks)
        || state == 'T' || state == 't' || state == 'Z' || state == 'X' || state == 'x') {
        endSearchCapture();
        return;
    }
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    const bool acked = hasSearchAck(m_searchSeq);
    const quint64 deltaTicks = cpuTicks > m_shellLastCpuTicks ? (cpuTicks - m_shellLastCpuTicks) : 0;
    m_shellLastCpuTicks = cpuTicks;
    // Count CPU progress only when the Qt main thread is actively busy (state 'R'
    // or >= 2 ticks / ~20 ms CPU in the 200 ms interval), so a sleeping/deadlocked
    // main thread with occasional background/clock wakeups still releases at 1.2 s.
    const bool makingCpuProgress = (state == 'R') || (deltaTicks >= 2);
    if (acked || makingCpuProgress) {
        m_searchLastProgressMs = nowMs;
    }
    // Hard safety cap: never hold keyboard capture longer than 6 s total even
    // for an extremely slow shell, and drop capture after 1.2 s of zero CPU
    // progress + no Qt main-thread ack (deadlocked/hung shell).
    const qint64 elapsedMs = nowMs - m_searchCaptureStartedMs;
    const qint64 idleMs = nowMs - m_searchLastProgressMs;
    if (elapsedMs >= 6000 || (!acked && idleMs >= 1200)) {
        endSearchCapture();
    }
}

void GlassEffect::triggerSearch()
{
    if (m_searchCapturing) {
        endSearchCapture();
        sendShellFifo(QByteArrayLiteral("searchClose\n"));
        return;
    }
    if (isSearchFocused()) {
        sendShellFifo(QByteArrayLiteral("search\n"));
        return;
    }
    char state = '?';
    quint64 cpuTicks = 0;
    if (!readShellProcState(state, cpuTicks)
        || state == 'T' || state == 't' || state == 'Z' || state == 'X' || state == 'x') {
        return;
    }
    const quint64 seq = ++m_searchSeq;
    const QByteArray msg = QByteArrayLiteral("search\t") + QByteArray::number(seq) + '\n';
    if (!sendShellFifo(msg)) {
        return;
    }
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    m_searchCapturing = true;
    m_searchSubmitted = false;
    m_pendingSearchCmds.clear();
    m_searchCaptureStartedMs = nowMs;
    m_searchLastProgressMs = nowMs;
    m_shellLastCpuTicks = cpuTicks;
    m_captureStartSurface = (waylandServer() && waylandServer()->seat())
        ? waylandServer()->seat()->focusedKeyboardSurface()
        : nullptr;
    m_searchCaptureTimer.start();
}

bool GlassEffect::handleSearchPointerButton(KWin::PointerButtonEvent *event)
{
    if (m_searchCapturing && event && event->state == KWin::PointerButtonState::Pressed) {
        // Clicking anywhere while Spotlight is still opening cancels early
        // capture immediately so the user is never trapped.
        endSearchCapture();
        sendShellFifo(QByteArrayLiteral("searchClose\n"));
    }
    return false;
}

bool GlassEffect::handleSearchKey(KWin::KeyboardKeyEvent *event)
{
    if (!event || !m_valid || effects->isScreenLocked()) {
        return false;
    }
    if (event->state == KWin::KeyboardKeyState::Released) {
        if (m_consumedScanCodes.remove(event->nativeScanCode)) {
            return true;
        }
        return false;
    }
    // Check Spotlight shortcut (default Meta+Space, or user-customized shortcut)
    // synchronously inside KWin's input chain before GlobalShortcut / Forward.
    if (event->state == KWin::KeyboardKeyState::Pressed && !m_searchShortcuts.isEmpty()) {
        const QKeyCombination pressed(event->modifiersRelevantForGlobalShortcuts, event->key);
        const QKeySequence pressedSeq(pressed);
        bool matched = false;
        for (const QKeySequence &seq : std::as_const(m_searchShortcuts)) {
            if (!seq.isEmpty() && seq == pressedSeq) {
                matched = true;
                break;
            }
        }
        if (matched) {
            m_consumedScanCodes.insert(event->nativeScanCode);
            triggerSearch();
            return true;
        }
    }
    if (event->state == KWin::KeyboardKeyState::Pressed && !m_inputSwitchShortcuts.isEmpty()) {
        const QKeyCombination pressed(event->modifiersRelevantForGlobalShortcuts, event->key);
        const QKeySequence pressedSeq(pressed);
        for (const QKeySequence &seq : std::as_const(m_inputSwitchShortcuts)) {
            if (!seq.isEmpty() && seq == pressedSeq) {
                m_consumedScanCodes.insert(event->nativeScanCode);
                sendShellFifo(QByteArrayLiteral("inputSwitch\n"));
                return true;
            }
        }
    }
    if (!m_searchCapturing) {
        return false;
    }
    // The instant Search.qml owns real Wayland keyboard focus, flush buffered
    // keystrokes in order and let subsequent keystrokes flow natively through Wayland.
    if (isSearchFocused()) {
        flushPendingSearchCmds();
        endSearchCapture();
        return false;
    }
    // If the shell stopped, died, or another non-Spotlight window took focus
    // (e.g. Welcome / Installer / dialog), stop capturing immediately so typing
    // is never swallowed.
    if (!isShellAlive()) {
        endSearchCapture();
        return false;
    }
    if (waylandServer() && waylandServer()->seat()) {
        SurfaceInterface *curSurf = waylandServer()->seat()->focusedKeyboardSurface();
        if (curSurf && curSurf != m_captureStartSurface) {
            endSearchCapture();
            return false;
        }
    }
    if (event->state != KWin::KeyboardKeyState::Pressed && event->state != KWin::KeyboardKeyState::Repeated) {
        return false;
    }
    switch (event->key) {
    case Qt::Key_Shift:
    case Qt::Key_Control:
    case Qt::Key_Alt:
    case Qt::Key_Meta:
    case Qt::Key_Super_L:
    case Qt::Key_Super_R:
    case Qt::Key_Hyper_L:
    case Qt::Key_Hyper_R:
    case Qt::Key_AltGr:
    case Qt::Key_CapsLock:
    case Qt::Key_NumLock:
    case Qt::Key_ScrollLock:
        // Never swallow modifier keys so KWin's modifier state stays exact.
        return false;
    case Qt::Key_Escape:
        m_consumedScanCodes.insert(event->nativeScanCode);
        endSearchCapture();
        sendShellFifo(QByteArrayLiteral("searchClose\n"));
        return true;
    case Qt::Key_Backspace:
        m_consumedScanCodes.insert(event->nativeScanCode);
        if (!m_searchSubmitted && m_pendingSearchCmds.size() < 256) {
            m_pendingSearchCmds.append(QByteArrayLiteral("searchBackspace\n"));
        }
        return true;
    case Qt::Key_Return:
    case Qt::Key_Enter:
        m_consumedScanCodes.insert(event->nativeScanCode);
        if (!m_searchSubmitted && m_pendingSearchCmds.size() < 256) {
            m_searchSubmitted = true;
            m_pendingSearchCmds.append(QByteArrayLiteral("searchSubmit\n"));
        }
        return true;
    default:
        break;
    }
    if ((event->modifiers & (Qt::ControlModifier | Qt::AltModifier | Qt::MetaModifier)) != 0) {
        return false;
    }
    QString clean;
    clean.reserve(event->text.size());
    for (const QChar ch : event->text) {
        if (ch.unicode() >= 0x20 && ch.unicode() != 0x7f) {
            clean.append(ch);
        }
    }
    if (!clean.isEmpty()) {
        m_consumedScanCodes.insert(event->nativeScanCode);
        if (!m_searchSubmitted && m_pendingSearchCmds.size() < 256) {
            m_pendingSearchCmds.append(QByteArrayLiteral("searchType\t") + clean.toUtf8() + '\n');
        }
        return true;
    }
    return false;
}

bool GlassEffect::isActive() const
{
    return m_valid && !effects->isScreenLocked();
}

bool GlassEffect::blocksDirectScanout() const
{
    return false;
}

} // namespace Ambrosia

#include "moc_glass.cpp"
