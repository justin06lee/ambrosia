// macOS 26 Accessibility Panel Editor Toolbar Ordering sheet — pixel-matched to
// ACPEToolbarOrderingWindowController-win-480x350 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 967
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressed: dark ? "#3d3d3d" : "#d4d4d4"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 927
        height: 16
        text: "Drag a toolbar to the Above or Below section to have it appear above or below a panel. Drag a toolbar within a section to change the order in that section."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // Cancel button (803,306 66x24, r: 6)
    Rectangle {
        x: 803
        y: 306
        width: 66
        height: 24
        radius: 6
        color: tbCancelMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: tbCancelMa
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK button (881,306 66x24, r: 6)
    Rectangle {
        x: 881
        y: 306
        width: 66
        height: 24
        radius: 6
        color: tbOkMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: tbOkMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
