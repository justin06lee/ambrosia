import QtQuick
import Ambrosia

// Shared macOS Certificate Viewer sheet, pixel-matched to macOS 27.3
// SecurityInterface.framework CertDisplay.nib (499×215 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 499
    implicitHeight: 215
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#242222" : "#ffffff"

    property string certificateDetails: ""

    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e5" : "#262626"
    readonly property color boxBorder: Theme.dark ? "#3e3e3e" : "#eaeaea"
    readonly property color boxFill: Theme.dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        x: 20; y: 19; width: 459; height: 133
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder
        clip: true

        Text {
            anchors.fill: parent
            anchors.margins: 8
            text: root.certificateDetails
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            renderType: Text.NativeRendering
            wrapMode: Text.WordWrap
        }
    }

    Rectangle {
        x: 22; y: 171; width: 24; height: 24; radius: 12
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 307; y: 172; width: 80; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 399; y: 172; width: 80; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
