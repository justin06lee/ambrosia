#pragma once

#include "../../kit/speech.h"

#include <QColor>
#include <QObject>
#include <QQuickWindow>
#include <QStringList>
#include <QUrl>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;
class QProcess;

// What the window can't do from QML: the system's appearance, the window's
// shadow (KWin draws it), the Save panel for a PDF, and a second launch
// bringing the first forward.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Notes")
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
    // For grabs: what to show over the window (format: the Format menu).
    Q_PROPERTY(QString show READ show CONSTANT)
    // The clock has twenty-four hours here, not twice twelve.
    Q_PROPERTY(bool hour24 READ hour24 NOTIFY clockChanged)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        QString show;
        bool active = false;
        bool newNote = false;
        bool quickNote = false;
        QStringList files;
    };

    explicit App(const Options &options);
    ~App() override;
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
    QString show() const { return m_options.show; }
    bool hour24() const;
    bool speaking() const { return m_speech.speaking(); }

    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }
    // File ▸ Share: Mail, Messages.
    Q_INVOKABLE void shareText(const QString &target, const QString &title, const QString &body) const;

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // The window is up: with --grab it is saved a little later and the app
    // leaves.
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // Edit ▸ Attach File…: the Open panel for pictures; `picturesChosen`
    // says which, and which window asked.
    Q_INVOKABLE void choosePictures(QQuickWindow *asker);
    // File ▸ Import to Notes…: open dialog for .md, .txt, and .html files.
    Q_INVOKABLE void chooseImportFiles();
    // A file opened in the program that is its kind's (a picture's:
    // Preview). Not by Qt's own way, which asks the desktop's portal,
    // which asks which program each time.
    Q_INVOKABLE void openFile(const QString &path);

    // A note's own window opens where the last of its name was left
    // (../../kit/placing.h): the name for a note's key.
    Q_INVOKABLE QString frameFor(const QString &key) const;
    // The windows notes had of their own when the session ended are
    // open again at the next start (../../kit/resume.h): whether a
    // window closing now is one to keep, one more kept, and those kept
    // (taken: they are forgotten).
    Q_INVOKABLE bool leaving() const;
    Q_INVOKABLE void keep(const QString &key) const;
    Q_INVOKABLE QStringList takeKept() const;
    Q_INVOKABLE bool takeNewNote();
    Q_INVOKABLE bool takeQuickNote();
    Q_INVOKABLE QStringList takeFiles();

public Q_SLOTS:
    // A second launch: bring the window forward.
    Q_SCRIPTABLE void Show(const QString &token);
    Q_SCRIPTABLE void OpenRequest(bool newNote, const QStringList &files, const QString &token);
    Q_SCRIPTABLE void QuickNote(const QString &token);

Q_SIGNALS:
    void clockChanged();
    void appearanceChanged();
    void speakingChanged();
    void showRequested();
    void newNoteRequested();
    void quickNoteRequested();
    void picturesChosen(const QStringList &files, QQuickWindow *asker);
    void importFilesChosen(const QStringList &files);

private:
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    bool m_choosing = false;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
