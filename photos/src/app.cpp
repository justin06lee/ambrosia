#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "../../kit/share.h"
#include "../../kit/wallpaper.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDir>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QLocale>
#include <QPalette>
#include <QQmlEngine>
#include <QStandardPaths>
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
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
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

bool App::offscreen() const
{
    return QGuiApplication::platformName() == QLatin1String("offscreen");
}

bool App::hour24() const
{
    // The locale's short time has no AM or PM in it.
    return !QLocale().timeFormat(QLocale::ShortFormat).contains(QLatin1Char('a'), Qt::CaseInsensitive);
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow->create())
        qWarning("Photos: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    // (Later than other apps' grabs: the thumbnails are made first.)
    QTimer::singleShot(2500, window, [this, window] {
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

QList<QUrl> App::takeFiles()
{
    QList<QUrl> files;
    for (const QString &path : std::as_const(m_options.files))
        files.append(QUrl::fromLocalFile(path));
    m_options.files.clear();
    return files;
}

void App::reveal(const QString &path)
{
    if (path.isEmpty())
        return;
    const bool folder = QFileInfo(path).isDir();
    QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.FileManager1"), QStringLiteral("/org/freedesktop/FileManager1"),
                                                       QStringLiteral("org.freedesktop.FileManager1"),
                                                       folder ? QStringLiteral("ShowFolders") : QStringLiteral("ShowItems"));
    call << QStringList{QUrl::fromLocalFile(path).toString()} << QString();
    QDBusConnection::sessionBus().asyncCall(call);
}

bool App::setDesktopPicture(const QString &path) const
{
    return kitSetDesktopPicture(path);
}

void App::stayAwake(bool on)
{
    if (on == m_awake)
        return;
    m_awake = on;
    const auto saver = [](const QString &method) {
        return QDBusMessage::createMethodCall(QStringLiteral("org.freedesktop.ScreenSaver"), QStringLiteral("/ScreenSaver"),
                                              QStringLiteral("org.freedesktop.ScreenSaver"), method);
    };
    const auto release = [saver](uint cookie) {
        QDBusMessage call = saver(QStringLiteral("UnInhibit"));
        call << cookie;
        QDBusConnection::sessionBus().asyncCall(call);
    };
    if (!on) {
        // (Not answered yet: the answer lets go of it, below.)
        if (m_awakeCookie != 0)
            release(m_awakeCookie);
        m_awakeCookie = 0;
        return;
    }
    QDBusMessage call = saver(QStringLiteral("Inhibit"));
    call << QStringLiteral("org.ambrosia.photos") << QStringLiteral("Playing a slideshow");
    auto *watcher = new QDBusPendingCallWatcher(QDBusConnection::sessionBus().asyncCall(call), this);
    connect(watcher, &QDBusPendingCallWatcher::finished, this, [this, release](QDBusPendingCallWatcher *done) {
        const QDBusPendingReply<uint> reply = *done;
        done->deleteLater();
        if (reply.isError())
            return;
        if (m_awake && m_awakeCookie == 0)
            m_awakeCookie = reply.value();
        else
            release(reply.value());
    });
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    QList<QUrl> given;
    for (const QString &path : files)
        given.append(QUrl::fromLocalFile(QFileInfo(path).absoluteFilePath()));
    if (!given.isEmpty())
        Q_EMIT filesGiven(given);
}

void App::chooseMusicFile()
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Choose Slideshow Music"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFile);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Audio Files (*.mp3 *.m4a *.aac *.wav *.flac *.ogg *.opus);;All Files (*)"));
    const QStringList music = QStandardPaths::standardLocations(QStandardPaths::MusicLocation);
    if (!music.isEmpty())
        dialog->setDirectory(music.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT musicChosen(dialog->selectedFiles().first());
    });
    dialog->open();
}

void App::chooseSlideshowTarget(const QString &suggestedName)
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Export Slideshow"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setDefaultSuffix(QStringLiteral("mp4"));
    dialog->setNameFilter(QStringLiteral("MPEG-4 Movie (*.mp4)"));
    const QStringList movies = QStandardPaths::standardLocations(QStandardPaths::MoviesLocation);
    const QString base = suggestedName.trimmed().isEmpty() ? QStringLiteral("Slideshow.mp4") : suggestedName.trimmed();
    const QString dir = movies.isEmpty() ? QDir::homePath() : movies.first();
    dialog->setDirectory(dir);
    dialog->selectFile(base.endsWith(QLatin1String(".mp4"), Qt::CaseInsensitive) ? base : base + QStringLiteral(".mp4"));
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty()) {
            QString target = dialog->selectedFiles().first();
            if (!target.endsWith(QLatin1String(".mp4"), Qt::CaseInsensitive))
                target += QStringLiteral(".mp4");
            Q_EMIT slideshowTargetChosen(target);
        }
    });
    dialog->open();
}

void App::share(const QString &target, const QStringList &paths) const
{
    kitShareFiles(target, paths);
}
