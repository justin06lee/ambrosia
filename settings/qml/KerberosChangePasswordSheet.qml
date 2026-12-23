import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Change Password sheet, pixel-matched to macOS 27.3 Golden Gate
// Ticket Viewer.app KTVDialogs.nib (476×247 pt).
Rectangle {
    id: root

    implicitWidth: 476
    implicitHeight: 247
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property alias oldPassword: oldInput.text
    property alias newPassword: newInput.text
    property alias verifyPassword: verifyInput.text
    property string errorMessage: "Error messages"
    property bool canContinue: true

    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#616060" : "#b8b8b8"

    // Key outline glyph (33.3×50 at 28,20.5)
    Canvas {
        id: chgKeyIcon
        x: 28; y: 20.5; width: 34; height: 50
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
        Connections { target: root; function onDarkChanged() { chgKeyIcon.requestPaint() } }
    }

    Text {
        x: 97; y: 29; width: 359; height: 32
        text: "Ticket Viewer requires that you change the password associated with this Kerberos identity."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        x: 97; y: 64; width: 359; height: 16
        visible: root.errorMessage.length > 0
        text: root.errorMessage
        color: "#ff2600"
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text { x: 62.5; y: 100; width: 92.5; height: 16; text: "Old Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 95; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: oldInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 57; y: 132; width: 98; height: 16; text: "New Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 127; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: newInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 18; y: 164; width: 137; height: 16; text: "Verify New Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 159; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: verifyInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Rectangle {
        x: 287; y: 204; width: 78.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 377.5; y: 204; width: 78.5; height: 24; radius: 6; color: root.canContinue ? root.ctrlFill : root.disFill
        Text { anchors.centerIn: parent; text: "Continue"; color: root.canContinue ? root.ctrlInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; enabled: root.canContinue; cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor; onClicked: root.continueClicked() }
    }
}
