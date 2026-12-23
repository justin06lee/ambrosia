import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 484
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property var channels: matchNib ? [""] : ["36 (5 GHz)", "44 (5 GHz)", "149 (5 GHz)", "6 (2.4 GHz)"]
    property int channelIndex: 0
    property var widths: matchNib ? [""] : ["20 MHz", "40 MHz", "80 MHz", "160 MHz"]
    property int widthIndex: 0
    property bool capturing: false

    signal toggleCaptureClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color chevronColor: dark ? "#dcdcdc" : "#404040"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 18
        y: 20
        width: 448
        text: "Use your Mac as a dedicated sniffer to capture Wi-Fi traffic. Choose a channel and channel width, then click 'Start' to begin."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Text {
        x: 18
        y: 60
        width: 448
        text: "Click 'Stop' when you are finished and a wireless capture file will be created in /var/tmp."
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // Channel row
    Text {
        x: 96.5
        y: 126
        width: 57.5
        height: 16
        text: "Channel:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 160
        y: 122
        width: 304
        height: 24
        radius: 6
        color: chMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.channels[root.channelIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: chChev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { chChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: chMa
            anchors.fill: parent
            onClicked: root.channelIndex = (root.channelIndex + 1) % root.channels.length
        }
    }

    // Width row
    Text {
        x: 110
        y: 155
        width: 44
        height: 16
        text: "Width:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Rectangle {
        x: 160
        y: 152.5
        width: 304
        height: 24
        radius: 6
        color: wMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            x: 10
            y: 0
            width: parent.width - 28
            height: parent.height
            text: root.widths[root.widthIndex] || ""
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: wChev
            x: parent.width - 18
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3, 4.5); ctx.lineTo(6, 1.8); ctx.lineTo(9, 4.5)
                ctx.moveTo(3, 7.5); ctx.lineTo(6, 10.2); ctx.lineTo(9, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { wChev.requestPaint() }
            }
            Component.onCompleted: requestPaint()
        }

        MouseArea {
            id: wMa
            anchors.fill: parent
            onClicked: root.widthIndex = (root.widthIndex + 1) % root.widths.length
        }
    }

    // Start / Stop button
    Rectangle {
        x: 384
        y: 183
        width: 80
        height: 24
        radius: 6
        color: startMa.pressed ? root.btnPressedBg : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.capturing ? "Stop" : "Start"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        MouseArea {
            id: startMa
            anchors.fill: parent
            onClicked: {
                root.capturing = !root.capturing
                root.toggleCaptureClicked()
            }
        }
    }
}
