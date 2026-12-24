import QtQuick
import Ambrosia

// Archive Utility password prompt sheet, pixel-matched to macOS 27.3
// Archive Utility.app ProgressView.nib (367×156 pt).
Rectangle {
    id: root

    implicitWidth: 367
    implicitHeight: 156
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: "Prompt"
    property string password: ""
    onPasswordChanged: if (pwdInput.text !== password) pwdInput.text = password
    onVisibleChanged: if (!visible) { password = ""; pwdInput.text = ""; }
    property bool storeInKeychain: true

    signal cancelClicked()
    signal okClicked(string password, bool storeInKeychain)

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"

    Text {
        x: 20; y: 20; width: 327; height: 16
        text: root.promptText
        textFormat: Text.PlainText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Text {
        x: 20; y: 48; width: 64; height: 16
        text: "Password:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 89; y: 43; width: 259; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            id: pwdInput
            x: 8; y: 0; width: parent.width - 16; height: 26
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextChanged: root.password = text
            onAccepted: root.okClicked(root.password, root.storeInKeychain)
            Keys.onEscapePressed: root.cancelClicked()
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Item {
        x: 20; y: 76; width: 260; height: 16
        Rectangle {
            width: 16; height: 16; radius: 4.5
            color: root.storeInKeychain ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.storeInKeychain
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = tick
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.2); ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Store Password in Keychain"
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.storeInKeychain = !root.storeInKeychain }
    }

    Rectangle {
        x: 208; y: 112; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 281; y: 112; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked(root.password, root.storeInKeychain) }
    }
}
