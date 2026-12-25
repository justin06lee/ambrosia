// macOS 27.3 Golden Gate Automator Crop Images By Percentages pane — pixel-matched to
// Crop Images main.nib Percentage tab (461x102) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 461
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property int modeIndex: 0
    property var modeOptions: ["By Percentages", "To Dimensions"]
    property int widthIndex: 0
    property var sizeOptions: ["100", "200", "320", "640", "800", "1024", "1280", "1920"]
    property int heightIndex: 0

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color labelInk: dk ? "#fafafa" : "#060606"
    readonly property color popFill: dk ? "#353333" : "#ebebeb"
    readonly property color popInk: dk ? "#e0e0e0" : "#242424"
    readonly property color chevInk: dk ? "#e0e0e0" : "#242424"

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
            if (!ctx) return
            ctx.reset()
            ctx.strokeStyle = root.chevInk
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
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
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
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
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
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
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
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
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
