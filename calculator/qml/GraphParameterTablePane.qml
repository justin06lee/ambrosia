import QtQuick
import Ambrosia

// Grapher Interpolation Parameter Table pane, pixel-matched to macOS 27.3
// Grapher.app Interpolator.nib (450×209 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 450
    implicitHeight: 209
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerLine: dark ? "#393939" : "#e5e5e5"
    readonly property color headerSep: dark ? "#414141" : "#e5e5e5"
    readonly property color cornerBg: dark ? "#2f2f2f" : "#fafafa"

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
            Text { x: 332; y: 0; width: 54; height: 27; text: "Uncertainty"; elide: Text.ElideRight; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 390; y: 6; width: 1; height: 15; color: root.headerSep }
            Rectangle { x: 407; y: 6; width: 1; height: 15; color: root.headerSep }
        }
        Rectangle { x: 1; y: 28; width: 408; height: 1; color: root.headerLine }
        Rectangle {
            x: 394; y: 153; width: 15; height: 15
            color: root.cornerBg; border.width: 0.5; border.color: root.headerSep
        }
    }
}
