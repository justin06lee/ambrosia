#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "library.h"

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
#ifdef AMBROSIA_HAS_WEBENGINE
#include <QtWebEngineQuick/qtwebenginequickglobal.h>
#endif

int main(int argc, char *argv[])
{
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
#ifdef AMBROSIA_HAS_WEBENGINE
    bool isGrab = false;
    for (int i = 1; i < argc; ++i) {
        if (QString::fromLocal8Bit(argv[i]) == QLatin1String("--grab"))
            isGrab = true;
    }
    if (!isGrab)
        QtWebEngineQuick::initialize();
#endif
    KitPlacing placing(argc, argv, "org.ambrosia.music");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-music"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-music"));
    QApplication::setApplicationDisplayName(QStringLiteral("Music"));
    QApplication::setApplicationVersion(QStringLiteral(MUSIC_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.music"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.music")));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia Music: play and organize your music library"));
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addPositionalArgument(QStringLiteral("files"), QStringLiteral("Audio files to import and play."), QStringLiteral("[files...]"));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as active (for grabs)."));
    const QCommandLineOption libraryOpt(QStringLiteral("library"), QStringLiteral("Music folder to scan."), QStringLiteral("directory"));
    parser.addOptions({appearance, grab, active, libraryOpt});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    for (const QString &f : parser.positionalArguments()) {
        const QUrl u = QUrl::fromUserInput(f, QDir::currentPath(), QUrl::AssumeLocalFile);
        if (u.isLocalFile())
            options.files.append(QFileInfo(u.toLocalFile()).absoluteFilePath());
    }

    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && !parser.isSet(libraryOpt);
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.music"))) {
        QDBusMessage call = QDBusMessage::createMethodCall(
            QStringLiteral("org.ambrosia.music"), QStringLiteral("/org/ambrosia/music"),
            QStringLiteral("org.ambrosia.Music"), QStringLiteral("Show"));
        call << options.files << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        bus.call(call);
        return 0;
    }

    QString root = parser.value(libraryOpt);
    if (root.isEmpty())
        root = QStandardPaths::writableLocation(QStandardPaths::MusicLocation);
    if (root.isEmpty())
        root = QDir::homePath() + QStringLiteral("/Music");
    QDir().mkpath(root);

    App musicApp(options);
    Library library(root);
    QObject::connect(&musicApp, &App::filesChosen, &library, &Library::importFiles);
    if (!options.files.isEmpty())
        library.importFiles(options.files);

    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/music"), &musicApp, QDBusConnection::ExportScriptableSlots);

    QQmlApplicationEngine engine;
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Music"), QStringLiteral("Main"));
    return app.exec();
}
