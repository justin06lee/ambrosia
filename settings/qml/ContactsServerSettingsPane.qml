import QtQuick
import Ambrosia

// macOS 26 Contacts — Accounts > Server Settings tab (341×292)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property string serverAddress: ""
    property string searchBase: ""
    property var scopes: [qsTr("Base"), qsTr("One Level"), qsTr("Subtree")]
    property int scopeIndex: 0
    property string serverPath: ""
    property string portText: ""
    property bool useSsl: false

    signal settingsEdited()

    implicitWidth: 341
    implicitHeight: 292
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    onDkChanged: scopeChevronCanvas.requestPaint()

    // Row 0: Server Address
    Text {
        x: 0
        y: 25
        width: 103
        horizontalAlignment: Text.AlignRight
        text: qsTr("Server Address:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 110.5
        y: 19
        width: 214.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: addrInput.text.length === 0
            text: qsTr("example.apple.com")
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: addrInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverAddress
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            onTextEdited: {
                root.serverAddress = text
                root.settingsEdited()
            }
        }
    }

    // Row 1: Search Base
    Text {
        x: 0
        y: 55
        width: 103
        horizontalAlignment: Text.AlignRight
        text: qsTr("Search Base:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 110.5
        y: 49
        width: 214.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: searchBaseInput.text.length === 0
            text: qsTr("ou=person, o=my company")
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: searchBaseInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.searchBase
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            onTextEdited: {
                root.searchBase = text
                root.settingsEdited()
            }
        }
    }

    // Row 2: Scope popup
    Text {
        x: 0
        y: 83
        width: 103
        horizontalAlignment: Text.AlignRight
        text: qsTr("Scope:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 111.5
        y: 80
        width: 212.5
        height: 20
        radius: 5
        color: root.dk ? "#363636" : "#efefef"

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.scopes[Math.max(0, Math.min(root.scopeIndex, root.scopes.length - 1))]
            color: root.dk ? "#dfdfdf" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        Canvas {
            id: scopeChevronCanvas
            x: parent.width - 18
            y: 3
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#262626"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.5)
                ctx.lineTo(6.5, 3.0)
                ctx.lineTo(9.0, 5.5)
                ctx.moveTo(4.0, 8.5)
                ctx.lineTo(6.5, 11.0)
                ctx.lineTo(9.0, 8.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.scopeIndex = (root.scopeIndex + 1) % root.scopes.length
                root.settingsEdited()
            }
        }
    }

    // Row 3: Server Path
    Text {
        x: 0
        y: 113
        width: 103
        horizontalAlignment: Text.AlignRight
        text: qsTr("Server Path:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 110.5
        y: 107
        width: 214.5
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: pathInput.text.length === 0
            text: qsTr("/principals/user/")
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: pathInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.serverPath
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            onTextEdited: {
                root.serverPath = text
                root.settingsEdited()
            }
        }
    }

    // Row 4: Port + Use SSL
    Text {
        x: 0
        y: 143
        width: 103
        horizontalAlignment: Text.AlignRight
        text: qsTr("Port:")
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 110.5
        y: 137
        width: 44
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3a3a3a" : "#e0e0e0"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: portInput.text.length === 0
            text: qsTr("Auto")
            color: root.dk ? "#adadad" : "#898989"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        TextInput {
            id: portInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.portText
            color: root.dk ? "#dfdfdf" : "#000000"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            onTextEdited: {
                root.portText = text
                root.settingsEdited()
            }
        }
    }

    Rectangle {
        x: 161.5
        y: 142
        width: 14
        height: 14
        radius: 4
        color: root.useSsl ? (root.dk ? "#0a84ff" : "#007aff") : (root.dk ? "#3d3d3d" : "#ebebeb")

        Canvas {
            id: sslCheckCanvas
            anchors.fill: parent
            visible: root.useSsl
            onPaint: {
                var ctx = getContext("2d")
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
        x: 180
        y: 142
        text: qsTr("Use SSL")
        color: root.dk ? "#dfdfdf" : "#262626"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useSsl = !root.useSsl
                root.settingsEdited()
            }
        }
    }
}
