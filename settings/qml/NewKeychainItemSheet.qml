import QtQuick
import Ambrosia

// Keychain Access New Password Item sheet, pixel-matched to macOS 26
// Keychain Access.app NewKeychainItem.nib (426×398 pt).
Rectangle {
    id: root

    implicitWidth: 426
    implicitHeight: 398
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string itemName: ""
    property string accountName: ""
    property string password: ""
    property bool showPassword: false
    property bool canAdd: itemName.length > 0 && password.length > 0

    signal cancelClicked()
    signal addClicked(string itemName, string accountName, string password)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disabledFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disabledInk: Theme.dark ? "#767676" : "#9c9c9c"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color checkOffFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color checkOnFill: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color checkOnTick: Theme.dark ? "#e1e1e1" : "#202020"

    Text { x: 20; y: 20; width: 386; height: 16; text: "Keychain Item Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 19; y: 43; width: 388; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 8; y: 0; width: parent.width - 16; height: 26; text: root.itemName; onTextChanged: root.itemName = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter }
    }
    Text {
        x: 20; y: 76; width: 386; height: 26
        text: "Enter a name for this keychain item. If you are adding an Internet password item, enter its URL here (for example: https://www.apple.com)."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; wrapMode: Text.WordWrap
    }

    Text { x: 20; y: 117; width: 386; height: 16; text: "Account Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 19; y: 139; width: 388; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 8; y: 0; width: parent.width - 16; height: 26; text: root.accountName; onTextChanged: root.accountName = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter }
    }
    Text { x: 20; y: 172; width: 386; height: 13; text: "Enter the account name associated with this keychain item."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }

    Text { x: 20; y: 196; width: 362; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 19; y: 219; width: 364; height: 45; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 8; y: 6; width: parent.width - 16; height: 33; echoMode: root.showPassword ? TextInput.Normal : TextInput.Password; text: root.password; onTextChanged: root.password = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    }
    Text { x: 20; y: 271; width: 386; height: 13; text: "Enter the password to be stored in the keychain."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }

    Item {
        x: 20; y: 332; width: 130; height: 14
        Rectangle {
            width: 14; height: 14; radius: 4
            color: root.showPassword ? root.checkOnFill : root.checkOffFill
            Canvas {
                visible: root.showPassword
                anchors.fill: parent
                property color tick: root.checkOnTick
                onTickChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = tick; ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 7.2); ctx.lineTo(6.0, 9.8); ctx.lineTo(10.6, 4.2); ctx.stroke()
                }
            }
        }
        Text { x: 19; y: 0; height: 14; text: "Show Password"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.showPassword = !root.showPassword }
    }

    Rectangle {
        x: 250; y: 354; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 334; y: 354; width: 72; height: 24; radius: 6; color: root.canAdd ? root.ctrlFill : root.disabledFill
        Text { anchors.centerIn: parent; text: "Add"; color: root.canAdd ? root.ctrlInk : root.disabledInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canAdd; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.addClicked(root.itemName, root.accountName, root.password) }
    }
}
