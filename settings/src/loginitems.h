#pragma once

#include <QFileSystemWatcher>
#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Login Items & Extensions: what opens at login (~/.config/autostart),
// background user services, and Files Quick Actions stored in
// ~/.config/ambrosia/files.conf (quickActionsDisabled).
class LoginItems : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    // [{value (the file), text, icon}], sorted.
    Q_PROPERTY(QVariantList items READ items NOTIFY changed)
    // The same of every app there is, to add from.
    Q_PROPERTY(QVariantList apps READ apps CONSTANT)
    // User background services: [{id, name, status, running, enabled, icon}], sorted.
    Q_PROPERTY(QVariantList background READ background NOTIFY changed)
    // Files Quick Actions: [{id, label, enabled}], backed by ~/.config/ambrosia/files.conf.
    Q_PROPERTY(QVariantList quickActions READ quickActions NOTIFY changed)

public:
    explicit LoginItems(QObject *parent = nullptr);

    QVariantList items() const;
    QVariantList apps() const;
    QVariantList background() const;
    QVariantList quickActions() const;

    Q_INVOKABLE void add(const QString &file);
    Q_INVOKABLE void remove(const QString &file);
    Q_INVOKABLE void setBackground(const QString &id, bool enabled);
    Q_INVOKABLE void setQuickActionEnabled(const QString &id, bool enabled);

Q_SIGNALS:
    void changed();

private:
    QFileSystemWatcher m_watcher;
};
