import QtQuick
import Ambrosia

// ColorSync Devices split-pane inspector, pixel-matched to macOS 27.3 Golden Gate
// ColorSync Utility Devices.nib (583×369 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 583
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string deviceId: "<<do not localize>>"
    property string deviceScope: "<<do not localize>>"
    property string modeTitle: "Mode \u201c%@\u201d"
    property string factoryName: "<<do not localize>>"
    property string factoryPath: "<<do not localize>>"
    property string currentName: "<<do not localize>>"
    property string currentPath: "<<do not localize>>"

    signal openFactoryClicked()
    signal openCurrentClicked()
    signal profileMenuClicked()
    signal helpClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color hdrInk: dark ? "#ffffff" : "#272727"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerSub: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color headerSep: dark ? "#424242" : "#e5e5e5"
    readonly property color divColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Left device outline table (0,0 268×369)
    Rectangle {
        x: 0; y: 0; width: 268; height: 369
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder
        clip: true

        Rectangle {
            x: 1; y: 1; width: 266; height: 27; color: root.tableBg
            Text {
                x: 19; y: 0; height: 27; text: "Device"
                color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 207.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 216; y: 0; height: 27; text: "Default"
                color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
        Rectangle { x: 1; y: 28; width: 266; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 266; height: 0.5; color: root.headerSub }
    }

    // Right inspector
    Text { x: 289; y: 20; width: 140; height: 16; text: "Device Information:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 287; y: 44; width: 38.5; height: 14; text: "ID:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 44; width: 230; height: 14; text: root.deviceId; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Text { x: 287; y: 66; width: 38.5; height: 14; text: "Scope:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 66; width: 230; height: 14; text: root.deviceScope; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }

    Rectangle { x: 273; y: 99.5; width: 306; height: 1; color: root.divColor }

    Text { x: 289; y: 121; width: 160; height: 16; text: root.modeTitle; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Text { x: 289; y: 153; width: 120; height: 16; text: "Factory Profile:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Text { x: 287; y: 177; width: 38.5; height: 14; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 177; width: 230; height: 14; text: root.factoryName; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 287; y: 199; width: 38.5; height: 14; text: "Path:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 199; width: 175; height: 14; text: root.factoryPath; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle }

    Rectangle {
        x: 514.5; y: 199; width: 48.5; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Open"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openFactoryClicked() }
    }

    Text { x: 289; y: 233.5; width: 100; height: 16; text: "Current Profile:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    // Pull-down chevron pill (387.5,229.5 24×25 -> 20×20 pill centered)
    Rectangle {
        x: 389.5; y: 231.5; width: 20; height: 20; radius: 5
        color: root.dark ? "#2f2d2d" : "#f2f2f2"
        Canvas {
            anchors.centerIn: parent; width: 9; height: 6
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = Theme.accent.bg.toString(); ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(1.5, 1.5); ctx.lineTo(4.5, 4.5); ctx.lineTo(7.5, 1.5); ctx.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.profileMenuClicked() }
    }

    Text { x: 287; y: 259.5; width: 38.5; height: 14; text: "Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 259.5; width: 230; height: 14; text: root.currentName; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 287; y: 281.5; width: 38.5; height: 14; text: "Path:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Text { x: 333.5; y: 281.5; width: 175; height: 14; text: root.currentPath; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter; elide: Text.ElideMiddle }

    Rectangle {
        x: 514.5; y: 281.5; width: 48.5; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Open"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openCurrentClicked() }
    }

    Rectangle {
        x: 539; y: 325; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
