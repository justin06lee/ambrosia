import QtQuick
import Ambrosia

// AppKit Color Well Swatch Palette Popover (AppKit.framework/NSColorPopover.nib, 244x436).
// Pixel-matched against macOS 27.3 Golden Gate AppKit.framework in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 244
    implicitHeight: 436
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    signal colorPicked(color value)
    signal showColorsClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color ctrlFill: dk ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dk ? "#444242" : "#dadada"

    readonly property var paletteRows: [
        ["#ffffff","#ffffff","#ebebeb","#d6d6d6","#c0c0c0","#aaaaaa","#929292","#7a7a7a","#606060","#444444","#232323","#000000"],
        ["#00364a","#001e57","#11053b","#2e073e","#3c081b","#5c0700","#5a1c00","#583400","#553d00","#666100","#4f5503","#263e0f"],
        ["#004d65","#002e7a","#1a0a53","#450e59","#561029","#831100","#7c2a00","#7a4a00","#785700","#8d8600","#6f7608","#38571a"],
        ["#006d8f","#0042aa","#2c1376","#61177c","#791a3e","#b51a00","#ad3e00","#a96800","#a77b00","#c4bc00","#9aa60e","#4f7a28"],
        ["#008cb4","#0056d6","#371a94","#7b219f","#9a244f","#e32400","#d95000","#d58400","#d29d00","#f5ec00","#c3d117","#669c35"],
        ["#00a3d7","#0061ff","#4d22b3","#9929bd","#b92d5d","#ff4013","#ff6a00","#ffaa00","#fec700","#fffc41","#d9eb37","#77bb41"],
        ["#00c7fc","#3a88fe","#5e30eb","#be38f3","#e63b7a","#ff6251","#ff8647","#ffb43f","#fecb3e","#fff76b","#e4ef65","#96d35f"],
        ["#53d5fd","#74a7fe","#874efe","#d357fe","#ed719e","#ff8c82","#ffa57d","#ffc677","#ffd877","#fff995","#ebf38f","#b1dd8c"],
        ["#94e3fe","#a8c6fe","#b18cfe","#e392fe","#f4a4c0","#ffb5af","#ffc4ab","#ffd9a8","#ffe4a8","#fffbb9","#f2f7b7","#cce8b5"],
        ["#caf0fe","#d4e3fe","#d9cafe","#f1c9fe","#f9d3e0","#ffdad8","#ffe2d6","#ffecd5","#fff2d5","#fefcdd","#f8fadb","#e0edd4"]
    ]

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component SwatchMatrix: Canvas {
        x: 14
        width: 216
        height: 180
        property bool isDark: root.dk
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()
            ctx.beginPath()
            ctx.roundedRect(0, 0, width, height, 6, 6)
            ctx.clip()

            for (var r = 0; r < 10; r++) {
                var row = root.paletteRows[r]
                for (var c = 0; c < 12; c++) {
                    ctx.fillStyle = row[c]
                    ctx.fillRect(c * 18, r * 18, 18, 18)
                }
            }

            // Red "no color" diagonal slash in top-left swatch (0, 0)
            ctx.strokeStyle = isDark ? "#ff5659" : "#ff4d51"
            ctx.lineWidth = 1.5
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(3.25, 14.25)
            ctx.lineTo(14.25, 3.25)
            ctx.stroke()

            ctx.restore()

            // Subtle inner perimeter rim
            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.35)" : "rgba(0,0,0,0.16)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 5.5, 5.5)
            ctx.stroke()
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: function(mouse) {
                var c = Math.max(0, Math.min(11, Math.floor(mouse.x / 18)))
                var r = Math.max(0, Math.min(9, Math.floor(mouse.y / 18)))
                root.colorPicked(root.paletteRows[r][c])
            }
        }
    }

    SwatchMatrix { y: 14 }
    SwatchMatrix { y: 208 }

    // Show Colors… (75, 402, 94.5x20)
    Rectangle {
        x: 75
        y: 402
        width: 94.5
        height: 20
        radius: 5
        color: showMa.pressed ? root.ctrlPressed : root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Show Colors..."
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ opsz: 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: showMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showColorsClicked()
        }
    }
}
