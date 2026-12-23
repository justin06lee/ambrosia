import QtQuick
import Ambrosia

// Network Share Change Password sheet (NetAuthAgent ChangePassword, 391x212).
// Pixel-matched against macOS 27.3 NetAuthAgent.app (ChangePassword.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 391
    implicitHeight: 212
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string promptText: ""
    property string oldPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""

    signal cancelled()
    signal changePasswordClicked(string oldPw, string newPw)
    signal passwordAssistantClicked()

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color keyInk: dark ? "#9d9d9d" : "#878787"

    onDarkChanged: keyCanvas.requestPaint()

    Text {
        x: 18
        y: 20
        width: 355
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    Text {
        x: 34
        y: 60
        width: 91
        horizontalAlignment: Text.AlignRight
        text: "Old Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 55
        width: 242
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
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.oldPassword
            onTextEdited: root.oldPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text {
        x: 28.5
        y: 94
        width: 96.5
        horizontalAlignment: Text.AlignRight
        text: "New Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 89
        width: 212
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
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            onTextEdited: root.newPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    // Password Assistant key button (SFPasswordAssistantButton, x: 356..364.5, y: 94..110)
    Item {
        x: 352
        y: 92
        width: 16
        height: 20

        Canvas {
            id: keyCanvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.keyInk
                ctx.fillStyle = root.keyInk
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Bow (top circle centered at (8.25, 6.2), radius 3.6)
                ctx.beginPath()
                ctx.arc(8.25, 6.2, 3.55, 0.35 * Math.PI, 2.15 * Math.PI, false)
                ctx.stroke()
                // Inner pinhole dot
                ctx.beginPath()
                ctx.arc(8.25, 5.1, 0.9, 0, Math.PI * 2)
                ctx.fill()
                // Blade & two teeth
                ctx.beginPath()
                ctx.moveTo(6.9, 9.6)
                ctx.lineTo(6.9, 16.4)
                ctx.lineTo(8.3, 17.6)
                ctx.lineTo(9.7, 16.4)
                ctx.lineTo(9.7, 15.2)
                ctx.lineTo(10.8, 14.3)
                ctx.lineTo(9.7, 13.4)
                ctx.lineTo(9.7, 12.4)
                ctx.lineTo(10.8, 11.5)
                ctx.lineTo(9.7, 10.6)
                ctx.lineTo(9.7, 9.6)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.passwordAssistantClicked()
        }
    }

    Text {
        x: 82
        y: 128
        width: 43
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Rectangle {
        x: 130
        y: 123
        width: 242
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
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextEdited: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Rectangle {
        x: 160.5
        y: 168
        width: 66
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
        x: 238.5
        y: 168
        width: 132.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Change Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.changePasswordClicked(root.oldPassword, root.newPassword) }
    }
}
