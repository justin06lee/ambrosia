import QtQuick
import Ambrosia

// macOS 27.3 Calendar — Accounts > Server Settings tab (341×312)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string serverAddress: ""
    property string serverPath: ""
    property string portText: ""
    property bool useSsl: false
    property bool useKerberos: false
    property string externalServer: ""
    property string externalPath: ""
    property string externalPortText: ""
    property bool externalUseSsl: false

    signal settingsEdited()

    implicitWidth: 341
    implicitHeight: 312
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    // Row 0: Server Address
    Text {
        x: 0
        y: 20
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("Server Address:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 15
        width: 203
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: srvAddrInput.text.length === 0
            text: qsTr("example.apple.com")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: srvAddrInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverAddress
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.serverAddress = text
                root.settingsEdited()
            }
        }
    }

    // Row 1: Server Path
    Text {
        x: 0
        y: 46
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("Server Path:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 41
        width: 203
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: srvPathInput.text.length === 0
            text: qsTr("/calendars/user/")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: srvPathInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverPath
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.serverPath = text
                root.settingsEdited()
            }
        }
    }

    // Row 2: Port + Use SSL
    Text {
        x: 0
        y: 72
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("Port:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 67
        width: 92
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: port1Input.text.length === 0
            text: qsTr("Auto")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: port1Input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.portText
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.portText = text
                root.settingsEdited()
            }
        }
    }

    Rectangle {
        x: 218
        y: 72
        width: 14
        height: 14
        radius: 4
        color: root.useSsl ? Theme.accent.bg : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: ssl1Tick
            anchors.fill: parent
            visible: root.useSsl
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(5.9, 9.7)
                ctx.lineTo(10.6, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useSsl = !root.useSsl
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 236.5
        y: 72
        text: qsTr("Use SSL")
        color: root.dk ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useSsl = !root.useSsl
                root.settingsEdited()
            }
        }
    }

    // Row 3: Use Kerberos v5 for authentication
    Rectangle {
        x: 120
        y: 98
        width: 14
        height: 14
        radius: 4
        color: root.useKerberos ? Theme.accent.bg : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: kerbTick
            anchors.fill: parent
            visible: root.useKerberos
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(5.9, 9.7)
                ctx.lineTo(10.6, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useKerberos = !root.useKerberos
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 138.5
        y: 98
        text: qsTr("Use Kerberos v5 for authentication")
        color: root.dk ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useKerberos = !root.useKerberos
                root.settingsEdited()
            }
        }
    }

    // Horizontal divider (x=9, y=119.5, w=323)
    Rectangle {
        x: 9
        y: 119.5
        width: 323
        height: 1
        color: root.dk ? "#424242" : "#eaeaea"
    }

    // Row 4: External Server
    Text {
        x: 0
        y: 133
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("External Server:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 128
        width: 203
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: extSrvInput.text.length === 0
            text: qsTr("example.apple.com")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: extSrvInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.externalServer
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.externalServer = text
                root.settingsEdited()
            }
        }
    }

    // Row 5: External Server Path
    Text {
        x: 0
        y: 159
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("Server Path:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 154
        width: 203
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: extPathInput.text.length === 0
            text: qsTr("/calendars/user/")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: extPathInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.externalPath
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.externalPath = text
                root.settingsEdited()
            }
        }
    }

    // Row 6: External Port + Use SSL
    Text {
        x: 0
        y: 185
        width: 111
        horizontalAlignment: Text.AlignRight
        text: qsTr("Port:")
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        font.letterSpacing: Theme.trackingFor(11)
    }

    Rectangle {
        x: 119
        y: 180
        width: 92
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: port2Input.text.length === 0
            text: qsTr("Auto")
            color: root.dk ? "#9e9e9e" : "#777777"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
        }

        TextInput {
            id: port2Input
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.externalPortText
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.letterSpacing: Theme.trackingFor(11)
            onTextEdited: {
                root.externalPortText = text
                root.settingsEdited()
            }
        }
    }

    Rectangle {
        x: 218
        y: 185
        width: 14
        height: 14
        radius: 4
        color: root.externalUseSsl ? Theme.accent.bg : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: ssl2Tick
            anchors.fill: parent
            visible: root.externalUseSsl
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 1.6
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.4, 7.2)
                ctx.lineTo(5.9, 9.7)
                ctx.lineTo(10.6, 4.4)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.externalUseSsl = !root.externalUseSsl
                root.settingsEdited()
            }
        }
    }

    Text {
        x: 236.5
        y: 185
        text: qsTr("Use SSL")
        color: root.dk ? "#dedddd" : "#272727"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.letterSpacing: Theme.trackingFor(11)

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.externalUseSsl = !root.externalUseSsl
                root.settingsEdited()
            }
        }
    }
}
