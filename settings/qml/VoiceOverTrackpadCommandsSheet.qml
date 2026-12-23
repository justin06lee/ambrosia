import QtQuick
import Ambrosia

// VoiceOver Trackpad Commander Assign Commands sheet, pixel-matched to macOS 27.3
// VoiceOver Utility Commanders-TrackpadTab.nib (587×426 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 587
    implicitHeight: 426
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string modifierKey: "No Modifier"

    signal helpClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerTick: dark ? "#494949" : "#e1e1e1"
    readonly property color gridLineEven: dark ? "#404040" : "#e8e8e8"
    readonly property color gridLineOdd: dark ? "#4a4a4a" : "#dedfdf"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#2c2c2c" : "#f4f5f5"

    Text {
        x: 19; y: 13; width: 410
        text: "Select a modifier key, then assign a command to a gesture. Unmodified, built-in VoiceOver gestures cannot be changed."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: 448.5; y: 25; width: 118.5; height: 24; radius: 6; color: root.ctrlFill
        Text { x: 12; anchors.verticalCenter: parent.verticalCenter; text: root.modifierKey; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        Canvas {
            id: modChev
            x: parent.width - 18; y: 6; width: 12; height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.ctrlInk; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.5); ctx.lineTo(9, 4.5); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.5); ctx.lineTo(9, 7.5); ctx.stroke()
            }
        }
    }

    // Gesture-to-Command table (19,56 548×318)
    Rectangle {
        x: 19; y: 56; width: 548; height: 318
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 20pt row stripes clipped strictly inside 1pt border
        Item {
            x: 1; y: 29; width: 546; height: 288; clip: true
            Column {
                width: 546
                Repeater {
                    model: 15
                    Rectangle {
                        width: 546; height: 20
                        color: index % 2 === 0 ? root.rowEven : root.rowOdd
                        Rectangle { x: 258; y: 0; width: 1; height: 20; color: index % 2 === 0 ? root.gridLineEven : root.gridLineOdd }
                        Rectangle { x: 516; y: 0; width: 1; height: 20; color: index % 2 === 0 ? root.gridLineEven : root.gridLineOdd }
                    }
                }
            }
        }

        // Header bar (27pt tall inside border)
        Rectangle {
            x: 1; y: 1; width: 546; height: 27; color: root.headerBg
            Text { x: 10; y: 0; height: 27; text: "Trackpad Gesture"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 258; y: 3; width: 1; height: 21; color: root.headerTick }
            Text { x: 264; y: 0; height: 27; text: "Command"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 516; y: 3; width: 1; height: 21; color: root.headerTick }
        }
        Rectangle { x: 1; y: 28; width: 546; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 546; height: 0.5; color: root.dark ? "#323232" : "#e8e8e8" }
    }

    Rectangle {
        x: 19; y: 383; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 511; y: 383; width: 56; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Done"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
