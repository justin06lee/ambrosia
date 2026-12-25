import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 416
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    signal editRequested()

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#dfdfdf" : "#232323"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 0; y: 8
        text: "Network Account Server:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
    }

    // Edit... button (189.5, 4, 58x24, r=6)
    Rectangle {
        x: 189.5; y: 4; width: 58; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Edit..."
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editRequested() }
    }
}
