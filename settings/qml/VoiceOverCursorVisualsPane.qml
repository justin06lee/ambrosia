// macOS 26 VoiceOver Utility Visuals Cursor tab pane (Visuals-CursorTab-Cursor_t0i0-546x370).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 546
    implicitHeight: 370

    property bool isDark: Theme.dark
    property bool showCursor: true
    property real magnification: 0.0
    property var moveByOptions: ["Word", "Sentence", "Line", "Paragraph"]
    property int moveByIndex: 0
    signal settingsEdited()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    // Show VoiceOver cursor checkbox
    Item {
        x: 191.5; y: 100.5; width: 170; height: 16

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: root.showCursor
                ? (root.isDark ? "#484848" : "#e2e2e2")
                : (root.isDark ? "#3d3d3d" : "#ebebeb")

            Canvas {
                id: showChk
                anchors.fill: parent
                visible: root.showCursor
                property bool darkMode: root.isDark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.isDark ? "#efefef" : "#222222"
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Show VoiceOver cursor"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.showCursor = !root.showCursor
                root.settingsEdited()
            }
        }
    }

    // Magnification slider
    Text {
        x: 20; y: 168.5; width: 235.5
        horizontalAlignment: Text.AlignRight
        text: "VoiceOver Cursor Magnification:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Item {
        id: magSlider
        x: 264; y: 167.5; width: 216; height: 19

        Rectangle {
            x: 0; y: 5; width: parent.width; height: 6; radius: 3
            color: root.isDark ? "#3d3d3d" : "#ebebeb"

            Rectangle {
                x: 0; y: 0
                width: Math.max(6, Math.min(parent.width, (parent.width - 20) * root.magnification + 10))
                height: 6; radius: 3
                color: root.isDark ? "#5d5d5d" : "#d0d0d0"
            }
        }

        Repeater {
            model: 14
            Rectangle {
                required property int index
                x: 9.2 + index * (196.0 / 13.0)
                y: 13.5
                width: 1.5; height: 1.5; radius: 0.75
                color: root.isDark ? "#5c5c5c" : "#bebebe"
            }
        }

        Rectangle {
            x: (parent.width - 20) * root.magnification
            y: 0; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.isDark ? 0 : 0.5
            border.color: "#e6e6e6"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function updatePos(mx) {
                root.magnification = Math.max(0, Math.min(1, (mx - 10) / (magSlider.width - 20)))
                root.settingsEdited()
            }
            onPressed: function(e) { updatePos(e.x) }
            onPositionChanged: function(e) { if (pressed) updatePos(e.x) }
        }
    }

    Text {
        x: 258; y: 193
        text: "Small"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fbfbfb" : "#060606"
        renderType: Text.QtRendering
    }

    Text {
        x: 435; y: 193; width: 51
        horizontalAlignment: Text.AlignRight
        text: "Large"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#fbfbfb" : "#060606"
        renderType: Text.QtRendering
    }

    // Move cursor by popup
    Text {
        x: 20; y: 249.5; width: 338
        horizontalAlignment: Text.AlignRight
        text: "When reading text, move VoiceOver cursor by:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 367; y: 245.5; width: 105; height: 24; radius: 6
        color: root.isDark ? "#363636" : "#efefef"

        Text {
            x: 12; width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: root.moveByOptions[root.moveByIndex] || ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e3e3e3" : "#262626"
            renderType: Text.QtRendering
        }

        Canvas {
            id: moveChev
            x: parent.width - 19; y: 4; width: 13; height: 16
            property bool darkMode: root.isDark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0)
                ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.moveByIndex = (root.moveByIndex + 1) % root.moveByOptions.length
                root.settingsEdited()
            }
        }
    }
}
