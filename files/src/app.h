#pragma once

#include <QColor>
#include <QJsonObject>
#include <QObject>
#include <QPointer>
#include <QQuickWindow>
#include <QSize>
#include <QTimer>
#include <QUrl>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

#include <functional>

class QQmlEngine;
class QJSEngine;

// The application: opens Finder windows (from the command line, from a
// second launch over D-Bus, from QML), opens files in their apps, and tells
// QML the appearance. One process serves every window.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Files")
    Q_PROPERTY(bool dark READ dark NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY appearanceChanged)
    Q_PROPERTY(QString highlightColor READ highlightColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool differentiateWithoutColor READ differentiateWithoutColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceMotion READ reduceMotion NOTIFY appearanceChanged)
    Q_PROPERTY(bool increaseContrast READ increaseContrast NOTIFY appearanceChanged)
    Q_PROPERTY(bool showBorders READ showBorders NOTIFY appearanceChanged)
    Q_PROPERTY(bool reduceTransparency READ reduceTransparency NOTIFY appearanceChanged)
    Q_PROPERTY(bool wallpaperTint READ wallpaperTint NOTIFY appearanceChanged)
    Q_PROPERTY(QString wallpaperColor READ wallpaperColor NOTIFY appearanceChanged)
    Q_PROPERTY(bool springLoading READ springLoading NOTIFY appearanceChanged)
    Q_PROPERTY(int springLoadingDelayMs READ springLoadingDelayMs NOTIFY appearanceChanged)
    Q_PROPERTY(bool showWindowTitleIcons READ showWindowTitleIcons NOTIFY appearanceChanged)
    Q_PROPERTY(QString sidebarIconSize READ sidebarIconSize NOTIFY appearanceChanged)
    Q_PROPERTY(QString folderColor READ folderColor NOTIFY appearanceChanged)
    Q_PROPERTY(QString view READ view CONSTANT)
    Q_PROPERTY(QStringList expand READ expand CONSTANT)
    Q_PROPERTY(QString select READ select CONSTANT)
    Q_PROPERTY(bool active READ active CONSTANT)
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    // "flush" (macOS 27.2.1 full-height Liquid Glass panel, default) or "floating" (inset glass panel).
    Q_PROPERTY(QString sidebar READ sidebar CONSTANT)
    // How many Finder windows are open (Window ▸ Merge All Windows).
    Q_PROPERTY(int windowCount READ windowCount NOTIFY windowsChanged)

public:
    struct Options {
        QString appearance; // "light" or "dark" to force one
        QString grab;       // save the first window to this PNG once loaded, then quit
        QString view;       // the first window's view
        QSize size;         // the first window's size
        bool bench = false; // print how long the first folder took, then quit
        QStringList expand; // folders (paths in the first folder) to open in place, for grabs
        QString select;     // the item to select in the first folder, for grabs
        bool active = false; // draw the first window active, for grabs
        QString sidebar;    // which sidebar windows have
        QString panel;      // the first window as an Open or Save panel: open, folder, save
        QString settings;   // open Files Settings on general, tags, sidebar or advanced (for grabs)
        bool archiveSettings = false; // open Archive Utility Settings window
        QString info;       // open Get Info on this path (for grabs)
        bool look = false;  // open Quick Look on the selected item and grab it instead (for grabs)
    };

    App(QQmlEngine *engine, const Options &options);
    static App *create(QQmlEngine *, QJSEngine *);
    static App *instance() { return s_instance; }
    // Tells or asks by an alert of ours (kit/AlertWindow.qml), from
    // anywhere in the app: `what` is { heading, detail, buttons, secret,
    // icon } (Files' own icon unless one is named), `then` hears the
    // button's role and what was typed. With no QML to draw it, Qt's own
    // box says the words and `then` hears "".
    static void tell(QVariantMap what, std::function<void(const QString &role, const QString &typed)> then = {});

    bool dark() const;
    QColor accent() const;
    QString highlightColor() const;
    bool differentiateWithoutColor() const;
    bool reduceMotion() const;
    bool increaseContrast() const;
    bool showBorders() const;
    bool reduceTransparency() const;
    bool wallpaperTint() const;
    QString wallpaperColor() const;
    bool springLoading() const;
    int springLoadingDelayMs() const;
    bool showWindowTitleIcons() const;
    QString sidebarIconSize() const;
    QString folderColor() const;
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    Q_INVOKABLE void offerWindowMenu(int localX, int localY) const;
    QString view() const { return m_options.view; }
    QStringList expand() const { return m_options.expand; }
    QString select() const { return m_options.select; }
    bool active() const { return m_options.active; }
    bool offscreen() const { return !m_options.grab.isEmpty(); }
    QString sidebar() const { return m_options.sidebar; }

    // select: the name of an item to select once the folder is read.
    Q_INVOKABLE void openWindow(const QUrl &url, const QString &select = QString());
    Q_INVOKABLE void openWindowWithTab(const QString &tabJson);
    Q_INVOKABLE void openSettings(const QString &tab);
    Q_INVOKABLE void openArchiveSettings();
    Q_INVOKABLE void openQuickActionsSettings();
    // Edit ▸ Show Clipboard: brings the live Clipboard window forward or opens it.
    Q_INVOKABLE void openClipboard();
    // The windows open, with their tabs, are kept for next time, as
    // Finder's are: whatever changes one calls this, and a moment later
    // they are written to files-windows.json in the state folder. A
    // window the user closes is forgotten; one the session closes on its
    // way out (kit/resume.h's kitLeaving) stays in the file, and is in it
    // still if Files is ended with windows open.
    Q_INVOKABLE void remember();
    int windowCount() const;
    // The other Finder windows, for one that takes their tabs.
    Q_INVOKABLE QVariantList otherWindows(QQuickWindow *window) const;
    // Opens the windows kept, at the start of the process (and from then
    // on they are kept: a run that only grabs or measures never calls
    // this). How many came back.
    int restore();
    // Staggered non-blocking restore used by `ambrosia-files --background` at
    // login so org.freedesktop.impl.portal.desktop.ambrosia answers D-Bus in
    // milliseconds instead of blocking app.exec() while building QML windows.
    void restoreAsync(bool activateLast, std::function<void(int)> done = {});
    // Each item's folder in a window, the item selected (one window a
    // folder): what "Show in Folder" asks through FileManager1 below.
    void showItems(const QStringList &uris);
    Q_INVOKABLE void openFile(const QUrl &url);
    // Whether opening this file expands it: an archive whose app is
    // Archive Utility (ours, org.ambrosia.archive), not one the user gave
    // to another app.
    Q_INVOKABLE bool expands(const QUrl &url) const;
    // The apps that open this kind of thing, the one that does by default
    // first: each a map of name, id (its desktop file's) and icon.
    Q_INVOKABLE QVariantList appsFor(const QUrl &url) const;
    // Opens them in that app; with no id, KDE's window for choosing one.
    Q_INVOKABLE void openWith(const QList<QUrl> &urls, const QString &id);
    // Share: the ways these files can be sent on from here (KDE's Purpose
    // plugins that take them: mail, Bluetooth, a paired phone and the
    // like), each a map of name and id; `share` sends them that way, the
    // plugin asking what it needs to in a window of its own.
    Q_INVOKABLE QVariantList shareWays(const QList<QUrl> &urls);
    Q_INVOKABLE void share(const QString &id);
    // File ▸ Share (Mail, Messages, Notes) directly from the menu bar.
    Q_INVOKABLE void shareUrls(const QString &target, const QList<QUrl> &urls) const;
    // Quick Look's Markup: the picture in Preview with its Markup toolbar.
    Q_INVOKABLE void markup(const QUrl &url);
    // Set Desktop Picture: updates Ambrosia's live wallpaper in settings.json.
    Q_INVOKABLE bool setDesktopPicture(const QUrl &url) const;
    // Pin or unpin a local folder as a live Dock Stack in settings.json (`dockFolders`).
    Q_INVOKABLE bool isInDock(const QUrl &url) const;
    Q_INVOKABLE bool toggleDockFolder(const QUrl &url) const;
    // Services ▸ New Terminal at Folder: opens the system terminal at a local folder.
    Q_INVOKABLE bool openTerminal(const QUrl &url) const;
    // Get Info (⌘I): the item's Info window, brought forward if it's open.
    Q_INVOKABLE void openInfo(const QUrl &url);
    // An Open or Save panel (Portal): a Finder window with `panel` set, not
    // shown yet, so it can be put over the window that asked first.
    QQuickWindow *openPanel(const QUrl &folder, const QVariantMap &panel);
    // Whether a panel's filter takes a file by its name: any of the globs,
    // or a type that is one of the MIME types (image/* for a whole family).
    Q_INVOKABLE bool accepts(const QString &name, const QStringList &globs, const QStringList &mimes) const;
    // Whether a Save would write over something.
    Q_INVOKABLE bool exists(const QUrl &url) const;
    // The room left on the disk a folder is on, as the status bar says it:
    // "31.34 GB". Empty for a place that isn't on a disk.
    Q_INVOKABLE QString roomOn(const QUrl &url) const;
    // The progress window, for the copies and moves in FileOps.jobs: made
    // when one has run for a second; it closes itself after the last.
    void openProgress();
    // The keys held now (Qt.AltModifier ...), for what a drop does.
    Q_INVOKABLE int modifiers() const;
    // Gives a frameless Files window KWin's shadow, for its corner radius.
    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // A window's first folder is on screen: grab or report it if asked to.
    Q_INVOKABLE void shown(QQuickWindow *window, double loadMs, double firstMs);

public Q_SLOTS:
    // org.ambrosia.Files.Open: another launch hands its folders over.
    Q_SCRIPTABLE void Open(const QStringList &urls);
    // Wayland-aware launch handoff carrying XDG_ACTIVATION_TOKEN so KWin raises the window.
    Q_SCRIPTABLE void OpenWithToken(const QStringList &urls, const QString &token);
    // org.ambrosia.Files.Trash: the Dock's Trash hands over what's dropped
    // on it, so Edit > Undo in Files puts it back, as in Finder.
    Q_SCRIPTABLE void Trash(const QStringList &urls);
    // org.ambrosia.Files.Expand: archives opened from anywhere (the
    // Archive Utility desktop entry, `ambrosia-files --unarchive`) are
    // expanded beside themselves, with no window.
    Q_SCRIPTABLE void Expand(const QStringList &urls);
    // org.ambrosia.Files.QuickAction: runs Finder Quick Actions (rotateLeft,
    // createPdf, removeBackground, convertPng, convertJpeg, convertHeic) on
    // behalf of Desktop Icons, Dock Stacks, and Spotlight.
    Q_SCRIPTABLE void QuickAction(const QString &action, const QStringList &urls);
    // org.ambrosia.Files.Find: the shell's Search asks the index for the
    // items whose names have every word of the query, best first, at most
    // limit of them. Two strings for each: its path (a folder's ends in a
    // slash), then the thumbnail the cache already holds of it, or "".
    Q_SCRIPTABLE QStringList Find(const QString &query, int limit);

Q_SIGNALS:
    void appearanceChanged();
    void windowsChanged();

private:
    QQmlEngine *m_engine;
    Options m_options;
    QObject *m_share = nullptr; // Purpose's menu, made at the first Share
    QList<QUrl> m_shareUrls;
    bool m_first = true;
    QQuickWindow *makeWindow(const QUrl &url, const QString &select, const QVariantMap &more, bool activate = true);
    void refreshAppearance(bool notify = true);
    QJsonObject keptOf(QQuickWindow *window) const;
    void left(QQuickWindow *window);
    void keep();
    bool m_keeping = false;
    QString m_highlightColor = QStringLiteral("auto");
    bool m_differentiateWithoutColor = false;
    bool m_reduceMotion = false;
    bool m_increaseContrast = false;
    bool m_showBorders = false;
    bool m_reduceTransparency = false;
    bool m_wallpaperTint = true;
    QString m_wallpaperColor;
    bool m_springLoading = true;
    int m_springLoadingDelayMs = 750;
    QString m_sidebarIconSize = QStringLiteral("medium");
    QString m_folderColor = QStringLiteral("auto");
    bool m_showWindowTitleIcons = false;
    QColor m_accent;
    QList<QPointer<QQuickWindow>> m_windows;
    QList<QJsonObject> m_leaving; // closed by the session, not the user
    QTimer m_keep;
    QTimer m_forget;
    QList<QPointer<QQuickWindow>> m_infos;
    QPointer<QQuickWindow> m_progress;
    QPointer<QQuickWindow> m_clipboard;
    static App *s_instance;
};

// org.freedesktop.FileManager1, which apps call for "Show in Folder" (a
// browser's downloads, the shell's Search): Files answers it while it runs,
// which is from login, so they show the item here and not in Dolphin.
class FileManager1 : public QObject
{
    Q_OBJECT
    Q_CLASSINFO("D-Bus Interface", "org.freedesktop.FileManager1")

public:
    explicit FileManager1(App *app);

public Q_SLOTS:
    Q_SCRIPTABLE void ShowFolders(const QStringList &uris, const QString &startupId);
    Q_SCRIPTABLE void ShowItems(const QStringList &uris, const QString &startupId);
    Q_SCRIPTABLE void ShowItemProperties(const QStringList &uris, const QString &startupId);

private:
    App *m_app;
};
