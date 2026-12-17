import QtQuick
import Ambrosia

// Console Archive Shield high-volume logger confirmation sheet, pixel-matched to
// macOS 26 Console.app ArchiveShieldViewController.nib (522×340 pt).
Rectangle {
    id: root

    implicitWidth: 522
    implicitHeight: 340
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var processes: []

    signal cancelClicked()
    signal showAllClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"

    // Caution triangle + folder badge (64×64 at 20,16; badge 32×32 at 52,48)
    Item {
        x: 20; y: 16; width: 64; height: 64
        Canvas {
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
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
        x: 99; y: 16; width: 403; height: 16
        text: "Show all messages?"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 99; y: 40; width: 403; height: 56
        text: "A small number of processes account for a high volume of messages. To optimize performance, messages from these high-volume loggers are hidden. Showing all messages in this archive may adversely affect system performance."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    // High-volume loggers table (20,116 482×160)
    Rectangle {
        x: 20; y: 116; width: 482; height: 160
        color: root.headerBg
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Header bar (28pt tall inside border: y=1..28)
        Rectangle {
            x: 1; y: 1; width: 480; height: 27; color: root.headerBg
            Text {
                x: 10; y: 0; height: 27; text: "Process"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 231; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 237; y: 0; width: 171; height: 27; text: "Messages"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 414; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 420; y: 0; width: 25; height: 27; text: "%"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 450; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 480; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 480; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }

    Rectangle {
        x: 282.5; y: 296; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 360.5; y: 296; width: 140.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Show All Messages"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showAllClicked() }
    }
}
