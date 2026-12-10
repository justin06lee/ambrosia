#pragma once

#include <QColor>
#include <QObject>
#include <QQuickWindow>
#include <QStringList>
#include <QUrl>
#include <QVariantList>
#include <QVariantMap>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// What the window can't do from QML: the system's appearance, the window's
// shadow (KWin draws it), how this place writes a date and starts a week,
// a calendar file from elsewhere read, and a second launch bringing the
// first forward (with the files it was given).
class App : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_CLASSINFO("D-Bus Interface", "org.ambrosia.Calendar")
    Q_PROPERTY(bool dark READ dark NOTIFY appearanceChanged)
    Q_PROPERTY(QColor accent READ accent NOTIFY appearanceChanged)
    // Draw windows as the one in front (for grabs, where none is).
    Q_PROPERTY(bool active READ active CONSTANT)
    // Drawn with no screen (a grab on a machine without one): a mask draws
    // nothing there, so windows leave their corner masks off.
    Q_PROPERTY(bool offscreen READ offscreen CONSTANT)
    // The clock has twenty-four hours here, not twice twelve.
    Q_PROPERTY(bool hour24 READ hour24 CONSTANT)
    // A date is written day first here (10/12/26), not month first.
    Q_PROPERTY(bool dayFirst READ dayFirst CONSTANT)
    // The weekday a week starts on here: 0 is Sunday.
    Q_PROPERTY(int firstWeekday READ firstWeekday CONSTANT)

public:
    struct Options {
        QString appearance; // "light" or "dark" forces it
        QString grab;       // save the window to this PNG once shown, then quit
        QString view;       // open in this view (for grabs)
        QString day;        // and on this day
        bool active = false;
        QStringList files;  // calendar files to take in
    };

    explicit App(const Options &options);
    static App *create(QQmlEngine *, QJSEngine *);

    bool dark() const;
    QColor accent() const;
    bool active() const { return m_options.active; }
    bool offscreen() const;
    bool hour24() const;
    bool dayFirst() const;
    int firstWeekday() const;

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

public Q_SLOTS:
    // A second launch: bring the window forward, and take in its files.
    Q_SCRIPTABLE void Show(const QStringList &files, const QString &token);
    // And show this day ("2026-12-10").
    Q_SCRIPTABLE void Go(const QString &day);

Q_SIGNALS:
    void appearanceChanged();
    void showRequested();
    void dayAsked(const QString &day);
    void filesGiven(const QVariantList &files);

private:
    QVariantList read(const QStringList &paths) const;

    static App *s_instance;
    Options m_options;
    bool m_grabbed = false;
};
