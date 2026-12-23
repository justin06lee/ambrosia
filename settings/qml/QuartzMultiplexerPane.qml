// QuartzMultiplexerPane.qml — Quartz Composer Multiplexer inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCMultiplexerUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string inputCount: "4"
    property int inputTypeIndex: 0

    readonly property var typeItems: [
        "Virtual", "Boolean", "Index", "Number", "Color", "String", "Image", "Structure", "Mesh"
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color winFieldBg: dark ? "#181818" : "#ffffff"
    readonly property color winFieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepTopBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"
    readonly property color stepInk: dark ? "#b0b0b0" : "#898989"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Row 1: Number of Multiplexer Inputs
    Text {
        x: 7; y: 21; width: 179
        horizontalAlignment: Text.AlignRight
        text: "Number of Multiplexer Inputs:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 190; y: 18; width: 35; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1; border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.inputCount
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.inputCount = text
        }
    }
    Item {
        x: 229; y: 19; width: 17; height: 20
        Canvas {
            id: muxStep
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { muxStep.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                const w = width, h = height, r = 5
                ctx.clearRect(0, 0, w, h)
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(w - r, 0); ctx.arcTo(w, 0, w, r, r)
                ctx.lineTo(w, h - r); ctx.arcTo(w, h, w - r, h, r)
                ctx.lineTo(r, h); ctx.arcTo(0, h, 0, h - r, r)
                ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r)
                ctx.closePath(); ctx.clip()
                ctx.fillStyle = root.stepTopBg; ctx.fillRect(0, 0, w, 10)
                ctx.fillStyle = root.stepBotBg; ctx.fillRect(0, 10, w, 10)
                ctx.fillStyle = root.stepDiv; ctx.fillRect(3.5, 9.5, 10, 1)
                ctx.restore()
                ctx.strokeStyle = root.stepInk; ctx.lineWidth = 1.2
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 7.0); ctx.lineTo(8.5, 4.3); ctx.lineTo(11.4, 7.0)
                ctx.stroke()
                ctx.strokeStyle = root.stepInk
                ctx.beginPath()
                ctx.moveTo(5.6, 13.0); ctx.lineTo(8.5, 15.7); ctx.lineTo(11.4, 13.0)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.inputCount || "0", 10)
                root.inputCount = String((isNaN(v) ? 0 : v) + 1)
            }
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.inputCount || "0", 10)
                if (!isNaN(v) && v > 0) root.inputCount = String(v - 1)
            }
        }
    }

    // Row 2: Type of Input
    Text {
        x: 44; y: 55; width: 90
        horizontalAlignment: Text.AlignRight
        text: "Type of Input:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 136; y: 53; width: 110; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.typeItems[root.inputTypeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: muxChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { muxChev.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 5.4); ctx.lineTo(5.0, 2.8); ctx.lineTo(7.6, 5.4)
                ctx.moveTo(2.4, 8.6); ctx.lineTo(5.0, 11.2); ctx.lineTo(7.6, 8.6)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.inputTypeIndex = (root.inputTypeIndex + 1) % root.typeItems.length
        }
    }

    // Card (17, 86, 266x75)
    Rectangle {
        x: 17; y: 86; width: 266; height: 75; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "If set to Virtual, the multiplexer transmits any type of value. Otherwise, only values of the specified type can be transmitted."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }
}
