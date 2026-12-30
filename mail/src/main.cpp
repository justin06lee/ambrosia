#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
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
#include <QStandardPaths>
#include <QUrl>

int main(int argc, char *argv[])
{
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    KitPlacing placing(argc, argv, "org.ambrosia.mail");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-mail"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-mail"));
    QApplication::setApplicationDisplayName(QStringLiteral("Mail"));
    QApplication::setApplicationVersion(QStringLiteral(MAIL_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.mail"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.mail")));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia Mail: read, organize, and send email"));
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addPositionalArgument(QStringLiteral("mailto"), QStringLiteral("Optional mailto: URI to compose."), QStringLiteral("[mailto]"));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as active (for grabs)."));
    const QCommandLineOption storeOpt(QStringLiteral("store"), QStringLiteral("Mail store directory."), QStringLiteral("directory"));
    const QCommandLineOption attachOpt(QStringLiteral("attach"), QStringLiteral("Attach a local file to a new message."), QStringLiteral("file"));
    parser.addOptions({appearance, grab, active, storeOpt, attachOpt});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    if (!parser.positionalArguments().isEmpty())
        options.mailto = parser.positionalArguments().first();
    for (const QString &raw : parser.values(attachOpt)) {
        const QUrl u(raw);
        const QString local = u.isLocalFile() ? u.toLocalFile() : (u.scheme().isEmpty() ? raw.trimmed() : QString());
        if (!local.isEmpty() && QFileInfo(local).isFile())
            options.attachments.append(QFileInfo(local).absoluteFilePath());
    }

    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && !parser.isSet(storeOpt);
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.mail"))) {
        if (!options.attachments.isEmpty()) {
            QDBusMessage call = QDBusMessage::createMethodCall(
                QStringLiteral("org.ambrosia.mail"), QStringLiteral("/org/ambrosia/mail"),
                QStringLiteral("org.ambrosia.Mail"), QStringLiteral("ShowWithAttachments"));
            call << options.mailto << options.attachments << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        } else {
            QDBusMessage call = QDBusMessage::createMethodCall(
                QStringLiteral("org.ambrosia.mail"), QStringLiteral("/org/ambrosia/mail"),
                QStringLiteral("org.ambrosia.Mail"), QStringLiteral("Show"));
            call << options.mailto << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
            bus.call(call);
        }
        return 0;
    }

    QString dir = parser.value(storeOpt);
    if (dir.isEmpty())
        dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dir.isEmpty())
        dir = QDir::homePath() + QStringLiteral("/.local/share/ambrosia-mail");
    QDir().mkpath(dir);

    App mailApp(options);
    MailStore store(dir);
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/mail"), &mailApp, QDBusConnection::ExportScriptableSlots);

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Mail"), QStringLiteral("Main"));
    return app.exec();
}
