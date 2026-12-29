#pragma once

#include "../../kit/speech.h"

#include <QColor>
#include <QFileSystemWatcher>
#include <QObject>
#include <QQuickWindow>
#include <QSizeF>
#include <QStringList>
#include <QTimer>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// What the window can't do from QML: the system's appearance, the window's
// shadow (KWin draws it), how this place writes a date and starts a week,
// a calendar file from elsewhere read and one written, the named time
// zones (../kit/zones.h), Reminders' lists (their files, for the
// reminders that show among the events), and a second launch bringing
// the first forward (with the files it was given).
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Calendar")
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
    // The weekday a week starts on here: 0 is Sunday.
    Q_PROPERTY(int firstWeekday READ firstWeekday NOTIFY clockChanged)
    // This computer's time zone by name ("Europe/Berlin").
    Q_PROPERTY(QString zoneHere READ zoneHere NOTIFY clockChanged)
    Q_PROPERTY(bool speaking READ speaking NOTIFY speakingChanged)
    Q_PROPERTY(QUrl calendarIcon READ calendarIcon CONSTANT)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        QString view;       // open in this view (for grabs)
        QString day;        // and on this day
        bool active = false;
        QStringList files;  // calendar files to take in
        // Where Reminders keeps its lists; none: the usual place, or
        // (with a store of its own, for tests) nowhere.
        QString reminders;
        bool apart = false; // on a store of its own
        bool newEvent = false;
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
    int firstWeekday() const;
    QString zoneHere() const;

    Q_INVOKABLE void decorate(QQuickWindow *window, int radius);
    // The window is up: with --grab it is saved a little later and the app
    // leaves.
    Q_INVOKABLE void shown(QQuickWindow *window);
    Q_INVOKABLE void activate(QQuickWindow *window);
    // A day ("2026-12-10") as this place writes a short date.
    Q_INVOKABLE QString shortDate(const QString &day) const;
    // The view and day asked for at launch (none: as last left).
    Q_INVOKABLE QString askedView() const { return m_options.view; }
    Q_INVOKABLE QString askedDay() const { return m_options.day; }
    // The files given at launch, once: { name, text } each.
    Q_INVOKABLE QVariantList takeFiles();
    // A calendar file from elsewhere: { name, text }, or nothing where it
    // can't be read (or is larger than a calendar is).
    Q_INVOKABLE QVariantMap readFile(const QUrl &file) const;
    // Export: a Save panel over the window, opened in Documents on the
    // name given (with .ics), and the words written where it says;
    // `exportFailed` when they couldn't be. (Asked here, not from QML:
    // Qt's QML dialog loses a name given before it first opens.)
    Q_INVOKABLE void exportTo(QQuickWindow *window, const QString &name, const QString &text);
    // Export every calendar into a macOS-compatible Calendar Archive (.icbu)
    // bundle containing Info.plist, manifest.json, and Calendars/*.ics.
    Q_INVOKABLE void exportArchive(QQuickWindow *window, const QString &name, const QVariantList &calendars);
    Q_INVOKABLE bool writeArchive(const QString &path, const QVariantList &calendars) const;
    // Read all .ics files inside a Calendar Archive (.icbu) bundle directory.
    Q_INVOKABLE QVariantList readArchive(const QUrl &dir) const;
    // Render the active Calendar view (month grid, week/day schedule, or
    // 12-month year grid) to a vector PDF sized to `paper` (points) for
    // kit/Printing.qml & CUPS.
    Q_INVOKABLE bool makePrintPdf(const QVariantMap &model, const QUrl &target, const QSizeF &paper) const;
    // Minutes east of UTC a named zone stands at a moment; not a number
    // for a name that is no zone.
    Q_INVOKABLE double zoneOffset(const QString &name, double at) const;
    // Reminders' lists as their files: { id, text, stamp } each (none
    // where Reminders keeps nothing); one written back (a reminder
    // ticked here); and Reminders itself, brought forward.
    Q_INVOKABLE QVariantList reminderFiles() const;
    Q_INVOKABLE bool writeReminders(const QString &id, const QString &text);
    Q_INVOKABLE void openReminders() const;
    Q_INVOKABLE void openSettings(const QString &pane) const;
    Q_INVOKABLE void openUrl(const QString &raw) const;
    // System clipboard text for RFC 5545 VEVENT copy/paste across apps.
    Q_INVOKABLE void copyText(const QString &text) const;
    Q_INVOKABLE QString pasteText() const;
    // File ▸ Share: Mail, Messages, Notes.
    Q_INVOKABLE void shareText(const QString &target, const QString &title, const QString &body) const;
    // Contact vCard files from local address books (~/.local/share/{ambrosia/birthdays.vcf,contacts,kpeoplevcard,evolution/addressbook/system}).
    Q_INVOKABLE QStringList contactVcards() const;
    bool speaking() const { return m_speech.speaking(); }
    QUrl calendarIcon() const;
    Q_INVOKABLE bool speak(const QString &text) { return m_speech.speak(text); }
    Q_INVOKABLE void stopSpeaking() { m_speech.stop(); }
    Q_INVOKABLE bool takeNewEvent();

public Q_SLOTS:
    // A second launch: bring the window forward, and take in its files.
    Q_SCRIPTABLE void Show(const QStringList &files, const QString &token);
    Q_SCRIPTABLE void OpenNew(const QString &token);
    // And show this day ("2026-12-10").
    Q_SCRIPTABLE void Go(const QString &day);

Q_SIGNALS:
    void clockChanged();
    void appearanceChanged();
    void showRequested();
    void newEventRequested();
    void dayAsked(const QString &day);
    void filesGiven(const QVariantList &files);
    // A list of Reminders' was made, changed or removed.
    void remindersChanged();
    void exportFailed();
    void speakingChanged();

private:
    QVariantList read(const QStringList &paths) const;
    bool writeFile(const QString &path, const QString &text) const;
    void watchReminders();

    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
    QString m_reminders;
    QFileSystemWatcher m_watcher;
    QTimer m_settled;
    KitSpeech m_speech{this, [this](bool) { Q_EMIT speakingChanged(); }};
};
