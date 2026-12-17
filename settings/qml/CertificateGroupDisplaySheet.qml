import QtQuick
import Ambrosia

// System Certificate Chain / Group Viewer sheet, pixel-matched to macOS 26
// SecurityInterface.framework CertGroupDisplay.nib (484×283 pt).
Rectangle {
    id: root

    implicitWidth: 484
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Rectangle {
        x: 20; y: 20; width: 444; height: 73
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Rectangle {
        x: 20; y: 102; width: 444; height: 117
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Rectangle {
        x: 22; y: 239; width: 24; height: 24; radius: 12; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
    Rectangle {
        x: 292; y: 239; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 384; y: 239; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
