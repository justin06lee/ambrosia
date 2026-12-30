#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "client.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QIcon>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    KitPlacing placing(argc, argv, "org.ambrosia.messages");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-messages"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-messages"));
    QApplication::setApplicationDisplayName(QStringLiteral("Messages"));
    QApplication::setApplicationVersion(QStringLiteral(MESSAGES_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.messages"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.messages")));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia Messages: iMessage & SMS via BlueBubbles"));
    parser.addHelpOption();
    parser.addVersionOption();
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as active (for grabs)."));
    const QCommandLineOption newMsg(QStringList{QStringLiteral("n"), QStringLiteral("new")}, QStringLiteral("Start composing a new message."));
    parser.addOptions({appearance, grab, active, newMsg});
    parser.addPositionalArgument(QStringLiteral("url"), QStringLiteral("Optional sms: or imessage: URL to compose."), QStringLiteral("[url]"));
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    options.newMessage = parser.isSet(newMsg);
    const QStringList positional = parser.positionalArguments();
    if (!positional.isEmpty())
        options.initialUrl = positional.first();

    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty();
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.messages"))) {
        if (!options.initialUrl.isEmpty()) {
            QDBusMessage call = QDBusMessage::createMethodCall(
                QStringLiteral("org.ambrosia.messages"), QStringLiteral("/org/ambrosia/messages"),
                QStringLiteral("org.ambrosia.Messages"), QStringLiteral("OpenUrl"));
            call << options.initialUrl << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        } else {
            QDBusMessage call = QDBusMessage::createMethodCall(
                QStringLiteral("org.ambrosia.messages"), QStringLiteral("/org/ambrosia/messages"),
                QStringLiteral("org.ambrosia.Messages"), options.newMessage ? QStringLiteral("OpenNew") : QStringLiteral("Show"));
            call << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        }
        return 0;
    }

    App msgApp(options);
    MessagesClient client;
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/messages"), &msgApp, QDBusConnection::ExportScriptableSlots);

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Messages"), QStringLiteral("Main"));
    return app.exec();
}
