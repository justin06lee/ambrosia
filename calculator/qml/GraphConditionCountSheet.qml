import QtQuick
import Ambrosia

// Grapher Piecewise Condition Count sheet, pixel-matched to macOS 27.3
// Grapher.app Equation.nib Condition panel (222×100 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property string conditionCount: ""
    signal accepted(string count)
    signal cancelled()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"

    implicitWidth: 222
    implicitHeight: 100

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text {
        x: 18; y: 20; width: 140; height: 16
        text: "Number of conditions:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 162; y: 15; width: 41; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.conditionCount
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.conditionCount = text
            onAccepted: root.accepted(root.conditionCount)
        }
    }

    Rectangle {
        x: 50; y: 56; width: 70; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: cancelMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 132; y: 56; width: 70; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { id: okMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.accepted(root.conditionCount) }
    }
}
