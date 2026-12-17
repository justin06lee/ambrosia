import QtQuick
import Ambrosia

// Locked PDF Password Overlay view, pixel-matched to macOS 26
// PDFKit.framework NewPasswordView.nib (406×576 pt).
Rectangle {
    id: root

    implicitWidth: 406
    implicitHeight: 576
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string password: ""

    signal unlockSubmitted(string pw)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color phInk: Theme.dark ? "#8b8b8b" : "#787878"
    readonly property color fieldBg: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    // Minimal lock glyph (196.5,164.5 13×15)
    Canvas {
        x: 196.5; y: 164.5; width: 13; height: 15
        onPaint: {
            var ctx = getContext("2d"); ctx.reset()
            ctx.strokeStyle = root.phInk; ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.5, 5.2, 3.0, Math.PI, 0); ctx.lineTo(9.5, 7); ctx.moveTo(3.5, 5.2); ctx.lineTo(3.5, 7); ctx.stroke()
            ctx.beginPath(); ctx.roundedRect(2.2, 7.0, 8.6, 6.4, 1.5, 1.5); ctx.stroke()
        }
    }

    Text {
        x: 83; y: 224; width: 240; height: 16
        text: "This document is password protected."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 111.5; y: 248; width: 183.5; height: 14
        text: "Please enter the password below."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 82; y: 278; width: 242; height: 24; radius: 6; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 240; height: 22; radius: 5; color: root.fieldBg
            Text {
                anchors.centerIn: parent; visible: root.password.length === 0
                text: "Password"; color: root.phInk
                font.family: Theme.uiFont; font.pixelSize: 13
            }
            TextInput {
                anchors.fill: parent; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password; text: root.password; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13
                onTextEdited: root.password = text
                onAccepted: root.unlockSubmitted(root.password)
            }
        }
    }
}
