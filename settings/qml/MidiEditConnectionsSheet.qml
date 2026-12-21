import QtQuick
import Ambrosia

// Audio MIDI Setup Edit Connections sheet, pixel-matched to macOS 27.3 Golden Gate
// Audio MIDI Setup.app AddConnectionWindow.nib (480×270 pt).
Rectangle {
    id: root

    implicitWidth: 480
    implicitHeight: 270
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string titleText: "Edit Connections to xxxxx"

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color hdrInk: dark ? "#ffffff" : "#5c5c5c"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color tickCol: dark ? "#424242" : "#e5e5e5"

    Text {
        x: 160; y: 20; width: 160.5; height: 16
        text: root.titleText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    // Source / Destination table (20,44 440×162)
    Rectangle {
        x: 20; y: 44; width: 440; height: 162
        color: root.boxBg; border.width: 1; border.color: root.boxBorder
        Text {
            x: 11; y: 7; height: 16
            text: "Source"; color: root.hdrInk
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }
        Text {
            x: 163; y: 7; height: 16
            text: "Destination"; color: root.hdrInk
            font.family: Theme.uiFont; font.pixelSize: 12; font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
        }
        Rectangle { x: 156; y: 7; width: 1; height: 16; color: root.tickCol }
        Rectangle { x: 406; y: 7; width: 1; height: 16; color: root.tickCol }
        Rectangle { x: 1; y: 28; width: 438; height: 1; color: root.hdrLine }
        Rectangle { x: 1; y: 29; width: 438; height: 0.5; color: root.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    Rectangle {
        x: 339.5; y: 226; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 417.5; y: 226; width: 42.5; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
