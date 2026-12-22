import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreAudioKit.framework AUGenericViewFloatParameterCell.nib (414x46)
// Audio Unit continuous floating-point parameter slider cell with value & unit readouts.
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string parameterName: "Label"
    property string valueText: "Label"
    property string unitText: "Label"
    property real value: 0.3914

    signal valueEdited(real newValue)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color trackUnfilled: dark ? "#393838" : "#e6e6e6"
    readonly property color trackFilled: dark ? "#565454" : "#c5c5c5"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 7
        width: 336
        height: 16
        text: root.parameterName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 339
        y: -1
        width: 37
        height: 16
        text: root.valueText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 378
        y: -1
        width: 37
        height: 16
        text: root.unitText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 horizontal slider (0, 20, 414x21)
    Item {
        id: sliderTrackArea
        x: 0
        y: 20
        width: 414
        height: 21

        readonly property real clamped: Math.max(0, Math.min(1, root.value))
        readonly property real knobX: clamped * (width - 18)

        Rectangle {
            x: 0
            y: 8.5
            width: parent.width
            height: 4
            radius: 2
            color: root.trackUnfilled

            Rectangle {
                x: 0
                y: 0
                width: sliderTrackArea.knobX + 9
                height: parent.height
                radius: 2
                color: root.trackFilled
            }
        }

        // Capsule thumb (18x14, r=7)
        Rectangle {
            x: sliderTrackArea.knobX
            y: 3.5
            width: 18
            height: 14
            radius: 7
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            function updateFromX(mx) {
                var v = Math.max(0, Math.min(1, (mx - 9) / (sliderTrackArea.width - 18)))
                root.value = v
                root.valueEdited(v)
            }
            onPressed: function(mouse) { updateFromX(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
        }
    }
}
