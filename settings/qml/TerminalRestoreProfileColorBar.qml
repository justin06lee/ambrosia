import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool dk: dark
    signal restoreRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#e0e0e0" : "#242424"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 20
        y: 8
        width: 128.5
        height: 20
        radius: 5
        color: root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Restore Profile Color"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.restoreRequested()
        }
    }
}
