import QtQuick
import Ambrosia

// macOS 26 Display Connected quick-choice pane (Main-view-486x153, 486×153)
Rectangle {
    id: root

    property bool dk: Theme.dark

    signal mirrorDisplaysClicked()
    signal extendDesktopClicked()

    implicitWidth: 486
    implicitHeight: 153
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 40
        y: 31.5
        text: qsTr("Display Connected:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    // Mirror Displays button (33, 56, 131×24, r=6)
    Rectangle {
        x: 33
        y: 56
        width: 131
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Mirror Displays")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.mirrorDisplaysClicked()
        }
    }

    // Extend Desktop button (33, 89, 136×24, r=6)
    Rectangle {
        x: 33
        y: 89
        width: 136
        height: 24
        radius: 6
        color: root.dk ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Extend Desktop")
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.extendDesktopClicked()
        }
    }
}
