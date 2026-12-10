#include "app.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QDate>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLocale>
#include <QPalette>
#include <QQmlEngine>
#include <QStyleHints>
#include <QTimer>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    connect(qGuiApp, &QGuiApplication::paletteChanged, this, &App::appearanceChanged);
}

App *App::create(QQmlEngine *, QJSEngine *)
{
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

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

bool App::hour24() const
{
    // The locale's short time has no AM or PM in it.
    return !QLocale().timeFormat(QLocale::ShortFormat).contains(QLatin1Char('a'), Qt::CaseInsensitive);
}

int App::firstWeekday() const
{
    // Qt counts Monday 1 to Sunday 7.
    return QLocale().firstDayOfWeek() % 7;
}

bool App::dayFirst() const
{
    const QString format = QLocale().dateFormat(QLocale::ShortFormat);
    const qsizetype day = format.indexOf(QLatin1Char('d')), month = format.indexOf(QLatin1Char('M'));
    return day >= 0 && month >= 0 && day < month;
}

QString App::shortDate(const QString &day) const
{
    const QDate date = QDate::fromString(day, Qt::ISODate);
    return date.isValid() ? QLocale().toString(date, QLocale::ShortFormat) : day;
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow->create())
        qWarning("Calendar: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(900, window, [this, window] {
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
    window->show();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
}

QVariantMap App::readFile(const QUrl &file) const
{
    const QString path = file.isLocalFile() ? file.toLocalFile() : file.toString();
    const QFileInfo info(path);
    QFile source(path);
    // (Sixteen megabytes: as the Store's largest.)
    if (!info.isFile() || info.size() > 16 * 1024 * 1024 || !source.open(QIODevice::ReadOnly))
        return {};
    return {{QStringLiteral("name"), info.completeBaseName()}, {QStringLiteral("text"), QString::fromUtf8(source.readAll())}};
}

QVariantList App::read(const QStringList &paths) const
{
    QVariantList files;
    for (const QString &path : paths) {
        const QVariantMap file = readFile(QUrl::fromLocalFile(QFileInfo(path).absoluteFilePath()));
        if (!file.isEmpty())
            files.append(file);
    }
    return files;
}

QVariantList App::takeFiles()
{
    const QVariantList files = read(m_options.files);
    m_options.files.clear();
    return files;
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    const QVariantList given = read(files);
    if (!given.isEmpty())
        Q_EMIT filesGiven(given);
}

void App::Go(const QString &day)
{
    Q_EMIT dayAsked(day);
}
