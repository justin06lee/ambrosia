import QtQuick
import Ambrosia

// Keychain Access New Password Item sheet, pixel-matched to macOS 27.3
// Keychain Access.app NewKeychainItem.nib (426×398 pt).
Rectangle {
    id: root

    implicitWidth: 426
    implicitHeight: 398
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string itemName: ""
    property string accountName: ""
    property string password: ""
    property bool showPassword: false
    property bool canAdd: itemName.length > 0 && password.length > 0

    signal cancelClicked()
    signal addClicked(string itemName, string accountName, string password)
    signal passwordAssistantClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disabledFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disabledInk: dark ? "#616060" : "#b8b8b8"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color checkOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOnTick: dark ? "#e3e2e2" : "#212121"
    readonly property color keyInk: dark ? "#9d9d9d" : "#878787"

    onDarkChanged: {
        kcKeyCanvas.requestPaint()
        entropyBar.requestPaint()
    }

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
        TextInput { x: 8; y: 6; width: parent.width - 16; height: 33; echoMode: root.showPassword ? TextInput.Normal : TextInput.Password; Accessible.passwordEdit: echoMode === TextInput.Password; text: root.password; onTextChanged: root.password = text; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13 }
    }

    // Password Assistant key button (SFPasswordAssistantButton, x: 397.5..406.0, y: 244.0..260.0)
    Item {
        x: 393.5
        y: 242
        width: 16
        height: 20

        Canvas {
            id: kcKeyCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.keyInk
                ctx.fillStyle = root.keyInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.arc(8.25, 6.2, 3.55, 0.35 * Math.PI, 2.15 * Math.PI, false)
                ctx.stroke()
                ctx.beginPath()
                ctx.arc(8.25, 5.1, 0.9, 0, Math.PI * 2)
                ctx.fill()
                ctx.beginPath()
                ctx.moveTo(6.9, 9.6)
                ctx.lineTo(6.9, 16.4)
                ctx.lineTo(8.3, 17.6)
                ctx.lineTo(9.7, 16.4)
                ctx.lineTo(9.7, 15.2)
                ctx.lineTo(10.8, 14.3)
                ctx.lineTo(9.7, 13.4)
                ctx.lineTo(9.7, 12.4)
                ctx.lineTo(10.8, 11.5)
                ctx.lineTo(9.7, 10.6)
                ctx.lineTo(9.7, 9.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.passwordAssistantClicked()
        }
    }

    Text { x: 20; y: 271; width: 386; height: 13; text: "Enter the password to be stored in the keychain."; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }

    // Password strength / entropy meter bar (SFEntropyBarView, x: 20.5..381.5, y: 288.5..303.5)
    Canvas {
        id: entropyBar
        x: 20.5
        y: 288.5
        width: 361
        height: 15
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var d = root.dark
            function rrect(rx, ry, rw, rh, r) {
                ctx.beginPath()
                ctx.moveTo(rx + r, ry)
                ctx.lineTo(rx + rw - r, ry)
                ctx.quadraticCurveTo(rx + rw, ry, rx + rw, ry + r)
                ctx.lineTo(rx + rw, ry + rh - r)
                ctx.quadraticCurveTo(rx + rw, ry + rh, rx + rw - r, ry + rh)
                ctx.lineTo(rx + r, ry + rh)
                ctx.quadraticCurveTo(rx, ry + rh, rx, ry + rh - r)
                ctx.lineTo(rx, ry + r)
                ctx.quadraticCurveTo(rx, ry, rx + r, ry)
                ctx.closePath()
            }
            // Outer 0.5pt fringe
            rrect(0, 0, width, height, 4.5)
            ctx.fillStyle = d ? "#1a1919" : "#bbbbbb"
            ctx.fill()
            // Top & bottom border bands inside clip
            ctx.save()
            rrect(0.5, 0.5, width - 1, height - 1, 4.0)
            ctx.clip()
            ctx.fillStyle = "#4b4b4b"
            ctx.fillRect(0.5, 0.5, width - 1, 0.5)
            ctx.fillStyle = "#666666"
            ctx.fillRect(0.5, 1.0, width - 1, 0.5)
            if (d) {
                ctx.fillStyle = "#787878"
                ctx.fillRect(0.5, 1.5, width - 1, 6.0)
                ctx.fillStyle = "#1e1e1e"
                ctx.fillRect(0.5, 7.5, width - 1, 6.0)
            } else {
                ctx.fillStyle = "#ffffff"
                ctx.fillRect(0.5, 1.5, width - 1, 12.0)
            }
            ctx.fillStyle = "#000000"
            ctx.fillRect(0.5, 13.5, width - 1, 1.0)
            // Left & right crisp 1pt dark edges inside clip (not overwriting top/bottom)
            ctx.fillStyle = d ? "#000000" : "#4b4b4b"
            ctx.fillRect(0.5, 1.5, 1.0, height - 3.0)
            ctx.fillRect(width - 1.5, 1.5, 1.0, height - 3.0)
            ctx.restore()
        }
    }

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
                    if (!ctx) return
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
