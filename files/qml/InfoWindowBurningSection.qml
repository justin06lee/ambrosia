import QtQuick
import Ambrosia

// Finder Get Info Burning Inspector Section (Finder.app/InfoWindowBurningView.nib, 265x104).
// Pixel-matched against macOS 27.3 Golden Gate Finder.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property bool expanded: true
    property string deviceValue: "Device Value"
    property string mediaCapValue: "Media Cap Value"
    property string contentSizeValue: "Content Size Value"

    signal calculateClicked()

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textControl: dk ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dk ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dk ? "#444242" : "#dadada"
    readonly property color chevColor: dk ? "#8c8b8b" : "#787878"
    readonly property color ruleColor: dk ? "#3f3d3d" : "#e5e5e5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Header row: disclosure chevron + "Burning:"
    Item {
        x: 0
        y: 0
        width: parent.width
        height: 16

        Canvas {
            id: discChev
            x: 7
            y: 3
            width: 13
            height: 13
            property bool dark: root.dk
            property bool open: root.expanded
            onDarkChanged: requestPaint()
            onOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevColor
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.8, 3.0)
                ctx.lineTo(8.5, 6.5)
                ctx.lineTo(4.8, 10.0)
                ctx.stroke()
            }
        }

        Text {
            x: 22
            y: 2.5
            width: 60
            height: 14
            text: "Burning:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            font.variableAxes: ({ "opsz": 11 })
            color: root.textPrimary
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // 3 readout rows (y=24.5, 38.5, 52.5)
    Repeater {
        model: [
            { label: "Device:",         y: 24.5, key: "deviceValue" },
            { label: "Media capacity:", y: 38.5, key: "mediaCapValue" },
            { label: "Content size:",   y: 52.5, key: "contentSizeValue" }
        ]

        Item {
            Text {
                x: 11
                y: modelData.y
                width: 85.5
                height: 14
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Text {
                x: 101
                y: modelData.y
                width: 150
                height: 14
                text: root[modelData.key]
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ "opsz": 11 })
                color: root.textPrimary
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                renderType: Text.NativeRendering
            }
        }
    }

    // Small "Calculate" button (x=98, y=74.5, w=69, h=20)
    Rectangle {
        x: 98
        y: 74.5
        width: 69
        height: 20
        radius: 5
        color: calcMa.pressed ? root.btnPressed : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Calculate"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            color: root.textControl
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: calcMa
            anchors.fill: parent
            onClicked: root.calculateClicked()
        }
    }

    // Bottom separator rule (y=102, h=1)
    Rectangle {
        x: 0
        y: 102
        width: parent.width
        height: 1
        color: root.ruleColor
    }
}
