// An app started at login must not make its first window before the menu
// bar is there to take its menus.
//
// Qt (KDE's platform theme) decides once per process whether menus go to
// a menu bar outside the window: when the first one is made it asks
// whether com.canonical.AppMenu.Registrar is on the session bus, and a
// "no" stands for as long as the process runs. In the Ambrosia session
// that name appears a moment after the shell starts (Plasma's appmenu
// module answers once the shell holds org.kde.kappmenuview), and an app
// brought back at login (Files with its kept windows, the apps Plasma
// starts again) can be quicker than that: its windows then had no menus
// in the bar until it was started again.
//
//     QApplication app(argc, argv);
//     kitAwaitMenuBar();
//
// waits for the name, three seconds at most, before anything is shown.
// Only in the Ambrosia session (XDG_SESSION_DESKTOP), where a menu bar is
// certain to come: elsewhere there may never be one. Does nothing in an
// app built without Qt's D-Bus module.
#pragma once

#include <QByteArray>
#include <QtGlobal>

#if __has_include(<QDBusConnection>)
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusServiceWatcher>
#include <QEventLoop>
#include <QObject>
#include <QString>
#include <QTimer>
#define KIT_MENUBAR_WAITS 1
#endif

inline void kitAwaitMenuBar(int atMost = 3000)
{
#ifdef KIT_MENUBAR_WAITS
    if (qgetenv("XDG_SESSION_DESKTOP") != "ambrosia" || qEnvironmentVariableIsSet("KDE_NO_GLOBAL_MENU"))
        return;
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!bus.isConnected() || !bus.interface())
        return;
    const QString name = QStringLiteral("com.canonical.AppMenu.Registrar");
    if (bus.interface()->isServiceRegistered(name))
        return;
    QDBusServiceWatcher watcher(name, bus, QDBusServiceWatcher::WatchForRegistration);
    QEventLoop loop;
    QObject::connect(&watcher, &QDBusServiceWatcher::serviceRegistered, &loop, &QEventLoop::quit);
    QTimer::singleShot(atMost, &loop, &QEventLoop::quit);
    // It may have come between the asking and the watching.
    if (!bus.interface()->isServiceRegistered(name))
        loop.exec();
#else
    Q_UNUSED(atMost);
#endif
}
