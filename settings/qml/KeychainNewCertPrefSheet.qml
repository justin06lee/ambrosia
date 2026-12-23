// macOS 27.3 Golden Gate Keychain Access ▸ New Certificate Preference sheet.
// Pixel-matched against macOS 27.3 NewCertificatePrefItem-win-426x217 (426×217 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 426
    implicitHeight: 217
    width: implicitWidth
    height: implicitHeight

    property string locationOrEmail: ""
    property string certificate: ""
    property bool canAdd: locationOrEmail.length > 0

    signal canceled()
    signal added(string location, string cert)

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color disBtnFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disText: dark ? "#616060" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 20
        text: "Location or Email Address:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Location field (x:19 y:43 w:388 h:26)
    Rectangle {
        x: 19
        y: 43
        width: 388
        height: 26
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.locationOrEmail
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.locationOrEmail = text
        }
    }

    Text {
        x: 21
        y: 76
        text: "Enter the location (URL) or email address for which a certificate is required."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    Text {
        x: 19.5
        y: 114
        text: "Certificate:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Certificate popup (x:92.5 y:110 w:229 h:24)
    Rectangle {
        x: 92.5
        y: 110
        width: 229
        height: 24
        radius: 6
        color: root.ctrlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.certificate
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        Canvas {
            id: certChev
            x: parent.width - 20
            y: 4
            width: 14
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.7); ctx.lineTo(10.5, 6.2)
                ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.3); ctx.lineTo(10.5, 9.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { certChev.requestPaint() }
            }
        }
    }

    Text {
        x: 21
        y: 140
        text: "Select the preferred certificate for the location or address specified above."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 10
        font.weight: Font.Medium
    }

    // Cancel (x:250 y:173 w:72 h:24)
    Rectangle {
        x: 250
        y: 173
        width: 72
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Add (x:334 y:173 w:72 h:24, disabled when empty)
    Rectangle {
        x: 334
        y: 173
        width: 72
        height: 24
        radius: 6
        color: root.canAdd ? root.ctrlFill : root.disBtnFill
        Text {
            anchors.centerIn: parent
            text: "Add"
            color: root.canAdd ? root.ctrlInk : root.disText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            enabled: root.canAdd
            onClicked: root.added(root.locationOrEmail, root.certificate)
        }
    }
}
