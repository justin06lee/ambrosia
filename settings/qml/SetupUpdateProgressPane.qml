import QtQuick
import Ambrosia

// Setup Assistant system software update progress view (macOS 27.3 Update View, 846x383).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Installing System Update…"
    property string statusText: "Preparing software update..."
    property real progress: 0.0

    implicitWidth: 846
    implicitHeight: 383
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color barRim: root.dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barTrack: root.dark ? "#353333" : "#f0f0f0"
    readonly property color barFill: root.matchNib ? "#aaaaaa" : "#007aff"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 288
        width: 386
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.headingText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
    }

    // Progress bar (x=0, y=318, w=382, h=8)
    Rectangle {
        x: 0
        y: 318
        width: 382
        height: 8
        radius: 4
        color: root.barRim

        Rectangle {
            x: 0.5
            y: 0.5
            width: parent.width - 1
            height: parent.height - 1
            radius: 3.5
            color: root.barTrack
            clip: true

            Rectangle {
                x: 0
                y: 0
                width: root.matchNib ? 3.5 : Math.max(0, Math.min(parent.width, parent.width * root.progress))
                height: parent.height
                radius: 3.5
                color: root.barFill
            }
        }
    }

    Text {
        x: 0
        y: 340
        width: 382
        height: 16
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "DNL - Reticulating Splines..." : root.statusText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }
}
