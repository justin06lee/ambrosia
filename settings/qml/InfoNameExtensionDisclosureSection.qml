// macOS 26 Finder Get Info Name & Extension disclosure section — pixel-matched to
// InfoWindowNameView-view-265x76 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 265
    implicitHeight: 80
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool expanded: false
    property string titleText: "Name & Extension:"

    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color titleColor: dark ? "#ffffff" : "#000000"
    readonly property color chevColor: dark ? "#808080" : "#bfbfbf"
    readonly property color sepColor: dark ? "#393939" : "#dddddd"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Canvas {
        id: nameChev
        x: 7
        y: 3
        width: 13
        height: 13
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            ctx.strokeStyle = root.chevColor
            ctx.lineWidth = 1.4
            ctx.lineCap = "round"
            ctx.lineJoin = "round"
            ctx.beginPath()
            if (root.expanded) {
                ctx.moveTo(3.0, 4.5)
                ctx.lineTo(6.5, 8.2)
                ctx.lineTo(10.0, 4.5)
            } else {
                ctx.moveTo(4.5, 3.0)
                ctx.lineTo(8.2, 6.5)
                ctx.lineTo(4.5, 10.0)
            }
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { nameChev.requestPaint() }
            function onExpandedChanged() { nameChev.requestPaint() }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    Text {
        x: 22
        y: 2.5
        width: 120
        height: 14
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.titleColor
        verticalAlignment: Text.AlignVCenter
    }

    // Bottom horizontal separator
    Rectangle {
        x: 0
        y: 78.5
        width: 265
        height: 1
        color: root.sepColor
    }
}
