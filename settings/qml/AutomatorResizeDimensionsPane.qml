import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 461
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property int modeIndex: 0
    property var modeOptions: ["To Dimensions", "By Percentage"]
    property int widthIndex: 0
    property var sizeOptions: ["100", "200", "320", "640", "800", "1024", "1280", "1920"]
    property int heightIndex: 0

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#303030" : "#e3e3e3"
    readonly property color popInk: dk ? "#dfdfdf" : "#232323"

    onDkChanged: {
        modeChev.requestPaint()
        wChev.requestPaint()
        hChev.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    component SmallChev: Canvas {
        width: 10
        height: 12
        onPaint: {
            var ctx = getContext("2d")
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

    Rectangle {
        x: 10
        y: 10
        width: 122
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.modeOptions[root.modeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            renderType: Text.QtRendering
        }

        SmallChev {
            id: modeChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.modeIndex = (root.modeIndex + 1) % root.modeOptions.length
        }
    }

    Text {
        x: 53.5 - implicitWidth
        y: 45.5
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 62.5
        y: 42
        width: 59
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.sizeOptions[root.widthIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            renderType: Text.QtRendering
        }

        SmallChev {
            id: wChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.widthIndex = (root.widthIndex + 1) % root.sizeOptions.length
        }
    }

    Text {
        x: 53.5 - implicitWidth
        y: 73.5
        text: "Height:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelInk
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 62.5
        y: 70
        width: 59
        height: 20
        radius: 5
        color: root.popFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.sizeOptions[root.heightIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.popInk
            renderType: Text.QtRendering
        }

        SmallChev {
            id: hChev
            x: parent.width - 15.5
            y: 4
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.heightIndex = (root.heightIndex + 1) % root.sizeOptions.length
        }
    }
}
