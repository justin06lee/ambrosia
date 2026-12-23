import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 480
    implicitHeight: 51
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var segments: []
    signal manageRequested()

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color titleInk: dark ? "#e3e2e2" : "#212121"
    readonly property color secondaryInk: dark ? "#8e8d8d" : "#8c8c8c"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color barFill: dark ? "#504e4e" : "#ffffff"
    readonly property color barBorder: dark ? "#474545" : "#d3d3d3"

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
            text: "Manage…"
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

    // iCloud Storage breakdown bar (20, 30, 460x18.5)
    Rectangle {
        id: storageBar
        x: 20
        y: 30
        width: 460
        height: 18.5
        radius: 3.5
        color: root.barFill
        border.width: 0.5
        border.color: root.barBorder
        clip: true

        Row {
            anchors.fill: parent
            anchors.margins: 0.5
            spacing: 1
            Repeater {
                model: root.segments
                Rectangle {
                    required property var modelData
                    height: parent.height
                    width: Math.max(2, (parent.width - Math.max(0, root.segments.length - 1)) * (modelData.fraction || 0))
                    color: modelData.color || Theme.accent.bg
                }
            }
        }
    }
}
