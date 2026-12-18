// macOS 26 AppKit Replace Existing Ruler confirmation sheet (AppKit NSTextRulerOptions).
// Pixel-matched against macOS 26 NSTextRulerOptions-win-254x94 (254×96 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 254
    implicitHeight: 96
    width: implicitWidth
    height: implicitHeight

    signal cancelled()
    signal replaceRequested()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "There is already a ruler with that name.\nDo you want to replace it?"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Cancel button (x:102 y:56 w:62 h:20)
    Rectangle {
        x: 102
        y: 56
        width: 62
        height: 20
        radius: 5
        color: cancelArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Replace button (x:172 y:56 w:62 h:20)
    Rectangle {
        x: 172
        y: 56
        width: 62
        height: 20
        radius: 5
        color: replaceArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Replace"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: replaceArea
            anchors.fill: parent
            onClicked: root.replaceRequested()
        }
    }
}
