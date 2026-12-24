#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "shadow.h"
#include "../../kit/placing.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QClipboard>
#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileDialog>
#include <QGuiApplication>
#include <QImage>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPalette>
#include <QProcess>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QUrl>
#include <QWindow>

#include <pwd.h>
#include <unistd.h>

App *App::s_instance = nullptr;

App::App(const Options &options, QObject *parent)
    : QObject(parent)
    , m_options(options)
{
    s_instance = this;
    // Prefer the signed-in Apple Account display name from ~/.config/ambrosia/icloud.json
    {
        QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        if (cfg.isEmpty())
            cfg = QDir::homePath() + QStringLiteral("/.config");
        QFile f(cfg + QStringLiteral("/ambrosia/icloud.json"));
        if (f.open(QIODevice::ReadOnly)) {
            static constexpr qint64 kMaxIcloudBytes = 1 << 20;
            const QByteArray raw = f.read(kMaxIcloudBytes + 1);
            QJsonParseError err;
            const QJsonDocument doc = raw.size() <= kMaxIcloudBytes ? QJsonDocument::fromJson(raw, &err) : QJsonDocument{};
            const QJsonObject obj = (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
            if (obj.value(QStringLiteral("signedIn")).toBool(false)) {
                const QString dn = obj.value(QStringLiteral("displayName")).toString().trimmed();
                if (!dn.isEmpty())
                    m_userName = dn;
            }
        }
    }
    if (m_userName.isEmpty()) {
        if (passwd *pw = getpwuid(getuid())) {
            const QString gecos = QString::fromLocal8Bit(pw->pw_gecos).section(QLatin1Char(','), 0, 0).trimmed();
            m_userName = gecos.isEmpty() ? QString::fromLocal8Bit(pw->pw_name) : gecos;
        }
    }
    if (m_userName.isEmpty())
        m_userName = qEnvironmentVariable("USER", QStringLiteral("User"));
    const QStringList parts = m_userName.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    if (parts.size() >= 2)
        m_userInitials = (parts.first().left(1) + parts.last().left(1)).toUpper();
    else
        m_userInitials = m_userName.left(2).toUpper();

    updateDark();
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::updateDark);
    kitWatchPalette(this, [this] { emit accentChanged(); });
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

bool App::reduceMotion() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceMotion();
}

bool App::increaseContrast() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitIncreaseContrast();
}

bool App::showBorders() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitShowBorders();
}

bool App::reduceTransparency() const
{
    if (!m_options.appearance.isEmpty())
        return false;
    return kitReduceTransparency();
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
    return QStringLiteral(MUSIC_VERSION);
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
        finishGrab(window, m_options.grab);
    });
}

void App::finishGrab(QQuickWindow *window, const QString &path)
{
    if (!window || path.isEmpty())
        return;
    const QImage shot = window->grabWindow();
    shot.save(path);
    QCoreApplication::quit();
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

void App::chooseFiles()
{
    if (m_choosing)
        return;
    m_choosing = true;
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Import Music"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Audio Files (*.mp3 *.flac *.m4a *.m4b *.alac *.aac *.ogg *.oga *.opus *.wav *.aiff *.aif *.wv *.ape *.dsf *.dff);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    if (!music.isEmpty() && QFileInfo(music).isDir())
        dialog->setDirectory(music);
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        m_choosing = false;
        if (result == QDialog::Accepted) {
            const QStringList chosen = dialog->selectedFiles();
            if (!chosen.isEmpty())
                Q_EMIT filesChosen(chosen);
        }
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseImportPlaylist()
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Import Playlist"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFile);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Playlists (*.m3u8 *.m3u);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    if (!music.isEmpty() && QFileInfo(music).isDir())
        dialog->setDirectory(music);
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT importPlaylistChosen(dialog->selectedFiles().first());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseExportPlaylist(const QString &suggestedName)
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Export Playlist"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setAcceptMode(QFileDialog::AcceptSave);
    dialog->setFileMode(QFileDialog::AnyFile);
    dialog->setDefaultSuffix(QStringLiteral("m3u8"));
    dialog->setNameFilter(QStringLiteral("M3U8 Playlist (*.m3u8);;M3U Playlist (*.m3u);;All Files (*)"));
    const QString music = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    const QString dir = (!music.isEmpty() && QFileInfo(music).isDir()) ? music : QDir::homePath();
    QString safe = suggestedName.trimmed();
    safe.remove(QChar(0));
    safe.replace(QLatin1Char('/'), QLatin1Char('-')).replace(QLatin1Char('\\'), QLatin1Char('-'));
    if (safe.isEmpty() || safe == QLatin1String(".") || safe == QLatin1String(".."))
        safe = QStringLiteral("Playlist");
    dialog->setDirectory(dir);
    dialog->selectFile(safe.endsWith(QLatin1String(".m3u8"), Qt::CaseInsensitive) ? safe : safe + QStringLiteral(".m3u8"));
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT exportPlaylistChosen(dialog->selectedFiles().first());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

QString App::formatTime(qint64 ms) const
{
    if (ms < 0)
        ms = 0;
    const qint64 secs = ms / 1000;
    const qint64 hours = secs / 3600;
    const qint64 mins = (secs % 3600) / 60;
    const qint64 rem = secs % 60;
    if (hours > 0)
        return QStringLiteral("%1:%2:%3").arg(hours).arg(mins, 2, 10, QLatin1Char('0')).arg(rem, 2, 10, QLatin1Char('0'));
    return QStringLiteral("%1:%2").arg(mins).arg(rem, 2, 10, QLatin1Char('0'));
}

void App::revealInFiles(const QString &path) const
{
    if (path.isEmpty())
        return;
    const QString uri = QUrl::fromLocalFile(path).toString();
    QProcess::startDetached(
        QStringLiteral("sh"),
        {QStringLiteral("-c"),
         QStringLiteral("for name in org.ambrosia.files org.freedesktop.FileManager1; do "
                        "busctl --user --auto-start=yes call \"$name\" /org/freedesktop/FileManager1 "
                        "org.freedesktop.FileManager1 ShowItems ass 1 \"$1\" \"\" >/dev/null 2>&1 && break; done"),
         QStringLiteral("sh"), uri});
}

void App::copyText(const QString &text) const
{
    if (auto *cb = QGuiApplication::clipboard())
        cb->setText(text);
}

void App::notifySong(const QString &title, const QString &artist, const QString &album) const
{
    if (title.trimmed().isEmpty())
        return;
    QString body = artist.trimmed();
    if (!album.trimmed().isEmpty())
        body = body.isEmpty() ? album.trimmed() : (body + QStringLiteral(" — ") + album.trimmed());
    QProcess::startDetached(QStringLiteral("notify-send"),
                            {QStringLiteral("-a"), QStringLiteral("Music"),
                             QStringLiteral("-i"), QStringLiteral("org.ambrosia.music"),
                             QStringLiteral("--"), title.trimmed(), body});
}

void App::Show(const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT raiseRequested();
    if (!files.isEmpty())
        Q_EMIT filesChosen(files);
}
