import QtQuick
import Ambrosia

// Archive Utility encrypt/extract password dialog, pixel-matched to macOS 27.3
// Archive Utility.app PasswordForEncryptOrExtract.nib (525×132 pt).
Rectangle {
    id: root

    implicitWidth: 525
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string password: ""
    onPasswordChanged: if (pwdInput.text !== password) pwdInput.text = password
    onVisibleChanged: if (!visible) { password = ""; pwdInput.text = ""; }
    property bool storeInKeychain: true
    property string actionLabel: "Encrypt"

    signal cancelClicked()
    signal actionClicked(string password, bool storeInKeychain)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color checkInk: dark ? "#e3e3e3" : "#343434"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color checkOffFill: dark ? "#403f3f" : "#ebebeb"
    readonly property color checkOnFill: activeControls ? Theme.accent.bg : (dark ? "#4c4b4b" : "#e2e2e2")
    readonly property color checkOnTick: activeControls ? "#ffffff" : (dark ? "#e5e5e5" : "#262626")

    Text {
        x: 50; y: 24.5; width: 64; height: 16
        text: "Password:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 119; y: 19; width: 287; height: 26; radius: 7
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
            onAccepted: root.actionClicked(root.password, root.storeInKeychain)
            Keys.onEscapePressed: root.cancelClicked()
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: TextInput.AlignVCenter
        }
    }

    Item {
        x: 120; y: 52; width: 220; height: 16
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
            x: 22; y: 0.5; height: 16
            text: "Store Password in Keychain"
            color: root.checkInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.storeInKeychain = !root.storeInKeychain }
    }

    Rectangle {
        x: 356; y: 88; width: 66; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 434; y: 88; width: 71; height: 24; radius: 7
        color: root.ctrlFill
        Text { anchors.centerIn: parent; anchors.horizontalCenterOffset: -1; anchors.verticalCenterOffset: 0.5; text: root.actionLabel; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionClicked(root.password, root.storeInKeychain) }
    }
}
