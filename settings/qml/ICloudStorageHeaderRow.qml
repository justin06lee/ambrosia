import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 51
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    signal manageRequested()

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color titleInk: dk ? "#fafafa" : "#060606"
    readonly property color secondaryInk: dk ? "#868686" : "#9c9c9c"
    readonly property color btnFill: dk ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dk ? "#dfdfdf" : "#232323"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20.5
        y: 6.5
        text: "iCloud"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.titleInk
        renderType: Text.QtRendering
    }

    Text {
        x: 387.5 - implicitWidth
        y: 7.5
        text: "iCloud Storage:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.secondaryInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 397
        y: 2
        width: 83
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Manage..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.manageRequested()
        }
    }
}
