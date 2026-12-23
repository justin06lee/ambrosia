import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 540
    implicitHeight: 208
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool allowThirdPartyActions: true

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia 55x55 warning triangle emblem (20, 20)
    Canvas {
        id: cautionCanvas
        x: 20
        y: 20
        width: 55
        height: 55
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            function drawRoundedTriangle(cx, topY, botY, halfW, r) {
                ctx.beginPath()
                ctx.moveTo(cx - r * 0.55, topY + r * 0.9)
                ctx.quadraticCurveTo(cx, topY - r * 0.15, cx + r * 0.55, topY + r * 0.9)
                ctx.lineTo(cx + halfW - r * 0.55, botY - r * 0.9)
                ctx.quadraticCurveTo(cx + halfW + r * 0.1, botY + r * 0.05, cx + halfW - r, botY)
                ctx.lineTo(cx - halfW + r, botY)
                ctx.quadraticCurveTo(cx - halfW - r * 0.1, botY + r * 0.05, cx - halfW + r * 0.55, botY - r * 0.9)
                ctx.closePath()
            }

            // Crisp white outer bevel triangle
            drawRoundedTriangle(27.5, 4.5, 50.5, 25.2, 5.2)
            ctx.fillStyle = "#f2f2f2"
            ctx.fill()

            // Amber-gold gradient fill
            var grad = ctx.createLinearGradient(27.5, 7, 27.5, 49)
            grad.addColorStop(0.0, "#ffe042")
            grad.addColorStop(0.55, "#f5be0f")
            grad.addColorStop(1.0, "#d99b04")
            drawRoundedTriangle(27.5, 7.6, 48.0, 22.0, 4.0)
            ctx.fillStyle = grad
            ctx.fill()

            // Exclamation mark stem & dot
            ctx.fillStyle = "#ffffff"
            ctx.beginPath()
            ctx.roundedRect(25.2, 17.5, 4.6, 17.5, 2.3, 2.3)
            ctx.fill()
            ctx.beginPath()
            ctx.arc(27.5, 41.2, 2.7, 0, Math.PI * 2)
            ctx.fill()
        }
        Connections {
            target: root
            function onDarkChanged() { cautionCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    Text {
        x: 88
        y: 20
        width: 340
        height: 16
        text: "Enable Automator Actions from Third Parties"
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.primaryText
    }

    Text {
        x: 88
        y: 47
        width: 434
        text: "Enabling Automator Actions from third parties allows developers to extend the functionality of Automator. Enabling this functionality allows actions written by third party developers to execute arbitrary actions on your behalf while you are running Workflows."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.primaryText
    }

    Item {
        x: 90
        y: 128
        width: 300
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 3.5
            color: root.allowThirdPartyActions ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: allowChk
                anchors.fill: parent
                visible: root.allowThirdPartyActions
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { allowChk.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: "Enable Automator actions from third parties"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.allowThirdPartyActions = !root.allowThirdPartyActions
        }
    }

    Rectangle {
        x: 399.5
        y: 164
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
        x: 477.5
        y: 164
        width: 42.5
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
