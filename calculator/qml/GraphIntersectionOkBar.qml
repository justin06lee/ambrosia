import QtQuick
import Ambrosia

// macOS 27.3 Grapher.app Find Intersection -> OK footer bar
// (IntersectionFinder.nib, 300x64).
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 64

    property bool dark: Theme.dark
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Rectangle {
        x: 237.5; y: 20; width: 42.5; height: 24; radius: 6
        color: ma.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
