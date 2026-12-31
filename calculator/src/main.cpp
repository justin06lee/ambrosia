#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QIcon>
#include <QQmlApplicationEngine>

int main(int argc, char *argv[])
{
    // Inter Variable has a real Bold: never let Qt fake one over it.
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    KitPlacing placing(argc, argv, "org.ambrosia.calculator");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-calculator"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-calculator"));
    QApplication::setApplicationDisplayName(QStringLiteral("Calculator"));
    QApplication::setApplicationVersion(QStringLiteral(CALCULATOR_VERSION));
    // The Wayland app id: the Dock and the menu bar know it by this.
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.calculator"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("accessories-calculator")));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia's Calculator"));
    parser.addHelpOption();
    parser.addVersionOption();
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once it is shown, then quit."), QStringLiteral("file"));
    const QCommandLineOption keys(QStringLiteral("keys"), QStringLiteral("Keys to press as it opens, as on the buttons: 2+3×4="), QStringLiteral("keys"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw the window as the active one (for grabs)."));
    parser.addOptions({grab, keys, active});
    parser.process(app);

    App::Options options;
    options.grab = parser.value(grab);
    options.keys = parser.value(keys);
    options.active = parser.isSet(active);

    // One Calculator, as on a Mac: a second launch raises and activates the
    // existing window (with its activation token) and leaves.
    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && options.keys.isEmpty();
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.calculator"))) {
        QDBusMessage call = QDBusMessage::createMethodCall(
            QStringLiteral("org.ambrosia.calculator"), QStringLiteral("/org/ambrosia/calculator"),
            QStringLiteral("org.ambrosia.Calculator"), QStringLiteral("Show"));
        call << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        bus.call(call);
        return 0;
    }

    App calculator(options);
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/calculator"), &calculator, QDBusConnection::ExportScriptableSlots);
    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Calculator"), QStringLiteral("CalculatorWindow"));
    return app.exec();
}
