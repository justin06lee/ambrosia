// macOS 27 Audio Network Send pane — pixel-matched to AUNetSend-view-343x205
// (CoreAudioAUUI.bundle) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 343
    implicitHeight: 205
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string statusText: ""
    property bool connected: true
    property int formatIndex: 0
    property string portText: ""
    property string bonjourName: ""
    property string password: ""

    readonly property var formats: [
        "32 bit floating point PCM",
        "24 bit integer PCM",
        "16 bit integer PCM",
        "24 bit Apple Lossless",
        "16 bit Apple Lossless",
        "µ-Law",
        "IMA 4:1",
        "AAC 128 kbps per channel",
        "AAC 96 kbps per channel",
        "AAC 64 kbps per channel"
    ]

    signal disconnectClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#474646" : "#dbdbdb"
    readonly property color ctrlFill: dark ? "#424141" : "#e9e9e9"
    readonly property color ctrlText: dark ? "#e6e6e6" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Top grouped card (Status, Data Format, Port)
    Rectangle {
        x: 12
        y: -1
        width: 328.5
        height: 94
        radius: 10
        color: root.boxFill
    }

    Text {
        x: 22
        y: 10
        width: 70
        height: 14
        text: "Status:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 98
        y: 10
        width: 140
        height: 14
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 249
        y: 7
        width: 79.5
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: root.connected ? "Disconnect" : "Connect"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.connected = !root.connected
                root.disconnectClicked()
            }
        }
    }

    Text {
        x: 22
        y: 35
        width: 70
        height: 14
        text: "Data Format:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    // Data Format popup
    Rectangle {
        x: 98
        y: 32
        width: 229.5
        height: 20
        radius: 5
        color: root.ctrlFill

        Text {
            x: 10
            y: 0
            width: 200
            height: 20
            text: root.formats[root.formatIndex]
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: formatChevron
            x: 214
            y: 4
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // up chevron
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(4.75, 1.75)
                ctx.lineTo(7.5, 4.5)
                ctx.stroke()
                // down chevron
                ctx.beginPath()
                ctx.moveTo(2.0, 7.5)
                ctx.lineTo(4.75, 10.25)
                ctx.lineTo(7.5, 7.5)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { formatChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.formatIndex = (root.formatIndex + 1) % root.formats.length
        }
    }

    Text {
        x: 22
        y: 63
        width: 70
        height: 14
        text: "Port:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 97
        y: 58
        width: 99.5
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.portText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.portText = text
        }
    }

    // Options header
    Text {
        x: 19
        y: 101
        width: 49
        height: 14
        text: "Options"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Bottom grouped card (Bonjour name, Password)
    Rectangle {
        x: 12
        y: 113
        width: 328.5
        height: 80
        radius: 10
        color: root.boxFill
    }

    Text {
        x: 30
        y: 130
        width: 91
        height: 14
        text: "Bonjour name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 126.5
        y: 127
        width: 202
        height: 22
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.bonjourName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.bonjourName = text
        }
    }

    Text {
        x: 30
        y: 162
        width: 91
        height: 14
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.labelColor
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 126.5
        y: 155
        width: 203
        height: 24
        radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            text: root.password
            echoMode: TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.labelColor
            verticalAlignment: Text.AlignVCenter
            clip: true
            onTextEdited: root.password = text
        }
    }
}
