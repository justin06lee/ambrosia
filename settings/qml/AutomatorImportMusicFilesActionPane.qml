import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false

    implicitWidth: 403
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component SmallPopup: Rectangle {
        property string text: ""
        height: 20
        radius: 5
        color: root.btnFill
        Text {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: parent.text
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

    SmallPopup { x: 10; y: 11; width: 127; text: "Existing playlist" }
    SmallPopup { x: 145; y: 11.5; width: 224; text: "loading…" }
}
