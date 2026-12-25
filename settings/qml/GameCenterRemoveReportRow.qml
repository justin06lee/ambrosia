// macOS 27.3 Game Center existing-friend Remove & Report actions row — pixel-matched to
// InfoViewSlices.nib (338×40) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 338
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal removeRequested()
    signal reportRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20
        y: 8
        width: 69
        height: 24
        radius: 6
        color: remMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeRequested()
        }
    }

    Rectangle {
        x: 226
        y: 8
        width: 62
        height: 24
        radius: 6
        color: repMa.pressed
            ? (root.dark ? "#444242" : "#dadada")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: "Report"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#303030"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: repMa
            anchors.fill: parent
            onClicked: root.reportRequested()
        }
    }
}
