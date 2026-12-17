import QtQuick
import Ambrosia

// Terminal.app Add Remote Service sheet (ServiceBrowser, 391x200).
// Pixel-matched against macOS 26 Terminal.app (ServiceBrowser.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 391
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string serviceName: ""
    property string bonjourName: ""
    property string commandPath: ""
    property bool includeUsername: false

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color placeholderText: dark ? "#7a7a7a" : "#999999"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color checkFill: dark ? "#343434" : "#dedede"
    readonly property color checkActiveFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

    // Service Name
    Text {
        x: 62.5
        y: 24
        width: 92
        horizontalAlignment: Text.AlignRight
        text: "Service Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 159.5
        y: 19
        width: 212.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.serviceName.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Secure Shell"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.serviceName
            onTextEdited: root.serviceName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Bonjour Name
    Text {
        x: 61
        y: 58
        width: 93.5
        horizontalAlignment: Text.AlignRight
        text: "Bonjour Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 159.5
        y: 53
        width: 212.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.bonjourName.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "_ssh._tcp."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.bonjourName
            onTextEdited: root.bonjourName = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Command to execute
    Text {
        x: 18
        y: 92
        width: 136.5
        horizontalAlignment: Text.AlignRight
        text: "Command to execute:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 159.5
        y: 87
        width: 212.5
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.commandPath.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "/usr/bin/ssh"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.placeholderText
        }
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.commandPath
            onTextEdited: root.commandPath = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Include user name in command checkbox (160.5, 120)
    Item {
        x: 160.5
        y: 120
        width: 215
        height: 16

        Rectangle {
            width: 16
            height: 16
            radius: 4
            color: root.includeUsername ? root.checkActiveFill : root.checkFill

            Text {
                visible: root.includeUsername
                anchors.centerIn: parent
                text: "\u2713"
                font.pixelSize: 11
                font.weight: Font.Bold
                color: root.dark ? "#e1e1e1" : "#202020"
            }
        }
        Text {
            x: 22
            y: 0
            text: "Include user name in command"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.includeUsername = !root.includeUsername
        }
    }

    // Cancel (219, 156, 70x24)
    Rectangle {
        x: 219
        y: 156
        width: 70
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (301, 156, 70x24)
    Rectangle {
        x: 301
        y: 156
        width: 70
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
