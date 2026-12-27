#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QTimer>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

class QQmlEngine;
class QJSEngine;

// Where the reminders are kept: a directory (~/.local/share/ambrosia/
// reminders, or --store) holding one iCalendar file for each list,
// "<name>.ics". This only reads and writes whole files: what a file says
// is reminders.mjs's. It watches the directory and says `changed` a
// moment after a file in it was made, renamed or removed (by Reminders or
// by another program: the window compares what it reads with what it
// last read or wrote).
class Store : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString root READ root CONSTANT)

public:
    explicit Store(const QString &root);
    static Store *create(QQmlEngine *, QJSEngine *);

    QString root() const { return m_root; }

    // Every list: { id, text, stamp } (when its file last changed, in
    // milliseconds).
    Q_INVOKABLE QVariantList read() const;
    Q_INVOKABLE bool write(const QString &id, const QString &text);
    Q_INVOKABLE bool remove(const QString &id);
    // Saved list templates live in <root>/templates/<id>.ics so they never
    // trigger live due notifications or appear among active lists.
    Q_INVOKABLE QVariantList readTemplates() const;
    Q_INVOKABLE bool writeTemplate(const QString &id, const QString &text);
    Q_INVOKABLE bool removeTemplate(const QString &id);

Q_SIGNALS:
    void changed();

private:
    QString file(const QString &id) const;
    QString templateFile(const QString &id) const;
    void watchFiles();

    static Store *s_instance;
    QString m_root;
    QFileSystemWatcher m_watcher;
    QTimer m_settled;
};
