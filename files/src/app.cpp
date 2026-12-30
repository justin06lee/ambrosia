#include "app.h"
#include "../../kit/highlight.h"
#include "../../kit/kwin_compat.h"
#include "../../kit/titlebar.h"
#include "../../kit/share.h"
#include "../../kit/wallpaper.h"
#include "format.h"
#include "../../kit/alert.h"
#include "../../kit/resume.h"
#include "fileops.h"
#include "index.h"
#include "portal.h"
#include "prefs.h"
#include "thumbnailer.h"

#include <KApplicationTrader>
#include <KDesktopFile>
#include <KIO/ApplicationLauncherJob>
#include <KIO/JobUiDelegateFactory>
#include <KIO/OpenUrlJob>
#include <KJobUiDelegate>
#include <KService>
#include <KWindowShadow>
#include <KWindowSystem>
#include <Purpose/AlternativesModel>
#include <Purpose/Menu>

#include <QClipboard>
#include <QImage>
#include <QMessageBox>
#include <QDir>
#include <QFileInfo>
#include <QProcess>
#include <QGuiApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QMimeData>
#include <QMimeDatabase>
#include <QUrlQuery>
#include <QPainter>
#include <QPainterPath>
#include <QPalette>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQuickWindow>
#include <QRegularExpression>
#include <QSaveFile>
#include <QStandardPaths>
#include <QLocale>
#include <QStorageInfo>
#include <QStyleHints>
#include <QTimer>

#include <algorithm>
#include <cctype>
#include <cmath>
#include <cstdio>
#include <tuple>
#include <vector>

App *App::s_instance = nullptr;
namespace {
QList<QJsonObject> s_pendingRestore; // queued by restoreAsync, not yet opened
}

void App::tell(QVariantMap what, std::function<void(const QString &role, const QString &typed)> then)
{
    if (!what.contains(QStringLiteral("icon")))
        what[QStringLiteral("icon")] = QStringLiteral("org.ambrosia.files");
    // Over the window in front, when one of ours is: the alert stands on
    // its middle and holds it still, as a Mac's sheet does.
    if (QWindow *front = QGuiApplication::focusWindow(); front && front->isVisible() && !what.contains(QStringLiteral("transientParent")))
        what[QStringLiteral("transientParent")] = QVariant::fromValue(front);
    if (s_instance && kitAlert(s_instance->m_engine, QStringLiteral("Files"), what, then))
        return;
    auto *box = new QMessageBox(QMessageBox::Warning, QStringLiteral("Files"), what.value(QStringLiteral("heading")).toString(), QMessageBox::Ok);
    box->setInformativeText(what.value(QStringLiteral("detail")).toString());
    box->setAttribute(Qt::WA_DeleteOnClose);
    if (then)
        connect(box, &QMessageBox::finished, box, [then] { then({}, {}); });
    box->open();
}

App::App(QQmlEngine *engine, const Options &options)
    : m_engine(engine)
    , m_options(options)
{
    s_instance = this;
    QJSEngine::setObjectOwnership(this, QJSEngine::CppOwnership);
    refreshAppearance(false);
    connect(QGuiApplication::styleHints(), &QStyleHints::colorSchemeChanged, this, [this] { refreshAppearance(true); });
    kitWatchPalette(this, [this] { refreshAppearance(true); });
    kitWatchHighlight(this, [this] { refreshAppearance(true); });
    // Files' Settings: Remove items from the Trash after 30 days. A while
    // after starting, every few hours since (Files stays running), and as
    // the setting is turned on.
    auto *sweep = new QTimer(this);
    sweep->setInterval(6 * 60 * 60 * 1000);
    connect(sweep, &QTimer::timeout, this, &FileOps::sweepTrash);
    sweep->start();
    QTimer::singleShot(60 * 1000, this, &FileOps::sweepTrash);
    connect(Prefs::instance(), &Prefs::trashExpiresChanged, this, &FileOps::sweepTrash);
    // The windows kept: written a moment after the last change. One the
    // session closed on its way out is forgotten if Files is still here
    // two minutes on (a log out called off), or at the next new window.
    m_keep.setSingleShot(true);
    m_keep.setInterval(400);
    connect(&m_keep, &QTimer::timeout, this, &App::keep);
    m_forget.setSingleShot(true);
    m_forget.setInterval(2 * 60 * 1000);
    connect(&m_forget, &QTimer::timeout, this, [this] {
        m_leaving.clear();
        keep();
    });
}

App *App::create(QQmlEngine *, QJSEngine *)
{
    return s_instance;
}

void App::refreshAppearance(bool notify)
{
    const bool forced = !m_options.appearance.isEmpty();
    const QJsonObject obj = kitAmbrosiaSettings();
    m_highlightColor = forced ? QStringLiteral("auto") : kitHighlightColor();
    m_differentiateWithoutColor = forced ? false : kitDifferentiateWithoutColor();
    m_reduceMotion = forced ? false : kitReduceMotion(obj);
    m_increaseContrast = forced ? false : kitIncreaseContrast(obj);
    m_showBorders = forced ? false : kitShowBorders(obj);
    m_reduceTransparency = forced ? false : kitReduceTransparency(obj);
    m_wallpaperTint = kitWallpaperTint(obj);
    m_wallpaperColor = kitWallpaperColor(obj, dark());
    m_springLoading = forced ? true : kitSpringLoading(obj);
    m_springLoadingDelayMs = forced ? 750 : kitSpringLoadingDelayMs(obj);
    m_sidebarIconSize = forced ? QStringLiteral("medium") : kitSidebarIconSize(obj);
    m_folderColor = forced ? QStringLiteral("auto") : kitFolderColor(obj);
    m_showWindowTitleIcons = forced ? false : kitShowWindowTitleIcons(obj);
    m_accent = forced ? QColor() : kitAccentColor(obj);
    if (notify) {
        emit appearanceChanged();
        QTimer::singleShot(0, this, [] { kitRefreshTopLevelWindows(); });
    }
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
    return m_accent;
}

QString App::highlightColor() const
{
    return m_highlightColor;
}

bool App::differentiateWithoutColor() const
{
    return m_differentiateWithoutColor;
}

bool App::reduceMotion() const
{
    return m_reduceMotion;
}

bool App::increaseContrast() const
{
    return m_increaseContrast;
}

bool App::showBorders() const
{
    return m_showBorders;
}

bool App::reduceTransparency() const
{
    return m_reduceTransparency;
}

bool App::wallpaperTint() const
{
    return m_wallpaperTint;
}

QString App::wallpaperColor() const
{
    return m_wallpaperColor;
}

bool App::springLoading() const
{
    return m_springLoading;
}

int App::springLoadingDelayMs() const
{
    return m_springLoadingDelayMs;
}

QString App::sidebarIconSize() const
{
    return m_sidebarIconSize;
}

QString App::folderColor() const
{
    return m_folderColor;
}

bool App::showWindowTitleIcons() const
{
    return m_showWindowTitleIcons;
}

void App::titleBarDoubleClick(QQuickWindow *window) const
{
    kitTitleBarDoubleClick(window);
}

void App::offerWindowMenu(int localX, int localY) const
{
    kitOfferWindowMenu(localX, localY);
}

void App::openWindow(const QUrl &url, const QString &select)
{
    makeWindow(url, select, {});
}

void App::openWindowWithTab(const QString &tabJson)
{
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(tabJson.toUtf8(), &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return;
    const QJsonObject tab = doc.object();
    const QUrl url(tab.value(QLatin1String("url")).toString());
    if (!url.isValid())
        return;
    QVariantMap more;
    if (const QString view = tab.value(QLatin1String("view")).toString(); !view.isEmpty())
        more.insert(QStringLiteral("view"), view);
    QQuickWindow *window = makeWindow(url, {}, more);
    if (!window)
        return;
    const QJsonObject kept{{QStringLiteral("tabAt"), 0}, {QStringLiteral("tabs"), QJsonArray{tab}}};
    QMetaObject::invokeMethod(window, "takeKept", Q_ARG(QVariant, QString::fromUtf8(QJsonDocument(kept).toJson(QJsonDocument::Compact))));
}

void App::openSettings(const QString &tab)
{
    const int idx = tab == QLatin1String("tags") ? 1 : tab == QLatin1String("sidebar") ? 2 : tab == QLatin1String("advanced") ? 3 : 0;
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("SettingsWindow"));
    QObject *object = component.createWithInitialProperties({{QStringLiteral("current"), idx}});
    if (!object) {
        qWarning().noquote() << component.errorString();
        return;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return;
    }
    window->show();
    if (!m_options.grab.isEmpty()) {
        QTimer::singleShot(800, window, [this, window] {
            window->grabWindow().save(m_options.grab);
            QGuiApplication::quit();
        });
    }
}

void App::openArchiveSettings()
{
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("ArchiveSettingsWindow"));
    QObject *object = component.create();
    if (!object) {
        qWarning().noquote() << component.errorString();
        return;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return;
    }
    connect(window, &QQuickWindow::closing, window, &QObject::deleteLater);
    window->show();
    if (!m_options.grab.isEmpty()) {
        QTimer::singleShot(800, window, [this, window] {
            window->grabWindow().save(m_options.grab);
            QGuiApplication::quit();
        });
    }
}

void App::openQuickActionsSettings()
{
    QProcess::startDetached(QStringLiteral("ambrosia-settings"), {QStringLiteral("loginitems")});
}

void App::openClipboard()
{
    if (m_clipboard) {
        if (m_clipboard->visibility() == QWindow::Minimized)
            m_clipboard->showNormal();
        m_clipboard->show();
        m_clipboard->raise();
        m_clipboard->requestActivate();
        KWindowSystem::activateWindow(m_clipboard);
        return;
    }
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("ClipboardWindow"));
    QObject *object = component.create();
    if (!object) {
        qWarning().noquote() << component.errorString();
        return;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return;
    }
    connect(window, &QQuickWindow::closing, window, &QObject::deleteLater);
    m_clipboard = window;
    window->show();
}

QQuickWindow *App::makeWindow(const QUrl &url, const QString &select, const QVariantMap &more, bool activate)
{
    // The session lives on: what it closed a while ago is gone for good.
    if (!m_leaving.isEmpty()) {
        m_leaving.clear();
        m_forget.stop();
    }
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("FinderWindow"));
    QVariantMap initial{{QStringLiteral("startUrl"), url}};
    if (!select.isEmpty())
        initial.insert(QStringLiteral("reselect"), select);
    if (m_first) {
        if (!m_options.view.isEmpty())
            initial.insert(QStringLiteral("view"), m_options.view);
        if (m_options.size.isValid()) {
            initial.insert(QStringLiteral("width"), m_options.size.width());
            initial.insert(QStringLiteral("height"), m_options.size.height());
        }
    }
    // KWin keeps where each window stands by this name (kit/placing.h):
    // the first free of "window", "window-2" ... for a new one, so it
    // opens where the last one in that place was.
    if (m_keeping)
        initial.insert(QStringLiteral("frameName"), QStringLiteral("window"));
    initial.insert(more);
    QObject *object = component.createWithInitialProperties(initial);
    if (!object) {
        qWarning().noquote() << component.errorString();
        return nullptr;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return nullptr;
    }
    m_windows.append(window);
    connect(window, &QQuickWindow::closing, this, [this, window] { left(window); });
    connect(window, &QQuickWindow::closing, window, &QObject::deleteLater);
    window->setProperty("first", m_first);
    m_first = false;
    if (activate)
        kitActivateWindow(window);
    remember();
    Q_EMIT windowsChanged();
    return window;
}

namespace {

QString keptPath()
{
    QString state = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
    if (state.isEmpty())
        state = QDir::homePath() + QStringLiteral("/.local/state");
    return state + QStringLiteral("/ambrosia/files-windows.json");
}

// Whether a tab kept can be shown again: a folder that is still there, or
// one of the places that aren't folders. A disk since taken out, a server
// or a search is not.
bool stillThere(const QUrl &url)
{
    if (url.isLocalFile())
        return QFileInfo(url.toLocalFile()).isDir();
    const QString scheme = url.scheme();
    if (scheme == QLatin1String("search")) {
        const QString s = url.toString();
        return s.startsWith(QLatin1String("search:?tag=")) || s.contains(QLatin1String("title="));
    }
    return scheme == QLatin1String("trash") || scheme == QLatin1String("applications") || scheme == QLatin1String("recentlyused");
}

}

void App::remember()
{
    if (m_keeping)
        m_keep.start();
}

QJsonObject App::keptOf(QQuickWindow *window) const
{
    QVariant json;
    QMetaObject::invokeMethod(window, "kept", Q_RETURN_ARG(QVariant, json));
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(json.toString().toUtf8(), &err);
    QJsonObject kept = (err.error == QJsonParseError::NoError && doc.isObject()) ? doc.object() : QJsonObject{};
    kept.insert(QStringLiteral("frame"), window->property("framedAs").toString());
    return kept;
}

int App::windowCount() const
{
    int count = 0;
    for (const QPointer<QQuickWindow> &window : m_windows)
        if (window && !window->property("isPanel").toBool())
            ++count;
    return count;
}

QVariantList App::otherWindows(QQuickWindow *self) const
{
    QVariantList others;
    for (const QPointer<QQuickWindow> &window : m_windows)
        if (window && window != self && !window->property("isPanel").toBool())
            others << QVariant::fromValue<QObject *>(window.data());
    return others;
}

void App::left(QQuickWindow *window)
{
    const bool was = m_windows.removeOne(window);
    if (was)
        Q_EMIT windowsChanged();
    if (!was || !m_keeping)
        return;
    // Not closed by the user: by the session on its way out (kept, for
    // the next login, unless the user said not to reopen windows) or by
    // something else (the Dock's Quit: forgotten). On the way out there
    // may be no moment later to write in.
    const bool leaving = !window->property("closedHere").toBool() && kitLeaving();
    if (leaving && kitReopens()) {
        m_leaving.append(keptOf(window));
        m_forget.start();
    } else if (leaving) {
        s_pendingRestore.clear();
    }
    if (leaving)
        keep();
    else
        remember();
}

void App::keep()
{
    QJsonArray windows;
    for (const QPointer<QQuickWindow> &window : std::as_const(m_windows)) {
        if (window)
            windows.append(keptOf(window));
    }
    for (const QJsonObject &gone : std::as_const(m_leaving))
        windows.append(gone);
    // Preserve un-opened Finder windows queued in restoreAsync() so logging out,
    // rebooting, or losing power mid-restore never drops remaining windows.
    for (const QJsonObject &pending : std::as_const(s_pendingRestore))
        windows.append(pending);
    const QString path = keptPath();
    QDir().mkpath(QFileInfo(path).path());
    QSaveFile file(path);
    if (!file.open(QIODevice::WriteOnly))
        return;
    const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("windows"), windows}}).toJson();
    if (file.write(payload) != payload.size()) {
        file.cancelWriting();
        return;
    }
    file.commit();
}

int App::restore()
{
    static constexpr qint64 kMaxKeptWindowsBytes = 4 << 20;
    m_keeping = true;
    const QString kp = keptPath();
    if (!QFileInfo(kp).isFile())
        return 0;
    QFile file(kp);
    if (!file.open(QIODevice::ReadOnly))
        return 0;
    const QByteArray raw = file.read(kMaxKeptWindowsBytes + 1);
    if (raw.size() > kMaxKeptWindowsBytes)
        return 0;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return 0;
    const QJsonArray windows = doc.object().value(QLatin1String("windows")).toArray();
    int came = 0;
    QPointer<QQuickWindow> last;
    for (const QJsonValue &each : windows) {
        QJsonObject kept = each.toObject();
        const QJsonArray all = kept.value(QLatin1String("tabs")).toArray();
        QJsonArray tabs;
        int at = kept.value(QLatin1String("tabAt")).toInt();
        for (int i = 0; i < all.size(); ++i) {
            if (stillThere(QUrl(all.at(i).toObject().value(QLatin1String("url")).toString())))
                tabs.append(all.at(i));
            else if (i < kept.value(QLatin1String("tabAt")).toInt())
                --at;
        }
        if (tabs.isEmpty())
            continue;
        at = qBound(0, at, int(tabs.size()) - 1);
        const QJsonObject front = tabs.at(at).toObject();
        QVariantMap more;
        if (const QString view = front.value(QLatin1String("view")).toString(); !view.isEmpty())
            more.insert(QStringLiteral("view"), view);
        if (const QString frame = kept.value(QLatin1String("frame")).toString(); !frame.isEmpty())
            more.insert(QStringLiteral("frameName"), frame);
        QQuickWindow *window = makeWindow(QUrl(front.value(QLatin1String("url")).toString()), {}, more, false);
        if (!window)
            continue;
        kept.insert(QStringLiteral("tabs"), tabs);
        kept.insert(QStringLiteral("tabAt"), at);
        QMetaObject::invokeMethod(window, "takeKept", Q_ARG(QVariant, QString::fromUtf8(QJsonDocument(kept).toJson(QJsonDocument::Compact))));
        last = window;
        ++came;
    }
    // On macOS, login-restored Finder windows leave the frontmost restored
    // window active rather than unfocused with dimmed traffic lights.
    if (last && !m_options.bench && m_options.grab.isEmpty()) {
        auto activateFront = [last] {
            if (!last || !last->isVisible() || last->visibility() == QWindow::Minimized)
                return;
            last->raise();
            last->requestActivate();
            KWindowSystem::activateWindow(last);
        };
        activateFront();
        QTimer::singleShot(150, last, activateFront);
    }
    return came;
}

void App::restoreAsync(bool activateLast, std::function<void(int)> done)
{
    static constexpr qint64 kMaxKeptWindowsBytes = 4 << 20;
    m_keeping = true;
    auto entries = std::make_shared<QList<QJsonObject>>();
    const QString kp = keptPath();
    if (QFileInfo(kp).isFile()) {
        QFile file(kp);
        if (file.open(QIODevice::ReadOnly)) {
            const QByteArray raw = file.read(kMaxKeptWindowsBytes + 1);
            if (raw.size() <= kMaxKeptWindowsBytes) {
                QJsonParseError err;
                const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
                if (err.error == QJsonParseError::NoError && doc.isObject()) {
                    const QJsonArray windows = doc.object().value(QLatin1String("windows")).toArray();
                    for (const QJsonValue &each : windows) {
                        QJsonObject kept = each.toObject();
                        const QJsonArray all = kept.value(QLatin1String("tabs")).toArray();
                        QJsonArray tabs;
                        int at = kept.value(QLatin1String("tabAt")).toInt();
                        for (int i = 0; i < all.size(); ++i) {
                            if (stillThere(QUrl(all.at(i).toObject().value(QLatin1String("url")).toString())))
                                tabs.append(all.at(i));
                            else if (i < kept.value(QLatin1String("tabAt")).toInt())
                                --at;
                        }
                        if (tabs.isEmpty())
                            continue;
                        kept.insert(QStringLiteral("tabs"), tabs);
                        kept.insert(QStringLiteral("tabAt"), qBound(0, at, int(tabs.size()) - 1));
                        entries->append(kept);
                    }
                }
            }
        }
    }
    if (entries->isEmpty()) {
        if (done)
            done(0);
        return;
    }
    s_pendingRestore = *entries;
    struct State {
        int came = 0;
        QPointer<QQuickWindow> last;
    };
    auto state = std::make_shared<State>();
    auto step = std::make_shared<std::function<void()>>();
    *step = [this, state, step, activateLast, done = std::move(done)]() mutable {
        if (s_pendingRestore.isEmpty()) {
            if (activateLast && state->last && !m_options.bench && m_options.grab.isEmpty()) {
                QPointer<QQuickWindow> last = state->last;
                if (last->isVisible() && last->visibility() != QWindow::Minimized) {
                    last->raise();
                    last->requestActivate();
                    KWindowSystem::activateWindow(last);
                }
            }
            if (done)
                done(state->came);
            *step = nullptr;
            return;
        }
        const QJsonObject kept = s_pendingRestore.takeFirst();
        const QJsonArray tabs = kept.value(QLatin1String("tabs")).toArray();
        const int at = kept.value(QLatin1String("tabAt")).toInt();
        const QJsonObject front = tabs.at(at).toObject();
        QVariantMap more;
        if (const QString view = front.value(QLatin1String("view")).toString(); !view.isEmpty())
            more.insert(QStringLiteral("view"), view);
        if (const QString frame = kept.value(QLatin1String("frame")).toString(); !frame.isEmpty())
            more.insert(QStringLiteral("frameName"), frame);
        if (QQuickWindow *window = makeWindow(QUrl(front.value(QLatin1String("url")).toString()), {}, more, false)) {
            QMetaObject::invokeMethod(window, "takeKept",
                                      Q_ARG(QVariant, QString::fromUtf8(QJsonDocument(kept).toJson(QJsonDocument::Compact))));
            state->last = window;
            ++state->came;
        }
        QTimer::singleShot(1200, this, [step] {
            if (*step)
                (*step)();
        });
    };
    QTimer::singleShot(500, this, [step] {
        if (*step)
            (*step)();
    });
}

QQuickWindow *App::openPanel(const QUrl &folder, const QVariantMap &panel)
{
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("FinderWindow"));
    QObject *object = component.createWithInitialProperties({{QStringLiteral("startUrl"), folder},
                                                             {QStringLiteral("panel"), panel},
                                                             {QStringLiteral("visible"), false},
                                                             {QStringLiteral("width"), 800},
                                                             {QStringLiteral("height"), 520}});
    if (!object) {
        qWarning().noquote() << component.errorString();
        return nullptr;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return nullptr;
    }
    connect(window, &QQuickWindow::closing, window, &QObject::deleteLater);
    return window;
}

bool App::accepts(const QString &name, const QStringList &globs, const QStringList &mimes) const
{
    static QHash<QString, QRegularExpression> patterns;
    for (const QString &glob : globs) {
        auto it = patterns.find(glob);
        if (it == patterns.end()) {
            if (patterns.size() >= 512)
                patterns.clear();
            it = patterns.insert(glob, QRegularExpression::fromWildcard(glob, Qt::CaseInsensitive));
        }
        if (it->match(name).hasMatch())
            return true;
    }
    if (mimes.isEmpty())
        return false;
    static const QMimeDatabase db;
    // (A package, an .rtfd, is rich text to an app that opens rich text.)
    const QMimeType type = Format::isPackage(name) ? db.mimeTypeForName(QStringLiteral("application/rtf"))
                                                   : db.mimeTypeForFile(name, QMimeDatabase::MatchExtension);
    for (const QString &mime : mimes) {
        if (mime.endsWith(QLatin1String("/*")) ? type.name().startsWith(QStringView(mime).chopped(1)) : type.inherits(mime))
            return true;
    }
    return false;
}

bool App::exists(const QUrl &url) const
{
    return url.isLocalFile() && QFileInfo::exists(url.toLocalFile());
}

QString App::roomOn(const QUrl &url) const
{
    if (!url.isLocalFile())
        return {};
    const QStorageInfo disk(url.toLocalFile());
    if (!disk.isValid() || !disk.isReady())
        return {};
    const qint64 room = disk.bytesAvailable();
    // Two places past a gigabyte/terabyte, as Finder's status bar counts.
    if (room >= 1000000000000LL)
        return QLocale().toString(double(room) / 1e12, 'f', 2) + QStringLiteral(" TB");
    if (room >= 1000000000)
        return QLocale().toString(double(room) / 1e9, 'f', 2) + QStringLiteral(" GB");
    return Format::size(room);
}

void App::openInfo(const QUrl &url)
{
    m_infos.removeAll(nullptr);
    for (const QPointer<QQuickWindow> &window : std::as_const(m_infos)) {
        if (window->property("url").toUrl() == url) {
            kitActivateWindow(window);
            return;
        }
    }
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("InfoWindow"));
    QObject *object = component.createWithInitialProperties({{QStringLiteral("startUrl"), url}});
    if (!object) {
        qWarning().noquote() << component.errorString();
        return;
    }
    auto *window = qobject_cast<QQuickWindow *>(object);
    if (!window) {
        object->deleteLater();
        return;
    }
    connect(window, &QQuickWindow::closing, window, &QObject::deleteLater);
    m_infos << window;
    KWindowSystem::activateWindow(window);
    if (!m_options.info.isEmpty() && !m_options.grab.isEmpty()) {
        QTimer::singleShot(1000, window, [this, window] {
            window->grabWindow().save(m_options.grab);
            QCoreApplication::quit();
        });
    }
}

void App::openProgress()
{
    if (m_progress)
        return;
    QQmlComponent component(m_engine, QStringLiteral("Files"), QStringLiteral("ProgressWindow"));
    // Over the window being worked in, which keeps the keyboard.
    auto *focused = qobject_cast<QQuickWindow *>(QGuiApplication::focusWindow());
    QObject *object = component.createWithInitialProperties({{QStringLiteral("owner"), QVariant::fromValue(focused)}});
    if (!object) {
        qWarning().noquote() << component.errorString();
        return;
    }
    m_progress = qobject_cast<QQuickWindow *>(object);
    if (!m_progress) {
        object->deleteLater();
        return;
    }
    connect(m_progress, &QQuickWindow::closing, m_progress, &QObject::deleteLater);
}

void App::openFile(const QUrl &url)
{
    // An application (its desktop entry, as Applications lists them) starts.
    if (url.isLocalFile() && KDesktopFile::isDesktopFile(url.toLocalFile())) {
        const KService::Ptr app(new KService(url.toLocalFile()));
        if (app->isValid() && app->isApplication()) {
            auto *job = new KIO::ApplicationLauncherJob(app);
            job->start();
            return;
        }
    }
    // A package (a folder that is one document, an .rtfd) opens in
    // TextEdit, or in whatever opens rich text when that isn't installed:
    // to the system it is a folder, which would open here.
    if (url.isLocalFile() && Format::isPackage(url.fileName()) && QFileInfo(url.toLocalFile()).isDir()) {
        KService::Ptr app = KService::serviceByDesktopName(QStringLiteral("org.ambrosia.textedit"));
        if (!app)
            app = KApplicationTrader::preferredService(QStringLiteral("application/rtf"));
        if (app) {
            auto *job = new KIO::ApplicationLauncherJob(app);
            job->setUrls({url});
            job->start();
            return;
        }
    }
    auto *job = new KIO::OpenUrlJob(url);
    job->start();
}

// Purpose's own menu is never shown: it lists what takes the files, and
// starting one from it brings the plugin's own window where it needs to
// ask something (which device, which account). The rows are Files' to
// draw. What isn't sending a file on is left out (a copy to the
// clipboard, Save As, a code to scan, code review sites), and so is what
// would publish it to everyone at a click (Imgur, YouTube); the two a Mac
// has too go by a Mac's names and come first.
QVariantList App::shareWays(const QList<QUrl> &urls)
{
    QVariantList ways;
    if (urls.isEmpty())
        return ways;
    auto *menu = qobject_cast<Purpose::Menu *>(m_share);
    if (!menu) {
        menu = new Purpose::Menu;
        menu->model()->setPluginType(QStringLiteral("Export"));
        m_share = menu;
        connect(menu, &Purpose::Menu::finished, this, [](const QJsonObject &, int error, const QString &message) {
            // 1 is KIO's "the user called it off".
            if (error != 0 && error != 1)
                tell({{QStringLiteral("heading"), QStringLiteral("The items couldn’t be shared.")}, {QStringLiteral("detail"), message}});
        });
    }
    m_shareUrls = urls;
    const bool hasNativeMail = !QStandardPaths::findExecutable(QStringLiteral("ambrosia-mail")).isEmpty();
    const bool hasNativeMessages = !QStandardPaths::findExecutable(QStringLiteral("ambrosia-messages")).isEmpty();
    const bool hasNativeNotes = !QStandardPaths::findExecutable(QStringLiteral("ambrosia-notes")).isEmpty();
    if (hasNativeMail)
        ways.append(QVariantMap{{QStringLiteral("name"), QStringLiteral("Mail")}, {QStringLiteral("id"), QStringLiteral("ambrosia.mail")}});
    if (hasNativeMessages)
        ways.append(QVariantMap{{QStringLiteral("name"), QStringLiteral("Messages")}, {QStringLiteral("id"), QStringLiteral("ambrosia.messages")}});
    if (hasNativeNotes)
        ways.append(QVariantMap{{QStringLiteral("name"), QStringLiteral("Notes")}, {QStringLiteral("id"), QStringLiteral("ambrosia.notes")}});

    QJsonArray list;
    QString mime;
    const QMimeDatabase db;
    for (const QUrl &url : urls) {
        list.append(url.toString());
        const QString one = db.mimeTypeForUrl(url).name();
        mime = mime.isEmpty() || mime == one ? one : QStringLiteral("*/*");
    }
    menu->model()->setInputData(QJsonObject{{QStringLiteral("urls"), list}, {QStringLiteral("mimeType"), mime}});
    menu->reload();
    static const QStringList left = {
        QStringLiteral("clipboardplugin"), QStringLiteral("saveasplugin"), QStringLiteral("barcodeplugin"),
        QStringLiteral("phabricatorplugin"), QStringLiteral("reviewboardplugin"),
        QStringLiteral("imgurplugin"), QStringLiteral("youtubeplugin"),
    };
    const int nativeCount = ways.size();
    for (const QAction *action : menu->actions()) {
        const QString id = action->property("pluginId").toString();
        if (id.isEmpty() || left.contains(id))
            continue;
        if (hasNativeMail && id == QLatin1String("emailplugin"))
            continue;
        QString name = action->text().remove(u'&');
        if (id == QLatin1String("emailplugin"))
            name = QStringLiteral("Mail");
        else if (id == QLatin1String("bluetoothplugin"))
            name = QStringLiteral("Bluetooth");
        const QVariantMap way{{QStringLiteral("name"), name}, {QStringLiteral("id"), id}};
        if (id == QLatin1String("emailplugin"))
            ways.prepend(way);
        else if (id == QLatin1String("bluetoothplugin"))
            ways.insert(nativeCount, way);
        else
            ways.append(way);
    }
    return ways;
}

void App::markup(const QUrl &url)
{
    if (url.isLocalFile())
        QProcess::startDetached(QStringLiteral("ambrosia-preview"), {QStringLiteral("--markup"), QStringLiteral("--"), url.toLocalFile()});
}

void App::shareUrls(const QString &target, const QList<QUrl> &urls) const
{
    QStringList paths;
    for (const QUrl &u : urls)
        paths << (u.isLocalFile() ? u.toLocalFile() : u.toString());
    if (!paths.isEmpty())
        kitShareFiles(target, paths);
}

void App::share(const QString &id)
{
    if (id == QLatin1String("ambrosia.mail")) {
        shareUrls(QStringLiteral("mail"), m_shareUrls);
        return;
    }
    if (id == QLatin1String("ambrosia.messages")) {
        shareUrls(QStringLiteral("messages"), m_shareUrls);
        return;
    }
    if (id == QLatin1String("ambrosia.notes")) {
        shareUrls(QStringLiteral("notes"), m_shareUrls);
        return;
    }
    auto *menu = qobject_cast<Purpose::Menu *>(m_share);
    if (!menu)
        return;
    for (QAction *action : menu->actions()) {
        if (action->property("pluginId").toString() == id) {
            action->trigger();
            return;
        }
    }
}

QVariantList App::appsFor(const QUrl &url) const
{
    const QString mime = QMimeDatabase().mimeTypeForUrl(url).name();
    QVariantList apps;
    QStringList seen;
    for (const KService::Ptr &app : KApplicationTrader::queryByMimeType(mime)) {
        // Archive Utility is in no list of apps, as on a Mac, but is one
        // of the apps an archive opens with.
        if ((app->noDisplay() && app->desktopEntryName() != QLatin1String("org.ambrosia.archive")) || seen.contains(app->name()))
            continue;
        seen << app->name();
        apps.append(QVariantMap{{QStringLiteral("name"), app->name()}, {QStringLiteral("id"), app->storageId()},
                                {QStringLiteral("icon"), app->icon()}});
    }
    return apps;
}

void App::openWith(const QList<QUrl> &urls, const QString &id)
{
    const KService::Ptr app = id.isEmpty() ? KService::Ptr() : KService::serviceByStorageId(id);
    // With no app named, the job asks which (KDE's Open With window).
    auto *job = app ? new KIO::ApplicationLauncherJob(app) : new KIO::ApplicationLauncherJob();
    job->setUrls(urls);
    job->setUiDelegate(KIO::createDefaultJobUiDelegate(KJobUiDelegate::AutoHandlingEnabled, nullptr));
    job->start();
}

bool App::setDesktopPicture(const QUrl &url) const
{
    return kitSetDesktopPicture(url);
}

static QString ambrosiaSettingsPath()
{
    QString cfg = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfg.isEmpty())
        cfg = QDir::homePath() + QStringLiteral("/.config");
    return cfg + QStringLiteral("/ambrosia/settings.json");
}

static QString canonicalFolderPath(const QUrl &url)
{
    if (!url.isLocalFile())
        return {};
    const QFileInfo fi(url.toLocalFile());
    if (!fi.exists() || !fi.isDir())
        return {};
    const QString c = fi.canonicalFilePath();
    return c.isEmpty() ? fi.absoluteFilePath() : c;
}

bool App::isInDock(const QUrl &url) const
{
    static constexpr qint64 kMaxSettingsBytes = 1 << 20;
    const QString path = canonicalFolderPath(url);
    if (path.isEmpty())
        return false;
    const QString sp = ambrosiaSettingsPath();
    if (!QFileInfo(sp).isFile())
        return false;
    QFile in(sp);
    if (!in.open(QIODevice::ReadOnly))
        return false;
    const QByteArray raw = in.read(kMaxSettingsBytes + 1);
    if (raw.size() > kMaxSettingsBytes)
        return false;
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
    if (err.error != QJsonParseError::NoError || !doc.isObject())
        return false;
    const QJsonArray arr = doc.object().value(QStringLiteral("dockFolders")).toArray();
    for (const QJsonValue &v : arr) {
        if (v.toString() == path)
            return true;
    }
    return false;
}

bool App::toggleDockFolder(const QUrl &url) const
{
    static constexpr qint64 kMaxSettingsBytes = 1 << 20;
    const QString path = canonicalFolderPath(url);
    if (path.isEmpty())
        return false;
    const QString settingsPath = ambrosiaSettingsPath();
    QDir().mkpath(QFileInfo(settingsPath).path());
    QJsonObject obj;
    {
        const QFileInfo sInfo(settingsPath);
        if (sInfo.exists()) {
            if (!sInfo.isFile())
                return false;
            QFile in(settingsPath);
            if (!in.open(QIODevice::ReadOnly))
                return false;
            const QByteArray raw = in.read(kMaxSettingsBytes + 1);
            if (raw.size() > kMaxSettingsBytes)
                return false;
            if (!raw.trimmed().isEmpty()) {
                QJsonParseError err;
                const QJsonDocument doc = QJsonDocument::fromJson(raw, &err);
                if (err.error != QJsonParseError::NoError || !doc.isObject())
                    return false;
                obj = doc.object();
            }
        }
    }
    QJsonArray next;
    bool removed = false;
    const QJsonArray prev = obj.value(QStringLiteral("dockFolders")).toArray();
    for (const QJsonValue &v : prev) {
        const QString s = v.toString();
        if (s == path) {
            removed = true;
            continue;
        }
        if (!s.isEmpty())
            next.append(s);
    }
    if (!removed && next.size() < 32)
        next.append(path);
    obj.insert(QStringLiteral("dockFolders"), next);
    QSaveFile out(settingsPath);
    if (!out.open(QIODevice::WriteOnly))
        return false;
    out.setPermissions(QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    const QByteArray payload = QJsonDocument(obj).toJson();
    if (out.write(payload) != payload.size()) {
        out.cancelWriting();
        return false;
    }
    return out.commit();
}

bool App::openTerminal(const QUrl &url) const
{
    if (!url.isLocalFile())
        return false;
    QFileInfo fi(url.toLocalFile());
    const QString dir = fi.isDir() ? fi.absoluteFilePath() : fi.absolutePath();
    if (dir.isEmpty() || !QDir(dir).exists())
        return false;
    if (!QStandardPaths::findExecutable(QStringLiteral("konsole")).isEmpty())
        return QProcess::startDetached(QStringLiteral("konsole"), {QStringLiteral("--workdir"), dir});
    if (!QStandardPaths::findExecutable(QStringLiteral("ghostty")).isEmpty())
        return QProcess::startDetached(QStringLiteral("ghostty"), {QStringLiteral("--working-directory=") + dir});
    if (!QStandardPaths::findExecutable(QStringLiteral("alacritty")).isEmpty())
        return QProcess::startDetached(QStringLiteral("alacritty"), {QStringLiteral("--working-directory"), dir});
    if (!QStandardPaths::findExecutable(QStringLiteral("kitty")).isEmpty())
        return QProcess::startDetached(QStringLiteral("kitty"), {QStringLiteral("--directory"), dir});
    if (!QStandardPaths::findExecutable(QStringLiteral("foot")).isEmpty())
        return QProcess::startDetached(QStringLiteral("foot"), {QStringLiteral("--working-directory"), dir});
    if (!QStandardPaths::findExecutable(QStringLiteral("xterm")).isEmpty())
        return QProcess::startDetached(QStringLiteral("xterm"), {}, dir);
    return false;
}

void App::Trash(const QStringList &urls)
{
    if (!m_engine)
        return;
    QList<QUrl> list;
    for (const QString &url : urls)
        list << QUrl(url);
    if (auto *ops = m_engine->singletonInstance<FileOps *>("Files", "FileOps"))
        ops->trash(list);
}

void App::Expand(const QStringList &urls)
{
    if (!m_engine)
        return;
    QList<QUrl> list;
    for (const QString &url : urls)
        list << QUrl(url);
    if (auto *ops = m_engine->singletonInstance<FileOps *>("Files", "FileOps"))
        ops->expand(list);
}

void App::QuickAction(const QString &action, const QStringList &urls)
{
    if (!m_engine)
        return;
    QList<QUrl> list;
    for (const QString &raw : urls)
        list << (raw.startsWith(QLatin1String("file://")) ? QUrl(raw) : QUrl::fromLocalFile(raw));
    if (list.isEmpty())
        return;
    auto *ops = m_engine->singletonInstance<FileOps *>("Files", "FileOps");
    if (!ops)
        return;
    if (action == QLatin1String("rotateLeft"))
        ops->rotateLeft(list);
    else if (action == QLatin1String("createPdf"))
        ops->createPdf(list);
    else if (action == QLatin1String("removeBackground"))
        ops->removeBackground(list);
    else if (action == QLatin1String("copySubject") && !list.isEmpty())
        ops->copySubject(list.first());
    else if (action == QLatin1String("copyLiveText") && !list.isEmpty())
        ops->copyLiveText(list.first());
    else if (action == QLatin1String("convertPng"))
        ops->convertImages(list, QStringLiteral("png"), 0, true);
    else if (action == QLatin1String("convertJpeg"))
        ops->convertImages(list, QStringLiteral("jpeg"), 0, true);
    else if (action == QLatin1String("convertHeic"))
        ops->convertImages(list, QStringLiteral("heif"), 0, true);
}

bool App::expands(const QUrl &url) const
{
    if (!url.isLocalFile())
        return false;
    const KService::Ptr app = KApplicationTrader::preferredService(QMimeDatabase().mimeTypeForUrl(url).name());
    return app && app->desktopEntryName() == QLatin1String("org.ambrosia.archive");
}

QStringList App::Find(const QString &query, int limit)
{
    Index::Query q;
    q.words = query.split(QLatin1Char(' '), Qt::SkipEmptyParts);
    q.limit = 2000; // the shallowest matches; the best of them are picked here
    if (q.words.isEmpty() || limit < 1)
        return {};
    const Index::Result found = Index::instance()->find(q);
    // Best first: the name is the query (with or without its extension),
    // then starts with it, then has it at a word's start, then anywhere;
    // nearer the home before deeper, shorter names before longer.
    const std::string whole = Index::fold(query.simplified());
    struct Hit {
        int rank, depth;
        size_t length, at;
    };
    std::vector<Hit> hits;
    hits.reserve(found.paths.size());
    for (size_t i = 0; i < found.paths.size(); ++i) {
        const std::string &path = found.paths[i];
        const size_t slash = path.rfind('/');
        const std::string name = Index::fold(QString::fromUtf8(path.c_str() + (slash == std::string::npos ? 0 : slash + 1)));
        const size_t dot = name.rfind('.');
        const size_t in = name.find(whole);
        int rank = 1;
        if (name == whole || (dot != std::string::npos && dot > 0 && name.compare(0, dot, whole) == 0))
            rank = 4;
        else if (in == 0)
            rank = 3;
        else if (in != std::string::npos && !std::isalnum(static_cast<unsigned char>(name[in - 1])) && static_cast<unsigned char>(name[in - 1]) < 0x80)
            rank = 2;
        hits.push_back({rank, int(std::count(path.begin(), path.end(), '/')), name.size(), i});
    }
    const auto better = [&](const Hit &a, const Hit &b) {
        return std::tie(b.rank, a.depth, a.length, found.paths[a.at]) < std::tie(a.rank, b.depth, b.length, found.paths[b.at]);
    };
    const size_t count = std::min(hits.size(), size_t(limit));
    std::partial_sort(hits.begin(), hits.begin() + std::ptrdiff_t(count), hits.end(), better);
    QStringList items;
    for (size_t i = 0; i < count; ++i) {
        const QString path = QString::fromStdString(found.paths[hits[i].at]);
        const bool dir = found.dirs[hits[i].at];
        items << (dir ? path + QLatin1Char('/') : path) << (dir ? QString() : Thumbnailer::cached(path));
    }
    return items;
}

void App::showItems(const QStringList &uris)
{
    QList<QUrl> folders;
    for (const QString &uri : uris) {
        const QUrl item = QUrl(uri).adjusted(QUrl::StripTrailingSlash);
        const QUrl folder = item.adjusted(QUrl::RemoveFilename | QUrl::StripTrailingSlash);
        if (!item.isValid() || folders.contains(folder))
            continue;
        folders << folder;
        openWindow(folder, item.fileName());
    }
}

FileManager1::FileManager1(App *app)
    : QObject(app)
    , m_app(app)
{
}

void FileManager1::ShowFolders(const QStringList &uris, const QString &startupId)
{
    if (!startupId.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(startupId);
    if (!uris.isEmpty())
        m_app->Open(uris);
}

void FileManager1::ShowItems(const QStringList &uris, const QString &startupId)
{
    if (!startupId.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(startupId);
    m_app->showItems(uris);
}

void FileManager1::ShowItemProperties(const QStringList &uris, const QString &startupId)
{
    if (!startupId.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(startupId);
    for (const QString &uri : uris)
        m_app->openInfo(QUrl(uri));
}

int App::modifiers() const
{
    return int(QGuiApplication::queryKeyboardModifiers());
}

void App::OpenWithToken(const QStringList &urls, const QString &token)
{
    if (!token.isEmpty())
        KWindowSystem::setCurrentXdgActivationToken(token);
    Open(urls);
}

void App::Open(const QStringList &urls)
{
    // --panel: the first window as an Open or Save panel, to look it over.
    if (m_first && !m_options.panel.isEmpty()) {
        m_first = false;
        const QUrl folder = urls.isEmpty() ? QUrl::fromLocalFile(QDir::homePath()) : QUrl(urls.first());
        if (QQuickWindow *window = openPanel(folder, Portal::samplePanel(m_options.panel))) {
            if (m_options.size.isValid())
                window->resize(m_options.size);
            if (!m_options.view.isEmpty())
                window->setProperty("view", m_options.view);
            window->setProperty("first", true);
            window->show();
        }
        return;
    }
    if (urls.size() == 1 && urls.first() == QLatin1String("ambrosia:new-window")) {
        openWindow(Prefs::instance()->newWindowUrl());
        return;
    }
    if (urls.isEmpty()) {
        m_windows.removeAll(nullptr);
        QQuickWindow *target = nullptr;
        for (int i = m_windows.size() - 1; i >= 0; --i) {
            QQuickWindow *w = m_windows.at(i);
            if (w && (w->isVisible() || w->visibility() == QWindow::Minimized)) {
                if (!target || (target->visibility() == QWindow::Minimized && w->visibility() != QWindow::Minimized))
                    target = w;
            }
        }
        if (target) {
            kitActivateWindow(target);
            return;
        }
        openWindow(Prefs::instance()->newWindowUrl());
        return;
    }
    for (const QString &url : urls)
        openWindow(QUrl(url));
}

namespace {

// KWin's shadow for a window with rounded corners: two soft layers like
// macOS's (a wide one and a close one), split into the eight tiles
// KWindowShadow wants. The window's own shape is cut out, so the shadow
// doesn't show through its transparent corners.
KWindowShadow *makeShadow(QQuickWindow *window, int radius, qreal dpr)
{
    radius = std::clamp(radius, 0, 128);
    dpr = (std::isfinite(dpr) && dpr > 0) ? std::clamp(dpr, 1.0, 4.0) : 1.0;
    struct Layer {
        qreal y, blur, opacity;
    };
    const Layer layers[] = {{22, 50, 0.32}, {1, 3, 0.18}};
    const int pad = 72; // room for the widest layer, in points
    const int core = 2 * radius + 1;
    const int side = 2 * pad + core;
    QImage image(QSize(side, side) * dpr, QImage::Format_ARGB32_Premultiplied);
    if (image.isNull() || image.width() <= 0 || image.height() <= 0)
        return nullptr;
    image.setDevicePixelRatio(dpr);
    image.fill(Qt::transparent);
    const QRectF body(pad, pad, core, core);
    for (const Layer &layer : layers) {
        // A box blur three times over approximates a Gaussian.
        QImage mask(image.size(), QImage::Format_Alpha8);
        if (mask.isNull() || mask.width() <= 0 || mask.height() <= 0)
            return nullptr;
        mask.fill(0);
        {
            QPainter p(&mask);
            p.setRenderHint(QPainter::Antialiasing);
            p.scale(dpr, dpr);
            QPainterPath path;
            path.addRoundedRect(body.translated(0, layer.y), radius, radius);
            p.fillPath(path, QColor(0, 0, 0, int(255 * layer.opacity)));
        }
        const int r = std::max(1, int(std::lround(layer.blur * dpr / 3.0)));
        const int w = mask.width(), h = mask.height();
        std::vector<int> line(std::max(w, h));
        for (int pass = 0; pass < 3; ++pass) {
            for (int y = 0; y < h; ++y) {
                uchar *row = mask.scanLine(y);
                for (int x = 0; x < w; ++x)
                    line[x] = row[x];
                int sum = 0;
                for (int x = -r; x <= r; ++x)
                    sum += line[std::clamp(x, 0, w - 1)];
                for (int x = 0; x < w; ++x) {
                    row[x] = uchar(sum / (2 * r + 1));
                    sum += line[std::min(x + r + 1, w - 1)] - line[std::max(x - r, 0)];
                }
            }
            for (int x = 0; x < w; ++x) {
                for (int y = 0; y < h; ++y)
                    line[y] = mask.scanLine(y)[x];
                int sum = 0;
                for (int y = -r; y <= r; ++y)
                    sum += line[std::clamp(y, 0, h - 1)];
                for (int y = 0; y < h; ++y) {
                    mask.scanLine(y)[x] = uchar(sum / (2 * r + 1));
                    sum += line[std::min(y + r + 1, h - 1)] - line[std::max(y - r, 0)];
                }
            }
        }
        QPainter p(&image);
        QImage tinted(image.size(), QImage::Format_ARGB32_Premultiplied);
        tinted.fill(Qt::black);
        {
            QPainter t(&tinted);
            t.setCompositionMode(QPainter::CompositionMode_DestinationIn);
            t.drawImage(0, 0, mask);
        }
        p.drawImage(QPointF(0, 0), tinted);
    }
    {
        QPainter p(&image);
        p.setRenderHint(QPainter::Antialiasing);
        p.setCompositionMode(QPainter::CompositionMode_Clear);
        QPainterPath path;
        path.addRoundedRect(body, radius, radius);
        p.fillPath(path, Qt::black);
    }
    auto tile = [&](qreal x, qreal y, qreal w, qreal h) {
        auto t = KWindowShadowTile::Ptr::create();
        QImage part = image.copy(QRectF(x * dpr, y * dpr, w * dpr, h * dpr).toRect());
        part.setDevicePixelRatio(dpr);
        t->setImage(part);
        return t;
    };
    const qreal edge = pad + radius;
    auto *shadow = new KWindowShadow(window);
    shadow->setTopLeftTile(tile(0, 0, edge, edge));
    shadow->setTopTile(tile(edge, 0, 1, edge));
    shadow->setTopRightTile(tile(edge + 1, 0, edge, edge));
    shadow->setRightTile(tile(edge + 1, edge, edge, 1));
    shadow->setBottomRightTile(tile(edge + 1, edge + 1, edge, edge));
    shadow->setBottomTile(tile(edge, edge + 1, 1, edge));
    shadow->setBottomLeftTile(tile(0, edge + 1, edge, edge));
    shadow->setLeftTile(tile(0, edge, edge, 1));
    shadow->setPadding(QMargins(pad, pad, pad, pad));
    shadow->setWindow(window);
    return shadow;
}

}

void App::decorate(QQuickWindow *window, int radius)
{
    if (!window || QGuiApplication::platformName() == QLatin1String("offscreen"))
        return;
    auto *shadow = makeShadow(window, radius, window->devicePixelRatio());
    if (!shadow || !shadow->create())
        qWarning("Files: KWin took no shadow for the window");
}

void App::shown(QQuickWindow *window, double loadMs, double firstMs)
{
    if (!window || !window->property("first").toBool())
        return;
    if (m_options.bench) {
        std::printf("first_ms=%.2f load_ms=%.2f\n", firstMs, loadMs);
        std::fflush(stdout);
    }
    if (m_options.look) {
        // Quick Look on the selection, and its panel grabbed once drawn.
        QMetaObject::invokeMethod(window, "toggleLook");
        if (!m_options.grab.isEmpty()) {
            QTimer::singleShot(1500, window, [this, window] {
                for (QWindow *other : QGuiApplication::topLevelWindows()) {
                    auto *look = qobject_cast<QQuickWindow *>(other);
                    if (look && look != window && look->isVisible()) {
                        look->grabWindow().save(m_options.grab);
                        break;
                    }
                }
                QGuiApplication::quit();
            });
        }
    } else if (!m_options.grab.isEmpty()) {
        // Two frames later everything (fonts, images) has been drawn.
        QTimer::singleShot(300, window, [this, window] {
            window->grabWindow().save(m_options.grab);
            QGuiApplication::quit();
        });
    } else if (m_options.bench) {
        QGuiApplication::quit();
    }
}
