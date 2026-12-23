import QtQuick
import Ambrosia

// Platform SSO smart card identity & PIN prompt (macOS 27.3 POUISmartCardViewController, 194x76).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptLabel: "Smart Card"
    property string selectedIdentity: ""
    property string pin: ""

    implicitWidth: 194
    implicitHeight: 76
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: root.dark ? "#8b8b8b" : "#9e9e9e"
    readonly property color popBg: root.dark ? "#353333" : "#ebebeb"
    readonly property color popInk: root.dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: 194
        height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "Label" : root.promptLabel
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Smart card identity popup (x=0, y=22, w=194, h=24)
    Rectangle {
        x: 0
        y: 22
        width: 194
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            text: root.matchNib ? "" : root.selectedIdentity
            color: root.popInk
            font.family: Theme.uiFont
            font.pixelSize: 11
        }

        Canvas {
            anchors.right: parent.right
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            width: 9
            height: 12
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popInk
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.8, 4.4); ctx.lineTo(4.5, 1.8); ctx.lineTo(7.2, 4.4)
                ctx.moveTo(1.8, 7.6); ctx.lineTo(4.5, 10.2); ctx.lineTo(7.2, 7.6)
                ctx.stroke()
            }
        }
    }

    // Smart card PIN field (outer 1pt AppKit rim at x=-1, y=53, w=196, h=24)
    Item {
        anchors.fill: parent
        clip: true

        Canvas {
            x: -1
            y: 53
            width: 196
            height: 24
            property bool cDark: root.dark
            onCDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.beginPath()
                ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 6.5, 6.5)
                ctx.fillStyle = root.fieldBg
                ctx.fill()
                ctx.strokeStyle = root.fieldRim
                ctx.lineWidth = 1.0
                ctx.stroke()
            }

            Text {
                x: 7
                anchors.verticalCenter: parent.verticalCenter
                visible: root.pin.length === 0
                text: "PIN"
                color: root.placeholderInk
                font.family: Theme.uiFont
                font.pixelSize: 11
            }

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 7
                anchors.rightMargin: 7
                verticalAlignment: TextInput.AlignVCenter
                echoMode: TextInput.Password
                Accessible.passwordEdit: true
                text: root.pin
                onTextEdited: root.pin = text
                color: root.primaryInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                clip: true
            }
        }
    }
}
