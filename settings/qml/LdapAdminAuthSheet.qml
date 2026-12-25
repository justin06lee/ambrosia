import QtQuick
import Ambrosia

// Directory Utility LDAPv3 Directory Administrator authentication sheet (LDAPv3Panel, 488x150).
// Pixel-matched against macOS 27.3 Golden Gate Directory Utility.app (LDAPv3.daplug/LDAPv3Panel.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 488
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string administrator: ""
    property string password: ""
    property string statusText: "<programmatically generated>"

    signal cancelled()
    signal accepted()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 18
        y: 24
        width: 149
        horizontalAlignment: Text.AlignRight
        text: "Directory Administrator:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 172
        y: 19
        width: 297
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.administrator
            onTextEdited: root.administrator = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 101
        y: 56
        width: 66
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.labelText
        renderType: Text.NativeRendering
    }
    Rectangle {
        x: 172
        y: 51
        width: 297
        height: 26
        radius: 6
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
            font.variableAxes: ({ opsz: 13 })
            color: root.labelText
            clip: true
        }
    }

    Text {
        visible: root.statusText.length > 0
        x: 42
        y: 85
        width: 428
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.labelText
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Cancel (324, 106, 66x24)
    Rectangle {
        x: 324
        y: 106
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnText
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // OK (402, 106, 66x24)
    Rectangle {
        x: 402
        y: 106
        width: 66
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.btnText
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
