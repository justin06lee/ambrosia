import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 339
    implicitHeight: 37
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property int scopeIndex: 0
    property var scopeOptions: ["on these webpages", "linked from these webpages"]

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#353333" : "#ebebeb"
    readonly property color popInk: dk ? "#e0e0e0" : "#242424"

    onDkChanged: scopeChev.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 10.5
        y: 12
        text: "Get URLs of images"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 123
        y: 9
        width: 206
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopeOptions[root.scopeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: scopeChev
            x: parent.width - 15.5
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.4)
                ctx.lineTo(5.0, 1.8)
                ctx.lineTo(7.6, 4.4)
                ctx.moveTo(2.4, 7.6)
                ctx.lineTo(5.0, 10.2)
                ctx.lineTo(7.6, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.scopeIndex = (root.scopeIndex + 1) % root.scopeOptions.length
        }
    }
}
