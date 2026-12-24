import QtQuick
import Ambrosia

// Directory Utility Active Directory Unbind authentication sheet (ADSPanel, 406x133).
// Pixel-matched against macOS 27.3 Directory Utility.app (Active Directory.daplug/ADSPanel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 406
    implicitHeight: 133
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string username: ""
    property string password: ""

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    Text {
        x: 18
        y: 24
        width: 70
        horizontalAlignment: Text.AlignRight
        text: "Username:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 93
        y: 19
        width: 294
        height: 26
        radius: 7.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.username
            onTextEdited: root.username = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 22
        y: 49
        width: 66
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        color: root.labelText
    }
    Rectangle {
        x: 93
        y: 44
        width: 294
        height: 26
        radius: 7.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.labelText
            clip: true
        }
    }

    // Shared 1pt composited bezel seam where Username & Password bezels meet (y=44)
    Rectangle {
        x: 99
        y: 44
        width: 282
        height: 1
        color: root.dark ? "#4a4848" : "#b8b8b8"
    }

    // Cancel (240, 89, 66x24)
    Rectangle {
        x: 240
        y: 89
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (318, 89, 66x24)
    Rectangle {
        x: 318
        y: 89
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            color: root.btnText
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
