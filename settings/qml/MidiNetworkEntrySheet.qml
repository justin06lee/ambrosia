import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Audio MIDI Setup — Network Directory Entry sheet (MIDINetworkDriverInspector.nib, 352×162)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string entryName: ""
    property string hostAddress: ""
    property string portNumber: ""

    signal canceled()
    signal confirmed(string name, string address, string port)

    implicitWidth: 352
    implicitHeight: 162
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    // Row 0: Name
    Text {
        x: 0
        y: 25
        width: 71.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Name:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 79
        y: 19
        width: 253
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: nameInput.text.length === 0
            text: qsTr("entry name")
            color: root.dk ? "#a6a5a5" : "#828282"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.entryName
            color: root.dk ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            onTextEdited: root.entryName = text
        }
    }

    // Row 1: Address
    Text {
        x: 0
        y: 57
        width: 71.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Address:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 79
        y: 51
        width: 253
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: addrInput.text.length === 0
            text: qsTr("host.example.com")
            color: root.dk ? "#a6a5a5" : "#828282"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            id: addrInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.hostAddress
            color: root.dk ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            onTextEdited: root.hostAddress = text
        }
    }

    // Row 2: Port
    Text {
        x: 0
        y: 89
        width: 71.5
        horizontalAlignment: Text.AlignRight
        text: qsTr("Port:")
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 79
        y: 83
        width: 253
        height: 26
        radius: 6
        color: root.dark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#333333" : "#d1d1d1"

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: portInput.text.length === 0
            text: qsTr("5004")
            color: root.dk ? "#a6a5a5" : "#828282"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        TextInput {
            id: portInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.portNumber
            color: root.dk ? "#fbfbfb" : "#050505"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            onTextEdited: root.portNumber = text
        }
    }

    // Cancel button (189, 119, 66×24, r=6)
    Rectangle {
        x: 189
        y: 119
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("Cancel")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK button (265, 119, 66×24, r=6)
    Rectangle {
        x: 265
        y: 119
        width: 66
        height: 24
        radius: 6
        color: root.dark ? "#303030" : "#e3e3e3"

        Text {
            anchors.centerIn: parent
            text: qsTr("OK")
            color: root.dk ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.confirmed(root.entryName, root.hostAddress, root.portNumber)
        }
    }
}
