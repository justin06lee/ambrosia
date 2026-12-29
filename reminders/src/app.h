#pragma once

#include "../../kit/speech.h"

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

// What the window can't do from QML: the system's appearance, the window's
// shadow (KWin draws it), how this place writes a date, the clipboard,
// and a second launch bringing the first forward.
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Reminders")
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
    // A date is written day first here (10/12/26), not month first.
    Q_PROPERTY(bool dayFirst READ dayFirst NOTIFY clockChanged)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        bool active = false;
        bool newReminder = false;
        QStringList files;  // .ics files to import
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
    bool dayFirst() const;

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // The window is up: with --grab it is saved a little later and the app
    // leaves.
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // A day ("2026-12-10") as this place writes a short date.
    Q_INVOKABLE QString shortDate(const QString &day) const;
    // Words onto the clipboard, and the words it holds (reminders cut,
    // copied and pasted are their titles, a line each).
    Q_INVOKABLE void copyText(const QString &text);
    Q_INVOKABLE QString clipboardText() const;
    Q_INVOKABLE void openUrl(const QString &url) const;
    // Render the active Reminders view/list to a crisp vector PDF sized to
    // `paper` (points) for kit/Printing.qml & CUPS.
    Q_INVOKABLE bool makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const;
    // File ▸ Import… / Export List… (.ics VTODO files).
    Q_INVOKABLE QVariantMap readIcsFile(const QUrl &url) const;
    Q_INVOKABLE bool writeIcsFile(const QUrl &url, const QString &text) const;
    Q_INVOKABLE QList<QUrl> takeFiles();
    Q_INVOKABLE bool takeNewReminder();
    // File ▸ Share: Mail, Messages, Notes.
    Q_INVOKABLE void shareText(const QString &target, const QString &title, const QString &body) const;
    bool speaking() const { return m_speech.speaking(); }
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }

public Q_SLOTS:
    // A second launch: bring the window forward.
    Q_SCRIPTABLE void Show(const QString &token);
    Q_SCRIPTABLE void OpenFiles(const QStringList &files, const QString &token);
    Q_SCRIPTABLE void OpenNew(const QString &token);

Q_SIGNALS:
    void clockChanged();
    void appearanceChanged();
    void showRequested();
    void newReminderRequested();
    void filesGiven(const QList<QUrl> &files);
    void speakingChanged();

private:
    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
