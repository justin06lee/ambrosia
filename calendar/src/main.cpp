#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "store.h"
#include "watch.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDate>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFileInfo>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QTimer>
#include <QUrl>

// The icon that says today's date, as the Dock's tile does (the theme has
// a tile for each day of a month; one without them gives the plain one).
// A window's own icon is what the ⌘Tab strip and Mission Control show.
static QIcon todaysIcon()
{
    const QString plain = QStringLiteral("org.ambrosia.calendar");
    return QIcon::fromTheme(plain + QLatin1Char('-') + QString::number(QDate::currentDate().day()), QIcon::fromTheme(plain));
}

// Calendar with no window: the watch (watch.h). One to a session.
static int watch(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    QCoreApplication::setApplicationName(QStringLiteral("ambrosia-calendar"));
    QCoreApplication::setOrganizationName(QStringLiteral("ambrosia"));
    QString root;
    for (int i = 1; i + 1 < argc; ++i) {
        if (qstrcmp(argv[i], "--store") == 0)
            root = QDir(QString::fromLocal8Bit(argv[i + 1])).absolutePath();
    }
    QDBusConnection bus = QDBusConnection::sessionBus();
    // (One on a directory of its own, for tests, stands apart.)
    if (root.isEmpty() && (!bus.isConnected() || !bus.registerService(QStringLiteral("org.ambrosia.calendar.watch"))))
        return 0;
    Watcher watcher(root);
    return watcher.ready() ? app.exec() : 1;
}

int main(int argc, char *argv[])
{
    for (int i = 1; i < argc; ++i) {
        if (qstrcmp(argv[i], "--watch") == 0)
            return watch(argc, argv);
    }
    // Inter Variable has a real Bold: never let Qt fake one over it.
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    // A QApplication: the pop-up menus are the platform's.
    KitPlacing placing(argc, argv, "org.ambrosia.calendar");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-calendar"));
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
    QApplication::setWindowIcon(todaysIcon());
    // (And tomorrow's, when the day turns.)
    QTimer dayTurns;
    int shownDay = QDate::currentDate().day();
    QObject::connect(&dayTurns, &QTimer::timeout, &app, [&shownDay] {
        if (QDate::currentDate().day() == shownDay)
            return;
        shownDay = QDate::currentDate().day();
        QApplication::setWindowIcon(todaysIcon());
    });
    dayTurns.start(60 * 1000);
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
    const QCommandLineOption reminders(QStringLiteral("reminders"), QStringLiteral("Read Reminders' lists from this directory, not the usual one."), QStringLiteral("directory"));
    const QCommandLineOption newEv(QStringList{QStringLiteral("n"), QStringLiteral("new")}, QStringLiteral("Create a new event immediately."));
    parser.addOptions({appearance, grab, active, store, view, day, reminders, newEv});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    options.view = parser.value(view);
    options.day = parser.value(day);
    options.newEvent = parser.isSet(newEv);
    for (const QString &file : parser.positionalArguments()) {
        if (file.startsWith(QLatin1String("webcal://"), Qt::CaseInsensitive)
            || file.startsWith(QLatin1String("webcals://"), Qt::CaseInsensitive)) {
            options.files.append(file.trimmed());
            continue;
        }
        const QUrl u = QUrl::fromUserInput(file, QDir::currentPath(), QUrl::AssumeLocalFile);
        if (u.isLocalFile())
            options.files.append(QFileInfo(u.toLocalFile()).absoluteFilePath());
    }
    const QString root = parser.isSet(store) ? QDir(parser.value(store)).absolutePath() : QString();
    // (One on a store of its own reads no reminders unless told where.)
    options.reminders = parser.isSet(reminders) ? QDir(parser.value(reminders)).absolutePath() : QString();
    options.apart = !root.isEmpty();

    // One Calendar over the usual calendars: a second launch brings the
    // first forward (with its activation token and its files) and leaves.
    // One started on a directory of its own, or for a grab, stands apart.
    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && root.isEmpty();
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.calendar"))) {
        if (options.newEvent) {
            QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.calendar"), QStringLiteral("/org/ambrosia/calendar"),
                                                               QStringLiteral("org.ambrosia.Calendar"), QStringLiteral("OpenNew"));
            call << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
            return 0;
        }
        QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.calendar"), QStringLiteral("/org/ambrosia/calendar"),
                                                           QStringLiteral("org.ambrosia.Calendar"), QStringLiteral("Show"));
        call << options.files << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        bus.call(call);
        // (Asked for a day, as the watch asks when its banner is clicked:
        // the first shows that day.)
        if (!options.day.isEmpty()) {
            QDBusMessage go = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.calendar"), QStringLiteral("/org/ambrosia/calendar"),
                                                             QStringLiteral("org.ambrosia.Calendar"), QStringLiteral("Go"));
            go << options.day;
            bus.call(go);
        }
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
