import QtQuick
import Ambrosia

// Keychain Access New Certificate Preference sheet (NewCertificatePrefItem, 426x217).
// Pixel-matched against macOS 27.3 Keychain Access.app (NewCertificatePrefItem.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 426
    implicitHeight: 217
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string locationOrEmail: ""
    property int certificateIndex: -1
    property var certificates: ["Default Identity"]

    signal cancelled()
    signal addClicked(string locationOrEmail, int certificateIndex)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnText: dark ? "#616060" : "#b8b8b8"

    Text {
        x: 17
        y: 20
        width: 165
        text: "Location or Email Address:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (20, 44, 386x24)
    Rectangle {
        x: 19
        y: 43
        width: 388
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.locationOrEmail
            onTextEdited: root.locationOrEmail = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 19
        y: 76
        width: 389
        text: "Enter the location (URL) or email address for which a certificate is required."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelText
    }

    Text {
        x: 17
        y: 114
        width: 71.5
        text: "Certificate:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Rectangle {
        x: 92.5
        y: 110
        width: 229
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.certificateIndex >= 0 ? root.certificates[root.certificateIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        Canvas {
            id: chev
            x: 210
            y: 5
            width: 14
            height: 14
            onPaint: {
                var ctx = getContext("2d");
                if (!ctx) return;
                ctx.reset();
                ctx.strokeStyle = root.btnText;
                ctx.lineWidth = 1.4;
                ctx.lineCap = "round";
                ctx.lineJoin = "round";
                ctx.beginPath();
                ctx.moveTo(4.2, 5.2); ctx.lineTo(7.0, 2.4); ctx.lineTo(9.8, 5.2);
                ctx.moveTo(4.2, 8.8); ctx.lineTo(7.0, 11.6); ctx.lineTo(9.8, 8.8);
                ctx.stroke();
            }
            Connections {
                target: root
                function onDarkChanged() { chev.requestPaint(); }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: root.certificateIndex = (root.certificateIndex + 1) % root.certificates.length }
    }

    Text {
        x: 19
        y: 140
        width: 389
        text: "Select the preferred certificate for the location or address specified above."
        font.family: Theme.uiFont
        font.pixelSize: 10
        color: root.labelText
    }

    Rectangle {
        x: 250
        y: 173
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 334
        y: 173
        width: 72
        height: 24
        radius: 6
        color: root.locationOrEmail.length > 0 ? root.btnFill : root.disBtnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.locationOrEmail.length > 0 ? root.btnText : root.disBtnText
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.locationOrEmail.length > 0
            onClicked: root.addClicked(root.locationOrEmail, root.certificateIndex)
        }
    }
}
