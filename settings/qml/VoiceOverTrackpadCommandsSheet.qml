import QtQuick
import Ambrosia

// VoiceOver Trackpad Commander Assign Commands sheet, pixel-matched to macOS 26
// VoiceOver Utility Commanders-TrackpadTab.nib (892×426 pt).
Rectangle {
    id: root

    implicitWidth: 892
    implicitHeight: 426
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string modifierKey: "No Modifier"

    signal helpClicked()
    signal doneClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#222222" : "#e5e5e5"
    readonly property color headerTick: Theme.dark ? "#464646" : "#cbcbcb"
    readonly property color gridLineEven: Theme.dark ? "#393939" : "#e5e5e5"
    readonly property color gridLineOdd: Theme.dark ? "#434343" : "#dbdcdc"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#292929" : "#f4f5f5"

    Text {
        x: 19; y: 13; width: 726; height: 16
        text: "Select a modifier key, then assign a command to a gesture. Unmodified, built-in VoiceOver gestures cannot be changed."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 753.5; y: 9; width: 118.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.modifierKey; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            x: parent.width - 18; y: 6; width: 12; height: 12
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#d8d8d8" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Gesture-to-Command table (19,40 853×334)
    Rectangle {
        x: 19; y: 40; width: 853; height: 334
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 20pt row stripes clipped strictly inside 1pt border
        Item {
            x: 1; y: 29; width: 851; height: 304; clip: true
            Column {
                width: 851
                Repeater {
                    model: 16
                    Rectangle {
                        width: 851; height: 20
                        color: index % 2 === 0 ? root.rowEven : root.rowOdd
                        Rectangle { x: 258; y: 0; width: 1; height: 20; color: index % 2 === 0 ? root.gridLineEven : root.gridLineOdd }
                        Rectangle { x: 516; y: 0; width: 1; height: 20; color: index % 2 === 0 ? root.gridLineEven : root.gridLineOdd }
                    }
                }
            }
        }

        // Header bar (28pt tall inside border)
        Rectangle {
            x: 1; y: 1; width: 851; height: 27; color: root.headerBg
            Text { x: 10; y: 0; height: 27; text: "Trackpad Gesture"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 258; y: 0; width: 1; height: 27; color: root.headerSep }
            Rectangle { x: 258; y: 6; width: 1; height: 16; color: root.headerTick }
            Text { x: 264; y: 0; height: 27; text: "Command"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 516; y: 0; width: 1; height: 27; color: root.headerSep }
            Rectangle { x: 516; y: 6; width: 1; height: 16; color: root.headerTick }
        }
        Rectangle { x: 1; y: 28; width: 851; height: 1; color: root.headerLine }
        Rectangle { visible: Theme.dark; x: 1; y: 29; width: 851; height: 0.5; color: "#2e2e2e" }
    }

    Rectangle {
        x: 19; y: 383; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 816; y: 383; width: 56; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Done"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
