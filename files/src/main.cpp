#include "../../kit/firstshortcut.h"
#include "../../kit/i18n.h"
#include "../../kit/menubar.h"
#include "../../kit/placing.h"
#include "../../kit/scrolling.h"
#include "app.h"
#include "flow.h"
#include "index.h"
#include "portal.h"
#include "thumbnailer.h"

#include <QApplication>
#include <QCommandLineParser>
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusMessage>
#include <QDir>
#include <QFile>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QPainter>
#include <QQuickImageProvider>
#include <QRegularExpression>
#include <QSvgRenderer>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>

#include <malloc.h>

int benchSearch(const QStringList &queries); // searchbench.cpp
int benchThumbs(const QString &dir);          // thumbbench.cpp

// Theme icons for QML, as image://icon/NAME (the app that opens a file, an
// application in Applications). One the theme doesn't have is a plain
// application's; failing that, a 1×1 nothing, which FileIcon reads as none.
class IconProvider : public QQuickImageProvider
{
public:
    IconProvider()
        : QQuickImageProvider(QQuickImageProvider::Pixmap)
    {
    }
    QPixmap requestPixmap(const QString &id, QSize *size, const QSize &requested) override
    {
        const QIcon icon = id.startsWith(QLatin1Char('/')) ? QIcon(id) : QIcon::fromTheme(id);
        const QSize wanted = requested.isValid() && !requested.isEmpty()
            ? QSize(std::clamp(requested.width(), 1, 1024), std::clamp(requested.height(), 1, 1024))
            : QSize(32, 32);
        QPixmap pixmap = icon.pixmap(wanted);
        if (pixmap.isNull())
            pixmap = QIcon::fromTheme(QStringLiteral("application-x-executable")).pixmap(wanted);
        if (pixmap.isNull()) {
            pixmap = QPixmap(1, 1);
            pixmap.fill(Qt::transparent);
        }
        if (size)
            *size = pixmap.size();
        return pixmap;
    }
};

// A tagged folder in its tag's color, as macOS 26 draws it
// (image://folder/COLOR): the art's blues move to the tag's hue, its middle
// blue becoming the tag's color and the rest keeping their steps of light
// around it; the paper stays white.
class FolderProvider : public QQuickImageProvider
{
public:
    FolderProvider()
        : QQuickImageProvider(QQuickImageProvider::Image)
    {
    }
    QImage requestImage(const QString &id, QSize *size, const QSize &requested) override
    {
        static const QHash<QString, QColor> tags = {
            {QStringLiteral("red"), QColor(0xef5651)},      {QStringLiteral("orange"), QColor(0xf39e41)},
            {QStringLiteral("yellow"), QColor(0xf5ca1b)},   {QStringLiteral("honey"), QColor(0xf5ca1b)},
            {QStringLiteral("green"), QColor(0x68d166)},    {QStringLiteral("blue"), QColor(0x3a94fa)},
            {QStringLiteral("purple"), QColor(0xcb45e7)},   {QStringLiteral("pink"), QColor(0xf74f9e)},
            {QStringLiteral("gray"), QColor(0xa2a2a7)},     {QStringLiteral("graphite"), QColor(0xa2a2a7)},
        };
        const bool empty = id.endsWith(QLatin1String("/empty"));
        const QString colorId = empty ? id.chopped(6) : id;
        QFile file(empty ? QStringLiteral(":/qt/qml/Files/art/folder-empty.svg") : QStringLiteral(":/qt/qml/Files/art/folder.svg"));
        if (!file.open(QIODevice::ReadOnly))
            return {};
        QString svg = QString::fromUtf8(file.read(2 << 20));
        if (const QColor tag = tags.value(colorId); tag.isValid()) {
            const QColor middle(0x63c4f0); // the front's middle blue
            static const QRegularExpression hex(QStringLiteral("#[0-9a-fA-F]{6}"));
            QString out;
            qsizetype last = 0;
            for (auto it = hex.globalMatch(svg); it.hasNext();) {
                const auto m = it.next();
                QColor c(m.captured());
                if (c.hslSaturationF() > 0.3) { // a blue, not the paper
                    const float light = std::clamp(tag.lightnessF() + 0.8f * (c.lightnessF() - middle.lightnessF()), 0.0f, 1.0f);
                    const float saturation = std::clamp(tag.hslSaturationF() * c.hslSaturationF() / middle.hslSaturationF(), 0.0f, 1.0f);
                    c = QColor::fromHslF(std::max(0.0f, tag.hslHueF()), saturation, light);
                }
                out += svg.mid(last, m.capturedStart() - last) + c.name();
                last = m.capturedEnd();
            }
            svg = out + svg.mid(last);
        }
        QSvgRenderer renderer(svg.toUtf8());
        const QSize outSize = requested.isValid() && !requested.isEmpty()
            ? QSize(std::clamp(requested.width(), 1, 1024), std::clamp(requested.height(), 1, 1024))
            : QSize(64, 64);
        QImage image(outSize, QImage::Format_ARGB32_Premultiplied);
        image.fill(Qt::transparent);
        QPainter painter(&image);
        renderer.render(&painter);
        painter.end();
        if (size)
            *size = image.size();
        return image;
    }
};

int main(int argc, char *argv[])
{
    // Two malloc arenas, not one per busy thread (listing, index, thumbnail
    // and render threads): fewer half-empty heaps held for the session.
    mallopt(M_ARENA_MAX, 2);
    KitPlacing placing(argc, argv, "org.ambrosia.files");
    QApplication app(argc, argv);
    kitInstallTranslator(&app, QStringLiteral("ambrosia-files"));
    takeFirstShortcutId(&app);
    kitScrolling(&app);
    kitPlacing(&app);
    kitAwaitMenuBar();
    QApplication::setApplicationName(QStringLiteral("ambrosia-files"));
    QApplication::setApplicationDisplayName(QStringLiteral("Files"));
    QApplication::setApplicationVersion(QStringLiteral(FILES_VERSION));
    // The Wayland app id: the Dock and the menu bar know Files by it.
    QApplication::setDesktopFileName(QStringLiteral("org.ambrosia.files"));
    QApplication::setWindowIcon(QIcon::fromTheme(QStringLiteral("org.ambrosia.files")));

    QCommandLineParser parser;
    parser.setApplicationDescription(QStringLiteral("Ambrosia's Files"));
    parser.addHelpOption();
    parser.addVersionOption();
    const QCommandLineOption newWindow(QStringLiteral("new-window"), QStringLiteral("Open a new window on the home folder."));
    const QCommandLineOption background(QStringLiteral("background"), QStringLiteral("Start with no window, as at login, and keep running."));
    const QCommandLineOption appearance(QStringLiteral("appearance"), QStringLiteral("Force light or dark."), QStringLiteral("mode"));
    const QCommandLineOption view(QStringLiteral("view"), QStringLiteral("The first window's view: icon, list, column, gallery."), QStringLiteral("view"));
    const QCommandLineOption size(QStringLiteral("size"), QStringLiteral("The first window's size, WxH in points."), QStringLiteral("size"));
    const QCommandLineOption grab(QStringLiteral("grab"), QStringLiteral("Save the first window to a PNG once its folder is shown, then quit."), QStringLiteral("file"));
    const QCommandLineOption bench(QStringLiteral("bench"), QStringLiteral("Print how long the first folder took to load, then quit."));
    const QCommandLineOption expand(QStringLiteral("expand"), QStringLiteral("Folders in the first one to open in place, comma-separated paths (for grabs)."), QStringLiteral("paths"));
    const QCommandLineOption select(QStringLiteral("select"), QStringLiteral("The item to select in the first folder (for grabs)."), QStringLiteral("name"));
    const QCommandLineOption active(QStringLiteral("active"), QStringLiteral("Draw the first window as the active one (for grabs, where no window has the keyboard)."));
    const QCommandLineOption sidebar(QStringLiteral("sidebar"), QStringLiteral("The sidebar: flush (the default) or floating."), QStringLiteral("style"));
    const QCommandLineOption unarchive(QStringLiteral("unarchive"),
                                       QStringLiteral("Expand the archives named beside themselves, with no window (Archive Utility)."));
    const QCommandLineOption panel(QStringLiteral("panel"), QStringLiteral("The first window as another app's panel: open, folder or save (to look it over)."), QStringLiteral("kind"));
    const QCommandLineOption settingsOpt(QStringLiteral("settings"), QStringLiteral("Open Files Settings on general, tags, sidebar or advanced (for grabs)."), QStringLiteral("tab"));
    const QCommandLineOption archiveSettingsOpt(QStringLiteral("archive-settings"), QStringLiteral("Open Archive Utility Settings."));
    const QCommandLineOption benchSearchOption(QStringLiteral("bench-search"),
                                               QStringLiteral("Time the index and these searches (comma-separated), with no window, then quit."),
                                               QStringLiteral("queries"));
    const QCommandLineOption benchThumbsOption(QStringLiteral("bench-thumbs"),
                                               QStringLiteral("Time thumbnails on thumbfix.sh's fixtures in this folder, with no window, then quit."),
                                               QStringLiteral("folder"));
    const QCommandLineOption lookOpt(QStringLiteral("look"), QStringLiteral("Open Quick Look on the selected item; --grab then saves it (for grabs)."));
    const QCommandLineOption infoOpt(QStringLiteral("info"), QStringLiteral("Open Get Info on this path; --grab then saves it (for grabs)."), QStringLiteral("path"));
    parser.addOptions({newWindow, background, appearance, view, size, grab, bench, expand, select, active, sidebar, panel, settingsOpt, archiveSettingsOpt, unarchive, benchSearchOption, benchThumbsOption, lookOpt, infoOpt});
    parser.addPositionalArgument(QStringLiteral("urls"), QStringLiteral("Folders to open."), QStringLiteral("[urls...]"));
    parser.process(app);

    if (parser.isSet(benchSearchOption))
        return benchSearch(parser.value(benchSearchOption).split(QLatin1Char(','), Qt::SkipEmptyParts));
    if (parser.isSet(benchThumbsOption))
        return benchThumbs(parser.value(benchThumbsOption));
    QStringList urls;
    for (const QString &arg : parser.positionalArguments())
        urls << QUrl::fromUserInput(arg, QDir::currentPath(), QUrl::AssumeLocalFile).toString();

    App::Options options;
    options.appearance = parser.value(appearance);
    options.view = parser.value(view);
    options.grab = parser.value(grab);
    options.bench = parser.isSet(bench);
    options.expand = parser.value(expand).split(QLatin1Char(','), Qt::SkipEmptyParts);
    options.select = parser.value(select);
    if (urls.isEmpty() && !options.select.isEmpty() && options.select.contains(QLatin1Char('/'))) {
        const QFileInfo sfi(options.select);
        if (sfi.exists()) {
            urls << QUrl::fromLocalFile(sfi.absolutePath()).toString();
            options.select = sfi.fileName();
        }
    }
    options.active = parser.isSet(active);
    options.panel = parser.value(panel);
    options.settings = parser.value(settingsOpt);
    options.archiveSettings = parser.isSet(archiveSettingsOpt);
    options.info = parser.value(infoOpt);
    options.look = parser.isSet(lookOpt);
    // The sidebar, from the command line or ~/.config/ambrosia/files.conf.
    QString cfgDir = QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation);
    if (cfgDir.isEmpty())
        cfgDir = QDir::homePath() + QStringLiteral("/.config");
    const QSettings settings(cfgDir + QStringLiteral("/ambrosia/files.conf"),
                             QSettings::IniFormat);
    options.sidebar = parser.isSet(sidebar) ? parser.value(sidebar) : settings.value(QStringLiteral("sidebar"), QStringLiteral("flush")).toString();
    if (const QStringList wh = parser.value(size).split(QLatin1Char('x')); wh.size() == 2) {
        const int w = wh[0].toInt(), h = wh[1].toInt();
        if (w > 0 && h > 0)
            options.size = QSize(w, h);
    }
    const bool oneShot = options.bench || !options.grab.isEmpty() || !options.panel.isEmpty() || !options.settings.isEmpty() || options.archiveSettings || !options.info.isEmpty();
    const bool expanding = parser.isSet(unarchive);
    const bool quiet = expanding || (parser.isSet(background) && urls.isEmpty());

    // One process serves every window: a second launch hands its folders to
    // the first and leaves.
    QDBusConnection bus = QDBusConnection::sessionBus();
    if (!oneShot && bus.isConnected() && !bus.registerService(QStringLiteral("org.ambrosia.files"))) {
        if (quiet && !expanding)
            return 0; // already running
        const QString token = qEnvironmentVariable("XDG_ACTIVATION_TOKEN");
        if (!expanding && !options.select.isEmpty() && !urls.isEmpty()) {
            const QUrl dirUrl(urls.first());
            const QString dirPath = dirUrl.isLocalFile() ? dirUrl.toLocalFile() : QString();
            if (!dirPath.isEmpty()) {
                const QString itemPath = QDir(dirPath).filePath(options.select);
                QDBusMessage show = QDBusMessage::createMethodCall(
                    QStringLiteral("org.ambrosia.files"),
                    QStringLiteral("/org/freedesktop/FileManager1"),
                    QStringLiteral("org.freedesktop.FileManager1"),
                    QStringLiteral("ShowItems"));
                show << QStringList{QUrl::fromLocalFile(itemPath).toString()} << token;
                bus.call(show);
                return 0;
            }
        }
        if (expanding) {
            QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.files"), QStringLiteral("/org/ambrosia/files"),
                                                               QStringLiteral("org.ambrosia.Files"), QStringLiteral("Expand"));
            call << urls;
            bus.call(call);
            return 0;
        }
        QStringList sendUrls = urls;
        if (sendUrls.isEmpty() && parser.isSet(newWindow))
            sendUrls << QStringLiteral("ambrosia:new-window");
        QDBusMessage call = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.files"), QStringLiteral("/org/ambrosia/files"),
                                                           QStringLiteral("org.ambrosia.Files"), QStringLiteral("OpenWithToken"));
        call << sendUrls << token;
        if (bus.call(call).type() == QDBusMessage::ErrorMessage) {
            QDBusMessage fallback = QDBusMessage::createMethodCall(QStringLiteral("org.ambrosia.files"), QStringLiteral("/org/ambrosia/files"),
                                                                   QStringLiteral("org.ambrosia.Files"), QStringLiteral("Open"));
            fallback << sendUrls;
            bus.call(fallback);
        }
        return 0;
    }

    // Files keeps running with no window open, as Finder does: started at
    // login (ambrosia-files.service), it is there for the Dock's Trash,
    // whose drops it trashes undoably, and for the next window.
    // Nor does it leave when a job ends with no window open (KDE's jobs
    // each hold the app open, and Qt quits it when the last one lets go):
    // the Trash drop or the archive that brought the job would take Files,
    // and its Undo, with it.
    if (!oneShot) {
        app.setQuitOnLastWindowClosed(false);
        QCoreApplication::setQuitLockEnabled(false);
    }

    QQmlApplicationEngine engine;
    engine.addImageProvider(QStringLiteral("icon"), new IconProvider);
    engine.addImageProvider(QStringLiteral("folder"), new FolderProvider);
    engine.addImageProvider(QStringLiteral("thumb"), new Thumbnailer);
    engine.addImageProvider(QStringLiteral("flow"), new FlowStrips);
    App files(&engine, options);
    if (!oneShot) {
        bus.registerObject(QStringLiteral("/org/ambrosia/files"), &files, QDBusConnection::ExportScriptableSlots);
        // "Show in Folder" from other apps comes here. If another file
        // manager holds the name (a Dolphin started for it earlier), Files
        // waits in line and has it once that one quits.
        bus.registerObject(QStringLiteral("/org/freedesktop/FileManager1"), new FileManager1(&files), QDBusConnection::ExportScriptableSlots);
        if (bus.isConnected() && bus.interface()) {
            bus.interface()->registerService(QStringLiteral("org.freedesktop.FileManager1"), QDBusConnectionInterface::QueueService,
                                             QDBusConnectionInterface::DontAllowReplacement);
        }
        // Every app's Open and Save come here too (portal.h): Files is the
        // session's file chooser for the desktop portal.
        bus.registerObject(QStringLiteral("/org/freedesktop/portal/desktop"), new Portal(&files), QDBusConnection::ExportScriptableSlots);
        bus.registerService(QStringLiteral("org.freedesktop.impl.portal.desktop.ambrosia"));
    }
    // The windows open when Files last ended come back, with their tabs
    // (at login, as Finder's do). When started via `ambrosia-files --background`
    // at login, defer and stagger window restore onto the event loop so the
    // registered org.freedesktop.impl.portal.desktop.ambrosia service answers
    // xdg-desktop-portal immediately instead of stalling login for 25 seconds,
    // and never steal focus from an app the user opened during login.
    const bool deferredBackground = !oneShot && quiet && options.settings.isEmpty()
        && !options.archiveSettings && options.info.isEmpty() && !expanding
        && urls.isEmpty() && !parser.isSet(newWindow);
    if (deferredBackground) {
        files.restoreAsync(false, [&files](int) {
            QTimer::singleShot(500, &files, [] { Index::instance()->start(); });
        });
    } else {
        const int came = oneShot ? 0 : files.restore();
        if (!options.settings.isEmpty())
            files.openSettings(options.settings);
        else if (options.archiveSettings)
            files.openArchiveSettings();
        else if (!options.info.isEmpty())
            files.openInfo(QUrl::fromUserInput(options.info, QDir::currentPath(), QUrl::AssumeLocalFile));
        else if (expanding)
            files.Expand(urls);
        else if (!quiet && (came == 0 || !urls.isEmpty() || parser.isSet(newWindow)))
            files.Open(urls);
        // The index behind search, warm from the start (a one-shot run starts
        // it only if it searches).
        if (!oneShot)
            Index::instance()->start();
    }
    return app.exec();
}
