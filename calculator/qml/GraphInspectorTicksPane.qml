import QtQuick
import Ambrosia

// Grapher Axis Ticks Spacing & Width inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×109 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real spacing: 1.0          // 0.7 .. 2.0
    property real majorWidth: 4.0       // 0 .. 16
    property real minorWidth: 4.0       // 0 .. 16
    property string majorWidthText: "12.3"
    property string minorWidthText: "12.3"
    property int tickPlacement: -1      // 0: inside, 1: center, 2: outside

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color matBorder: dark ? "#5b5959" : "#afafaf"
    readonly property color matDivider: dark ? "#848383" : "#afafaf"

    implicitWidth: 300
    implicitHeight: 109

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider5: Item {
        property real value: 4.0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, value / 16.0))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 5
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / 4.0) - 1
                y: 14
                width: 2; height: 2; radius: 1
                color: root.tickColor
            }
        }

        Rectangle {
            x: parent.knobX; y: 0.5; width: 10; height: 17; radius: 5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 5) / Math.max(1, width - 10)))
                parent.value = f * 16.0
                parent.moved(parent.value)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    // Spacing row (regular unticked slider)
    Text { x: 18; y: 7; width: 52; height: 14; text: "Spacing:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Item {
        id: spacingSlider
        x: 89; y: 6; width: 191; height: 16
        readonly property real frac: Math.max(0, Math.min(1, (root.spacing - 0.7) / 1.3))
        readonly property real knobX: Math.round(frac * (width - 20))

        Rectangle { x: 0; y: 5; width: parent.width; height: 6; radius: 3; color: root.trackEmpty }
        Rectangle { x: 0; y: 5; width: Math.max(6, parent.knobX + 10); height: 6; radius: 3; color: root.trackFill }
        Rectangle {
            x: parent.knobX; y: 0.5; width: 20; height: 15; radius: 7.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 10) / Math.max(1, width - 20)))
                root.spacing = 0.7 + f * 1.3
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    // Ticks: Major Width row
    Text { x: 18; y: 32; width: 40; height: 14; text: "Ticks:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 87; y: 32; width: 71; height: 14; text: "Major Width:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 163; y: 27; width: 35; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            text: root.majorWidthText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.majorWidthText = text
        }
    }
    TickedSlider5 {
        x: 205; y: 30; width: 75
        value: root.majorWidth
        onMoved: function(v) { root.majorWidth = v }
    }

    // Minor Width row
    Text { x: 86.5; y: 60; width: 71.5; height: 14; text: "Minor Width:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 163; y: 55; width: 35; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            text: root.minorWidthText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            horizontalAlignment: TextInput.AlignRight
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.minorWidthText = text
        }
    }
    TickedSlider5 {
        x: 205; y: 58; width: 75
        value: root.minorWidth
        onMoved: function(v) { root.minorWidth = v }
    }

    // 3-cell SmallSquare placement matrix (129,84 151×19)
    Rectangle {
        x: 129; y: 84; width: 151; height: 19
        color: root.matBorder

        Rectangle {
            x: 1; y: 1; width: 149; height: 17
            gradient: Gradient {
                GradientStop { position: 0.00; color: root.dark ? "#3b3939" : "#e3e3e3" }
                GradientStop { position: 0.25; color: root.dark ? "#3d3b3b" : "#eaeaea" }
                GradientStop { position: 0.50; color: root.dark ? "#403e3e" : "#f0f0f0" }
                GradientStop { position: 0.75; color: root.dark ? "#424040" : "#f4f4f4" }
                GradientStop { position: 1.00; color: root.dark ? "#444242" : "#f7f7f7" }
            }
        }

        Rectangle { x: 50; y: 1; width: 1; height: 17; color: root.matDivider }
        Rectangle { x: 100; y: 1; width: 1; height: 17; color: root.matDivider }

        Row {
            anchors.fill: parent
            Repeater {
                model: 3
                MouseArea {
                    required property int index
                    width: index === 2 ? 51 : 50
                    height: 19
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.tickPlacement = index
                }
            }
        }
    }
}
