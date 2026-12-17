import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Add Identity sheet, pixel-matched to macOS 26
// Ticket Viewer.app KTVDialogs.nib (490×251 pt).
Rectangle {
    id: root

    implicitWidth: 490
    implicitHeight: 251
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias identity: idInput.text
    property alias password: pwInput.text
    property bool rememberInKeychain: false
    property bool canContinue: identity.length > 0 && password.length > 0

    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color ctrlBg: Theme.dark ? "#343434" : "#dedede"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#767676" : "#9c9c9c"

    // Key outline glyph (33.3×50 at 28,24.5)
    Canvas {
        x: 28; y: 24.5; width: 34; height: 50
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = Theme.dark ? "#8e8e93" : "#6e6e73"
            ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(16.5, 13.5, 11, 0, Math.PI * 2); ctx.stroke()
            ctx.fillStyle = Theme.dark ? "#8e8e93" : "#6e6e73"
            ctx.beginPath(); ctx.arc(16.5, 10.5, 2.2, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath()
            ctx.moveTo(13.5, 24.5); ctx.lineTo(13.5, 44.5); ctx.lineTo(16.5, 47.5); ctx.lineTo(22.5, 41.5)
            ctx.lineTo(19.5, 38.5); ctx.lineTo(22.5, 35.5); ctx.lineTo(19.5, 32.5); ctx.lineTo(19.5, 24.5)
            ctx.stroke()
        }
    }

    Text {
        x: 101; y: 33; width: 369; height: 32
        text: "Ticket Viewer requires that you type your Kerberos identity and the associated password."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text { x: 11; y: 90; width: 71; height: 16; text: "Identity:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 85; width: 382; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: idInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 11; y: 123; width: 71; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 89; y: 118; width: 382; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: pwInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Rectangle {
        x: 90; y: 151; width: 16; height: 16; radius: 4.5; color: root.ctrlBg
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.rememberInKeychain = !root.rememberInKeychain }
    }
    Text {
        x: 112; y: 151; height: 16
        text: "Remember password in my keychain"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 301; y: 208; width: 78.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 391.5; y: 208; width: 78.5; height: 24; radius: 6; color: root.canContinue ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.canContinue ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canContinue; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.continueClicked() }
    }
}
