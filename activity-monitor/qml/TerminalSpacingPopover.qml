import QtQuick
import Ambrosia

// Terminal Character & Line Spacing popover, pixel-matched to macOS 27.3
// Terminal.app TTAppPreferences.nib (278×130 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property real characterSpacing: 1.0 // 0.5 .. 1.5
    property real lineSpacing: 1.0      // 0.5 .. 1.5
    property string characterSpacingText: ""
    property string lineSpacingText: ""

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color tickColor: dark ? "#545353" : "#c5c5c5"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 278
    implicitHeight: 130

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component TickedSlider3: Item {
        property real value: 1.0
        signal moved(real v)
        readonly property real frac: Math.max(0, Math.min(1, (value - 0.5) / 1.0))
        readonly property real knobX: Math.round(frac * (width - 10))
        height: 18

        Rectangle { x: 0; y: 7; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 7; width: Math.max(4, parent.knobX + 5); height: 4; radius: 2; color: root.trackFill }

        Repeater {
            model: 3
            Rectangle {
                required property int index
                x: Math.round(5 + index * (parent.width - 10) / 2.0) - 1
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
                parent.value = 0.5 + f
                parent.moved(parent.value)
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    Text { x: 6; y: 20; width: 112; height: 14; text: "Character Spacing"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    TickedSlider3 { x: 8; y: 42; width: 200; value: root.characterSpacing; onMoved: function(v) { root.characterSpacing = v } }
    Rectangle {
        x: 215; y: 37; width: 56; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.characterSpacingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.characterSpacingText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }

    Text { x: 6; y: 68; width: 82; height: 14; text: "Line Spacing"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 11 }) }
    TickedSlider3 { x: 8; y: 90; width: 200; value: root.lineSpacing; onMoved: function(v) { root.lineSpacing = v } }
    Rectangle {
        x: 215; y: 87; width: 56; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.lineSpacingText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.lineSpacingText = text
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 11 })
        }
    }
}
