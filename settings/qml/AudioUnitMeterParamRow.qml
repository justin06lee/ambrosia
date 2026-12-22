import QtQuick
import Ambrosia 1.0

// macOS 27.3 CoreAudioKit.framework AUGenericViewMeterParameterCell.nib (414x46)
// Audio Unit level meter parameter row with min, value, and unit readouts.
Item {
    id: root
    implicitWidth: 414
    implicitHeight: 46
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string parameterName: "Label"
    property string minLabel: "Label"
    property string valueText: "Label"
    property string unitText: "Label"
    property real level: 0.0

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 0
        y: 7
        width: 414
        height: 16
        text: root.parameterName
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        elide: Text.ElideRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 0
        y: 30
        width: 21
        height: 16
        text: root.minLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        clip: true
        verticalAlignment: Text.AlignVCenter
    }

    // Meter host region (28, 28, 306x18) - transparent when level == 0 (matching nib)
    Item {
        x: 28
        y: 28
        width: 306
        height: 18

        Rectangle {
            visible: root.level > 0.001
            x: 0
            y: 5
            width: parent.width * Math.max(0, Math.min(1, root.level))
            height: 8
            radius: 2
            color: "#34c759"
        }
    }

    Text {
        x: 336
        y: 30
        width: 37
        height: 16
        text: root.valueText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 379
        y: 30
        width: 37
        height: 16
        text: root.unitText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }
}
