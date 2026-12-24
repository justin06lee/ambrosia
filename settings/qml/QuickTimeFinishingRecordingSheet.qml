// QuickTimeFinishingRecordingSheet.qml — macOS 27.3 QuickTime Player finishing recording sheet (FinishingRecordingPanel.nib, 350x75)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 75
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string statusText: "Finishing Recording..."
    property real progress: 0.0

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color barBg: dark ? "#303030" : "#e8e8e8"
    readonly property color barBorder: dark ? "#3a3a3a" : "#d5d5d5"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 20; y: 12
        text: root.statusText
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // Progress bar (20, 41, 310x8, r=4, exact 0.5pt rim)
    Rectangle {
        x: 20; y: 41; width: 310; height: 8; radius: 4
        color: root.barBorder

        Rectangle {
            x: 0.5; y: 0.5; width: 309; height: 7; radius: 3.5
            color: root.barBg
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(parent.width, Math.round(root.progress * parent.width)))
            height: 8; radius: 4
            color: "#aaaaaa"
        }
    }
}
