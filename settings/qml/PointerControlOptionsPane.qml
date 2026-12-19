import QtQuick
import Ambrosia

// macOS 26 Accessibility — Pointer Control > Mouse & Trackpad options pane (382×300)
Rectangle {
    id: root

    property bool dk: Theme.dark

    signal trackpadOptionsClicked()
    signal mouseOptionsClicked()

    implicitWidth: 382
    implicitHeight: 300
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    // Trackpad Options... button (43, 256, 142×24, r=6)
    Rectangle {
        x: 43
        y: 256
        width: 142
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Trackpad Options...")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.trackpadOptionsClicked()
        }
    }

    // Mouse Options... button (197, 256, 142×24, r=6)
    Rectangle {
        x: 197
        y: 256
        width: 142
        height: 24
        radius: 6
        color: root.dk ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Mouse Options...")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.mouseOptionsClicked()
        }
    }
}
