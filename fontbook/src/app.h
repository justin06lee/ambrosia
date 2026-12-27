#pragma once

#include <QColor>
#include <QObject>
#include <QQuickWindow>
#include <QSizeF>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// What the windows can't do from QML: the system's appearance, each
// window's shadow (KWin draws it), showing a file in Files, and a second
// launch handing over the font files it was asked to open.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.FontBook")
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
    // The font files it was started with.
    Q_PROPERTY(QList<QUrl> files READ files CONSTANT)
    // For grabs: the view to open on ("" leaves it be), a typeface whose
    // page to open, and whether the info pane shows.
    Q_PROPERTY(QString view READ view CONSTANT)
    Q_PROPERTY(QString family READ family CONSTANT)
    Q_PROPERTY(bool info READ info CONSTANT)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        QString view;
        QString family;
        QList<QUrl> files;
        bool info = false;
        bool active = false;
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
    QList<QUrl> files() const { return m_options.files; }
    QString view() const { return m_options.view; }
    QString family() const { return m_options.family; }
    bool info() const { return m_options.info; }

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // A window is up: with --grab, the one to photograph (a font file's
    // preview when one was asked for) is saved a little later and the app
    // leaves.
    Q_INVOKABLE void shown(QQuickWindow *window, bool preview);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // Show a file in its folder, in Files (org.freedesktop.FileManager1).
    Q_INVOKABLE void reveal(const QString &path);
    Q_INVOKABLE void copyText(const QString &text) const;
    // The Open panel, for font files to add: addRequested with those
    // chosen.
    Q_INVOKABLE void chooseFonts();
    // File ▸ Export Fonts…: choose a folder and copy every unique font file into <dir>/<name>/.
    Q_INVOKABLE void exportFonts(QQuickWindow *window, const QString &name, const QStringList &files);
    Q_INVOKABLE int copyFontsTo(const QString &destDir, const QStringList &files) const;
    // File ▸ Print…: render a single-typeface Waterfall+Alphabet specimen or
    // multi-family Catalog PDF at 72pt 1:1 for kit/Printing.qml & CUPS.
    Q_INVOKABLE bool makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const;
    // Back up one corrupt key's raw value beside Font Book's settings file
    // before resetting only that key; returns the backup file path, or "" on failure.
    Q_INVOKABLE QString backupCorruptKey(const QString &keyName, const QString &rawValue) const;

public Q_SLOTS:
    // A second launch: open these font files (none: bring the window
    // forward).
    Q_SCRIPTABLE void Open(const QStringList &files, const QString &token);

Q_SIGNALS:
    void appearanceChanged();
    void openRequested(const QList<QUrl> &files);
    void addRequested(const QList<QUrl> &files);
    void exportFinished(int copied, const QString &folder);

private:
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    bool m_choosing = false;
};
