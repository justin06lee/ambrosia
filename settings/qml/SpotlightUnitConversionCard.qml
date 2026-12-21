// macOS 27.3 Spotlight Unit Conversion preview card (Spotlight).
// Pixel-matched against macOS 27.3 SPConversionPreview+Legacy-view-376x355 (376×355 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 376
    implicitHeight: 355
    width: implicitWidth
    height: implicitHeight

    property string sourceText: "350 meters"
    property string resultText: "0.35 kilometers"
    property var conversions: [
        { value: "382.77", unit: "yards" },
        { value: "382.77", unit: "yards" },
        { value: "382.77", unit: "yards" },
        { value: "382.77", unit: "yards" }
    ]

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryColor: dark ? "#fafafa" : "#060606"
    readonly property color secondaryColor: dark ? "#d2d2d2" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 117
        y: 44
        text: root.sourceText
        color: root.secondaryColor
        font.family: Theme.uiFont
        font.pixelSize: 20
    }

    Text {
        x: 117
        y: 71
        text: root.resultText
        color: root.primaryColor
        font.family: Theme.uiFont
        font.pixelSize: 34
    }

    Repeater {
        model: root.conversions
        Item {
            x: 0
            y: 204 + index * 26
            width: root.width
            height: 24

            Text {
                x: 80
                y: 0
                width: 105
                horizontalAlignment: Text.AlignRight
                text: modelData.value
                color: root.primaryColor
                font.family: Theme.uiFont
                font.pixelSize: 18
            }

            Text {
                x: 204
                y: 0
                text: modelData.unit
                color: root.secondaryColor
                font.family: Theme.uiFont
                font.pixelSize: 18
            }
        }
    }
}
