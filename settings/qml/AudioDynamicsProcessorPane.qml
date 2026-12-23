import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 388
    implicitHeight: 324
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string effectTitle: "Dynamics Processor"
    property bool detailsExpanded: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color disclosureColor: dark ? "#8e8e8e" : "#808080"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 90
        y: 6
        width: 208
        height: 20
        text: root.effectTitle
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 17
        color: root.primaryText
    }

    // Details disclosure row (16, 301)
    Item {
        x: 16
        y: 301
        width: 60
        height: 14

        Canvas {
            id: dynChev
            x: 0
            y: 0
            width: 13
            height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.disclosureColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.detailsExpanded) {
                    ctx.moveTo(3.0, 4.5); ctx.lineTo(6.5, 8.2); ctx.lineTo(10.0, 4.5)
                } else {
                    ctx.moveTo(4.5, 3.0); ctx.lineTo(8.2, 6.5); ctx.lineTo(4.5, 10.0)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { dynChev.requestPaint() }
                function onDetailsExpandedChanged() { dynChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        Text {
            x: 13
            y: 0
            height: 14
            text: "Details"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.detailsExpanded = !root.detailsExpanded
        }
    }

    Text {
        x: 290
        y: 301
        width: 75
        height: 14
        text: "Output Level"
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
}
