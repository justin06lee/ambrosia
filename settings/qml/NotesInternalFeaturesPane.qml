import QtQuick
import Ambrosia

// macOS 27.3 Notes Internal Features Pane — pixel-matched to ICMInternalSettingsViewController-view-480x155 (480x155pt)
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
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 22.5
        y: 20.5
        text: root.heading
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#e5e5e5" : "#242424"
    }

    Rectangle {
        x: 20
        y: 89.5
        width: 440
        height: 1
        color: root.dark ? "#474646" : "#eaeaea"
    }

    Rectangle {
        id: radarBtn
        x: 359
        y: 111
        width: 101
        height: 24
        radius: 6
        color: radarMa.pressed
            ? (root.dark ? "#474646" : "#e2e2e2")
            : (root.dark ? "#3b3a3a" : "#efefef")

        Text {
            anchors.centerIn: parent
            text: root.actionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
        }

        MouseArea {
            id: radarMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.fileRadar()
        }
    }
}
