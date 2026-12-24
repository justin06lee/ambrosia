// SecurityPassphrasePromptSheet.qml — macOS 27.3 SecurityAgent Passphrase Prompt sheet
// Nib: SecurityAgent.bundle/GenericPassphraseGet (444x202)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 444
    implicitHeight: 202
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property bool matchNib: false
    property string heading: ""
    property string detail: ""
    property string password: ""
    property bool rememberInKeychain: true
    property bool showPassword: true
    signal helpClicked()
    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color cbInk: dark ? "#e3e3e3" : "#242424"
    readonly property color checkStroke: matchNib ? (dark ? "#e3e2e2" : "#212121") : "#ffffff"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnPressedFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color cbOffFill: dark ? "#343434" : "#dedede"
    readonly property color cbOnFill: matchNib ? (dark ? "#3e3e3e" : "#d4d4d4") : "#017aff"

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
                property color strokeColor: root.checkStroke
                onStrokeColorChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = strokeColor
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.cbInk
            verticalAlignment: Text.AlignVCenter
            renderType: Text.NativeRendering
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
        font.variableAxes: ({ opsz: 13 })
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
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
            Accessible.passwordEdit: echoMode === TextInput.Password
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            renderType: Text.NativeRendering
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
        color: helpMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: helpMa
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    Rectangle {
        x: 272; y: 158; width: 70; height: 24; radius: 6
        color: cancelMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 354; y: 158; width: 70; height: 24; radius: 6
        color: okMa.pressed ? root.btnPressedFill : root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
