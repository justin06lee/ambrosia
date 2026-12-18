// SecurityPassphrasePromptSheet.qml — macOS 26 SecurityAgent Passphrase Prompt sheet
// Nib: SecurityAgent.bundle/GenericPassphraseGet-win-444x194 (444x202)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 444
    implicitHeight: 202
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: ""
    property string detail: ""
    property string password: ""
    property bool rememberInKeychain: true
    property bool showPassword: true
    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color cbOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"

    component CheckRow: Item {
        property string label: ""
        property bool checked: false
        signal toggled()
        height: 16
        width: 242

        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4
            color: parent.checked ? root.cbOnFill : root.cbOffFill
            Canvas {
                id: chk
                anchors.fill: parent
                visible: parent.parent.checked
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.ctrlInk
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: Theme
                    function onDarkChanged() { chk.requestPaint() }
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            onClicked: parent.toggled()
        }
    }

    Text {
        x: 94; y: 70; width: 64; height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 165; y: 65; width: 260; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.password
            onTextChanged: root.password = text
            echoMode: root.showPassword ? TextInput.Normal : TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    CheckRow {
        x: 166; y: 98; width: 242
        label: "Remember password in my keychain"
        checked: root.rememberInKeychain
        onToggled: root.rememberInKeychain = !root.rememberInKeychain
    }

    CheckRow {
        x: 166; y: 122; width: 150
        label: "Show password"
        checked: root.showPassword
        onToggled: root.showPassword = !root.showPassword
    }

    Rectangle {
        x: 20; y: 158; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    Rectangle {
        x: 272; y: 158; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 354; y: 158; width: 70; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
