// WirelessCaptureSnifferSheet.qml — Wireless Diagnostics Wi-Fi frame capture sniffer sheet
// Reference: macOS 27.3 Golden Gate WDCapture (484x227)
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 484
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight

    property string selectedChannel: ""
    property string selectedWidth: ""
    property var channelOptions: ["1 (2.4 GHz)", "6 (2.4 GHz)", "11 (2.4 GHz)", "36 (5 GHz)", "44 (5 GHz)", "149 (5 GHz)"]
    property var widthOptions: ["20 MHz", "40 MHz", "80 MHz", "160 MHz"]
    property bool capturing: false

    signal startToggled(bool capturing, string channel, string channelWidth)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color controlBg: dark ? "#353333" : "#ebebeb"
    readonly property color controlPressedBg: dark ? "#464444" : "#dcdcdc"
    readonly property color controlText: dark ? "#e0e0e0" : "#242424"
    readonly property color chevronColor: dark ? "#e0e0e0" : "#242424"

    onDarkChanged: {
        chanChevron.requestPaint()
        widthChevron.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 19
        width: 444
        wrapMode: Text.WordWrap
        lineHeight: 1.08
        text: "Use your Mac as a dedicated sniffer to capture Wi-Fi traffic. Choose a channel and channel width, then click 'Start' to begin."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Text {
        x: 20
        y: 58
        width: 444
        wrapMode: Text.WordWrap
        lineHeight: 1.08
        text: "Click 'Stop' when you are finished and a wireless capture file will be created in /var/tmp."
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    // Channel row
    Text {
        x: 20
        y: 126
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "Channel:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Rectangle {
        x: 160
        y: 122
        width: 304
        height: 24
        radius: 6
        color: chanArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedChannel
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: chanChevron
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5); ctx.lineTo(5.0, 1.5); ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: chanArea
            anchors.fill: parent
            onClicked: {
                var idx = root.channelOptions.indexOf(root.selectedChannel)
                root.selectedChannel = root.channelOptions[(idx + 1) % root.channelOptions.length]
            }
        }
    }

    // Width row
    Text {
        x: 20
        y: 156.5
        width: 132
        horizontalAlignment: Text.AlignRight
        text: "Width:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
    }

    Rectangle {
        x: 160
        y: 152.5
        width: 304
        height: 24
        radius: 6
        color: widthArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            x: 10
            width: parent.width - 30
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedWidth
            elide: Text.ElideRight
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        Canvas {
            id: widthChevron
            x: parent.width - 18
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevronColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5); ctx.lineTo(5.0, 1.5); ctx.lineTo(8.0, 4.5)
                ctx.moveTo(2.0, 7.5); ctx.lineTo(5.0, 10.5); ctx.lineTo(8.0, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            id: widthArea
            anchors.fill: parent
            onClicked: {
                var idx = root.widthOptions.indexOf(root.selectedWidth)
                root.selectedWidth = root.widthOptions[(idx + 1) % root.widthOptions.length]
            }
        }
    }

    // Start / Stop button
    Rectangle {
        x: 384
        y: 183
        width: 80
        height: 24
        radius: 6
        color: startArea.pressed ? root.controlPressedBg : root.controlBg

        Text {
            anchors.centerIn: parent
            text: root.capturing ? "Stop" : "Start"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }

        MouseArea {
            id: startArea
            anchors.fill: parent
            onClicked: {
                root.capturing = !root.capturing
                root.startToggled(root.capturing, root.selectedChannel, root.selectedWidth)
            }
        }
    }
}
