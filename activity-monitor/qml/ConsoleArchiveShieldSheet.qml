import QtQuick
import Ambrosia

// Console Archive Shield high-volume logger confirmation sheet, pixel-matched to
// macOS 27.3 Console.app ArchiveShieldViewController.nib (522×344 pt).
Rectangle {
    id: root

    implicitWidth: 522
    implicitHeight: 344
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var processes: []

    signal cancelClicked()
    signal showAllClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSubLine: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"

    // Caution triangle + folder badge (64×64 at 20,20; badge 32×32 at 52,52)
    Item {
        x: 20; y: 20; width: 64; height: 64
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.fillStyle = "#e6e6e6"
                ctx.beginPath()
                ctx.moveTo(32, 4); ctx.lineTo(60, 54); ctx.quadraticCurveTo(62, 58, 57, 58)
                ctx.lineTo(7, 58); ctx.quadraticCurveTo(2, 58, 4, 54); ctx.closePath(); ctx.fill()

                ctx.fillStyle = "#f9d101"
                ctx.beginPath()
                ctx.moveTo(32, 8); ctx.lineTo(57, 53); ctx.quadraticCurveTo(58, 55, 55, 55)
                ctx.lineTo(9, 55); ctx.quadraticCurveTo(6, 55, 7, 53); ctx.closePath(); ctx.fill()

                ctx.fillStyle = "#ffffff"
                ctx.fillRect(29.8, 22, 4.4, 19)
                ctx.beginPath(); ctx.arc(32, 47.5, 2.8, 0, Math.PI * 2); ctx.fill()
            }
        }
        // Small folder badge at (32,32 32×32)
        Item {
            x: 32; y: 32; width: 32; height: 32
            Rectangle { x: 1; y: 4; width: 12; height: 6; radius: 2; color: "#43b4ee" }
            Rectangle { x: 1; y: 7; width: 30; height: 21; radius: 2.5; color: "#58c7f8" }
        }
    }

    Text {
        x: 99; y: 20.5; width: 403; height: 16
        text: "Show all messages?"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 99; y: 44.5; width: 403; height: 60
        text: "A small number of processes account for a high volume of messages. To optimize performance, messages from these high-volume loggers are hidden. Showing all messages in this archive may adversely affect system performance."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // High-volume loggers table (20,120 482×160)
    Rectangle {
        x: 20; y: 120; width: 482; height: 160
        color: root.headerBg
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Header bar (28pt tall inside border: y=1..28)
        Rectangle {
            x: 1; y: 1; width: 480; height: 27; color: root.headerBg
            Text {
                x: 10; y: 0.5; height: 27; text: "Process"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }
            Rectangle { x: 231; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 237; y: 0.5; width: 171; height: 27; text: "Messages"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }
            Rectangle { x: 414; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 420; y: 0.5; width: 20.5; height: 27; text: "%"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }
            Rectangle { x: 450; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 480; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 480; height: 0.5; color: root.headerSubLine }
    }

    Rectangle {
        x: 282.5; y: 300; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 360.5; y: 300; width: 140.5; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Show All Messages"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; renderType: Text.NativeRendering; font.variableAxes: ({ "opsz": 13 }) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showAllClicked() }
    }
}
