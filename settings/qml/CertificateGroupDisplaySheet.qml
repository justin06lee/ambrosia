import QtQuick
import Ambrosia

// System Certificate Chain / Group Viewer sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertGroupDisplay.nib (484×280 pt).
Rectangle {
    id: root

    implicitWidth: 484
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        x: 20; y: 20; width: 444; height: 70
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Rectangle {
        x: 20; y: 99; width: 444; height: 117
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Rectangle {
        x: 22; y: 236; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 292; y: 236; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 384; y: 236; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
