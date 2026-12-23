import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string nodeTitle: ""
    property string nodeNotes: ""
    property string nodeName: matchNib ? "<Name>" : "Gaussian Blur"
    property string nodeDescription: matchNib ? "<Description>" : "Applies a separable Gaussian blur kernel to the input image."

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color ruleColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Title row
    Text {
        x: 18
        y: 23
        width: 33
        height: 14
        text: "Title:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.primaryText
    }

    Canvas {
        id: titleFieldCanvas
        x: 53
        y: 19
        width: 205
        height: 22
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
            function onDarkChanged() { titleFieldCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 58
        y: 23
        width: 195
        height: 14
        text: root.nodeTitle
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
        clip: true
        onTextEdited: root.nodeTitle = text
    }

    // Notes row
    Text {
        x: 18
        y: 48
        width: 41
        height: 14
        text: "Notes:"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.primaryText
    }

    Canvas {
        id: notesFieldCanvas
        x: 61
        y: 47
        width: 220
        height: 102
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
            function onDarkChanged() { notesFieldCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextEdit {
        x: 66
        y: 52
        width: 210
        height: 92
        text: root.nodeNotes
        wrapMode: TextEdit.Wrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
        clip: true
        onTextChanged: root.nodeNotes = text
    }

    // Horizontal separator (20, 155.5, 260, 1)
    Rectangle {
        x: 20
        y: 155.5
        width: 260
        height: 1
        color: root.ruleColor
    }

    // Metadata labels
    Text {
        x: 18
        y: 165
        width: 264
        height: 20
        text: root.nodeName
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        color: root.primaryText
    }

    Text {
        x: 18
        y: 193
        width: 264
        height: 187
        text: root.nodeDescription
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }
}
