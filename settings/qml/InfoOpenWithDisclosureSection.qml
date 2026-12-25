// macOS 27.3 Finder Get Info Open With disclosure section (InfoWindowOpenWithView.nib, 265x113).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 265
    implicitHeight: 113
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool expanded: false
    property string headingText: "Open with:"
    property string selectedApp: ""
    signal toggled(bool expanded)
    signal popupClicked()
    signal changeAllClicked()

    readonly property color textInk: dark ? "#e3e2e2" : "#212121"
    readonly property color chevInk: dark ? "#808080" : "#bfbfbf"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepInk: dark ? "#3f3d3d" : "#e5e5e5"

    Item {
        id: headerRow
        x: 0
        y: 0
        width: root.width
        height: 20

        Canvas {
            id: chevCanvas
            x: 7
            y: 3
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevInk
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
                function onDarkChanged() { chevCanvas.requestPaint() }
                function onExpandedChanged() { chevCanvas.requestPaint() }
            }
        }

        Text {
            x: 22
            y: 2.5
            height: 14
            verticalAlignment: Text.AlignVCenter
            text: root.headingText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.textInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.expanded = !root.expanded
                root.toggled(root.expanded)
            }
        }
    }

    // Small NSPopUpButton (15, 24, 235x20)
    Rectangle {
        x: 15
        y: 24
        width: 235
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedApp
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }

        Canvas {
            id: popChev
            x: parent.width - 15
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.8); ctx.lineTo(4.0, 2.5); ctx.lineTo(6.2, 4.8)
                ctx.moveTo(1.8, 7.2); ctx.lineTo(4.0, 9.5); ctx.lineTo(6.2, 7.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.popupClicked()
        }
    }

    Text {
        x: 15
        y: 49
        width: 230
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: "Use this application to open all documents like this one."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.textInk
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 15
        y: 84
        width: 85.5
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Change All…"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.changeAllClicked()
        }
    }

    // Bottom separator hairline: y=111.5, h=1
    Rectangle {
        x: 0
        y: 111.5
        width: root.width
        height: 1
        color: root.sepInk
    }
}
