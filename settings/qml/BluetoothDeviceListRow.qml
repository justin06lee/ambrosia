import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 CoreBluetoothUI.framework CBDeviceCellView.nib (475x39).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string deviceName: "Device name"
    property string statusText: "Status String"

    signal activated()

    implicitWidth: 475
    implicitHeight: 39

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#fafafa" : "#060606"
    readonly property color statusInk: matchNib ? "#000000" : (dark ? "#9c9b9b" : "#7f7f7f")

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 45; y: 0; width: 422; height: 17
        text: root.deviceName
        font.family: Theme.uiFont; font.pixelSize: 13
        color: root.titleInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 45; y: 20; width: 422; height: 14
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.statusInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    MouseArea { anchors.fill: parent; onClicked: root.activated() }
}
