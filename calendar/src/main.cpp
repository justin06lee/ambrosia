#include "../../kit/firstshortcut.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "store.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFileInfo>
#include <QIcon>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    // Inter Variable has a real Bold: never let Qt fake one over it.
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    // A QApplication: the pop-up menus are the platform's.
    KitPlacing placing(argc, argv, "org.ambrosia.calendar");
    QApplication app(argc, argv);
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-calendar"));
    QApplication::setApplicationDisplayName(QStringLiteral("Calendar"));
    QApplication::setApplicationVersion(QStringLiteral(CALENDAR_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    // The Wayland app id: the Dock and the menu bar know it by this.
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.calendar"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.calendar")));
    // The Settings window may outlive the main one for a moment: Main.qml
    // ends the app when the main window goes.
    QApplication::setQuitOnLastWindowClosed(false);

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia's Calendar: events by day, week, month and year, each calendar kept as an iCalendar file"));
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addPositionalArgument(QStringLiteral("files"), QStringLiteral("Calendar files (.ics) to take in, each as a calendar."), QStringLiteral("[files...]"));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once it has drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as the active one (for grabs)."));
    const QCommandLineOption store(QStringLiteral("store"), QStringLiteral("Keep the calendars in this directory, not the usual one."), QStringLiteral("directory"));
    const QCommandLineOption view(QStringLiteral("view"), QStringLiteral("Open by day, week, month or year."), QStringLiteral("view"));
    const QCommandLineOption day(QStringLiteral("day"), QStringLiteral("Open on this day (2026-12-10)."), QStringLiteral("day"));
    parser.addOptions({appearance, grab, active, store, view, day});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    options.view = parser.value(view);
    options.day = parser.value(day);
    for (const QString &file : parser.positionalArguments())
        options.files.append(QFileInfo(file).absoluteFilePath());
    const QString root = parser.isSet(store) ? QDir(parser.value(store)).absolutePath() : QString();

    // One Calendar over the usual calendars: a second launch brings the
    // first forward (with its activation token and its files) and leaves.
    // One started on a directory of its own, or for a grab, stands apart.
    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && root.isEmpty();
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.calendar"))) {
        QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.calendar"), QStringLiteral("/org/ambrosia/calendar"),
                                                           QStringLiteral("org.ambrosia.Calendar"), QStringLiteral("Show"));
        call << options.files << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        bus.call(call);
        return 0;
    }

    App calendar(options);
    Store kept(root);
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/calendar"), &calendar, QDBusConnection::ExportScriptableSlots);
    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Calendar"), QStringLiteral("Main"));
    return app.exec();
}
