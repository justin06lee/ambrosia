#pragma once

#include <QColor>
#include <QObject>
#include <QQuickWindow>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

#include <atomic>
#include <memory>

class QQmlEngine;
class QJSEngine;

// What the window can't do from QML: the system's appearance, the window's
// shadow (KWin draws it), a file shown in Files, and a second launch
// bringing the first forward (with the files it was given, to import).
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Photos")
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
    // Draw windows as the one in front (for grabs, where none is).
    Q_PROPERTY(bool active READ active CONSTANT)
    // Drawn with no screen (a grab on a machine without one): a mask draws
    // nothing there, so windows leave their corner masks off.
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    // The clock has twenty-four hours here, not twice twelve.
    Q_PROPERTY(bool hour24 READ hour24 NOTIFY clockChanged)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        QString view;       // open in this view (for grabs)
        bool active = false;
        QStringList files;  // pictures to import
    };

    explicit App(const Options &options);
    static App *create(QQmlEngine *, QJSEngine *);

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
    Q_INVOKABLE void titleBarDoubleClick(QQuickWindow *window) const;
    Q_INVOKABLE void offerWindowMenu(int localX, int localY) const;
    bool active() const { return m_options.active; }
    bool offscreen() const;
    bool hour24() const;

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // The window is up: with --grab it is saved a little later and the app
    // leaves.
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // The view asked for at launch (none: as last left).
    Q_INVOKABLE QString askedView() const { return m_options.view; }
    // The files given at launch, once.
    Q_INVOKABLE QList<QUrl> takeFiles();
    // Show a file in its folder, or a folder, in Files
    // (org.freedesktop.FileManager1).
    Q_INVOKABLE void reveal(const QString &path);
    Q_INVOKABLE void copyText(const QString &text) const;
    // Set Desktop Picture: updates Ambrosia's live wallpaper in settings.json.
    Q_INVOKABLE bool setDesktopPicture(const QString &path) const;
    // File ▸ Share: Mail, Messages, Notes.
    Q_INVOKABLE void share(const QString &target, const QStringList &paths) const;
    // Image ▸ Copy Subject: lifts subject from background as a transparent PNG to clipboard.
    Q_INVOKABLE bool copySubject(const QString &path) const;
    // Image ▸ Copy Live Text: OCRs text in the photo via local tesseract and copies it to clipboard.
    Q_INVOKABLE QString copyLiveText(const QString &path) const;
    // While a slideshow plays, the screen neither dims nor locks
    // (org.freedesktop.ScreenSaver, as a film's player asks).
    Q_INVOKABLE void stayAwake(bool on);
    // File pickers and async background Music library scanner for Slideshow music & Export Slideshow (.mp4).
    Q_INVOKABLE void chooseMusicFile();
    Q_INVOKABLE void startMusicLibraryScan();
    Q_INVOKABLE void chooseSlideshowTarget(const QString &suggestedName);
    // Authenticate via polkit (Ambrosia Authorization dialog) to unlock the Hidden album.
    Q_INVOKABLE void authenticateHidden();

public Q_SLOTS:
    // A second launch: bring the window forward, and import its files.
    Q_SCRIPTABLE void Show(const QStringList &files, const QString &token);

Q_SIGNALS:
    void clockChanged();
    void appearanceChanged();
    void showRequested();
    void filesGiven(const QList<QUrl> &files);
    void musicChosen(const QString &path);
    void musicLibraryScanned(const QVariantList &tracks, bool truncated, int totalFound);
    void slideshowTargetChosen(const QString &path);
    void hiddenAuthResult(bool ok);

private:
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    bool m_awake = false;
    bool m_authenticating = false;
    // What the screen saver gave to take the asking back by (0: not yet).
    uint m_awakeCookie = 0;
    std::shared_ptr<std::atomic<int>> m_musicScanSeq = std::make_shared<std::atomic<int>>(0);
};
