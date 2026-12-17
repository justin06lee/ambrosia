import QtQuick
import Ambrosia

// Kerberos Ticket Viewer Change Password sheet, pixel-matched to macOS 26
// Ticket Viewer.app KTVDialogs.nib (476×247 pt).
Rectangle {
    id: root

    implicitWidth: 476
    implicitHeight: 247
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property alias oldPassword: oldInput.text
    property alias newPassword: newInput.text
    property alias verifyPassword: verifyInput.text
    property bool canContinue: oldPassword.length > 0 && newPassword.length > 0 && newPassword === verifyPassword

    signal cancelClicked()
    signal continueClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#767676" : "#9c9c9c"

    // Key outline glyph (33.3×50 at 28,20.5)
    Canvas {
        x: 28; y: 20.5; width: 34; height: 50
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
        x: 97; y: 29; width: 359; height: 32
        text: "Ticket Viewer requires that you change the password associated with this Kerberos identity."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text { x: 62.5; y: 100; width: 92.5; height: 16; text: "Old Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 95; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: oldInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 57; y: 132; width: 98; height: 16; text: "New Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 127; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: newInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 18; y: 164; width: 137; height: 16; text: "Verify New Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 162; y: 159; width: 295; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: verifyInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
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
