#include "app.h"
#include "library.h"
#include "../../kit/clock.h"
#include "../../kit/highlight.h"
#include "../../kit/reveal.h"
#include "../../kit/titlebar.h"
#include "../../kit/share.h"
#include "../../kit/livetext.h"
#include "../../kit/wallpaper.h"
#include "shadow.h"

#include <KWindowShadow>
#include <KWindowSystem>

#include <QBuffer>
#include <QClipboard>
#include <QColorSpace>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDBusPendingCall>
#include <QDBusPendingCallWatcher>
#include <QDBusPendingReply>
#include <QDir>
#include <QDirIterator>
#include <QFileDialog>
#include <QFileInfo>
#include <QGuiApplication>
#include <QImage>
#include <QImageReader>
#include <QLocale>
#include <QMimeData>
#include <QPalette>
#include <QPointer>
#include <QProcess>
#include <QQmlEngine>
#include <QStandardPaths>
#include <QStyleHints>
#include <QThreadPool>
#include <QTimer>
#include <QVector>
#include <QWindow>

#include <algorithm>

App *App::s_instance = nullptr;

App::App(const Options &options)
    : m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, &App::appearanceChanged);
    kitWatchPalette(this, [this] { emit appearanceChanged(); });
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
    kitRevealInFiles(path, true);
}

bool App::setDesktopPicture(const QString &path) const
{
    QString eff = path;
    if (Library *lib = Library::instance()) {
        bool failed = false;
        eff = lib->resolvedFileFor(path, &failed);
        if (failed || eff.isEmpty())
            return false;
    }
    return kitSetDesktopPicture(eff);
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
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::startMusicLibraryScan()
{
    const QStringList dirs = QStandardPaths::standardLocations(QStandardPaths::MusicLocation);
    const QString root = dirs.isEmpty() ? QString() : dirs.first();
    const int seq = ++(*m_musicScanSeq);
    auto seqRef = m_musicScanSeq;
    QPointer<App> self(this);

    QThreadPool::globalInstance()->start([self, root, seq, seqRef]() {
        QVariantList out;
        int totalFound = 0;
        bool truncated = false;
        constexpr int kMaxTracks = 5000;
        if (!root.isEmpty() && QFileInfo::exists(root)) {
            static const QStringList kFilters = {
                QStringLiteral("*.mp3"), QStringLiteral("*.m4a"), QStringLiteral("*.aac"),
                QStringLiteral("*.wav"), QStringLiteral("*.flac"), QStringLiteral("*.ogg"),
                QStringLiteral("*.opus"),
            };
            QDirIterator it(root, kFilters, QDir::Files | QDir::Readable | QDir::NoSymLinks,
                            QDirIterator::Subdirectories);
            while (it.hasNext()) {
                if (seqRef->load() != seq)
                    return;
                const QString filePath = it.next();
                const QFileInfo fi(filePath);
                if (!fi.isFile())
                    continue;
                ++totalFound;
                if (out.size() < kMaxTracks) {
                    out.append(QVariantMap{
                        {QStringLiteral("title"), fi.completeBaseName()},
                        {QStringLiteral("path"), fi.absoluteFilePath()},
                    });
                } else {
                    truncated = true;
                }
            }
            std::sort(out.begin(), out.end(), [](const QVariant &a, const QVariant &b) {
                return a.toMap().value(QStringLiteral("title")).toString()
                           .compare(b.toMap().value(QStringLiteral("title")).toString(), Qt::CaseInsensitive) < 0;
            });
        }
        if (seqRef->load() != seq || !self)
            return;
        QMetaObject::invokeMethod(self, [self, seq, seqRef, out, truncated, totalFound]() {
            if (self && seqRef->load() == seq)
                Q_EMIT self->musicLibraryScanned(out, truncated, totalFound);
        }, Qt::QueuedConnection);
    });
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
    dialog->winId();
    if (QWindow *handle = dialog->windowHandle()) {
        if (QWindow *parent = QGuiApplication::focusWindow())
            handle->setTransientParent(parent);
    }
    dialog->open();
}

void App::share(const QString &target, const QStringList &paths) const
{
    QStringList resolved;
    QStringList failedNames;
    resolved.reserve(paths.size());
    for (const QString &p : paths) {
        if (Library *lib = Library::instance()) {
            bool failed = false;
            const QString eff = lib->resolvedFileFor(p, &failed);
            if (failed || eff.isEmpty()) {
                failedNames.append(QFileInfo(p).fileName());
                continue;
            }
            resolved.append(eff);
        } else {
            resolved.append(p);
        }
    }
    if (!resolved.isEmpty())
        kitShareFiles(target, resolved);
    if (!failedNames.isEmpty()) {
        if (Library *lib = Library::instance()) {
            QStringList shown = failedNames.mid(0, 5);
            QString list = shown.join(QStringLiteral(", "));
            if (failedNames.size() > 5)
                list += QStringLiteral("… and %1 more").arg(failedNames.size() - 5);
            const QString msg = failedNames.size() == 1
                ? QStringLiteral("Couldn’t share 1 photo: %1.").arg(list)
                : QStringLiteral("Couldn’t share %1 photos: %2.").arg(failedNames.size()).arg(list);
            Q_EMIT lib->saveError(msg);
        }
    }
}

void App::copyText(const QString &text) const
{
    if (!text.isEmpty()) {
        if (QClipboard *cb = QGuiApplication::clipboard())
            cb->setText(text);
    }
}

bool App::copySubject(const QString &path) const
{
    QString eff = path;
    if (Library *lib = Library::instance()) {
        bool failed = false;
        eff = lib->resolvedFileFor(path, &failed);
        if (failed || eff.isEmpty())
            return false;
    }
    if (eff.isEmpty() || !QFileInfo(eff).isFile())
        return false;
    QImageReader reader(eff);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 64ll * 1024 * 1024))
        return false;
    const QImage src = reader.read();
    if (src.isNull())
        return false;

    QImage img = src.convertToFormat(QImage::Format_ARGB32);
    img.setDotsPerMeterX(src.dotsPerMeterX());
    img.setDotsPerMeterY(src.dotsPerMeterY());
    if (src.colorSpace().isValid())
        img.setColorSpace(src.colorSpace());
    const int w = img.width(), h = img.height();
    if (w < 2 || h < 2 || qint64(w) * qint64(h) > 64ll * 1024 * 1024)
        return false;

    double sumR = 0, sumG = 0, sumB = 0;
    int borderCount = 0;
    auto samplePixel = [&](int x, int y) {
        const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
        if (qAlpha(px) < 16)
            return;
        sumR += qRed(px);
        sumG += qGreen(px);
        sumB += qBlue(px);
        ++borderCount;
    };
    const int stepX = qMax(1, w / 64), stepY = qMax(1, h / 64);
    for (int x = 0; x < w; x += stepX) {
        samplePixel(x, 0);
        samplePixel(x, h - 1);
    }
    for (int y = 0; y < h; y += stepY) {
        samplePixel(0, y);
        samplePixel(w - 1, y);
    }
    if (borderCount > 0) {
        const double bgR = sumR / borderCount, bgG = sumG / borderCount, bgB = sumB / borderCount;
        auto colorDistSq = [](int r1, int g1, int b1, double r2, double g2, double b2) {
            const double dr = r1 - r2, dg = g1 - g2, db = b1 - b2;
            return 0.299 * dr * dr + 0.587 * dg * dg + 0.114 * db * db;
        };
        const double hardThreshSq = 38.0 * 38.0;
        const double stepThreshSq = 20.0 * 20.0;
        QVector<quint8> bg(w * h, 0);
        QVector<int> queue;
        queue.reserve(w * 4 + h * 4);
        auto trySeed = [&](int x, int y) {
            const int idx = y * w + x;
            if (bg[idx])
                return;
            const QRgb px = reinterpret_cast<const QRgb *>(img.constScanLine(y))[x];
            if (qAlpha(px) < 16 || colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB) <= hardThreshSq) {
                bg[idx] = 1;
                queue.append(idx);
            }
        };
        for (int x = 0; x < w; ++x) {
            trySeed(x, 0);
            trySeed(x, h - 1);
        }
        for (int y = 1; y < h - 1; ++y) {
            trySeed(0, y);
            trySeed(w - 1, y);
        }
        const int dx[4] = {-1, 1, 0, 0};
        const int dy[4] = {0, 0, -1, 1};
        for (int head = 0; head < queue.size(); ++head) {
            const int cur = queue[head];
            const int cx = cur % w, cy = cur / w;
            const QRgb cpx = reinterpret_cast<const QRgb *>(img.constScanLine(cy))[cx];
            const int cr = qRed(cpx), cg = qGreen(cpx), cb = qBlue(cpx);
            for (int k = 0; k < 4; ++k) {
                const int nx = cx + dx[k], ny = cy + dy[k];
                if (nx < 0 || nx >= w || ny < 0 || ny >= h)
                    continue;
                const int nidx = ny * w + nx;
                if (bg[nidx])
                    continue;
                const QRgb npx = reinterpret_cast<const QRgb *>(img.constScanLine(ny))[nx];
                if (qAlpha(npx) < 16
                    || (colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), bgR, bgG, bgB) <= hardThreshSq
                        && colorDistSq(qRed(npx), qGreen(npx), qBlue(npx), cr, cg, cb) <= stepThreshSq)) {
                    bg[nidx] = 1;
                    queue.append(nidx);
                }
            }
        }
        const double softMaxSq = 58.0 * 58.0;
        for (int y = 0; y < h; ++y) {
            QRgb *line = reinterpret_cast<QRgb *>(img.scanLine(y));
            for (int x = 0; x < w; ++x) {
                const int idx = y * w + x;
                if (bg[idx]) {
                    line[x] = qRgba(0, 0, 0, 0);
                    continue;
                }
                bool touchesBg = false;
                for (int k = 0; k < 4; ++k) {
                    const int nx = x + dx[k], ny = y + dy[k];
                    if (nx >= 0 && nx < w && ny >= 0 && ny < h && bg[ny * w + nx]) {
                        touchesBg = true;
                        break;
                    }
                }
                if (touchesBg) {
                    const QRgb px = line[x];
                    const double d2 = colorDistSq(qRed(px), qGreen(px), qBlue(px), bgR, bgG, bgB);
                    if (d2 < softMaxSq) {
                        const double frac = qBound(0.0, (d2 - hardThreshSq) / (softMaxSq - hardThreshSq), 1.0);
                        line[x] = qRgba(qRed(px), qGreen(px), qBlue(px), int(qAlpha(px) * frac));
                    }
                }
            }
        }
    }

    QByteArray pngBytes;
    QBuffer buf(&pngBytes);
    buf.open(QIODevice::WriteOnly);
    if (!img.save(&buf, "PNG"))
        return false;
    auto *cb = QGuiApplication::clipboard();
    if (!cb)
        return false;
    auto *mime = new QMimeData;
    mime->setImageData(img);
    mime->setData(QStringLiteral("image/png"), pngBytes);
    cb->setMimeData(mime);
    QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    return true;
}

QString App::copyLiveText(const QString &path) const
{
    QString eff = path;
    if (Library *lib = Library::instance()) {
        bool failed = false;
        eff = lib->resolvedFileFor(path, &failed);
        if (failed || eff.isEmpty())
            return {};
    }
    if (eff.isEmpty() || !QFileInfo(eff).isFile())
        return {};
    QImageReader reader(eff);
    reader.setAutoTransform(true);
    const QSize imgSize = reader.size();
    if (imgSize.isValid() && (imgSize.width() > 32768 || imgSize.height() > 32768
                              || qint64(imgSize.width()) * imgSize.height() > 200'000'000LL))
        return {};
    const QImage src = reader.read();
    if (src.isNull())
        return {};
    const QString text = kitExtractLiveText(src);
    if (!text.isEmpty()) {
        if (auto *cb = QGuiApplication::clipboard())
            cb->setText(text);
        QProcess::startDetached(QStringLiteral("/usr/lib/ambrosia/sound"), {QStringLiteral("complete")});
    }
    return text;
}

void App::authenticateHidden()
{
    if (m_authenticating)
        return;
    const QString pkexec = QStandardPaths::findExecutable(QStringLiteral("pkexec"));
    const QString trueBin = QStandardPaths::findExecutable(QStringLiteral("true"));
    if (pkexec.isEmpty() || trueBin.isEmpty()) {
        Q_EMIT hiddenAuthResult(false);
        return;
    }
    m_authenticating = true;
    auto *proc = new QProcess(this);
    connect(proc, &QProcess::finished, this, [this, proc](int exitCode, QProcess::ExitStatus status) {
        m_authenticating = false;
        const bool ok = (status == QProcess::NormalExit && exitCode == 0);
        proc->deleteLater();
        Q_EMIT hiddenAuthResult(ok);
    });
    connect(proc, &QProcess::errorOccurred, this, [this, proc](QProcess::ProcessError) {
        if (!m_authenticating)
            return;
        m_authenticating = false;
        proc->deleteLater();
        Q_EMIT hiddenAuthResult(false);
    });
    proc->start(pkexec, {trueBin});
}
