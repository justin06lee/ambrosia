#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/titlebar.h"
#include "../../kit/placing.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QFileDialog>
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

App::~App()
{
    stopSpeaking();
}

bool App::speak(const QString &text)
{
    stopSpeaking();
    const QString trimmed = text.trimmed();
    if (trimmed.isEmpty())
        return false;

    QString program;
    QStringList args;
    bool useStdin = false;
    if (const QString p = QStandardPaths::findExecutable(QStringLiteral("spd-say")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--wait") << QStringLiteral("--") << trimmed.left(16384);
    } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak-ng")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--stdin");
        useStdin = true;
    } else if (const QString p = QStandardPaths::findExecutable(QStringLiteral("espeak")); !p.isEmpty()) {
        program = p;
        args << QStringLiteral("--stdin");
        useStdin = true;
    } else {
        return false;
    }

    auto *proc = new QProcess(this);
    m_speech = proc;
    m_speaking = true;
    Q_EMIT speakingChanged();
    connect(proc, &QProcess::finished, this, [this, proc](int, QProcess::ExitStatus) {
        if (m_speech == proc) {
            m_speech = nullptr;
            if (m_speaking) {
                m_speaking = false;
                Q_EMIT speakingChanged();
            }
        }
        proc->deleteLater();
    });
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError) {
        if (m_speech == proc) {
            m_speech = nullptr;
            if (m_speaking) {
                m_speaking = false;
                Q_EMIT speakingChanged();
            }
        }
        proc->deleteLater();
    });
    proc->start(program, args);
    if (useStdin) {
        proc->write(trimmed.toUtf8());
        proc->closeWriteChannel();
    }
    return true;
}

void App::stopSpeaking()
{
    if (m_speech) {
        QProcess *proc = m_speech;
        m_speech = nullptr;
        proc->disconnect(this);
        if (proc->state() != QProcess::NotRunning) {
            proc->terminate();
            if (!proc->waitForFinished(250))
                proc->kill();
        }
        proc->deleteLater();
    }
    if (m_speaking) {
        m_speaking = false;
        Q_EMIT speakingChanged();
    }
}

App *App::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

void App::openFile(const QString &path)
{
    if (!path.isEmpty() && !QProcess::startDetached(QStringLiteral("xdg-open"), {path}))
        qWarning("Notes: couldn’t open %s", qPrintable(path));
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
        const QString key = each.toArray().first().toString();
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
    if (!docs.isEmpty())
        dialog->setDirectory(docs.first());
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
    if (!docs.isEmpty())
        dialog->setDirectory(docs.first());
    connect(dialog, &QFileDialog::finished, this, [this, dialog](int result) {
        if (result == QDialog::Accepted && !dialog->selectedFiles().isEmpty())
            Q_EMIT importFilesChosen(dialog->selectedFiles());
    });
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
        qWarning("Notes: KWin took no shadow for the window");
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

void App::Show(const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Q_EMIT showRequested();
}
