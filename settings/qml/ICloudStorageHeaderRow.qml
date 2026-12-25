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

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color titleInk: dark ? "#f5f5f5" : "#0d0d0d"
    readonly property color secondaryInk: "#939393"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnInk: dark ? "#dfdfdf" : "#232323"
    readonly property color barFill: dark ? "#303030" : "#ffffff"
    readonly property color barBorder: dark ? "#474545" : "#d3d3d3"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20.5
        y: 6
        text: "iCloud"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.letterSpacing: Theme.trackingFor(13)
        font.weight: Font.Medium
        color: root.titleInk
    }

    Text {
        x: 387.5 - implicitWidth
        y: 6.5
        text: "iCloud Storage:"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.letterSpacing: Theme.trackingFor(12)
        font.weight: Font.Medium
        color: root.secondaryInk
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
            anchors.verticalCenterOffset: -0.5
            text: "Manage…"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.letterSpacing: Theme.trackingFor(13)
            font.weight: Font.Medium
            color: root.btnInk
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.manageRequested()
        }
    }

    // iCloud Storage breakdown bar (20, 30, 460x18.5; hidden when segments empty, matching macOS 27.3)
    Rectangle {
        id: storageBar
        visible: root.segments.length > 0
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
