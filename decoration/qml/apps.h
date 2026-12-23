#pragma once

#include <QObject>
#include <QString>
#include <QVariantMap>

namespace Ambrosia
{

// What an app is called and which icon it wears: its desktop file's Name
// ("System Settings" for org.ambrosia.settings) and Icon. KWin's QML knows a
// window's desktop file and no more.
class Apps : public QObject
{
    Q_OBJECT

public:
    using QObject::QObject;

    // The name for a desktop file's name (without ".desktop"), or "" when
    // there is no such app.
    Q_INVOKABLE QString name(const QString &desktopFile) const;

    // The name of its icon (the file's Icon=), or "".
    Q_INVOKABLE QString icon(const QString &desktopFile) const;

    // What apps say of themselves just now, by desktop file's name: each a
    // map with "count" (a Mac's red badge; 0 for none) and "progress" (0 to
    // 1; under 0 for none). The shell hears them say it and keeps what
    // shows in a file (shell/Badges.qml); this reads that file.
    Q_INVOKABLE QVariantMap badges() const;

    // Invokes a named KWin global shortcut asynchronously (e.g. "Ambrosia App Windows"
    // when ↑/↓ is pressed on an app in ⌘Tab to open App Exposé).
    Q_INVOKABLE void invokeKWin(const QString &shortcut) const;
};

}
