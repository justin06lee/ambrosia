import QtQuick
import Ambrosia

// Setup Assistant multilingual keyboard layout list & +/- control (macOS 27.3 MultilingualKeyboardController, 450x267).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    signal addClicked()
    signal removeClicked()

    implicitWidth: 450
    implicitHeight: 267
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color listRim: root.dark ? "#353535" : "#e5e5e5"
    readonly property color listEdge: root.dark ? "#2b2b2b" : "#f0f0f0"
    readonly property color segBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color segDiv: root.dark ? "#646363" : "#b4b4b4"
    readonly property color segInk: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Left 2pt bordered scroll edge (x=0, y=5, w=2, h=220)
    Rectangle {
        x: 0
        y: 5
        width: 2
        height: 220
        color: root.listRim

        Rectangle {
            x: 1
            y: 1
            width: 1
            height: 218
            color: root.listEdge
        }
    }

    // Bottom +/- segmented control (x=1, y=233, w=52, h=21)
    Rectangle {
        x: 1
        y: 233
        width: 52
        height: 21
        radius: 5.5
        color: root.segBg

        Rectangle {
            x: 25.5
            y: 4
            width: 1
            height: 13
            color: root.segDiv
        }

        // Plus glyph
        Canvas {
            x: 0; y: 0; width: 25.5; height: 21
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.segInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(13.0, 6.2); ctx.lineTo(13.0, 14.8)
                ctx.moveTo(8.7, 10.5); ctx.lineTo(17.3, 10.5)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
        }

        // Minus glyph
        Canvas {
            x: 26.5; y: 0; width: 25.5; height: 21
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.segInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.moveTo(8.2, 10.5); ctx.lineTo(16.8, 10.5)
                ctx.stroke()
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
        }
    }
}
