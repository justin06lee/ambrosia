import QtQuick
import Ambrosia

// Shared macOS Certificate Group Viewer sheet, pixel-matched to macOS 26
// SecurityInterface.framework CertGroupDisplay.nib (484×283 pt).
Rectangle {
    id: root

    implicitWidth: 484
    implicitHeight: 283
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var certificates: []
    property string selectedDetails: ""

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color boxBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        x: 20; y: 20; width: 444; height: 73
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true
    }

    Rectangle {
        x: 20; y: 102; width: 444; height: 117
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 8
            text: root.selectedDetails
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        x: 22; y: 239; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 292; y: 239; width: 80; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 384; y: 239; width: 80; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
