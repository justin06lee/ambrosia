import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Activity Monitor — Running System Diagnostics sheet (ActivityMonitor-win-449x178, 449×178)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string headingText: qsTr("Running System Diagnostics...")
    property string messageText: qsTr("When the diagnostic is complete, a Finder window displays\nthe results.")
    property real progress: 0.0

    signal canceled()

    implicitWidth: 449
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#242222" : "#ffffff"

    Text {
        x: 20
        y: 20.5
        text: root.headingText
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 20
        y: 44.5
        width: 409
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        text: root.messageText
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
    }

    // Pill progress bar (20, 102, 409×8, r=4) — Rectangle-based (no unsupported Canvas.roundedRect)
    Rectangle {
        id: diagProgressTrack
        x: 20
        y: 102
        width: 409
        height: 8
        radius: 4
        clip: true
        color: root.dk ? "#3b3a3a" : "#f3f3f3"
        border.width: 0.5
        border.color: root.dk ? "#454444" : "#e5e5e5"

        Rectangle {
            readonly property real clamped: Math.max(0, Math.min(1, root.progress))
            x: 0
            y: 0
            width: clamped > 0 ? Math.max(8, clamped * parent.width) : 4
            height: parent.height
            radius: Math.min(4, width / 2)
            color: clamped > 0 ? "#017aff" : (root.dk ? "#787878" : "#aaaaaa")
        }
    }

    // Cancel button (363, 134, 66×24, r=6)
    Rectangle {
        x: 363
        y: 134
        width: 66
        height: 24
        radius: 6
        color: root.dk ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dk ? "#e5e5e5" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }
}
