#pragma once

#include "store.h"

#include <QFileSystemWatcher>
#include <QHash>
#include <QJSEngine>
#include <QJSValue>
#include <QObject>
#include <QSettings>
#include <QDBusServiceWatcher>
#include <QTimer>

// Reminders with no window (--watch, from login: ambrosia-reminders-
// watch.service): it says when a reminder falls due, on a banner that
// stays until it is answered: Complete, In an Hour, or a click, which
// opens Reminders. What falls due, and a file with a reminder done or put
// off, is asked of the same model the window uses (qml/watch.mjs, run in
// a plain script engine). It reads the lists when one changes and when
// the next reminder is due (and every ten minutes at least: a clock set,
// a computer woken). What was told of is known by one moment kept from
// run to run: everything due up to it has been. It also says how many
// reminders Today holds, for the Dock to show on Reminders' icon (the
// Unity launcher's signal, which the shell's Badges.qml hears), at each
// look and when the day turns.
class Watcher : public QObject
{
    Q_OBJECT

public:
    explicit Watcher(const QString &root, QObject *parent = nullptr);
    // The model was read: without it there is nothing to watch with.
    bool ready() const { return !m_module.isError() && !m_module.isUndefined(); }

private Q_SLOTS:
    void acted(uint id, const QString &action);
    void closed(uint id, uint reason);

private:
    void check();
    QJSValue ask(const QString &name, const QJSValueList &arguments);
    QJSValue files();
    // When a day's reminders are told of ("09:00"); none: they aren't.
    QString dayTime() const;
    uint notify(const QString &title, const QString &body);
    // The count on Reminders' icon in the Dock; and the same said again
    // a little later, twice (for a shell that wasn't listening yet).
    void badge(int count);
    void badgeAgain();

    Store m_store;
    QFileSystemWatcher m_prefsWatch;
    QString m_prefsFile;
    QJSEngine m_engine;
    QJSValue m_module;
    QTimer m_timer;
    QSettings m_state;
    // The banners up: a notification's number, and its reminder's key.
    QHash<uint, QString> m_shown;
    // The count last said; -1: none yet.
    int m_badge = -1;
};
