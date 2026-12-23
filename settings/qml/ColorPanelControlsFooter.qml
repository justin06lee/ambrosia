// macOS 27.3 Golden Gate Color Panel controls footer with HDR Boost, Opacity, swatch grid, and actions (NSColorPanel-view-454x490).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 454
    implicitHeight: 490

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property real hdrBoost: 0.5
    property real opacityValue: 0.5
    property string hdrPercent: "100%"
    property string opacityPercent: "100%"
    property color currentColor: "#ffffff"
    property int selectedSwatch: -1
    signal eyedropperClicked()
    signal swatchSelected(int index)
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    // HDR Boost label
    Text {
        x: 20; y: 276
        text: "HDR Boost"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#d1d1d1" : "#262626"
        renderType: Text.QtRendering
    }

    // HDR Boost slider track + ticks + thumb
    Item {
        x: 20; y: 290; width: 356; height: 24

        Rectangle {
            x: 0; y: 10; width: parent.width; height: 4; radius: 2
            color: root.isDark ? "#393838" : "#e6e6e6"

            Rectangle {
                x: 0; y: 0
                width: Math.round(root.hdrBoost * (parent.width - 10)) + 5
                height: parent.height
                radius: 2
                color: root.isDark ? "#484646" : "#d5d5d5"
            }
        }

        Rectangle { x: 4; y: 17.5; width: 1.5; height: 1.5; radius: 0.75; color: root.isDark ? "#5a5959" : "#bdbdbd" }
        Rectangle { x: parent.width - 5.5; y: 17.5; width: 1.5; height: 1.5; radius: 0.75; color: root.isDark ? "#5a5959" : "#bdbdbd" }

        Rectangle {
            x: Math.round(root.hdrBoost * (parent.width - width))
            y: 3
            width: 10; height: 18; radius: 5
            color: "#ffffff"
            border.width: root.isDark ? 0 : 1
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setVal(mx) {
                root.hdrBoost = Math.max(0, Math.min(1, mx / width))
            }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }

    // HDR Boost percentage box
    Rectangle {
        x: 383; y: 290; width: 52; height: 24; radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.hdrPercent
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.isDark ? "#575757" : "#b8b8b8"
            renderType: Text.QtRendering
            onTextEdited: root.hdrPercent = text
        }
    }

    // Opacity label
    Text {
        x: 20; y: 322
        text: "Opacity"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.isDark ? "#d1d1d1" : "#262626"
        renderType: Text.QtRendering
    }

    // Opacity checkerboard capsule slider
    Item {
        x: 20; y: 336.5; width: 356; height: 23

        Canvas {
            id: opacityCanvas
            anchors.fill: parent
            property bool darkMode: root.isDark
            property real val: root.opacityValue
            onDarkModeChanged: requestPaint()
            onValChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var w = width, h = height, r = h / 2

                // Rounded capsule clip
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0.5)
                ctx.lineTo(w - r, 0.5)
                ctx.arcTo(w - 0.5, 0.5, w - 0.5, r, r - 0.5)
                ctx.arcTo(w - 0.5, h - 0.5, w - r, h - 0.5, r - 0.5)
                ctx.lineTo(r, h - 0.5)
                ctx.arcTo(0.5, h - 0.5, 0.5, r, r - 0.5)
                ctx.arcTo(0.5, 0.5, r, 0.5, r - 0.5)
                ctx.closePath()
                ctx.clip()

                var cA = root.isDark ? "#333333" : "#e5e5e5"
                var cB = "#ffffff"
                var cell = 7.5
                var rows = Math.ceil(h / cell) + 1
                var cols = Math.ceil(w / cell) + 1
                for (var row = 0; row < rows; ++row) {
                    for (var col = 0; col < cols; ++col) {
                        ctx.fillStyle = ((row + col) % 2 === (root.isDark ? 0 : 1)) ? cB : cA
                        ctx.fillRect(col * cell, row * cell, cell, cell)
                    }
                }
                ctx.restore()

                // Capsule hairline border
                ctx.strokeStyle = root.isDark ? "#1b1b1b" : "#cecece"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(r, 0.5)
                ctx.lineTo(w - r, 0.5)
                ctx.arcTo(w - 0.5, 0.5, w - 0.5, r, r - 0.5)
                ctx.arcTo(w - 0.5, h - 0.5, w - r, h - 0.5, r - 0.5)
                ctx.lineTo(r, h - 0.5)
                ctx.arcTo(0.5, h - 0.5, 0.5, r, r - 0.5)
                ctx.arcTo(0.5, 0.5, r, 0.5, r - 0.5)
                ctx.closePath()
                ctx.stroke()

                // Circular opacity thumb
                var cx = r + val * (w - h)
                var cy = h / 2
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 2.5
                ctx.beginPath()
                ctx.arc(cx, cy, 8.75, 0, Math.PI * 2)
                ctx.stroke()

                ctx.strokeStyle = root.isDark ? "#555555" : "#cccccc"
                ctx.lineWidth = 0.75
                ctx.beginPath()
                ctx.arc(cx, cy, 10.0, 0, Math.PI * 2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setVal(mx) {
                var r = height / 2
                root.opacityValue = Math.max(0, Math.min(1, (mx - r) / (width - height)))
            }
            onPressed: function(m) { setVal(m.x) }
            onPositionChanged: function(m) { if (pressed) setVal(m.x) }
        }
    }

    // Opacity percentage box
    Rectangle {
        x: 383; y: 336; width: 52; height: 24; radius: 6
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4; anchors.rightMargin: 4
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.opacityPercent
            font.family: Theme.uiFont
            font.pixelSize: 12
            color: root.isDark ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
            onTextEdited: root.opacityPercent = text
        }
    }

    // Horizontal divider
    Rectangle {
        x: 20; y: 370.5; width: 414; height: 1
        color: root.isDark ? "#3f3d3d" : "#e5e5e5"
    }

    // Active color well
    Rectangle {
        x: 20; y: 383; width: 32; height: 28; radius: 6
        color: root.currentColor
        border.width: root.isDark ? 0 : 1
        border.color: "#bdbdbd"
    }

    // Eyedropper button
    Canvas {
        id: eyedropperCanvas
        x: 27; y: 420; width: 18; height: 18
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var col = root.isDark ? "#8e8e8e" : "#6e6e6e"
            ctx.strokeStyle = col
            ctx.fillStyle = col
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            // Bulb
            ctx.beginPath()
            ctx.arc(14.0, 4.0, 2.6, 0, Math.PI * 2)
            ctx.fill()
            // Collar
            ctx.beginPath()
            ctx.moveTo(9.8, 5.2); ctx.lineTo(12.8, 8.2)
            ctx.stroke()
            // Glass stem
            ctx.beginPath()
            ctx.moveTo(11.0, 7.0)
            ctx.lineTo(4.5, 13.5)
            ctx.lineTo(2.5, 15.5)
            ctx.lineTo(4.5, 13.5)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(9.8, 5.8); ctx.lineTo(4.2, 11.4); ctx.lineTo(3.5, 14.5); ctx.lineTo(6.6, 13.8); ctx.lineTo(12.2, 8.2)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.eyedropperClicked()
        }
    }

    // 19x3 swatch grid
    Repeater {
        model: 57
        delegate: Rectangle {
            required property int index
            property int col: index % 19
            property int row: Math.floor(index / 19)
            x: 57 + col * 19
            y: 383 + row * 19
            width: 17; height: 17; radius: 4
            color: "transparent"
            border.width: 1
            border.color: root.selectedSwatch === index ? Theme.accent.bg : (root.isDark ? "#5a5959" : "#bdbdbd")

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.selectedSwatch = index
                    root.swatchSelected(index)
                }
            }
        }
    }

    // Cancel & OK buttons
    Rectangle {
        x: 290; y: 446; width: 66; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 368; y: 446; width: 66; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.isDark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted()
        }
    }
}
