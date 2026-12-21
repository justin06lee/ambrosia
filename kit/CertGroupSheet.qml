import QtQuick
import Ambrosia

// Shared macOS Certificate Group Viewer sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertGroupDisplay.nib (484×280 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 484
    implicitHeight: 280
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var certificates: []
    property string selectedDetails: ""

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color boxBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        x: 20; y: 20; width: 444; height: 70
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true
    }

    Rectangle {
        x: 20; y: 99; width: 444; height: 117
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
            renderType: Text.NativeRendering
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        x: 22; y: 236; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "?"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 14; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 292; y: 236; width: 80; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 384; y: 236; width: 80; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
