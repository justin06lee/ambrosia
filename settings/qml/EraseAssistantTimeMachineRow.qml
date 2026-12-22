import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Erase Assistant.app DUITimeMachineViewController.nib (480x56).
// Centered secondary status notice shown during Time Machine backup checks in Erase Assistant.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string statusText: matchNib ? "<<Do Not Localize>>" : "Back up with Time Machine before erasing"

    implicitWidth: 480
    implicitHeight: 56

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color secondaryInk: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 18
        y: 20
        width: root.width - 36
        height: 16
        text: root.statusText
        color: root.secondaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
