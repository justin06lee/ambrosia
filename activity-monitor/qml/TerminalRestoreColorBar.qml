import QtQuick
import Ambrosia

// Terminal Color Picker Restore ANSI Default accessory bar, pixel-matched to
// macOS 27.3 Terminal.app TTAppPreferences.nib (200×36 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string buttonLabel: "Restore ANSI Default"
    signal restoreRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"

    implicitWidth: 200
    implicitHeight: 36

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Rectangle {
        x: 35; y: 8; width: 130.5; height: 20; radius: 6
        color: btnMa.pressed ? root.btnPressed : root.btnFill
        Text {
            anchors.centerIn: parent
            text: root.buttonLabel
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }
        MouseArea {
            id: btnMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.restoreRequested()
        }
    }
}
