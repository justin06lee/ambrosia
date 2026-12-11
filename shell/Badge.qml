import QtQuick
import Ambrosia

// An app's count on its icon, as a Mac shows one: white on red, a capsule
// at the icon's top right corner and a little past it. Whoever shows the
// icon lays this over its canvas (the Dock, ⌘Tab's strip) and says the
// icon's side; nothing shows for a count of 0.
//
// Only QtQuick, so KWin's switcher can use it too.
Rectangle {
    id: badge

    property int count: 0
    // The side of the icon it sits on.
    property real icon: Theme.size.dock.icon

    readonly property real tall: Math.round(icon * 0.36)

    visible: count > 0
    x: icon - width + tall * 0.22
    y: -tall * 0.18
    width: Math.max(tall, label.implicitWidth + tall * 0.56)
    height: tall
    radius: tall / 2
    color: Theme.color.palette.red

    Label {
        id: label
        anchors.centerIn: parent
        // Past 9999 a Mac says no number.
        text: badge.count > 9999 ? "••••" : String(badge.count)
        font.pixelSize: Math.max(9, Math.round(badge.tall * 0.62))
        font.weight: Font.Medium
        color: "white"
    }
}
