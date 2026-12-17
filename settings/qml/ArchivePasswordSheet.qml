import QtQuick
import Ambrosia

// Archive Utility Encrypt/Extract Password sheet (PasswordForEncryptOrExtract-win-525x132, 525x132).
// Pixel-matched against macOS 26 Archive Utility.app (PasswordForEncryptOrExtract.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 525
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string password: ""
    property bool storeInKeychain: true

    signal canceled()
    signal encryptRequested()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color ctrlText: dark ? "#dddddd" : "#262626"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"
    readonly property color chkOffFill: dark ? "#343434" : "#dedede"
    readonly property color chkOnFill: dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color chkGlyph: dark ? "#e1e1e1" : "#202020"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Text { x: 50; y: 24; text: "Password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 119; y: 19; width: 287; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.password
            font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText
            onTextEdited: root.password = text
        }
    }

    Item {
        x: 120; y: 52; width: 205; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.storeInKeychain ? root.chkOnFill : root.chkOffFill
            Canvas {
                id: pwChk
                anchors.fill: parent; visible: root.storeInKeychain
                property bool darkMode: root.dark
                onDarkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);
                    ctx.strokeStyle = root.chkGlyph.toString();
                    ctx.lineWidth = 1.6; ctx.lineCap = "round"; ctx.lineJoin = "round";
                    ctx.beginPath(); ctx.moveTo(4, 8.3); ctx.lineTo(6.8, 11.2); ctx.lineTo(12, 4.8); ctx.stroke();
                }
            }
        }
        Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: "Store Password in Keychain"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.ctrlText }
        MouseArea { anchors.fill: parent; onClicked: root.storeInKeychain = !root.storeInKeychain }
    }

    Rectangle {
        x: 356; y: 88; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.canceled() }
    }

    Rectangle {
        x: 434; y: 88; width: 71; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Encrypt"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.encryptRequested() }
    }
}
