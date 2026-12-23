#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QCoreApplication>
#include <QGuiApplication>
#include <QImage>
#include <QPalette>
#include <QStyleHints>
#include <QTimer>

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
    return QStringLiteral(MAIL_VERSION);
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
    if (!window)
        return;
    if (auto *shadow = makeShadow(window, radius, window->effectiveDevicePixelRatio())) {
        shadow->setWindow(window);
        shadow->create();
    }
}

void App::shown(QQuickWindow *window)
{
    if (!window || m_options.grab.isEmpty())
        return;
    QTimer::singleShot(450, window, [this, window]() {
        window->grabWindow().save(m_options.grab);
        QCoreApplication::quit();
    });
}

void App::activate(QQuickWindow *window)
{
    if (!window)
        return;
    window->show();
    window->raise();
    window->requestActivate();
}

void App::Show(const QString &mailto, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    if (!mailto.isEmpty())
        Q_EMIT composeMailto(mailto);
}
