import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Add Identity sheet, pixel-matched to macOS 27.3 Golden Gate
// Ticket Viewer.app KTVDialogs.nib (490×251 pt).
Rectangle {
    id: root

    implicitWidth: 490
    implicitHeight: 251
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property alias identity: idInput.text
    property alias password: pwInput.text
    property bool rememberInKeychain: true
    property string errorMessage: "Error messages"
    property bool canContinue: true

    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlBg: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#616060" : "#b8b8b8"

    // Key outline glyph (33.3×50 at 28,24.5)
    Canvas {
        id: addKeyIcon
        x: 28; y: 24.5; width: 34; height: 50
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = root.dark ? "#98989d" : "#6e6e73"
            ctx.lineWidth = 2.6; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(16.5, 13.5, 11, 0, Math.PI * 2); ctx.stroke()
            ctx.fillStyle = root.dark ? "#98989d" : "#6e6e73"
            ctx.beginPath(); ctx.arc(16.5, 10.5, 2.2, 0, Math.PI * 2); ctx.fill()
            ctx.beginPath()
            ctx.moveTo(13.5, 24.5); ctx.lineTo(13.5, 44.5); ctx.lineTo(16.5, 47.5); ctx.lineTo(22.5, 41.5)
            ctx.lineTo(19.5, 38.5); ctx.lineTo(22.5, 35.5); ctx.lineTo(19.5, 32.5); ctx.lineTo(19.5, 24.5)
            ctx.stroke()
        }
        Connections { target: root; function onDarkChanged() { addKeyIcon.requestPaint() } }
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
        TextInput { id: pwInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Rectangle {
        x: 90; y: 151; width: 16; height: 16; radius: 4.5
        color: root.rememberInKeychain ? root.cbOnBg : root.ctrlBg
        Canvas {
            id: addChk
            anchors.fill: parent
            visible: root.rememberInKeychain
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
                ctx.lineWidth = 1.85; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.2); ctx.lineTo(6.8, 11.4); ctx.lineTo(12.0, 4.6)
                ctx.stroke()
            }
            Connections { target: root; function onDarkChanged() { addChk.requestPaint() } }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { root.rememberInKeychain = !root.rememberInKeychain; addChk.requestPaint() } }
    }
    Text {
        x: 112; y: 151; height: 16
        text: "Remember password in my keychain"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 90; y: 185; width: 380; height: 16
        visible: root.errorMessage.length > 0
        text: root.errorMessage
        color: "#ff2600"
        font.family: Theme.uiFont; font.pixelSize: 13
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
