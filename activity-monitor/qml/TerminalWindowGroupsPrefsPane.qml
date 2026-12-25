import QtQuick
import Ambrosia

// macOS 27.3 Terminal.app Preferences -> Window Groups pane
// (TTAppPreferences.nib -> Window Groups tab, 667x511).
Item {
    id: root
    implicitWidth: 667
    implicitHeight: 511

    property bool dark: Theme.dark
    signal removeClicked()
    signal actionsClicked()
    signal helpClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color textControl: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color sqBorder: dark ? "#5b5959" : "#b4b4b4"
    readonly property color sqSeam: dark ? "#848383" : "#b4b4b4"
    readonly property color sqTop: dark ? "#454343" : "#fafafa"
    readonly property color sqBot: dark ? "#3f3d3d" : "#f5f5f5"
    readonly property color sqInk: dark ? "#e3e2e2" : "#2a2a2a"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20; y: 20; width: 627; height: 32
        text: "A window group is a configuration of one or more Terminal windows. Use the “Save Windows as Group…” item in the Window menu to save a new one."
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Alternating zebra table well (627x396, rowHeight=19)
    Rectangle {
        x: 20; y: 60; width: 627; height: 396
        color: root.tableBorder
        Item {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            clip: true
            Repeater {
                model: 21
                Rectangle {
                    x: 0; y: index * 19; width: parent.width; height: 19
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                }
            }
        }
    }

    // SmallSquare Remove (-) + Action (...) joined bar at (20,465) 57x20
    Rectangle {
        x: 20; y: 465; width: 57; height: 20
        color: root.sqBorder
        Rectangle {
            x: 1; y: 1; width: parent.width - 2; height: parent.height - 2
            gradient: Gradient {
                GradientStop { position: 0.00; color: root.dark ? "#454343" : "#fafafa" }
                GradientStop { position: 0.14; color: root.dark ? "#444242" : "#fafafa" }
                GradientStop { position: 0.30; color: root.dark ? "#434141" : "#f9f9f9" }
                GradientStop { position: 0.50; color: root.dark ? "#413f3f" : "#f7f7f7" }
                GradientStop { position: 0.72; color: root.dark ? "#3f3e3e" : "#f6f6f6" }
                GradientStop { position: 1.00; color: root.dark ? "#3f3d3d" : "#f5f5f5" }
            }
        }
        // Center seam at x=41 (local x=21)
        Rectangle {
            x: 21; y: 1; width: 1; height: 18
            color: root.sqSeam
        }
        // Minus glyph centered in left 22pt button
        Rectangle {
            x: 6.5; y: 9.5; width: 9; height: 1
            color: root.sqInk
        }
        // Action circle-with-3-dots + down chevron in right 36pt popup
        Canvas {
            x: 22; y: 1; width: 34; height: 18
            property color ink: root.sqInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.fillStyle = ink
                // Circle outline centered at (11.5, 9)
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.arc(11.5, 9, 5.8, 0, Math.PI * 2)
                ctx.stroke()
                // 3 horizontal dots
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(11.5 + i * 2.7, 9, 0.85, 0, Math.PI * 2)
                    ctx.fill()
                }
                // Down chevron at x=25..30
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(24.5, 7.6)
                ctx.lineTo(27.2, 10.4)
                ctx.lineTo(29.9, 7.6)
                ctx.stroke()
            }
        }
        MouseArea {
            x: 0; y: 0; width: 22; height: 20
            onClicked: root.removeClicked()
        }
        MouseArea {
            x: 22; y: 0; width: 35; height: 20
            onClicked: root.actionsClicked()
        }
    }

    // Help (?) circular button
    Rectangle {
        x: 623; y: 467; width: 24; height: 24; radius: 12
        color: helpMa.pressed ? root.btnPressed : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.textControl
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }
}
