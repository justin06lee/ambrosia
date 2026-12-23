// QuartzPhysicsPane.qml — Quartz Composer Physics simulation inputs inspector pane (macOS 27.3)
// Nib: QuartzComposer.framework/QCPhysicsUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string inputCount: "1"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winFieldBg: dark ? "#181818" : "#ffffff"
    readonly property color winFieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepTopBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotBg: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepDivTop: dark ? "#514f4f" : "#cbcbcb"
    readonly property color stepDivBot: dark ? "#484646" : "#d5d5d5"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#b5b5b5" : "#5c5c5c"
    readonly property color stepBotInk: dark ? "#808080" : "#b8b8b8"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 17; y: 22
        text: "Number of Inputs"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 145; y: 19; width: 35; height: 21; radius: 5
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
        x: 184; y: 20; width: 17; height: 20
        Canvas {
            id: physStep
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { physStep.requestPaint() }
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
                ctx.fillStyle = root.stepDivTop; ctx.fillRect(3.5, 9.5, 10, 0.5)
                ctx.fillStyle = root.stepDivBot; ctx.fillRect(3.5, 10.0, 10, 0.5)
                ctx.restore()
                ctx.strokeStyle = root.chevronInk; ctx.lineWidth = 1.2
                ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 7.0); ctx.lineTo(8.5, 4.3); ctx.lineTo(11.4, 7.0)
                ctx.stroke()
                ctx.strokeStyle = root.stepBotInk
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

    Rectangle {
        x: 17; y: 53; width: 266; height: 56; radius: 10
        color: root.cardBg
        Text {
            x: 13; y: 11; width: 226
            text: "Use the up and down buttons to change the number of values to simulate."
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
