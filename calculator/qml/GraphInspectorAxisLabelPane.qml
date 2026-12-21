import QtQuick
import Ambrosia

// Grapher Axis Label Position / Rotation / Font inspector pane, pixel-matched
// to macOS 27.3 Grapher.app Inspector.nib (300×156 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real alongAxis: 0.0        // -0.2 .. 1.2
    property real perpendicular: 0.0    // -100 .. 100
    property real rotationDegrees: 360  // 0 .. 360

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color dialFill: dark ? "#353333" : "#ebebeb"
    readonly property color dialMark: dark ? "#eaeaea" : "#242424"

    implicitWidth: 300
    implicitHeight: 156

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider: Item {
        property real minValue: 0
        property real maxValue: 1
        property real value: 0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, (value - minValue) / (maxValue - minValue)))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        // Right (empty) track
        Rectangle {
            x: 0; y: 7; width: parent.width; height: 4; radius: 2
            color: root.trackEmpty
        }
        // Left (filled) track
        Rectangle {
            x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2
            color: root.trackFill
        }
        // Single center tick dot
        Rectangle {
            x: Math.round(parent.width / 2) - 1; y: 14; width: 2; height: 2; radius: 1
            color: root.tickColor
        }
        // Vertical pill thumb (10×17)
        Rectangle {
            x: parent.knobX; y: 0.5; width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 5) / Math.max(1, width - 10)))
                var nv = parent.minValue + f * (parent.maxValue - parent.minValue)
                parent.value = nv
                parent.moved(nv)
            }
            onPressed: function(m) { updateFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) updateFromX(m.x) }
        }
    }

    // Position rows
    Text { x: 18; y: 8; width: 52; height: 14; text: "Position:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 84; y: 8.5; width: 55; height: 13; text: "Along Axis"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider {
        x: 146; y: 8; width: 134
        minValue: -0.2; maxValue: 1.2; value: root.alongAxis
        onMoved: function(v) { root.alongAxis = v }
    }

    Text { x: 68; y: 34.5; width: 71; height: 13; text: "Perpendicular"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    TickedSlider {
        x: 146; y: 34; width: 134
        minValue: -100; maxValue: 100; value: root.perpendicular
        onMoved: function(v) { root.perpendicular = v }
    }

    // Rotation row
    Text { x: 18; y: 74; width: 55; height: 14; text: "Rotation:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 145; y: 69; width: 46; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: Math.round(root.rotationDegrees) + "°"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onEditingFinished: {
                var n = parseFloat(text.replace("°", ""))
                if (!isNaN(n)) root.rotationDegrees = Math.max(0, Math.min(360, n))
            }
        }
    }

    // Circular angle dial (20×20)
    Rectangle {
        id: dial
        x: 198; y: 71; width: 20; height: 20; radius: 10
        color: root.dialFill

        Item {
            anchors.fill: parent
            rotation: root.rotationDegrees % 360
            Rectangle {
                x: 9; y: 2.5; width: 2; height: 5; radius: 1
                color: root.dialMark
            }
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updateAngle(mx, my) {
                var a = Math.atan2(mx - 10, -(my - 10)) * 180 / Math.PI
                if (a < 0) a += 360
                root.rotationDegrees = Math.round(a)
            }
            onPressed: function(m) { updateAngle(m.x, m.y) }
            onPositionChanged: function(m) { if (pressed) updateAngle(m.x, m.y) }
        }
    }

    // Font row (custom font preview container hosted at 146,110 134×38)
    Text { x: 18; y: 122; width: 40; height: 14; text: "Font:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
}
