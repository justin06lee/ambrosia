import QtQuick
import QtQuick.Shapes
import Ambrosia
import Notes

// A floating macOS 26.6.2 Liquid Glass capsule on the toolbar:
// smooth multi-ring soft drop shadow, 1 pt 45-degree diagonal Liquid Glass
// specular rim in Dark mode, and pure floating white pill with delicate
// outer hairline in Light mode.
Item {
    id: capsule

    default property alias content: row.data

    implicitWidth: row.implicitWidth
    implicitHeight: Look.control

    readonly property real cornerRadius: Math.min(width, height) / 2
    readonly property string pillPath: {
        const w = width, h = height, r = cornerRadius;
        if (w <= 0 || h <= 0)
            return "";
        if (Math.abs(w - h) < 0.5)
            return `M ${r} 0 A ${r} ${r} 0 1 1 ${r} ${h} A ${r} ${r} 0 1 1 ${r} 0 Z`;
        return `M ${r} 0 H ${w - r} A ${r} ${r} 0 0 1 ${w} ${r} V ${h - r} A ${r} ${r} 0 0 1 ${w - r} ${h} H ${r} A ${r} ${r} 0 0 1 0 ${h - r} V ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
    }

    // Feathered 4-layer floating Liquid Glass drop shadow (works identically on GPU & offscreen).
    Repeater {
        model: Look.dark
            ? [{ pad: 4.5, dy: 2.0, col: "#0c000000" }, { pad: 3.0, dy: 1.5, col: "#12000000" }, { pad: 1.5, dy: 1.0, col: "#1c000000" }]
            : [{ pad: 5.5, dy: 2.5, col: "#03000000" }, { pad: 3.5, dy: 1.8, col: "#04000000" }, { pad: 2.0, dy: 1.2, col: "#05000000" }, { pad: 0.8, dy: 0.5, col: "#06000000" }]
        Rectangle {
            required property var modelData
            x: -modelData.pad
            y: -modelData.pad + modelData.dy
            width: capsule.width + modelData.pad * 2
            height: capsule.height + modelData.pad * 2
            radius: Math.min(width, height) / 2
            color: modelData.col
        }
    }

    // Dark mode: 45-degree diagonal Liquid Glass specular rim + dark glass well.
    Shape {
        visible: Look.dark && capsule.pillPath !== ""
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: capsule.height
                GradientStop { position: 0.0; color: Look.capsuleRim }
                GradientStop { position: 0.36; color: Look.capsule }
                GradientStop { position: 0.64; color: Look.capsule }
                GradientStop { position: 1.0; color: Look.capsuleRim }
            }
            PathSvg { path: capsule.pillPath }
        }
    }
    Rectangle {
        visible: Look.dark
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, capsule.cornerRadius - 1)
        color: Look.capsule
    }

    // Light mode: crisp floating white Liquid Glass pill with whisper-thin hairline
    // and bright inner rim (matched to macOS 26.6.2 Notes).
    Rectangle {
        visible: !Look.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: Look.capsule
        border.width: 0.5
        border.color: Look.capsuleRim
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: Math.max(0, capsule.cornerRadius - 0.5)
            color: "transparent"
            border.width: 1
            border.color: "#ddffffff"
        }
    }

    Rectangle {
        visible: Theme.increaseContrast || Theme.showBorders
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: "transparent"
        border.width: 1
        border.color: Look.dark ? "#9a9a9a" : "#444444"
    }

    Row {
        id: row
        height: parent.height
    }
}
