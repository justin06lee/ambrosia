import QtQuick
import Ambrosia

// Grapher 3D Axis Frame Limits min/max matrix pane (FrameLimits, 385x94).
// Pixel-matched against macOS 27.3 Grapher.app (FrameLimits.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 385
    implicitHeight: 94
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string xMin: ""
    property string xMax: ""
    property string yMin: ""
    property string yMax: ""
    property string zMin: ""
    property string zMax: ""

    readonly property color labelText: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#323131" : "#efefef"

    Rectangle {
        x: 57; y: 4; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.xMin; onTextChanged: root.xMin = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }
    Rectangle {
        x: 221; y: 4; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.xMax; onTextChanged: root.xMax = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Rectangle {
        x: 57; y: 34; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.yMin; onTextChanged: root.yMin = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }
    Rectangle {
        x: 221; y: 34; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.yMax; onTextChanged: root.yMax = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Rectangle {
        x: 57; y: 64; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.zMin; onTextChanged: root.zMin = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }
    Rectangle {
        x: 221; y: 64; width: 158; height: 24; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.zMax; onTextChanged: root.zMax = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }
}
