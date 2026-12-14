import QtQuick
import QtQuick.Shapes
import Ambrosia

// One of the toolbar's floating Liquid Glass capsules (macOS 26/27 Finder):
// feathered drop shadow, 1 pt 45-degree diagonal Liquid Glass specular rim
// in Dark mode, and pure floating white pill with whisper-thin hairline in Light mode.
Item {
    id: capsule

    default property alias content: row.data
    property real padding: 0

    implicitWidth: row.implicitWidth + 2 * padding
    implicitHeight: Finder.control

    readonly property real cornerRadius: Math.min(width, height) / 2
    readonly property string pillPath: {
        const w = width, h = height, r = cornerRadius;
        if (w <= 0 || h <= 0)
            return "";
        if (Math.abs(w - h) < 0.5)
            return `M ${r} 0 A ${r} ${r} 0 1 1 ${r} ${h} A ${r} ${r} 0 1 1 ${r} 0 Z`;
        return `M ${r} 0 H ${w - r} A ${r} ${r} 0 0 1 ${w} ${r} V ${h - r} A ${r} ${r} 0 0 1 ${w - r} ${h} H ${r} A ${r} ${r} 0 0 1 0 ${h - r} V ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
    }
    readonly property color wellFill: Theme.dark ? "#2f2f2e" : "#fafafa"
    readonly property color rimPeak: Theme.dark ? "#5d5d59" : "#11000000"

    Repeater {
        model: Theme.dark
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

    Shape {
        visible: Theme.dark && capsule.pillPath !== ""
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: capsule.width
                y2: capsule.height
                GradientStop { position: 0.0; color: capsule.rimPeak }
                GradientStop { position: 0.42; color: capsule.wellFill }
                GradientStop { position: 0.58; color: capsule.wellFill }
                GradientStop { position: 1.0; color: capsule.rimPeak }
            }
            PathSvg { path: capsule.pillPath }
        }
    }
    Rectangle {
        visible: Theme.dark
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, capsule.cornerRadius - 1)
        color: capsule.wellFill
    }

    Rectangle {
        visible: !Theme.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: capsule.wellFill
        border.width: 0.5
        border.color: capsule.rimPeak
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: Math.max(0, capsule.cornerRadius - 0.5)
            color: "transparent"
            border.width: 1
            border.color: "#ddffffff"
        }
    }

    Row {
        id: row
        x: capsule.padding
        height: parent.height
    }
}
