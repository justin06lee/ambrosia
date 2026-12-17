import QtQuick
import Ambrosia

// Grapher Interpolation Parameter Table pane, pixel-matched to macOS 26
// Grapher.app Interpolator.nib (450×209 pt).
Rectangle {
    id: root

    implicitWidth: 450
    implicitHeight: 209
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color headerLine: Theme.dark ? "#383838" : "#e5e5e5"
    readonly property color headerSep: Theme.dark ? "#424242" : "#e5e5e5"

    Rectangle {
        x: 20; y: 20; width: 410; height: 169
        color: root.tableBg; border.width: 1; border.color: root.tableBorder; clip: true

        Rectangle {
            x: 1; y: 1; width: 408; height: 27; color: root.tableBg
            Rectangle { x: 28; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 34; y: 0; height: 27; text: "Parameter"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 135; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 141; y: 0; height: 27; text: "Initial Value"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 232; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 238; y: 0; height: 27; text: "Value"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 326; y: 6; width: 1; height: 15; color: root.headerSep }
            Text { x: 332; y: 0; width: 68; height: 27; text: "Uncertainty"; elide: Text.ElideRight; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        }
        Rectangle { x: 1; y: 28; width: 408; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 408; height: 0.5; color: "#2e2e2e"; visible: Theme.dark }
    }
}
