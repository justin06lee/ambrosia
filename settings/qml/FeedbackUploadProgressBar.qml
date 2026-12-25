import QtQuick
import Ambrosia

// Feedback Assistant Upload Task Progress Bar (FBAUploadTaskProgressViewController.nib, 480x23).
// Pixel-matched against macOS 27.3 Golden Gate Feedback Assistant.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 480
    implicitHeight: 23
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string statusText: "Sending attachments… <no loc>"
    property real progress: 0.0

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"
    readonly property color trackRim: dk ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dk ? "#353333" : "#f0f0f0"
    readonly property color capFill: "#aaaaaa"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top 0.5pt separator hairline
    Rectangle {
        x: 0
        y: 0
        width: parent.width
        height: 0.5
        color: root.ruleColor
    }

    Text {
        x: 0
        y: 9
        width: 185.5
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 11 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Nested-rim 8pt progress bar (189.5, 12, 290.5x8)
    Rectangle {
        x: 189.5
        y: 12
        width: 290.5
        height: 8
        radius: 4
        color: root.trackRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
            clip: true

            Rectangle {
                x: root.progress <= 0.001 ? -3.5 : 0
                y: 0
                height: parent.height
                width: root.progress <= 0.001 ? 7 : Math.max(7, Math.min(parent.width, parent.width * root.progress))
                radius: 3.5
                color: root.capFill
            }
        }
    }
}
