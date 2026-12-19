// macOS 26 Game Center existing-friend Remove & Report actions row — pixel-matched to
// InfoViewSlices-view-338x40-1 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 338
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark

    signal removeRequested()
    signal reportRequested()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20
        y: 8
        width: 69
        height: 24
        radius: 6
        color: remMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Remove"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: remMa
            anchors.fill: parent
            onClicked: root.removeRequested()
        }
    }

    Rectangle {
        x: 101
        y: 8
        width: 62
        height: 24
        radius: 6
        color: repMa.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Report"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: repMa
            anchors.fill: parent
            onClicked: root.reportRequested()
        }
    }
}
