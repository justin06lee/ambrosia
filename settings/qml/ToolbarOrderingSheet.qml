// macOS 27.3 Accessibility Panel Editor Toolbar Ordering sheet — pixel-matched to
// ACPEToolbarOrderingWindowController (480x350) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 350
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark

    signal cancelled()
    signal accepted()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#434141" : "#dcdcdc"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        width: 440
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 16
        text: "Drag a toolbar to the Above or Below section to have it appear above or below a panel. Drag a toolbar within a section to change the order in that section."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Cancel button (316,306 66x24, r: 6)
    Rectangle {
        x: 316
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

    // OK button (394,306 66x24, r: 6)
    Rectangle {
        x: 394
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
