import QtQuick
import QtQuick.Shapes
import Ambrosia
import Mail

// Floating macOS 26.6.2 Liquid Glass toolbar capsule (36 pt tall, feathered drop shadow,
// pure #fafafa Light / #2a2928 Dark pill, subtle outer hairline + inner specular highlight).
Item {
    id: cap
    default property alias content: inner.data
    property real radius: height / 2
    height: 36

    readonly property string pillPath: {
        const w = width, h = height, r = Math.min(radius, w / 2, h / 2);
        if (w <= 0 || h <= 0)
            return "";
        if (Math.abs(w - h) < 0.5)
            return `M ${r} 0 A ${r} ${r} 0 1 1 ${r} ${h} A ${r} ${r} 0 1 1 ${r} 0 Z`;
        return `M ${r} 0 H ${w - r} A ${r} ${r} 0 0 1 ${w} ${r} V ${h - r} A ${r} ${r} 0 0 1 ${w - r} ${h} H ${r} A ${r} ${r} 0 0 1 0 ${h - r} V ${r} A ${r} ${r} 0 0 1 ${r} 0 Z`;
    }

    Repeater {
        model: [
            { dy: 2.2, pad: 3.5, a: Look.dark ? 0.12 : 0.015 },
            { dy: 1.2, pad: 2.0, a: Look.dark ? 0.14 : 0.020 },
            { dy: 0.5, pad: 0.8, a: Look.dark ? 0.16 : 0.025 },
        ]
        Rectangle {
            required property var modelData
            x: -modelData.pad
            y: modelData.dy - modelData.pad
            width: cap.width + 2 * modelData.pad
            height: cap.height + 2 * modelData.pad
            radius: cap.radius + modelData.pad
            color: Qt.rgba(0, 0, 0, modelData.a)
        }
    }

    // Dark mode: vertical Liquid Glass specular meniscus rim + translucent dark well.
    Shape {
        visible: Look.dark && cap.pillPath !== ""
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1
            fillGradient: LinearGradient {
                x1: 0
                y1: 0
                x2: 0
                y2: cap.height
                GradientStop { position: 0.0; color: "#605f5e" }
                GradientStop { position: 0.36; color: Look.capsuleFill }
                GradientStop { position: 0.64; color: Look.capsuleFill }
                GradientStop { position: 1.0; color: "#747372" }
            }
            PathSvg { path: cap.pillPath }
        }
    }
    Rectangle {
        visible: Look.dark
        anchors.fill: parent
        anchors.margins: 1
        radius: Math.max(0, cap.radius - 1)
        color: Look.capsuleFill
    }

    Rectangle {
        visible: !Look.dark
        anchors.fill: parent
        radius: cap.radius
        color: Look.capsuleFill
        border.width: 0.5
        border.color: Look.capsuleRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: Math.max(0, parent.radius - 0.5)
            color: "transparent"
            border.width: 1
            border.color: "#ddffffff"
        }
    }

    Rectangle {
        visible: Theme.increaseContrast || Theme.showBorders
        anchors.fill: parent
        radius: cap.radius
        color: "transparent"
        border.width: 1
        border.color: Look.dark ? "#9a9a9a" : "#444444"
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
