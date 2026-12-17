import QtQuick
import Ambrosia

// Archive Utility encrypt/extract password dialog, pixel-matched to macOS 26
// Archive Utility.app PasswordForEncryptOrExtract.nib (525×132 pt).
Rectangle {
    id: root

    implicitWidth: 525
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string password: ""
    property bool storeInKeychain: true
    property string actionLabel: "Encrypt"

    signal cancelClicked()
    signal actionClicked(string password, bool storeInKeychain)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    Text {
        x: 50; y: 24; width: 64; height: 16
        text: "Password:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 119; y: 19; width: 287; height: 26; radius: 7
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            x: 8; y: 0; width: parent.width - 16; height: 26
            echoMode: TextInput.Password
            text: root.password
            onTextChanged: root.password = text
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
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
        x: 356; y: 88; width: 66; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 434; y: 88; width: 71; height: 24; radius: 6
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: root.actionLabel; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.actionClicked(root.password, root.storeInKeychain) }
    }
}
