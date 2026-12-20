import QtQuick
import Ambrosia

// macOS 27.3 Display Connected quick-choice pane (Main-view-486x153, 486×153)
Rectangle {
    id: root

    property bool dark: Theme.dark
    readonly property bool dk: dark

    signal mirrorDisplaysClicked()
    signal extendDesktopClicked()

    implicitWidth: 486
    implicitHeight: 153
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    Text {
        x: 40
        y: 31.5
        text: qsTr("Display Connected:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    // Mirror Displays button (33, 56, 131×24, r=7)
    Rectangle {
        x: 33
        y: 56
        width: 131
        height: 24
        radius: 7
        color: root.dk ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Mirror Displays")
            color: root.dk ? "#e5e5e5" : "#303030"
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

    // Extend Desktop button (33, 89, 136×24, r=7)
    Rectangle {
        x: 33
        y: 89
        width: 136
        height: 24
        radius: 7
        color: root.dk ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Extend Desktop")
            color: root.dk ? "#e5e5e5" : "#303030"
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
