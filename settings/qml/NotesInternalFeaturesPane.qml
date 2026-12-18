import QtQuick
import Ambrosia

// macOS 26 Notes Internal Features Pane — pixel-matched to ICMInternalSettingsViewController-view-480x155 (480x155pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string heading: "In-development features:"
    property string actionText: "File a radar..."
    signal fileRadar()

    width: 480
    height: 155
    implicitWidth: 480
    implicitHeight: 155
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 22.5
        y: 20.5
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        x: 20
        y: 89.5
        width: 440
        height: 1
        color: root.dark ? "#393939" : "#dddddd"
    }

    Rectangle {
        id: radarBtn
        x: 359
        y: 111
        width: 101
        height: 24
        radius: 6
        color: radarMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: root.actionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        MouseArea {
            id: radarMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.fileRadar()
        }
    }
}
