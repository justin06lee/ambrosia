import QtQuick
import Ambrosia

// Workflow Loading Errors sheet, pixel-matched to macOS 26
// Automator.app AMLoadingErrors.nib (511×277 pt).
Rectangle {
    id: root

    implicitWidth: 511
    implicitHeight: 277
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "The behavior of this workflow may have changed because of the reasons listed below."

    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color tableBg: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    Text {
        x: 89; y: 29; width: 403; height: 32
        text: root.message; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap; lineHeight: 1.2
    }

    Rectangle {
        x: 20; y: 84; width: 471; height: 130
        color: root.tableBg; border.width: 1; border.color: root.tableBorder
    }

    Rectangle {
        x: 421; y: 234; width: 70; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
