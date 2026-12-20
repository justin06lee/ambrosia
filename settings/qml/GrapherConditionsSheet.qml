// macOS 27.3 Grapher ▸ Conditional Definition Conditions sheet.
// Pixel-matched against macOS 27.3 Equation.nib (222×100 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 222
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string conditionCount: ""

    signal canceled()
    signal accepted(string count)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20.5
        y: 20
        text: "Number of conditions:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    // Count field (x:162 y:15 w:41 h:26)
    Rectangle {
        x: 162
        y: 15
        width: 41
        height: 26
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.conditionCount
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.conditionCount = text
        }
    }

    // Cancel (x:50 y:56 w:70 h:24)
    Rectangle {
        x: 50
        y: 56
        width: 70
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK (x:132 y:56 w:70 h:24)
    Rectangle {
        x: 132
        y: 56
        width: 70
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted(root.conditionCount)
        }
    }
}
