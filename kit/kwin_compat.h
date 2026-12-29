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

// Optional override for --grab delay when measuring true launch-to-first-frame.
inline int kitGrabDelayMs(int fallbackMs)
{
    bool ok = false;
    const int v = qEnvironmentVariableIntValue("AMBROSIA_GRAB_DELAY_MS", &ok);
    return (ok && v >= 0 && v <= 10000) ? v : fallbackMs;
}
