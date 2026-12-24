#pragma once

#include "store.h"

#include <QFileSystemWatcher>
#include <QHash>
#include <QJSEngine>
#include <QJSValue>
#include <QJsonObject>
#include <QObject>
#include <QSet>
#include <QSettings>
#include <QTimer>

// The named zones for the watch's model (../kit/zones.h), as an object
// its script engine can ask.
class Zones : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QString here READ here CONSTANT)

public:
    using QObject::QObject;
    QString here() const;
    Q_INVOKABLE double offset(const QString &name, double at) const;
};

// Calendar with no window (--watch, from login: ambrosia-calendar-
// watch.service): it says when an event's alert comes due, on a banner
// that stays until it is answered: Snooze (the same again in a quarter of
// an hour), or a click, which opens Calendar on the event's day. Which
// alerts came due is asked of the same model the window uses
// (qml/watch.mjs, run in a plain script engine). It reads the calendars
// when one changes and when the next alert is due (and every ten minutes
// at least: a clock set, a computer woken). What was told of is known by
// one moment kept from run to run: everything due up to it has been.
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
    QSet<QString> hiddenCalendars() const;
    QJSValue ask(const QString &name, const QJSValueList &arguments);
    uint notify(const QString &title, const QString &body);
    // The banners put off: { key, title, body, day, at } each.
    QList<QJsonObject> snoozed() const;
    void setSnoozed(const QList<QJsonObject> &all);

    Store m_store;
    QJSEngine m_engine;
    QJSValue m_module;
    QTimer m_timer;
    QSettings m_state;
    QFileSystemWatcher m_prefsWatch;
    QString m_prefsFile;
    // The banners up: a notification's number, and what it tells of.
    QHash<uint, QJsonObject> m_shown;
};
