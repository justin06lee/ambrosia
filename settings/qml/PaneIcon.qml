import QtQuick
import QtQuick.Effects
import Ambrosia
import Settings

// A pane's icon, as System Settings draws them: a rounded square in the
// pane's color, lit from above, with its glyph in white. 20 points in the
// sidebar and in a page's rows, 49 in a pane's header.
Item {
    id: icon

    property string glyph
    property string tint: "gray"
    property real size: Look.icon
    property color glyphColor: tint === "white" ? "#007aff" : "white"
    readonly property var colors: Look.tints[tint] ?? Look.tints.gray

    width: size
    height: size

    Rectangle {
        anchors.fill: parent
        radius: icon.size * 0.25
        gradient: Gradient {
            GradientStop { position: 0; color: icon.colors[0] }
            GradientStop { position: 1; color: icon.colors[1] }
        }
        // A black square keeps its edge on a dark sidebar; white squares keep a hairline rim in Light.
        border.width: (icon.tint === "black" && Theme.dark) || (icon.tint === "white" && !Theme.dark) ? 0.5 : 0
        border.color: icon.tint === "white" ? "#18000000" : "#33ffffff"
        layer.enabled: !Theme.dark && icon.size <= 32
        layer.effect: MultiEffect {
            shadowEnabled: true
            shadowColor: "#000000"
            shadowOpacity: 0.14
            shadowBlur: 0.18
            shadowVerticalOffset: 0.8
            blurMax: 4
        }
    }

    Glyph {
        anchors.centerIn: parent
        name: icon.glyph
        size: icon.size * 0.80
        color: icon.glyphColor
    }
}
