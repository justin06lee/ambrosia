import QtQuick
import QtQuick.Shapes
import Ambrosia
import Settings

// A floating macOS 26 Liquid Glass capsule on the toolbar:
// feathered drop shadow, vertical top/bottom Liquid Glass specular meniscus rim
// in Dark mode (#757373 top / #747271 bottom over #4a4747), and pure floating
// white pill (#fbfbfb with crisp #f2ffffff inner rim) in Light mode.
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
    readonly property color wellFill: Theme.dark ? "#494745" : "#fbfbfb"
    readonly property color rimTop: Theme.dark ? "#6c6a69" : "#15000000"
    readonly property color rimBot: Theme.dark ? "#6c6a69" : "#15000000"

    Repeater {
        model: Theme.dark
            ? [{ pad: 1.5, dy: 0.8, col: "#0a000000" }, { pad: 0.6, dy: 0.4, col: "#10000000" }]
            : [
                { pad: 6.5, dy: 3.5, col: "#02000000" },
                { pad: 4.5, dy: 2.5, col: "#02000000" },
                { pad: 2.6, dy: 1.5, col: "#03000000" },
                { pad: 1.1, dy: 0.6, col: "#03000000" }
            ]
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
                x1: capsule.width / 2
                y1: 0
                x2: capsule.width / 2
                y2: capsule.height
                GradientStop { position: 0.0; color: capsule.rimTop }
                GradientStop { position: 0.22; color: capsule.wellFill }
                GradientStop { position: 0.78; color: capsule.wellFill }
                GradientStop { position: 1.0; color: capsule.rimBot }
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
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#fafafa" }
            GradientStop { position: 0.65; color: "#fdfdfd" }
            GradientStop { position: 1.0; color: "#fcfcfc" }
        }
        border.width: 0.5
        border.color: capsule.rimTop
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: Math.max(0, capsule.cornerRadius - 0.5)
            color: "transparent"
            border.width: 0.75
            border.color: "#f2ffffff"
        }
    }

    Rectangle {
        visible: Theme.increaseContrast || Theme.showBorders
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: "transparent"
        border.width: 1
        border.color: Theme.dark ? "#9a9a9a" : "#444444"
    }

    Row {
        id: row
        height: parent.height
    }
}
