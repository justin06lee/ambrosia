import QtQuick
import QtQuick.Shapes
import Ambrosia
import Notes

// A floating macOS 27.3 Liquid Glass capsule on the toolbar:
// active windows show a crisp floating pill with delicate 0.5 pt outer hairline
// and soft drop shadow; inactive windows drop to a flat #f2f2f2 / #414140 pill
// with a 0.5 pt outer hairline outside the 36 pt bounds.
Item {
    id: capsule

    default property alias content: row.data
    property bool front: true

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

    // Feathered drop shadow (active windows only; inactive macOS 27.3 capsules are flat).
    Repeater {
        model: !capsule.front ? [] : (Look.dark
            ? [{ pad: 1.5, dy: 0.8, col: "#0a000000" }, { pad: 0.6, dy: 0.4, col: "#10000000" }]
            : [{ pad: 2.0, dy: 1.5, col: "#07000000" }, { pad: 1.0, dy: 0.75, col: "#0a000000" }])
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

    // 0.5 pt outer hairline drawn outside the 36 pt capsule bounds (macOS 27.3).
    Rectangle {
        x: -0.5
        y: -0.5
        width: capsule.width + 1
        height: capsule.height + 1
        radius: Math.min(width, height) / 2
        color: "transparent"
        border.width: 0.5
        border.color: Look.borders
            ? (Look.dark ? "#9c9b9b" : "#8c8c8c")
            : (Look.dark ? "#1c1a1a" : (capsule.front ? "#1a000000" : "#dadada"))
    }

    // Dark mode active: subtle vertical Liquid Glass sheen; inactive: flat #414140.
    Rectangle {
        visible: Look.dark && capsule.front
        anchors.fill: parent
        radius: capsule.cornerRadius
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#494846" }
            GradientStop { position: 0.25; color: "#444443" }
            GradientStop { position: 0.85; color: "#434341" }
            GradientStop { position: 1.0; color: "#464543" }
        }
    }
    Rectangle {
        visible: Look.dark && !capsule.front
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: "#414140"
    }

    // Light mode: crisp floating frosted pill (active #fcfcfc, inactive #f2f2f2).
    Rectangle {
        visible: !Look.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: capsule.front ? "#fcfcfc" : Look.capsule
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
