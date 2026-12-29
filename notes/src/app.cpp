#include "app.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "../../kit/placing.h"
#include "../../kit/share.h"
#include "shadow.h"

#include "../../kit/kwin_compat.h"

#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImageReader>
#include <QLocale>
#include <QPalette>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QStyleHints>
#include <QTimer>
#include <QWindow>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
    kitWatchHighlight(this, [this] { emit appearanceChanged(); });
    kitWatchClock(this, [this] { emit clockChanged(); });
}

App::~App()
{
    stopSpeaking();
}

App *App::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

void App::openFile(const QString &path)
{
    const QString trimmed = path.trimmed();
    if (trimmed.isEmpty())
        return;
    QString target;
    const QUrl parsed(trimmed);
    const QString scheme = parsed.scheme().toLower();
    if (parsed.isValid() && scheme.size() > 1) {
        if (scheme != QLatin1String("file") && scheme != QLatin1String("http")
            && scheme != QLatin1String("https") && scheme != QLatin1String("mailto")
            && scheme != QLatin1String("tel")) {
            qWarning("Notes: blocked unsupported URL scheme %s", qPrintable(scheme));
            return;
        }
        target = parsed.toString();
    } else {
        target = QUrl::fromLocalFile(QFileInfo(trimmed).absoluteFilePath()).toString();
    }
    if (!QProcess::startDetached(QStringLiteral("xdg-open"), {target}))
        qWarning("Notes: couldn’t open %s", qPrintable(target));
}

QString App::frameFor(const QString &key) const
{
    return key.isEmpty() || !m_options.grab.isEmpty() ? QString() : kitFrameName(QStringLiteral("note:") + key);
}

bool App::leaving() const
{
    return m_options.grab.isEmpty() && kitKeeping();
}

void App::keep(const QString &key) const
{
    kitKeepWindow(QStringLiteral("notes"), {key});
}

QStringList App::takeKept() const
{
    // (Not kitTakeKept: these are notes' keys, not files' addresses.)
    QStringList keys;
    if (!m_options.grab.isEmpty())
        return keys;
    const QJsonArray kept = kitKeptWindows(QStringLiteral("notes"));
    QFile::remove(kitKeptPath(QStringLiteral("notes")));
    for (const QJsonValue &each : kept) {
        const QJsonArray arr = each.toArray();
        if (arr.isEmpty())
            continue;
        const QString key = arr.first().toString();
        if (!key.isEmpty() && !keys.contains(key))
            keys.append(key);
    }
    return keys;
}

void App::choosePictures(QQuickWindow *asker)
{
    if (m_choosing)
        return;
    m_choosing = true;
    QStringList patterns;
    const QList<QByteArray> formats = QImageReader::supportedImageFormats();
    for (const QByteArray &format : formats) {
        if (format != "pdf")
            patterns << QStringLiteral("*.") + QString::fromLatin1(format);
    }
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Attach"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setLabelText(QFileDialog::Accept, QStringLiteral("Attach"));
    dialog->setNameFilter(QStringLiteral("All Files (*);;Pictures (%1);;PDF Documents (*.pdf)").arg(patterns.join(QLatin1Char(' '))));
    const QStringList docs = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation);
    if (!docs.isEmpty() && QFileInfo(docs.first()).isDir())
        dialog->setDirectory(docs.first());
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog, asked = QPointer<QQuickWindow>(asker)](int result) {
        m_choosing = false;
        QStringList chosen;
        if (result == QDialog::Accepted) {
            const QList<QUrl> urls = dialog->selectedUrls();
            for (const QUrl &url : urls)
                chosen << url.toString();
        }
        if (!chosen.isEmpty() && asked)
            Q_EMIT picturesChosen(chosen, asked);
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        QWindow *parent = asker ? static_cast<QWindow *>(asker) : QGuiApplication::focusWindow();
        if (parent)
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::chooseImportFiles()
{
    auto *dialog = new QFileDialog(nullptr, QStringLiteral("Import to Notes"));
    dialog->setAttribute(Qt::WA_DeleteOnClose);
    dialog->setFileMode(QFileDialog::ExistingFiles);
    dialog->setAcceptMode(QFileDialog::AcceptOpen);
    dialog->setNameFilter(QStringLiteral("Notes Documents (*.md *.markdown *.txt *.html *.htm);;All Files (*)"));
    const QStringList docs = QStandardPaths::standardLocations(QStandardPaths::DocumentsLocation);
    if (!docs.isEmpty() && QFileInfo(docs.first()).isDir())
        dialog->setDirectory(docs.first());
    else
        dialog->setDirectory(QDir::homePath());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT importFilesChosen(dialog->selectedFiles());
    });
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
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

bool App::wallpaperTint() const
{
    return kitWallpaperTint();
}

QString App::wallpaperColor() const
{
    return kitWallpaperColor(dark());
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
    return kitClock24();
}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || offscreen())
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Notes: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window)
{
    if (m_options.grab.isEmpty() || m_grabbed)
        return;
    m_grabbed = true;
    QTimer::singleShot(kitGrabDelayMs(900), window, [this, window] {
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

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
}

void App::OpenRequest(bool newNote, const QStringList &files, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    if (!files.isEmpty())
        Q_EMIT importFilesChosen(files);
    if (newNote)
        Q_EMIT newNoteRequested();
}

void App::QuickNote(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
    Q_EMIT quickNoteRequested();
}

bool App::takeNewNote()
{
    const bool v = m_options.newNote;
    m_options.newNote = false;
    return v;
}

bool App::takeQuickNote()
{
    const bool v = m_options.quickNote;
    m_options.quickNote = false;
    return v;
}

QStringList App::takeFiles()
{
    const QStringList out = m_options.files;
    m_options.files.clear();
    return out;
}

void App::shareText(const QString &target, const QString &title, const QString &body) const
{
    kitShareText(target, title, body);
}
