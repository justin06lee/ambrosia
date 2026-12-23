// macOS 27.3 Safari Credit Card Data Editor form (Safari.framework).
// Pixel-matched against macOS 27.3 CreditCardDataEditor.nib (466×393 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 466
    implicitHeight: 393
    width: implicitWidth
    height: implicitHeight

    property string cardDescription: ""
    property string cardholderName: ""
    property string cardNumber: ""
    property string expiration: ""
    property string securityCode: ""

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color placeholderColor: dark ? "#a8a8a8" : "#8a8a8a"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Mini silver-lavender credit card badge (x:30 y:28 w:56 h:36 r:3.5)
    Canvas {
        id: cardBadge
        x: 30
        y: 28
        width: 56
        height: 36
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var r = 3.5, w = width, h = height
            var grad = ctx.createLinearGradient(0, 0, w, h)
            grad.addColorStop(0.0, "#c7c7d7")
            grad.addColorStop(0.6, "#bdbecf")
            grad.addColorStop(1.0, "#b4b4c4")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(r, 0); ctx.lineTo(w - r, 0); ctx.arcTo(w, 0, w, r, r)
            ctx.lineTo(w, h - r); ctx.arcTo(w, h, w - r, h, r)
            ctx.lineTo(r, h); ctx.arcTo(0, h, 0, h - r, r)
            ctx.lineTo(0, r); ctx.arcTo(0, 0, r, 0, r)
            ctx.closePath()
            ctx.fill()

            // EMV chip (top-right)
            ctx.fillStyle = "#e6e2d3"
            ctx.fillRect(43.5, 9.5, 8.0, 6.5)

            // Embossed mock digits & footer lines
            ctx.fillStyle = "rgba(255,255,255,0.88)"
            ctx.fillRect(5, 24.5, 45, 2.0)
            ctx.fillRect(5, 29.0, 20, 1.5)
            ctx.fillRect(42, 29.0, 8, 1.5)
        }
    }

    // Description field (x:95 y:33 w:342 h:26)
    Rectangle {
        x: 95
        y: 33
        width: 342
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: root.cardDescription.length === 0
            text: "Description"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.cardDescription
            onTextEdited: root.cardDescription = text
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Name row
    Text { x: 10; y: 87; width: 109; horizontalAlignment: Text.AlignRight; text: "Name:"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
    Rectangle {
        x: 126.5; y: 81; width: 310.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { x: 7; anchors.verticalCenter: parent.verticalCenter; visible: root.cardholderName.length === 0; text: "Name on Card"; color: root.placeholderColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        TextInput { anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7; verticalAlignment: TextInput.AlignVCenter; text: root.cardholderName; onTextEdited: root.cardholderName = text; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }

    // Card Number row
    Text { x: 10; y: 117; width: 109; horizontalAlignment: Text.AlignRight; text: "Card Number:"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
    Rectangle {
        x: 126.5; y: 111; width: 310.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { x: 7; anchors.verticalCenter: parent.verticalCenter; visible: root.cardNumber.length === 0; text: "Required"; color: root.placeholderColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        TextInput { anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7; verticalAlignment: TextInput.AlignVCenter; text: root.cardNumber; onTextEdited: root.cardNumber = text; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }

    // Expiration row
    Text { x: 10; y: 147; width: 109; horizontalAlignment: Text.AlignRight; text: "Expiration:"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
    Rectangle {
        x: 126.5; y: 141; width: 310.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { x: 7; anchors.verticalCenter: parent.verticalCenter; visible: root.expiration.length === 0; text: "MM/YY"; color: root.placeholderColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        TextInput { anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7; verticalAlignment: TextInput.AlignVCenter; text: root.expiration; onTextEdited: root.expiration = text; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }

    // Security Code row
    Text { x: 10; y: 177; width: 109; horizontalAlignment: Text.AlignRight; text: "Security Code:"; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13 }
    Rectangle {
        x: 126.5; y: 171; width: 310.5; height: 26; radius: 6
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        Text { x: 7; anchors.verticalCenter: parent.verticalCenter; visible: root.securityCode.length === 0; text: "3 or 4 Digits"; color: root.placeholderColor; font.family: Theme.uiFont; font.pixelSize: 13 }
        TextInput { anchors.fill: parent; anchors.leftMargin: 7; anchors.rightMargin: 7; verticalAlignment: TextInput.AlignVCenter; text: root.securityCode; onTextEdited: root.securityCode = text; color: root.textColor; font.family: Theme.uiFont; font.pixelSize: 13; clip: true }
    }
}
