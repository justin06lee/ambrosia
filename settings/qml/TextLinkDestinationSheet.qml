// macOS 27.3 AppKit Text Link Destination sheet (AppKit NSTextRulerOptions).
// Pixel-matched against macOS 27.3 NSTextRulerOptions (350×135 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 135
    width: implicitWidth
    height: implicitHeight

    property string destination: ""

    signal removeLinkRequested()
    signal cancelled()
    signal accepted(string destination)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color textColor: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: "Link destination:"
        color: root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Multi-line URL field (x:19 y:41 w:312 h:49 r:6)
    Rectangle {
        x: 19
        y: 41
        width: 312
        height: 49
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.WrapAnywhere
            text: root.destination
            onTextChanged: if (root.destination !== text) root.destination = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            clip: true
        }
    }

    // Remove Link button (x:20 y:99 w:86.5 h:20)
    Rectangle {
        x: 20
        y: 99
        width: 86.5
        height: 20
        radius: 5
        color: remArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Remove Link"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: remArea
            anchors.fill: parent
            onClicked: root.removeLinkRequested()
        }
    }

    // Cancel button (x:210 y:99 w:56 h:20)
    Rectangle {
        x: 210
        y: 99
        width: 56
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

    // OK button (x:274 y:99 w:56 h:20)
    Rectangle {
        x: 274
        y: 99
        width: 56
        height: 20
        radius: 5
        color: okArea.pressed ? (root.dark ? "#3e3e3e" : "#d4d4d4") : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted(root.destination)
        }
    }
}
