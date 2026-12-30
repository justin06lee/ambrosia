#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "library.h"
#include "thumbs.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDBusConnection>
#include <QDBusMessage>
#include <QDir>
#include <QFileInfo>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>

int main(int argc, char *argv[])
{
    // Inter Variable has a real Bold: never let Qt fake one over it.
    qputenv("QT_NO_SYNTHESIZED_BOLD", "1");
    // A QApplication: the pop-up menus are the platform's.
    KitPlacing placing(argc, argv, "org.ambrosia.photos");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-photos"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-photos"));
    QApplication::setApplicationDisplayName(QStringLiteral("Photos"));
    QApplication::setApplicationVersion(QStringLiteral(PHOTOS_VERSION));
    QApplication::setOrganizationName(QStringLiteral("ambrosia"));
    // The Wayland app id: the Dock and the menu bar know it by this.
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.photos"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.photos")));
    // The Settings and Info windows may outlive the main one for a moment:
    // Main.qml ends the app when the main window goes.
    QApplication::setQuitOnLastWindowClosed(false);

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia's Photos: the pictures in your Pictures folder by year, month and day, with favorites and albums"));
    parser.addHelpOption();
    parser.addVersionOption();
    parser.addPositionalArgument(QStringLiteral("files"), QStringLiteral("Pictures and folders to import."), QStringLiteral("[files...]"));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the window to a PNG once it has drawn, then quit."), QStringLiteral("file"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw windows as the active one (for grabs)."));
    const QCommandLineOption library(QStringLiteral("library"), QStringLiteral("Show this folder's pictures, and keep what is said of them inside it."), QStringLiteral("directory"));
    const QCommandLineOption view(QStringLiteral("view"), QStringLiteral("Open by years, months or all."), QStringLiteral("view"));
    parser.addOptions({appearance, grab, active, library, view});
    parser.process(app);

    App::Options options;
    options.appearance = parser.value(appearance);
    options.grab = parser.value(grab);
    options.active = parser.isSet(active);
    options.view = parser.value(view);
    for (const QString &file : parser.positionalArguments()) {
        const QUrl u = QUrl::fromUserInput(file, QDir::currentPath(), QUrl::AssumeLocalFile);
        if (u.isLocalFile())
            options.files.append(QFileInfo(u.toLocalFile()).absoluteFilePath());
    }

    // One Photos over the usual library: a second launch brings the first
    // forward (with its activation token and its files) and leaves. One
    // started on a folder of its own, or for a grab, stands apart.
    QDBusConnection bus = QDBusConnection::sessionBus();
    const bool usual = options.grab.isEmpty() && !parser.isSet(library);
    if (usual && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.photos"))) {
        QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.photos"), QStringLiteral("/org/ambrosia/photos"),
                                                           QStringLiteral("org.ambrosia.Photos"), QStringLiteral("Show"));
        call << options.files << qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        bus.call(call);
        return 0;
    }

    // The pictures folder: the one Settings names (qml/Prefs.qml keeps it),
    // else this user's Pictures.
    QString root = parser.value(library);
    if (root.isEmpty()) {
        QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
        if (cfgDir.isEmpty())
            cfgDir = QDir::homePath() + QStringLiteral("/.config");
        const QSettings kept(cfgDir + QStringLiteral("/ambrosia/photos.conf"),
                             QSettings::IniFormat);
        root = kept.value(QStringLiteral("photos/library")).toString();
        if (root.isEmpty() || !QFileInfo(root).isDir()) {
            root = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
            if (root.isEmpty())
                root = QDir::homePath() + QStringLiteral("/Pictures");
        }
    }
    QDir().mkpath(root);

    App photos(options);
    Library kept(root, parser.isSet(library));
    if (usual)
        bus.registerObject(QStringLiteral("/org/ambrosia/photos"), &photos, QDBusConnection::ExportScriptableSlots);
    QQmlApplicationEngine engine;
    // (The engine owns the provider.)
    engine.addImageProvider(QStringLiteral("photo"), new Thumbs(kept.cache()));
    QObject::connect(&engine, &QQmlApplicationEngine::objectCreationFailed, &app, [] { QCoreApplication::exit(1); }, Qt::QueuedConnection);
    engine.loadFromModule(QStringLiteral("Photos"), QStringLiteral("Main"));
    return app.exec();
}
