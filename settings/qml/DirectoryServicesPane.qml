import QtQuick
import Ambrosia

// Directory Utility Services configuration pane, pixel-matched to macOS 26
// Directory Utility.app MainWindow.nib (809×549 pt).
Rectangle {
    id: root

    implicitWidth: 809
    implicitHeight: 549
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var services: []

    signal editClicked()
    signal helpClicked()
    signal applyClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color rowEven: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: Theme.dark ? "#292929" : "#f4f5f5"

    // Services table (36,23 737×426)
    Rectangle {
        x: 36; y: 23; width: 737; height: 426
        color: root.rowEven
        border.width: 1; border.color: root.tableBorder
        clip: true

        // Alternating 20pt row stripes clipped strictly inside 1pt border
        Item {
            x: 1; y: 29; width: 735; height: 396; clip: true
            Column {
                width: 735
                Repeater {
                    model: 20
                    Rectangle { width: 735; height: 20; color: index % 2 === 0 ? root.rowEven : root.rowOdd }
                }
            }
        }

        // Header bar (28pt tall inside border)
        Rectangle {
            x: 1; y: 1; width: 735; height: 27; color: root.headerBg
            Text { x: 10; y: 0; height: 27; text: "Enable"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 55; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 61; y: 0; height: 27; text: "Service"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 336; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 342; y: 0; height: 27; text: "Version"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 705; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 735; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 735; height: 0.5; color: Theme.dark ? "#2e2e2e" : "#e5e5e5" }
    }

    // Square edit pencil button (36,455 23×22)
    Rectangle {
        x: 36; y: 455; width: 23; height: 22
        border.width: 1; border.color: Theme.dark ? "#565656" : "#afafaf"
        gradient: Gradient {
            GradientStop { position: 0.0; color: Theme.dark ? "#363636" : "#e3e3e3" }
            GradientStop { position: 1.0; color: Theme.dark ? "#404040" : "#f7f7f7" }
        }
        Canvas {
            x: 5; y: 4; width: 14; height: 13
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = Theme.dark ? "#e6e6e6" : "#222222"; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(2.5, 10.5); ctx.lineTo(10.5, 2.5); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editClicked() }
    }

    Rectangle {
        x: 678; y: 505; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 714; y: 505; width: 59; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Apply"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.applyClicked() }
    }
}
