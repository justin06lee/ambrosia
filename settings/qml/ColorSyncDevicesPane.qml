import QtQuick
import Ambrosia

// ColorSync Devices split-pane inspector, pixel-matched to macOS 26
// ColorSync Utility Devices.nib (583×369 pt).
Rectangle {
    id: root

    implicitWidth: 583
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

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

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"
    readonly property color divColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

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
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
            Rectangle { x: 207.5; y: 6; width: 1; height: 15; color: root.headerSep }
            Text {
                x: 216; y: 0; height: 27; text: "Default"
                color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
                verticalAlignment: Text.AlignVCenter
            }
        }
        Rectangle { x: 1; y: 28; width: 266; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 266; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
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
        color: Theme.dark ? "#292929" : "#e9e9e9"
        Canvas {
            anchors.centerIn: parent; width: 9; height: 6
            onPaint: {
                var ctx = getContext("2d"); ctx.reset()
                ctx.strokeStyle = "#0a84ff"; ctx.lineWidth = 1.5; ctx.lineCap = "round"; ctx.lineJoin = "round"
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
