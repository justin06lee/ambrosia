import QtQuick
import QtQuick.Shapes
import Ambrosia
import ActivityMonitor

// A floating macOS 26.6.2 Liquid Glass capsule on the toolbar:
// feathered drop shadow, 1 pt 45-degree diagonal Liquid Glass specular rim
// in Dark mode, and pure floating white pill with whisper-thin hairline in Light mode.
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

    Repeater {
        model: Look.dark
            ? [{ pad: 1.5, dy: 0.8, col: "#0a000000" }, { pad: 0.6, dy: 0.4, col: "#10000000" }]
            : [{ pad: 1.0, dy: 0.5, col: "#08000000" }, { pad: 0.5, dy: 0.25, col: "#0c000000" }]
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
                GradientStop { position: 0.34; color: Look.capsule }
                GradientStop { position: 0.68; color: Look.capsule }
                GradientStop { position: 1.0; color: Look.capsuleRimBottom }
            }
            PathSvg { path: capsule.pillPath }
        }
    }
    Rectangle {
        visible: Look.dark
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, capsule.cornerRadius - 1)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#5a5a57" }
            GradientStop { position: 0.14; color: "#52514f" }
            GradientStop { position: 0.84; color: "#51504d" }
            GradientStop { position: 1.0; color: "#585655" }
        }
    }

    Shape {
        visible: !Look.dark && capsule.pillPath !== ""
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: capsule.height
                GradientStop { position: 0.0; color: "#ffffff" }
                GradientStop { position: 0.28; color: "#d4d4d4" }
                GradientStop { position: 0.72; color: "#d4d4d4" }
                GradientStop { position: 1.0; color: "#ffffff" }
            }
            PathSvg { path: capsule.pillPath }
        }
    }
    Rectangle {
        visible: !Look.dark
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, capsule.cornerRadius - 1)
        color: Look.capsule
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
