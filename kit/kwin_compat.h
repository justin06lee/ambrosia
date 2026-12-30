#pragma once

// Portable wrapper for KWin's shadow and Wayland activation APIs:
// On Arch/Plasma Linux, KF6::WindowSystem is required and the real headers are
// always used. On macOS (offscreen local testing without KF6), this falls back
// to Qt's window activation and no-op KWin shadows.

#if __has_include(<KWindowShadow>)
#include <KWindowShadow>
#define KIT_HAS_KWINDOWSHADOW 1
#else
#include <QObject>
class QWindow;
class KWindowShadow : public QObject {
public:
    explicit KWindowShadow(QObject *parent = nullptr) : QObject(parent) {}
    void setWindow(QWindow *) {}
    bool create() { return false; }
};
#endif

#if __has_include(<KWindowSystem>)
#include <KWindowSystem>
#define KIT_HAS_KWINDOWSYSTEM 1
#else
#include <QString>
#include <QWindow>
namespace KWindowSystem {
inline void setCurrentXdgActivationToken(const QString &) {}
inline void activateWindow(QWindow *window)
{
    if (window) {
        window->raise();
        window->requestActivate();
    }
}
}
#endif

#include <QGuiApplication>
#include <QWindow>
#ifdef Q_OS_UNIX
#include <fcntl.h>
#include <sys/stat.h>
#include <unistd.h>
#endif

// Asks the running Ambrosia shell (over its private $XDG_RUNTIME_DIR FIFO) to
// bring an already-running app forward and un-minimise it if all of its windows
// are minimised. Needed on Wayland/KWin when an app is re-opened from a
// terminal, Files, or a script without an XDG_ACTIVATION_TOKEN (KWin rejects
// tokenless xdg_activation_v1 requests and QtWayland's showNormal() cannot
// un-minimise an xdg_toplevel). Non-blocking (<0.1 ms, fails closed with ENXIO
// if no shell is listening).
inline bool kitShellActivateApp(const QString &appId, const QString &title = QString())
{
#ifdef Q_OS_UNIX
    const QString cleanId = appId.trimmed();
    if (cleanId.isEmpty() || cleanId.size() > 128)
        return false;
    for (const QChar ch : cleanId) {
        if (ch.unicode() <= 0x20 || ch == QLatin1Char('/') || ch == QLatin1Char('\\'))
            return false;
    }
    const QByteArray rt = qgetenv("XDG_RUNTIME_DIR");
    if (rt.isEmpty())
        return false;
    const QByteArray fifoPath = rt + "/ambrosia-shell.cmd";
    const int fd = ::open(fifoPath.constData(), O_WRONLY | O_NONBLOCK | O_NOFOLLOW | O_CLOEXEC);
    if (fd < 0)
        return false;
    struct stat st {};
    if (::fstat(fd, &st) != 0 || !S_ISFIFO(st.st_mode) || st.st_uid != ::geteuid()) {
        ::close(fd);
        return false;
    }
    QString cleanTitle = title;
    cleanTitle.replace(QLatin1Char('\t'), QLatin1Char(' '));
    cleanTitle.replace(QLatin1Char('\r'), QLatin1Char(' '));
    cleanTitle.replace(QLatin1Char('\n'), QLatin1Char(' '));
    if (cleanTitle.size() > 200)
        cleanTitle.truncate(200);
    const QByteArray msg = "activateApp\t" + cleanId.toUtf8() + '\t' + cleanTitle.toUtf8() + '\n';
    const ssize_t n = ::write(fd, msg.constData(), size_t(msg.size()));
    ::close(fd);
    return n == msg.size();
#else
    Q_UNUSED(appId);
    Q_UNUSED(title);
    return false;
#endif
}

// Brings `window` forward and un-minimises it when minimised, using both
// Qt/KWindowSystem and (on Wayland) the Ambrosia shell's PlasmaWindowManagement
// path so tokenless launches from terminals, Files, and scripts still raise and
// un-minimise running apps reliably.
inline void kitActivateWindow(QWindow *window)
{
    if (!window)
        return;
    if (window->visibility() == QWindow::Minimized)
        window->showNormal();
    window->show();
    window->raise();
    window->requestActivate();
    KWindowSystem::activateWindow(window);
#ifdef Q_OS_LINUX
    if (QGuiApplication::platformName() == QLatin1String("wayland")
        && (!window->isActive() || window->visibility() == QWindow::Minimized)) {
        const QString appId = QGuiApplication::desktopFileName();
        if (!appId.isEmpty())
            kitShellActivateApp(appId, window->title());
    }
#endif
}

// Optional override for --grab delay when measuring true launch-to-first-frame.
inline int kitGrabDelayMs(int fallbackMs)
{
    bool ok = false;
    const int v = qEnvironmentVariableIntValue("AMBROSIA_GRAB_DELAY_MS", &ok);
    return (ok && v >= 0 && v <= 10000) ? v : fallbackMs;
}
