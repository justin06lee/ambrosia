import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 442
    implicitHeight: 143
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string promptText: matchNib ? "Multiline Label" : "Enter text for this workflow:"
    property string inputValue: ""

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 17
        y: 20
        width: 408
        text: root.promptText
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Outer-1pt AppKitTextField (20, 61, 402, 24)
    Canvas {
        id: textFieldCanvas
        x: 19
        y: 60
        width: 404
        height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { textFieldCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 24
        y: 65
        width: 394
        height: 16
        text: root.inputValue
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextEdited: root.inputValue = text
    }

    Rectangle {
        x: 278
        y: 100
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 356
        y: 100
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
