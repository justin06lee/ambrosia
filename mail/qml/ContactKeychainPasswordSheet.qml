import QtQuick
import Ambrosia

// Contacts Keychain Password prompt sheet, pixel-matched to macOS 27.3
// AddressBook.framework ABPasswordPanel.nib (420×227 pt).
Rectangle {
    id: root

    implicitWidth: 420
    implicitHeight: 227
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string descriptionText: "<Panel Description>\n<Do Not Localize>"
    property string reasonText: "<Panel Reason>\n<Do Not Localize>"
    property string passwordText: ""
    onPasswordTextChanged: if (pwdInput.text !== passwordText) pwdInput.text = passwordText
    property bool rememberInKeychain: false

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e3e2e2" : "#212121"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"

    Canvas {
        x: 24; y: 16; width: 64; height: 64
        onPaint: {
            const ctx = getContext("2d");
            if (!ctx) return;
            ctx.clearRect(0, 0, width, height);
            ctx.fillStyle = "#56bcf7";
            ctx.beginPath();
            ctx.moveTo(4, 15);
            ctx.quadraticCurveTo(4, 10, 9, 10);
            ctx.lineTo(23, 10);
            ctx.quadraticCurveTo(26, 10, 29, 14);
            ctx.lineTo(55, 14);
            ctx.quadraticCurveTo(60, 14, 60, 19);
            ctx.lineTo(60, 52);
            ctx.quadraticCurveTo(60, 56, 55, 56);
            ctx.lineTo(9, 56);
            ctx.quadraticCurveTo(4, 56, 4, 52);
            ctx.closePath();
            ctx.fill();
            const g = ctx.createLinearGradient(0, 18, 0, 56);
            g.addColorStop(0, "#6ad0ff");
            g.addColorStop(1, "#3baae9");
            ctx.fillStyle = g;
            ctx.beginPath();
            ctx.roundedRect(4, 18, 56, 38, 4.5, 4.5);
            ctx.fill();
        }
    }

    Text {
        x: 103; y: 31; width: 294; height: 32
        text: root.descriptionText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        lineHeight: 1.2
    }

    Text {
        x: 103; y: 69; width: 294; height: 28
        text: root.reasonText; color: Theme.dark ? "#000000" : "#000000"
        font.family: Theme.uiFont; font.pixelSize: 11
        lineHeight: 1.2
    }

    Rectangle {
        x: 102; y: 122; width: 215; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            id: pwdInput
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.passwordText; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.passwordText = text
            onAccepted: root.okClicked()
            Keys.onEscapePressed: root.cancelClicked()
        }
    }

    Item {
        x: 103; y: 155; width: 270; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.rememberInKeychain ? root.chkOn : root.chkOff
            Canvas {
                visible: root.rememberInKeychain; anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = root.chkGlyph; ctx.lineWidth = 1.8; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(4.0, 8.4); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.2, 4.6); ctx.stroke()
                }
            }
        }
        Text { x: 22; y: 0; height: 16; text: "Remember this password in my keychain"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rememberInKeychain = !root.rememberInKeychain }
    }

    Rectangle {
        x: 240; y: 184; width: 72; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 324; y: 184; width: 72; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
