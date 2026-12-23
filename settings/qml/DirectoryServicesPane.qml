import QtQuick
import Ambrosia

// Directory Utility Services configuration pane, pixel-matched to macOS 27.3
// Directory Utility.app MainWindow.nib (809×549 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 809
    implicitHeight: 549
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var services: []

    signal editClicked()
    signal helpClicked()
    signal applyClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color headerInk: dark ? "#ffffff" : "#2c2c2c"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSep: dark ? "#444444" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"

    // Services table (36,23 737×426)
    Rectangle {
        x: 36; y: 23; width: 737; height: 426
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 20pt row stripes clipped strictly inside 1pt border
        Item {
            x: 1; y: 29.5; width: 735; height: 395.5; clip: true
            Repeater {
                model: 20
                Rectangle {
                    required property int index
                    x: 0
                    y: index === 0 ? 0 : (19.5 + (index - 1) * 20)
                    width: 735
                    height: index === 0 ? 19.5 : 20
                    color: index % 2 === 0 ? root.rowEven : root.rowOdd
                }
            }
        }

        // Header bar (27pt tall inside border)
        Rectangle {
            x: 1; y: 1; width: 735; height: 27; color: root.headerBg
            Text { x: 10; y: 0; height: 27; text: "Enable"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
            Rectangle { x: 55; y: 6; width: 1; height: 16; color: root.headerSep }
            Text { x: 61; y: 0; height: 27; text: "Service"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
            Rectangle { x: 336; y: 6; width: 1; height: 16; color: root.headerSep }
            Text { x: 342; y: 0; height: 27; text: "Version"; color: root.headerInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
            Rectangle { x: 705; y: 6; width: 1; height: 16; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 735; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 735; height: 0.5; color: root.dark ? "#323232" : "#e8e8e8" }
    }

    // Square edit pencil button (36,456 23×20)
    Canvas {
        id: svcEditCanvas
        x: 36; y: 456; width: 23; height: 20
        property bool dk: root.dark
        onDkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            if (dk) {
                ctx.fillStyle = "#454343"; ctx.fillRect(1, 1, width - 2, 2)
                ctx.fillStyle = "#444242"; ctx.fillRect(1, 3, width - 2, 3)
                ctx.fillStyle = "#434141"; ctx.fillRect(1, 6, width - 2, 1.5)
                ctx.fillStyle = "#424040"; ctx.fillRect(1, 7.5, width - 2, 2.5)
                ctx.fillStyle = "#413f3f"; ctx.fillRect(1, 10, width - 2, 2)
                ctx.fillStyle = "#403f3f"; ctx.fillRect(1, 12, width - 2, 1.5)
                ctx.fillStyle = "#3f3e3e"; ctx.fillRect(1, 13.5, width - 2, 2.5)
                ctx.fillStyle = "#3f3d3d"; ctx.fillRect(1, 16, width - 2, 3)
            } else {
                ctx.fillStyle = "#fafafa"; ctx.fillRect(1, 1, width - 2, 2.5)
                ctx.fillStyle = "#f9f9f9"; ctx.fillRect(1, 3.5, width - 2, 3.5)
                ctx.fillStyle = "#f8f8f8"; ctx.fillRect(1, 7, width - 2, 3)
                ctx.fillStyle = "#f7f7f7"; ctx.fillRect(1, 10, width - 2, 3)
                ctx.fillStyle = "#f6f6f6"; ctx.fillRect(1, 13, width - 2, 3.5)
                ctx.fillStyle = "#f5f5f5"; ctx.fillRect(1, 16.5, width - 2, 2.5)
            }
            ctx.strokeStyle = dk ? "#5b5959" : "#b4b4b4"
            ctx.lineWidth = 1
            ctx.strokeRect(0.5, 0.5, width - 1, height - 1)
            ctx.strokeStyle = dk ? "#e3e2e2" : "#2a2a2a"
            ctx.lineWidth = 1.4; ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(7.5, 14.5); ctx.lineTo(15.0, 7.0)
            ctx.stroke()
            ctx.fillStyle = dk ? "#e3e2e2" : "#2a2a2a"
            ctx.beginPath()
            ctx.moveTo(6.5, 15.5); ctx.lineTo(8.5, 14.8); ctx.lineTo(7.2, 13.5)
            ctx.closePath(); ctx.fill()
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editClicked() }
    }

    Text {
        x: 69; y: 509
        text: "Click the lock to make changes."
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 678; y: 505; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 714; y: 505; width: 59; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
