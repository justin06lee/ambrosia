import QtQuick
import Ambrosia

// Terminal.app Add Remote Service sheet (ServiceBrowser, 391x200).
// Pixel-matched against macOS 27.3 Terminal.app (ServiceBrowser.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 391
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string serviceName: ""
    property string bonjourName: ""
    property string commandPath: ""
    property bool includeUsername: false

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderText: dark ? "#adadad" : "#898989"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkActiveFill: activeControls ? "#007aff" : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    // Service Name
    Text {
        x: 60
        y: 24.5
        width: 91.5
        horizontalAlignment: Text.AlignRight
        text: "Service Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.placeholderText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.labelText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Bonjour Name
    Text {
        x: 58.5
        y: 58.5
        width: 93
        horizontalAlignment: Text.AlignRight
        text: "Bonjour Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.placeholderText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.labelText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Command to execute
    Text {
        x: 15.5
        y: 92.5
        width: 136
        horizontalAlignment: Text.AlignRight
        text: "Command to execute:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        color: root.labelText
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.placeholderText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.labelText
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
                renderType: Text.NativeRendering
                font.variableAxes: ({ "opsz": 11 })
            }
        }
        Text {
            x: 22
            y: 0
            text: "Include user name in command"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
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
            font.weight: root.dark ? 500 : 400
            color: root.btnText
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
