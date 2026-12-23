import QtQuick
import Ambrosia 1.0

Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string resolutionText: ""

    implicitWidth: 391
    implicitHeight: 144
    width: implicitWidth
    height: implicitHeight

    readonly property color groundColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryText: root.dark ? "#fafafa" : "#060606"
    readonly property color btnFill: root.dark ? "#353333" : "#ebebeb"
    readonly property color btnText: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: root.dark ? "#383636" : "#d9d9d9"
    readonly property color sliderFill: root.dark ? "#565454" : "#c5c5c5"
    readonly property color tickColor: root.dark ? "#6b6969" : "#a8a8a8"
    readonly property color knobBorder: root.dark ? "#393838" : "#e2e2e2"

    Rectangle {
        anchors.fill: parent
        color: root.groundColor
    }

    component Label13: Text {
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.NativeRendering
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

    Label13 { x: 12; y: 11; width: 79.5; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Color Model:" }
    SmallPopup { x: 99.5; y: 10; width: 85; text: "RGB" }

    Label13 { x: 42.5; y: 39; width: 49; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Format:" }
    SmallPopup { x: 99.5; y: 38; width: 160; text: "DestTypes" }

    Label13 { x: 22; y: 70; width: 69.5; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Resolution:" }
    Rectangle {
        x: 98.5; y: 65; width: 70; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 8; y: 5; width: 54; height: 16
            text: root.resolutionText
            color: root.primaryText
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
            onTextEdited: root.resolutionText = text
        }
    }
    Label13 { x: 175.5; y: 70; width: 85; height: 16; verticalAlignment: Text.AlignVCenter; text: "dots per inch" }

    // Compression slider (max value, vertical pill thumb + 9 visible ticks)
    Label13 { x: 6; y: 97; width: 85.5; height: 16; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; text: "Compression:" }
    Rectangle {
        x: 100; y: 104.5; width: 145; height: 4; radius: 2
        color: root.sliderFill
    }
    Rectangle {
        x: 242.5; y: 98; width: 10; height: 17; radius: 5
        color: "#ffffff"
        border.width: root.dark ? 0 : 0.5
        border.color: root.knobBorder
    }
    Repeater {
        model: 9
        Rectangle {
            x: Math.round((104.0 + index * 15.8) * 2) / 2
            y: 112.0
            width: 1.5; height: 1.5; radius: 0.75
            color: root.tickColor
        }
    }

    Text {
        x: 88.5; y: 123; width: 28; height: 11
        text: "Least"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
    Text {
        x: 240.5; y: 123; width: 24; height: 11
        text: "Best"
        color: root.primaryText
        font.family: Theme.uiFont
        font.pixelSize: 9
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }
}
