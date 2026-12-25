import QtQuick
import Ambrosia

// ColorSync Utility HDR Gain Curve / Headroom Tag inspector pane (hagcTag.nib & hdgmTag.nib, 733x758).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 733
    implicitHeight: 758
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string headroomText: ""
    property real headroomValue: 0.5
    property real minValue: 0.0
    property real maxValue: 1.0

    signal headroomChanged(real value)

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dk ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dk ? "#383636" : "#d9d9d9"
    readonly property color trackFillLeft: dk ? "#565454" : "#c5c5c5"
    readonly property color trackFillRight: dk ? "#393838" : "#e6e6e6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // 686x686 HDR headroom curve plot host (matches nib NSView at 23.5, 20)
    Item {
        id: headroomPlotHost
        x: 23.5
        y: 20
        width: 686
        height: 686
    }

    Text {
        x: 21.5
        y: 718
        width: 71
        height: 16
        text: "Headroom:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 97.5
        y: 713
        width: 66
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.headroomText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.textPrimary
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: root.headroomText = text
        }
    }

    // Horizontal HDR headroom slider (track x=170.5..709.5, y=723, h=6)
    Item {
        id: sliderTrack
        x: 170.5
        y: 715
        width: 539
        height: 21

        readonly property real fraction: {
            var span = root.maxValue - root.minValue
            if (span <= 0) return 0.5
            return Math.max(0, Math.min(1, (root.headroomValue - root.minValue) / span))
        }
        readonly property real knobCx: 10 + fraction * (width - 20)

        Rectangle {
            x: 0
            y: 8
            width: parent.width
            height: 6
            radius: 3
            color: root.trackFillRight
        }

        Rectangle {
            x: 0
            y: 8
            width: Math.max(6, sliderTrack.knobCx)
            height: 6
            radius: 3
            color: root.trackFillLeft
        }

        // Subtle shadow beneath knob in Light mode
        Rectangle {
            visible: !root.dk
            x: sliderTrack.knobCx - 10.5
            y: 1.5
            width: 21
            height: 20
            radius: 10
            color: "#1a000000"
        }

        // Circular white thumb (20x20, center at y=725.5 -> local y=10.5)
        Rectangle {
            x: sliderTrack.knobCx - 10
            y: 0.5
            width: 20
            height: 20
            radius: 10
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 10) / (sliderTrack.width - 20)))
                root.headroomValue = root.minValue + f * (root.maxValue - root.minValue)
                root.headroomChanged(root.headroomValue)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }
}
