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

    // Feathered drop shadow (subtle in Dark, whisper-light in Light to match macOS 27.3).
    Repeater {
        model: Look.dark
            ? [{ pad: 1.5, dy: 0.8, col: "#0a000000" }, { pad: 0.6, dy: 0.4, col: "#10000000" }]
            : []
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

    // Dark mode: crisp macOS 27.3 dark glass well with subtle vertical sheen & dark outer bezel.
    Rectangle {
        visible: Look.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#494846" }
            GradientStop { position: 0.25; color: "#444443" }
            GradientStop { position: 0.85; color: "#434341" }
            GradientStop { position: 1.0; color: "#464543" }
        }
        border.width: 0.75
        border.color: Look.capsuleRim
    }

    // Light mode: crisp floating frosted Liquid Glass pill with hairline rim
    // (matched to macOS 27.3 Notes).
    Rectangle {
        visible: !Look.dark
        anchors.fill: parent
        radius: capsule.cornerRadius
        color: Look.capsule
        border.width: 0.75
        border.color: Look.capsuleRim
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
