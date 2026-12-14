import QtQuick
import QtQuick.Shapes
import Mail

// Floating macOS 26.6.2 Liquid Glass toolbar capsule (36 pt tall, feathered drop shadow,
// pure #fafafa Light / #2a2928 Dark pill, subtle outer hairline + inner specular highlight).
Item {
    id: cap
    default property alias content: inner.data
    property real radius: height / 2
    height: 36

    Repeater {
        model: [
            { dy: 5, pad: 4, a: Look.dark ? 0.28 : 0.04 },
            { dy: 2, pad: 2, a: Look.dark ? 0.22 : 0.05 },
            { dy: 1, pad: 0, a: Look.dark ? 0.16 : 0.04 },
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

    Rectangle {
        anchors.fill: parent
        radius: cap.radius
        color: Look.capsuleFill
        border.width: 0.5
        border.color: Look.capsuleRim

        Rectangle {
            anchors.fill: parent
            anchors.margins: 1
            radius: Math.max(0, parent.radius - 1)
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#1affffff" : "#ddffffff"
        }

        Item {
            id: inner
            anchors.fill: parent
        }
    }
}
