import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property bool advancedExpanded: false

    implicitWidth: 390
    implicitHeight: 480
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color chevInk: root.dark ? "#808080" : "#b4b4b4"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    Text {
        x: 10; y: 7; width: 34; height: 14
        verticalAlignment: Text.AlignVCenter
        text: "Filter:"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 50; y: 4; width: 69.5; height: 20; radius: 5
        color: root.btnFill
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: "None"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            width: 9; height: 12
            property color ink: root.btnText
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.5); ctx.lineTo(4.5, 2.2); ctx.lineTo(6.8, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.5); ctx.lineTo(4.5, 9.8); ctx.lineTo(6.8, 7.5)
                ctx.stroke()
            }
        }
    }

    // Center preview transform triangle glyph
    Text {
        x: 184; y: 87.5; width: 19.5; height: 17
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: "\u25B7"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 14
        renderType: Text.NativeRendering
    }

    // Disclosure chevron + Advanced options
    Item {
        x: 10; y: 172.5; width: 130; height: 14
        Canvas {
            x: 0; y: 0.5; width: 13; height: 13
            property color ink: root.chevInk
            property bool open: root.advancedExpanded
            onInkChanged: requestPaint()
            onOpenChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (open) {
                    ctx.moveTo(3.2, 4.8); ctx.lineTo(6.5, 8.2); ctx.lineTo(9.8, 4.8)
                } else {
                    ctx.moveTo(4.8, 3.2); ctx.lineTo(8.2, 6.5); ctx.lineTo(4.8, 9.8)
                }
                ctx.stroke()
            }
        }
        Text {
            x: 20; y: 0; height: 14
            verticalAlignment: Text.AlignVCenter
            text: "Advanced options"
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.advancedExpanded = !root.advancedExpanded }
    }
}
