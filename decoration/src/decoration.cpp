#include "decoration.h"
#include "button.h"
#include "shadow.h"

#include <KDecoration3/DecoratedWindow>
#include <KDecoration3/DecorationSettings>
#include <KDecoration3/ScaleHelpers>

#include <QDateTime>
#include <QDir>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QFontMetricsF>
#include <QGuiApplication>
#include <QHoverEvent>
#include <QLocale>
#include <QPainter>
#include <QPainterPath>
#include <QSettings>
#include <QStandardPaths>

namespace Ambrosia {

static bool hasArabicScript(const QString &s)
{
    for (QChar ch : s) {
        const ushort u = ch.unicode();
        if ((u >= 0x0600 && u <= 0x06FF) || (u >= 0x0750 && u <= 0x077F)
            || (u >= 0x08A0 && u <= 0x08FF) || (u >= 0xFB50 && u <= 0xFDFF)
            || (u >= 0xFE70 && u <= 0xFEFF))
            return true;
    }
    return false;
}

static bool isSessionRtl()
{
    const auto checkTag = [](const QString &raw) -> int {
        const QString tag = raw.section(QLatin1Char(':'), 0, 0).section(QLatin1Char('.'), 0, 0).trimmed();
        if (tag.isEmpty() || tag == QLatin1String("C") || tag == QLatin1String("POSIX"))
            return -1;
        return QLocale(tag).textDirection() == Qt::RightToLeft ? 1 : 0;
    };
    for (const char *var : {"LC_ALL", "LC_MESSAGES", "LANGUAGE", "LANG"}) {
        const int r = checkTag(qEnvironmentVariable(var));
        if (r >= 0)
            return r == 1;
    }
    return QLocale::system().textDirection() == Qt::RightToLeft || QGuiApplication::isRightToLeft();
}

// A window's title as a Mac would show it: a KDE or Mozilla app ends its
// titles with its own name after a dash ("mina — bash — Konsole",
// "A page — Mozilla Firefox"), which a Mac's windows never do. Where what
// follows the last dash is the app's name (it ends with the window's class,
// or the class with it, spaces and case aside), it is left off.
static QString title(const QString &caption, const QString &windowClass)
{
    static const QString dashes[] = {QStringLiteral(" — "), QStringLiteral(" – "), QStringLiteral(" - ")};
    const auto bare = [](const QString &text) { return text.toLower().remove(QLatin1Char(' ')).remove(QLatin1Char('-')); };
    const QString app = bare(windowClass.section(QLatin1Char('.'), -1).section(QLatin1Char(' '), -1));
    if (app.isEmpty())
        return caption;
    for (const QString &dash : dashes) {
        const int at = caption.lastIndexOf(dash);
        if (at <= 0)
            continue;
        const QString last = bare(caption.mid(at + dash.size()));
        if (!last.isEmpty() && (last.endsWith(app) || app.endsWith(last)))
            return caption.left(at);
    }
    return caption;
}

// One shared kdeglobals watcher across all KWin-decorated windows so toggling
// Increase Contrast, Show Borders, or Differentiate Without Color updates every
// open window frame and traffic light live without opening per-window FDs.
static QFileSystemWatcher *a11yWatcher()
{
    static QFileSystemWatcher *watcher = []() {
        auto *w = new QFileSystemWatcher;
        const QString base = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        const QString cfg = base.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : base;
        if (!cfg.isEmpty()) {
            const QString file = cfg + QStringLiteral("/kdeglobals");
            if (QFileInfo(cfg).isDir())
                w->addPath(cfg);
            if (QFileInfo(file).isFile())
                w->addPath(file);
            auto rewatch = [w, file](const QString &) {
                if (QFileInfo(file).isFile() && !w->files().contains(file))
                    w->addPath(file);
            };
            QObject::connect(w, &QFileSystemWatcher::directoryChanged, w, rewatch);
            QObject::connect(w, &QFileSystemWatcher::fileChanged, w, rewatch);
        }
        return w;
    }();
    return watcher;
}

using namespace KDecoration3;

// The frame has no borders, as on a Mac; KWin still lets an edge be grabbed
// this far outside it to resize.
constexpr qreal resizeReach = 6;
// The lights sit centered in the titlebar, as far from the left as from the top.
constexpr qreal inset = (Tokens::titlebar - Tokens::diameter) / 2;

Decoration::Decoration(QObject *parent, const QVariantList &args)
    : KDecoration3::Decoration(parent, args)
{
}

bool Decoration::init()
{
    auto *w = window();
    if (!w)
        return false;
    m_rtl = isSessionRtl();
    if (m_rtl) {
        // Construct explicitly in RTL because KWin swaps decorationButtonsLeft() with
        // ButtonsOnRight (empty in kwinrc). DecorationButtonGroup lays out buttons
        // right-to-left when QGuiApplication::isRightToLeft() is true (index 0 on right),
        // so add [Close, Minimize, Maximize] forward when Qt is RTL and reversed otherwise
        // to always place Close (red) outermost right and Maximize (green) innermost left.
        m_lights = new DecorationButtonGroup(this);
        m_lights->setSpacing(Tokens::gap);
        const auto populateRtl = [this] {
            const auto existing = m_lights->buttons();
            for (auto *btn : existing) {
                m_lights->removeButton(btn);
                btn->deleteLater();
            }
            const QList<DecorationButtonType> types = {
                DecorationButtonType::Close,
                DecorationButtonType::Minimize,
                DecorationButtonType::Maximize,
            };
            if (QGuiApplication::isRightToLeft()) {
                for (int i = 0; i < types.size(); ++i) {
                    if (auto *btn = Button::create(types[i], this, m_lights))
                        m_lights->addButton(btn);
                }
            } else {
                for (int i = types.size() - 1; i >= 0; --i) {
                    if (auto *btn = Button::create(types[i], this, m_lights))
                        m_lights->addButton(btn);
                }
            }
            if (m_schemeReady)
                updateLayout();
        };
        populateRtl();
        if (auto s = settings()) {
            connect(s.get(), &DecorationSettings::decorationButtonsLeftChanged, this, populateRtl);
            connect(s.get(), &DecorationSettings::decorationButtonsRightChanged, this, populateRtl);
        }
    } else {
        m_lights = new DecorationButtonGroup(DecorationButtonGroup::Position::Left, this, &Button::create);
        m_lights->setSpacing(Tokens::gap);
    }

    connect(w, &DecoratedWindow::activeChanged, this, [this] {
        updateShadow();
        update();
    });
    connect(w, &DecoratedWindow::captionChanged, this, [this] { update(titleBar()); });
    connect(w, &DecoratedWindow::widthChanged, this, &Decoration::updateLayout);
    connect(w, &DecoratedWindow::maximizedChanged, this, &Decoration::updateLayout);
    connect(w, &DecoratedWindow::nextScaleChanged, this, &Decoration::updateLayout);
    connect(w, &DecoratedWindow::paletteChanged, this, &Decoration::updateScheme);
    if (auto s = settings())
        connect(s.get(), &DecorationSettings::fontChanged, this, [this] { update(); });
    if (auto *watcher = a11yWatcher()) {
        connect(watcher, &QFileSystemWatcher::fileChanged, this, &Decoration::updateScheme);
        connect(watcher, &QFileSystemWatcher::directoryChanged, this, &Decoration::updateScheme);
    }

    updateScheme();
    return true;
}

struct A11yFlags {
    bool diffWithoutColor = false;
    bool increaseContrast = false;
    bool showBorders = false;
};

// Shared stat-cached reader so directoryChanged on ~/.config only parses
// kdeglobals once across all open KWin windows when kdeglobals actually changes.
static A11yFlags readA11yFlags()
{
    static QDateTime lastMtime;
    static qint64 lastSize = -1;
    static A11yFlags cached;
    const QString base = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    const QString cfg = base.isEmpty() ? QDir::homePath() + QStringLiteral("/.config") : base;
    if (cfg.isEmpty())
        return cached;
    const QString file = cfg + QStringLiteral("/kdeglobals");
    const QFileInfo info(file);
    if (!info.exists() || !info.isFile() || info.size() > 1048576) {
        lastSize = -1;
        lastMtime = {};
        cached = {};
        return cached;
    }
    const QDateTime mtime = info.lastModified();
    const qint64 size = info.size();
    if (lastSize != size || lastMtime != mtime) {
        QSettings ini(file, QSettings::IniFormat);
        ini.beginGroup(QStringLiteral("Ambrosia"));
        cached.diffWithoutColor = ini.value(QStringLiteral("DifferentiateWithoutColor"), false).toBool();
        cached.increaseContrast = ini.value(QStringLiteral("IncreaseContrast"), false).toBool();
        cached.showBorders = ini.value(QStringLiteral("ShowBorders"), false).toBool();
        ini.endGroup();
        lastMtime = mtime;
        lastSize = size;
    }
    return cached;
}

// Light or dark from the window's color scheme, which the shell's appearance
// switch sets: the Ambrosia schemes' window color is the token's.
void Decoration::updateScheme()
{
    auto *w = window();
    if (!w)
        return;
    const bool nextDark = w->palette().color(QPalette::Window).lightnessF() < 0.5;
    const A11yFlags flags = readA11yFlags();
    if (m_schemeReady && nextDark == m_dark
        && flags.diffWithoutColor == m_diffWithoutColor
        && flags.increaseContrast == m_increaseContrast
        && flags.showBorders == m_showBorders)
        return;
    m_schemeReady = true;
    m_dark = nextDark;
    m_diffWithoutColor = flags.diffWithoutColor;
    m_increaseContrast = flags.increaseContrast;
    m_showBorders = flags.showBorders;
    updateLayout();
}

void Decoration::updateLayout()
{
    auto *w = window();
    if (!w)
        return;
    const bool maximized = w->isMaximized();
    const BorderRadius radius = maximized ? BorderRadius() : BorderRadius(Tokens::radius);

    setBorders(QMarginsF(0, Tokens::titlebar, 0, 0));
    setResizeOnlyBorders(maximized ? QMarginsF() : QMarginsF(resizeReach, resizeReach, resizeReach, resizeReach));
    setTitleBar(QRectF(0, 0, w->width(), Tokens::titlebar));
    setOpaque(maximized);
    setBorderRadius(radius);
    // The hairline outer edge: crisp dark outline in Dark mode, soft gray in Light (macOS 26 measured),
    // elevated to high-contrast outline when Accessibility ▸ Increase Contrast or Show Borders is enabled.
    const QColor borderCol = m_increaseContrast
        ? (m_dark ? QColor(142, 141, 139, 255) : QColor(92, 91, 90, 255))
        : m_showBorders
            ? (m_dark ? QColor(255, 255, 255, 92) : QColor(0, 0, 0, 72))
            : (m_dark ? QColor(0, 0, 0, 190) : QColor(0, 0, 0, 42));
    const qreal borderWidth = m_increaseContrast ? 1.5 : (m_showBorders ? 1.0 : pixelSize(w->nextScale()));
    setBorderOutline(maximized ? BorderOutline() : BorderOutline(borderWidth, borderCol, radius));
    const qreal lightsX = m_rtl
        ? qMax<qreal>(inset, w->width() - inset - m_lights->geometry().width())
        : inset;
    m_lights->setPos(QPointF(lightsX, inset));
    updateShadow();
    update();
}

void Decoration::updateShadow()
{
    auto *w = window();
    if (!w)
        return;
    setShadow(windowShadow(m_dark, w->isActive()));
}

void Decoration::paint(QPainter *painter, const QRectF &repaintArea)
{
    auto *w = window();
    if (!w)
        return;
    const QRectF bar = titleBar();
    const qreal r = w->isMaximized() ? 0 : Tokens::radius;

    // macOS 26 standard titled window bar (true sRGB): elevated #2e2d2d active /
    // #2c2b2b inactive in Dark, clean #ffffff in Light, exact 1pt top rim
    // (#474646/#403f3f Dark), and 0.5pt bottom divider (#383737/#363434 Dark, #e8e8e8 Light).
    const bool active = w->isActive();
    const QColor barFill = m_dark
        ? (active ? QColor(46, 45, 45) : QColor(44, 43, 43))
        : QColor(255, 255, 255);
    const QColor topRim = m_dark
        ? (active ? QColor(71, 70, 70) : QColor(64, 63, 63))
        : QColor(255, 255, 255);
    const QColor bottomLine = m_increaseContrast
        ? (m_dark ? QColor(142, 141, 139) : QColor(92, 91, 90))
        : m_showBorders
            ? (m_dark ? QColor(255, 255, 255, 92) : QColor(0, 0, 0, 72))
            : (m_dark
                ? (active ? QColor(56, 55, 55) : QColor(54, 52, 52))
                : QColor(232, 232, 232));
    const qreal bottomLineH = (m_increaseContrast || m_showBorders) ? 1.0 : 0.5;

    painter->save();
    painter->setRenderHint(QPainter::Antialiasing);
    painter->setClipRect(bar);
    QPainterPath body;
    body.addRoundedRect(QRectF(0, 0, bar.width(), bar.height() + r + 1), r, r);
    painter->fillPath(body, barFill);
    painter->fillPath(body.subtracted(body.translated(0, 1)), topRim);
    painter->fillRect(QRectF(0, bar.bottom() - bottomLineH, bar.width(), bottomLineH), bottomLine);
    painter->restore();

    // The title: macOS 26 aligns standard window titles 16.5pt past the zoom light,
    // Bold 13pt, muted charcoal/silver active & soft gray inactive (mirrored in Arabic RTL).
    const QRectF text = m_rtl
        ? bar.adjusted(16.0, 0, -(bar.width() - m_lights->geometry().left() + 16.5), 0)
        : bar.adjusted(m_lights->geometry().right() + 16.5, 0, -16.0, 0);
    if (text.width() > 0) {
        const QString shown = title(w->caption(), w->windowClass());
        auto s = settings();
        QFont font = s ? s->font() : QFont();
        font.setPixelSize(13);
        font.setWeight(QFont::Bold);
        // Zero tracking on cursive Arabic window captions so glyphs join cleanly (Round AFI).
        font.setLetterSpacing(QFont::AbsoluteSpacing, hasArabicScript(shown) ? 0.0 : -0.15);
        // macOS 27.3 measured active Dark title peak RGB (172, 170, 169).
        const QColor titleColor = m_dark
            ? (active ? QColor(172, 170, 169) : QColor(96, 95, 95))
            : (active ? QColor(89, 89, 89) : QColor(184, 184, 184));
        painter->save();
        painter->setFont(font);
        painter->setPen(titleColor);
        const int align = (m_rtl ? Qt::AlignRight : Qt::AlignLeft) | Qt::AlignVCenter | Qt::TextSingleLine;
        painter->drawText(text, align,
                          QFontMetricsF(font).elidedText(shown, Qt::ElideRight, text.width()));
        painter->restore();
    }

    m_lights->paint(painter, repaintArea);
}

void Decoration::hoverMoveEvent(QHoverEvent *event)
{
    // (Before the lights hear of it: the green one asks where the pointer is.)
    m_pointer = event->position();
    KDecoration3::Decoration::hoverMoveEvent(event);
    setLightsHovered(m_lights->geometry().contains(event->position()));
}

void Decoration::hoverLeaveEvent(QHoverEvent *event)
{
    KDecoration3::Decoration::hoverLeaveEvent(event);
    setLightsHovered(false);
}

void Decoration::setLightsHovered(bool hovered)
{
    if (hovered == m_lightsHovered)
        return;
    m_lightsHovered = hovered;
    update(m_lights->geometry());
}

} // namespace Ambrosia
