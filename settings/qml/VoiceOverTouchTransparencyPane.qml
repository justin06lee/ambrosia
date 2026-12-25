// macOS 27.3 VoiceOver Utility Visuals Touch Background Transparency tab pane (Visuals-TouchTab.nib, 546×342).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 342

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property real transparency: 0.402
    signal transparencyEdited(real value)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 20; y: 153.5; width: 221.5
        horizontalAlignment: Text.AlignRight
        text: "Background Transparency:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Item {
        id: slider
        x: 250; y: 152.5; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.dark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.transparency + 10))
                height: 6; radius: 3
                color: root.dark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 21
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 20.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.dark ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.transparency
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                var v = Math.max(0, Math.min(1, (mx - 10) / (slider.width - 20)))
                root.transparency = v
                root.transparencyEdited(v)
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 245.5; y: 178
        text: "0%"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 430; y: 178; width: 50
        horizontalAlignment: Text.AlignRight
        text: "100%"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }
}
