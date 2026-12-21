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

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 0; y: 9
        text: "Network Account Server:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Edit... button (189.5, 4, 58x24, r=6)
    Rectangle {
        x: 189.5; y: 4; width: 58; height: 24; radius: 6; color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Edit..."
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editRequested() }
    }
}
