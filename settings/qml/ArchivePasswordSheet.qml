import QtQuick
import Ambrosia

// Archive Utility Encrypt/Extract Password sheet (PasswordForEncryptOrExtract-win-525x132, 525x132).
// Pixel-matched against macOS 27.3 Golden Gate Archive Utility.app (PasswordForEncryptOrExtract.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 525
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string password: ""
    property bool storeInKeychain: true

    signal canceled()
    signal encryptRequested()

    readonly property color labelText: dark ? "#e5e5e5" : "#262626"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#262626"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e5e5e5" : "#303030"
    readonly property color chkOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnFill: dark ? "#424141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text { x: 50; y: 24; text: "Password:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }

    Rectangle {
        x: 119; y: 19; width: 287; height: 26; radius: 7.5
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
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
                    if (!ctx) return;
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
        x: 356; y: 88; width: 66; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.canceled() }
    }

    Rectangle {
        x: 434; y: 88; width: 71; height: 24; radius: 7; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Encrypt"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.encryptRequested() }
    }
}
