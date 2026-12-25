import QtQuick
import Ambrosia

// Locked PDF Password Overlay view, pixel-matched to macOS 27.3
// PDFKit.framework NewPasswordView.nib (406×576 pt).
Rectangle {
    id: root

    implicitWidth: 406
    implicitHeight: 576
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string password: ""

    signal unlockSubmitted(string pw)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color phInk: dark ? "#8e8d8d" : "#787878"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    // Minimal lock glyph (196.5,164.5 13×15)
    Canvas {
        x: 196.5; y: 164.5; width: 13; height: 15
        property color ink: root.phInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            ctx.strokeStyle = ink; ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
            ctx.beginPath(); ctx.arc(6.5, 5.2, 3.0, Math.PI, 0); ctx.lineTo(9.5, 7); ctx.moveTo(3.5, 5.2); ctx.lineTo(3.5, 7); ctx.stroke()
            ctx.beginPath(); ctx.roundedRect(2.2, 7.0, 8.6, 6.4, 1.5, 1.5); ctx.stroke()
        }
    }

    Text {
        x: 83; y: 224.5; width: 240; height: 16
        text: "This document is password protected."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 111.5; y: 248; width: 183.5; height: 14
        text: "Please enter the password below."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 82; y: 278; width: 242; height: 24; radius: 6; color: root.fieldBorder
        Rectangle {
            x: 1; y: 1; width: 240; height: 22; radius: 5; color: root.fieldBg
            Text {
                anchors.centerIn: parent; visible: root.password.length === 0
                text: "Password"; color: root.phInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
            }
            TextInput {
                anchors.fill: parent; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                echoMode: TextInput.Password; Accessible.passwordEdit: true; text: root.password; color: root.labelInk
                font.family: Theme.uiFont; font.pixelSize: 13; font.weight: root.dark ? 500 : 400
                font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
                onTextEdited: root.password = text
                onAccepted: root.unlockSubmitted(root.password)
            }
        }
    }
}
