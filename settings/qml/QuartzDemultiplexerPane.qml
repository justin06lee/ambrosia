// QuartzDemultiplexerPane.qml — Quartz Composer Demultiplexer inspector pane
// Nib: QuartzComposer.framework/QCDemultiplexerUI-view-300x400 (300x400)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string outputCount: "4"
    property int outputTypeIndex: 0
    property bool useResetValue: false

    readonly property var typeItems: [
        "Virtual", "Boolean", "Index", "Number", "Color", "String", "Image", "Structure"
    ]

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2b2929" : "#f7f7f7"
    readonly property color winPopupBg: dark ? "#353333" : "#ebebeb"
    readonly property color winFieldBg: dark ? "#181818" : "#ffffff"
    readonly property color winFieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color stepTopBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepBotBg: dark ? "#353333" : "#ebebeb"
    readonly property color stepDiv: dark ? "#514f4f" : "#cbcbcb"
    readonly property color cbOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"
    readonly property color labelBold: dark ? "#fbfbfb" : "#050505"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color chevronInk: dark ? "#e0e0e0" : "#242424"
    readonly property color stepBotInk: dark ? "#b0b0b0" : "#898989"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    // Row 1: Number of Demultiplexer Outputs
    Text {
        x: 17; y: 21; width: 197
        horizontalAlignment: Text.AlignRight
        text: "Number of Demultiplexer Outputs:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Rectangle {
        x: 218; y: 18; width: 35; height: 21; radius: 5
        color: root.winFieldBg
        border.width: 1
        border.color: root.winFieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.outputCount
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelBold
            onTextEdited: root.outputCount = text
        }
    }

    // Stepper (257, 19, 17x20, r=5)
    Item {
        x: 257; y: 19; width: 17; height: 20
        Canvas {
            id: stepCanvas
            anchors.fill: parent
            Connections {
                target: root
                function onDarkChanged() { stepCanvas.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                const w = width, h = height, r = 5
                ctx.clearRect(0, 0, w, h)
                ctx.save()
                ctx.beginPath()
                ctx.moveTo(r, 0)
                ctx.lineTo(w - r, 0)
                ctx.arcTo(w, 0, w, r, r)
                ctx.lineTo(w, h - r)
                ctx.arcTo(w, h, w - r, h, r)
                ctx.lineTo(r, h)
                ctx.arcTo(0, h, 0, h - r, r)
                ctx.lineTo(0, r)
                ctx.arcTo(0, 0, r, 0, r)
                ctx.closePath()
                ctx.clip()

                ctx.fillStyle = root.stepTopBg
                ctx.fillRect(0, 0, w, 10)
                ctx.fillStyle = root.stepBotBg
                ctx.fillRect(0, 10, w, 10)
                ctx.fillStyle = root.stepDiv
                ctx.fillRect(3.5, 9.5, 10, 1)
                ctx.restore()

                // Up chevron
                ctx.strokeStyle = root.chevronInk
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(5.6, 7.0); ctx.lineTo(8.5, 4.3); ctx.lineTo(11.4, 7.0)
                ctx.stroke()

                // Down chevron
                ctx.strokeStyle = root.stepBotInk
                ctx.beginPath()
                ctx.moveTo(5.6, 13.0); ctx.lineTo(8.5, 15.7); ctx.lineTo(11.4, 13.0)
                ctx.stroke()
            }
        }
        MouseArea {
            anchors.top: parent.top; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.outputCount || "0", 10)
                root.outputCount = String((isNaN(v) ? 0 : v) + 1)
            }
        }
        MouseArea {
            anchors.bottom: parent.bottom; anchors.left: parent.left; anchors.right: parent.right; height: 10
            onClicked: {
                const v = parseInt(root.outputCount || "0", 10)
                if (!isNaN(v) && v > 0) root.outputCount = String(v - 1)
            }
        }
    }

    // Row 2: Type of Output
    Text {
        x: 47; y: 58; width: 108
        horizontalAlignment: Text.AlignRight
        text: "Type of Output:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelBold
    }
    Item {
        x: 164; y: 56; width: 110; height: 20
        Rectangle { anchors.fill: parent; radius: 5; color: root.winPopupBg }
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.typeItems[root.outputTypeIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: typeChev
            width: 10; height: 14
            anchors.right: parent.right; anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            Connections {
                target: root
                function onDarkChanged() { typeChev.requestPaint() }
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
            onClicked: root.outputTypeIndex = (root.outputTypeIndex + 1) % root.typeItems.length
        }
    }

    // Card 1: Type description (17, 89, 266x92)
    Rectangle {
        x: 17; y: 89; width: 266; height: 92; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "If set to Virtual, the demultiplexer transmits any type of value. Otherwise, only values of the specified type can be transmitted."
            wrapMode: Text.WordWrap
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            lineHeight: 14
            lineHeightMode: Text.FixedHeight
            color: root.labelBold
        }
    }

    // Use Reset Value checkbox
    Item {
        x: 17; y: 194; width: 147; height: 16
        Rectangle {
            x: 0; y: 1; width: 14; height: 14; radius: 4
            color: root.useResetValue ? root.cbOnBg : root.cbOffBg
            Canvas {
                id: rstChk
                anchors.fill: parent
                visible: root.useResetValue
                onVisibleChanged: requestPaint()
                Connections {
                    target: root
                    function onDarkChanged() { rstChk.requestPaint() }
                }
                onPaint: {
                    const ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.checkInk
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2)
                    ctx.lineTo(5.9, 9.9)
                    ctx.lineTo(10.6, 4.1)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 18; y: 1
            text: "Use Reset Value"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.useResetValue = !root.useResetValue
        }
    }

    // Card 2: Reset description (17, 223, 266x68)
    Rectangle {
        x: 17; y: 223; width: 266; height: 68; radius: 10
        color: root.cardBg
        Text {
            x: 12; y: 15; width: 238
            text: "If enabled, the unused outputs of the demultiplexer will be reset to a given value."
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
