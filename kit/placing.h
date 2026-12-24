// A window comes back where it was left, as a Mac's does: its place and
// size are the compositor's to keep (Wayland tells an app neither), and
// KWin keeps them for the windows that ask by the session-management
// protocol (xdg_session_manager_v1), under the app's name and the
// window's.
//
//     int main(int argc, char *argv[])
//     {
//         KitPlacing placing(argc, argv, "org.ambrosia.calculator");
//         QApplication app(argc, argv);
//         kitPlacing(&app);
//
// and a window that wants its place kept says which window it is:
//
//     Window { property string frameName: "main" }
//
// A document's window is named for the document (kitFrameName below), so
// each opens where it was.
//
// Two windows open at once can't share a name (the protocol ends an app
// that tries), so a second "main" is asked for as "main-2", the third as
// "main-3", each the lowest free: the window says what it got in
// `framedAs`.
//
// Qt names the session on its command line (-session) and has no public
// way to name a window: that part is its private QWaylandWindow
// interface, so it is used only by the Qt this was built with (same
// major.minor), and anywhere else, or built without Qt's private
// headers, this does nothing.
//
// A named window that closes while it is full screen leaves full screen
// first: KWin keeps the size a window has as it goes, and one kept at
// the screen's size came back as large as the screen for good, its own
// size forgotten. When it is the session's end that closes it (and
// windows are to be reopened), its name is kept
// (~/.local/state/ambrosia/<app id>-full) and the window of that name
// goes full screen again as it opens at the next start, as a Mac's
// does: in its old place first, so that is where it returns to.
#pragma once

#include <QDir>
#include <QEvent>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QHash>
#include <QIcon>
#include <QLibrary>
#include <QLibraryInfo>
#include <QPlatformSurfaceEvent>
#include <QPointer>
#include <QQuickWindow>
#include <QStandardPaths>
#include <QStringList>
#include <QVersionNumber>
#include <QWindow>

// Whether the session is ending is asked over D-Bus (resume.h): only in
// an app that links Qt's D-Bus module.
#if __has_include(<QDBusConnection>)
#include "resume.h"
#define KIT_PLACING_RESUMES 1
#endif

#include <cstring>
#include <vector>

#ifdef Q_OS_UNIX
#include <fcntl.h>
#include <sys/file.h>
#include <unistd.h>
#endif

#if defined(Q_OS_LINUX) && __has_include(<QtGui/qpa/qplatformwindow_p.h>)
#include <QtGui/qpa/qplatformwindow_p.h>
#define KIT_PLACING_NAMES 1
#endif

// Adds "-session <id>" to the command line Qt reads, unless one is there.
// Made before the application object and alive as long as it.
//
// One process at a time has the session: a second one asking for it would
// take it from the first (KWin calls the first's "replaced" and keeps its
// windows' places no more), and most of our apps' second launches only
// hand their files to the first and leave. So the first holds a lock (a
// file in the runtime folder, flock) for as long as it runs, and a process
// that finds it held asks for nothing.
class KitPlacing
{
public:
    KitPlacing(int &argc, char **&argv, const char *id)
    {
        for (int i = 1; i < argc; ++i) {
            if (argv[i] && std::strcmp(argv[i], "-session") == 0)
                return;
        }
#ifdef Q_OS_UNIX
        const QByteArray runtime = qgetenv("XDG_RUNTIME_DIR");
        if (runtime.isEmpty())
            return;
        const int fd = ::open((runtime + '/' + id + ".placing.lock").constData(), O_CREAT | O_RDWR | O_CLOEXEC | O_NOFOLLOW, 0600);
        if (fd < 0)
            return;
        if (::flock(fd, LOCK_EX | LOCK_NB) != 0) {
            ::close(fd);
            return;
        }
        // Held, and let go by the kernel, until the process ends.
#else
        return;
#endif
        m_args.assign(argv, argv + argc);
        m_args.push_back(const_cast<char *>("-session"));
        m_args.push_back(const_cast<char *>(id));
        m_args.push_back(nullptr);
        argc += 2;
        argv = m_args.data();
    }

private:
    std::vector<char *> m_args;
};

class KitPlacer : public QObject
{
public:
    explicit KitPlacer(QObject *parent = nullptr)
        : QObject(parent)
    {
        // The windows that were full screen when the last session ended:
        // taken (read and removed), each to be used once.
        const QString fp = fullPath();
        if (!fp.isEmpty() && QFileInfo(fp).isFile()) {
            QFile file(fp);
            if (file.open(QIODevice::ReadOnly)) {
                m_full = QString::fromUtf8(file.read(64 << 10)).split(QLatin1Char('\n'), Qt::SkipEmptyParts);
                file.close();
                file.remove();
            }
        }
    }

    // The name a window would be given now: `wanted`, or the lowest
    // "wanted-N" no open window holds.
    QString freeName(const QString &wanted) const
    {
        QString name = wanted;
        for (int n = 2; held(name); ++n)
            name = wanted + QLatin1Char('-') + QString::number(n);
        return name;
    }

protected:
    bool eventFilter(QObject *object, QEvent *event) override
    {
        if (!object->isWindowType())
            return false;
        auto *window = static_cast<QWindow *>(object);
        // Full screen again, asked as the window is shown: Qt Quick sets a
        // window's state itself just before, over anything set earlier.
        if (event->type() == QEvent::Show && m_toFull.removeAll(window) > 0)
            window->setWindowStates(window->windowStates() | Qt::WindowFullScreen);
        if (event->type() != QEvent::PlatformSurface)
            return false;
        if (static_cast<QPlatformSurfaceEvent *>(event)->surfaceEventType() == QPlatformSurfaceEvent::SurfaceCreated) {
            name(window);
        } else {
            m_names.remove(window);
            m_toFull.removeAll(window);
        }
        return false;
    }

private:
    bool held(const QString &name) const
    {
        for (auto it = m_names.cbegin(); it != m_names.cend(); ++it) {
            if (it.value() == name)
                return true;
        }
        return false;
    }

    void name(QWindow *window)
    {
        const QString wanted = window->property("frameName").toString();
        if (wanted.isEmpty() || !window->isTopLevel() || !qGuiApp || qGuiApp->sessionId().isEmpty())
            return;
#ifdef KIT_PLACING_NAMES
        auto *native = window->nativeInterface<QNativeInterface::Private::QWaylandWindow>();
        if (!native)
            return;
        const QString name = freeName(wanted);
        m_names.insert(window, name);
        native->setSessionRestoreId(name);
        window->setProperty("framedAs", name);
        // KWin puts it where it was, then makes it full screen from there.
        if (m_full.removeAll(name) > 0)
            m_toFull.append(window);
        // Told of its closing after the window's own handlers have said
        // whether it may (they were connected first): by the time Qt
        // says a surface is going, the window is hidden and it is too
        // late to ask anything for it.
        auto *quick = qobject_cast<QQuickWindow *>(window);
        if (quick && !window->property("kitPlacingWatched").toBool()) {
            window->setProperty("kitPlacingWatched", true);
            connect(quick, &QQuickWindow::closing, this, [this, window](QQuickCloseEvent *close) {
                // The event is Qt Quick's own class, a QObject with an
                // `accepted` property; its header is private.
                if (close && reinterpret_cast<QObject *>(close)->property("accepted").toBool())
                    leaveFull(window);
            });
        }
#endif
    }

    static QString fullPath()
    {
        const QString rawId = qGuiApp ? qGuiApp->sessionId() : QString();
        QString id;
        id.reserve(rawId.size());
        for (const QChar ch : rawId) {
            if (ch.isLetterOrNumber() || ch == QLatin1Char('-') || ch == QLatin1Char('_'))
                id.append(ch);
        }
        if (id.isEmpty())
            return QString();
        QString base = QStandardPaths::writableLocation(QStandardPaths::GenericStateLocation);
        if (base.isEmpty())
            base = QDir::homePath() + QStringLiteral("/.local/state");
        return base + QStringLiteral("/ambrosia/") + id.left(128) + QStringLiteral("-full");
    }

    // A named window closing while full screen: out of full screen first,
    // said to the compositor at once, since the app may be on its way out
    // too.
    void leaveFull(QWindow *window)
    {
        const QString name = m_names.value(window);
        if (name.isEmpty() || !(window->windowStates() & Qt::WindowFullScreen))
            return;
#ifdef KIT_PLACING_RESUMES
        if (kitKeeping()) {
            const QString path = fullPath();
            if (!path.isEmpty()) {
                QDir().mkpath(QFileInfo(path).path());
                QFile file(path);
                if (file.open(QIODevice::WriteOnly | QIODevice::Append)) {
                    const QByteArray line = name.toUtf8() + '\n';
                    if (file.write(line) == line.size())
                        file.flush();
                }
            }
        }
#endif
        window->setWindowStates(window->windowStates() & ~Qt::WindowFullScreen);
#if defined(Q_OS_LINUX) && QT_CONFIG(wayland)
        if (auto *wayland = qGuiApp->nativeInterface<QNativeInterface::QWaylandApplication>()) {
            // libwayland's own, found in the process (Qt's platform plugin
            // loaded it): nothing is linked for one call.
            using Flush = int (*)(struct wl_display *);
            static const Flush flush = reinterpret_cast<Flush>(QLibrary::resolve(QStringLiteral("wayland-client"), 0, "wl_display_flush"));
            if (flush && wayland->display())
                flush(wayland->display());
        }
#endif
    }

    QStringList m_full;
    QList<QWindow *> m_toFull;

    QHash<QWindow *, QString> m_names;
};

// A frame name for a document's window, from what it shows (its URL): one
// of `names` names, so a document opens where it, or one that shares its
// name, was last left, and KWin is never given more names to keep than
// that (each is under a kilobyte in its cache). FNV-1a, so the name is
// the same at every start. Not for a window whose size comes from what
// it shows (a picture's): it would open as large as the last of its name.
inline QString kitFrameName(const QString &key, int names = 256)
{
    quint32 hash = 2166136261u;
    const QByteArray bytes = key.toUtf8();
    for (const char byte : bytes)
        hash = (hash ^ quint8(byte)) * 16777619u;
    return QStringLiteral("document-") + QString::number(hash % quint32(qMax(1, names)));
}

// Once per app, after the application object. Returns the placer (null
// where windows can't be named).
inline KitPlacer *kitPlacing(QGuiApplication *app)
{
    if (QIcon::themeName().isEmpty() || QIcon::themeName() == QLatin1String("hicolor")) {
        QIcon::setThemeName(QStringLiteral("Ambrosia"));
        QIcon::setFallbackThemeName(QStringLiteral("breeze"));
    }
    static QPointer<KitPlacer> placer;
    if (placer)
        return placer;
#ifdef KIT_PLACING_NAMES
    const QVersionNumber running = QLibraryInfo::version();
    if (QGuiApplication::platformName() != QLatin1String("wayland") || running.majorVersion() != QT_VERSION_MAJOR
        || running.minorVersion() != QT_VERSION_MINOR)
        return nullptr;
    placer = new KitPlacer(app);
    app->installEventFilter(placer);
#else
    Q_UNUSED(app);
#endif
    return placer;
}
