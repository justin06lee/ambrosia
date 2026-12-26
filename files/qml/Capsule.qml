import QtQuick
import QtQuick.Shapes
import Ambrosia

// One of the toolbar's floating Liquid Glass capsules (macOS 26 Finder):
// feathered drop shadow, vertical top/bottom Liquid Glass specular meniscus rim
// in Dark mode (#757373 top / #747271 bottom over #4a4747), and pure floating
// white pill (#fbfbfb with crisp #ffffff inner rim) in Light mode.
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
    readonly property color wellFill: Theme.dark ? "#464543" : "#fdfdfd"
    readonly property color rimTop: Theme.dark ? "#8c8a88" : "#11000000"
    readonly property color rimBot: Theme.dark ? "#767472" : "#11000000"

    Repeater {
        model: Theme.dark
            ? [{ pad: 1.5, dy: 0.8, col: "#0a000000" }, { pad: 0.6, dy: 0.4, col: "#10000000" }]
            : [{ pad: 3.5, dy: 2.0, col: "#03000000" }]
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
        anchors.margins: 0.75
        radius: Math.max(0, capsule.cornerRadius - 0.75)
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#4f4e4c" }
            GradientStop { position: 0.14; color: "#464543" }
            GradientStop { position: 0.84; color: "#444341" }
            GradientStop { position: 1.0; color: "#4b4a48" }
        }
    }

    Rectangle {
        visible: !Theme.dark
        x: -0.5
        y: -0.5
        width: capsule.width + 1
        height: capsule.height + 1
        radius: capsule.cornerRadius + 0.5
        color: capsule.rimTop
    }
    Rectangle {
        visible: !Theme.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: "#ffffff"
        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(0, capsule.cornerRadius - 1)
            color: capsule.wellFill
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
        x: capsule.padding
        height: parent.height
    }
}
