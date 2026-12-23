#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "shadow.h"
#include "../../kit/placing.h"

#include <KWindowSystem>

#include <QClipboard>
#include <QCoreApplication>
#include <QDesktopServices>
#include <QGuiApplication>
#include <QImage>
#include <QPalette>
#include <QQuickWindow>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>

App *App::s_instance = nullptr;

App::App(const Options &options, QObject *parent)
    : QObject(parent)
    , m_options(options)
{
    s_instance = this;
    updateDark();
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::updateDark);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::accentChanged);
    kitWatchHighlight(this, [this] { emit accentChanged(); });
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

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

QString App::version() const
{
    return QStringLiteral(MESSAGES_VERSION);
}

void App::updateDark()
{
    bool next = false;
    if (m_options.appearance == QLatin1String("dark"))
        next = true;
    else if (m_options.appearance == QLatin1String("light"))
        next = false;
    else
        next = QGuiApplication::styleHints()->colorScheme() == Qt::ColorScheme::Dark;
    if (next != m_dark) {
        m_dark = next;
        Q_EMIT darkChanged();
    }
}

void App::decorate(QQuickWindow *window, int radius)
{
    MessagesShadow::install(window, radius);
}

void App::shown(QQuickWindow *window)
{
    if (!window) return;
    if (!m_options.grab.isEmpty()) {
        QTimer::singleShot(320, window, [this, window] {
            finishGrab(window, m_options.grab);
        });
    }
}

void App::activate(QQuickWindow *window)
{
    if (!window) return;
    window->raise();
    window->requestActivate();
}

void App::finishGrab(QQuickWindow *window, const QString &path)
{
    if (!window) return;
    const QImage img = window->grabWindow();
    img.save(path);
    QCoreApplication::quit();
}

void App::copyText(const QString &text)
{
    if (QClipboard *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void App::openUrl(const QString &url)
{
    const QUrl parsed = QUrl::fromUserInput(url.trimmed());
    if (parsed.isValid())
        QDesktopServices::openUrl(parsed);
}

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
}
