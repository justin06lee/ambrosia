import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: CalendarNotificationContentExtension_OSX.appex
// CalendarNotificationContentViewController.nib (454x80).
// Notification content preview banner displaying an event headline at 23pt.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string eventHeadline: matchNib ? "CalendarNotificationContentExtention_OSX" : "Design Review — Studio A"

    implicitWidth: 454
    implicitHeight: 80

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#fafafa" : "#060606"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 2
        y: 30
        width: root.width - 18
        height: 28
        text: root.eventHeadline
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 23
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
