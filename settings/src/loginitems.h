#pragma once

#include <QObject>
#include <QVariantList>
#include <QtQml/qqmlregistration.h>

// Login Items: what opens at login, the user's ~/.config/autostart, which the
// session starts. Services and timers aren't login items and aren't here.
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

public:
    explicit LoginItems(QObject *parent = nullptr);

    QVariantList items() const;
    QVariantList apps() const;
    QVariantList background() const;

    Q_INVOKABLE void add(const QString &file);
    Q_INVOKABLE void remove(const QString &file);
    Q_INVOKABLE void setBackground(const QString &id, bool enabled);

Q_SIGNALS:
    void changed();
};
