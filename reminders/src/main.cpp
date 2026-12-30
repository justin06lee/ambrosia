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
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFileInfo>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QUrl>

// Reminders with no window: the watch (watch.h). One to a session.
static int watch(int argc, char *argv[])
{
    QCoreApplication app(argc, argv);
    QCoreApplication::setApplicationName(QStringLiteral("ambrosia-reminders"));
    QCoreApplication::setOrganizationName(QStringLiteral("ambrosia"));
    QString root;
    for (int i = 1; i + 1 < argc; ++i) {
        if (qstrcmp(argv[i], "--store") == 0)
            root = QDir(QString::fromLocal8Bit(argv[i + 1])).absolutePath();
    }
    QDBusConnection bus = QDBusConnection::sessionBus();
    // (One on a directory of its own, for tests, stands apart.)
    if (root.isEmpty() && (!bus.isConnected() || !bus.registerService(QStringLiteral("org.ambrosia.reminders.watch"))))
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
    KitPlacing placing(argc, argv, "org.ambrosia.reminders");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-reminders"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-reminders"));
    QApplication::setApplicationDisplayName(QStringLiteral("Reminders"));
    QApplication::setApplicationVersion(QStringLiteral(REMINDERS_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    // The Wayland app id: the Dock and the menu bar know it by this.
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.reminders"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.reminders")));
    // The Settings window may outlive the main one for a moment: Main.qml
    // ends the app when the main window goes.
    QApplication::setQuitOnLastWindowClosed(false);

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia's Reminders: lists of things to do, each kept as an iCalendar file"));
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addPositionalArgument(QStringLiteral("files"), QStringLiteral("iCalendar (.ics) files to import."), QStringLiteral("[files...]"));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once it has drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as the active one (for grabs)."));
    const QCommandLineOption store(QStringLiteral("store"), QStringLiteral("Keep the lists in this directory, not the usual one."), QStringLiteral("directory"));
    const QCommandLineOption newRem(QStringList{QStringLiteral("n"), QStringLiteral("new")}, QStringLiteral("Create a new reminder immediately."));
    parser.addOptions({appearance, grab, active, store, newRem});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    options.newReminder = parser.isSet(newRem);
    for (const QString &f : parser.positionalArguments()) {
        const QUrl u = QUrl::fromUserInput(f, QDir::currentPath(), QUrl::AssumeLocalFile);
        if (u.isLocalFile())
            options.files.append(QFileInfo(u.toLocalFile()).absoluteFilePath());
    }
    const QString root = parser.isSet(store) ? QDir(parser.value(store)).absolutePath() : QString();

    // One Reminders over the usual lists: a second launch brings the first
    // forward (with its activation token and any .ics files) and leaves. One
    // started on a directory of its own, or for a grab, stands apart.
    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && root.isEmpty();
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.reminders"))) {
        if (options.newReminder) {
            QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.reminders"), QStringLiteral("/org/ambrosia/reminders"),
                                                               QStringLiteral("org.ambrosia.Reminders"), QStringLiteral("OpenNew"));
            call << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        } else if (!options.files.isEmpty()) {
            QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.reminders"), QStringLiteral("/org/ambrosia/reminders"),
                                                               QStringLiteral("org.ambrosia.Reminders"), QStringLiteral("OpenFiles"));
            call << options.files << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        } else {
            QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.reminders"), QStringLiteral("/org/ambrosia/reminders"),
                                                               QStringLiteral("org.ambrosia.Reminders"), QStringLiteral("Show"));
            call << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        }
        return 0;
    }

    App reminders(options);
    Store kept(root);
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/reminders"), &reminders, QDBusConnection::ExportScriptableSlots);
    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Reminders"), QStringLiteral("Main"));
    return app.exec();
}
