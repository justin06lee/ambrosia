import QtQuick
import Ambrosia

// macOS 27.3 NotesUI.framework ICMPasswordChangeSheetViewController.nib (503x358):
// Locked note password setup & change sheet with Old/New/Verify/Hint fields, validation warnings, and Reset/Cancel/Set Password.
Item {
    id: root
    implicitWidth: 503
    implicitHeight: 358

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "Set up a password to open this Note:"
    property string oldPassword: ""
    onOldPasswordChanged: if (oldPwdInput.text !== oldPassword) oldPwdInput.text = oldPassword
    property string newPassword: ""
    onNewPasswordChanged: if (newPwdInput.text !== newPassword) newPwdInput.text = newPassword
    property string verifyPassword: ""
    onVerifyPasswordChanged: if (verifyPwdInput.text !== verifyPassword) verifyPwdInput.text = verifyPassword
    property string passwordHint: ""
    onPasswordHintChanged: if (hintInput.text !== passwordHint) hintInput.text = passwordHint
    property string oldPwStatus: matchNib ? "Do not localize" : ""
    property string mismatchWarning: matchNib ? "The passwords don\u2019t match." : ""
    property string importantNotice: "IMPORTANT: If you forget this password, you won\u2019t be able to view your locked notes."
    property string hintWarning: matchNib ? "A hint is strongly recommended." : ""

    signal resetPasswordClicked()
    signal cancelClicked()
    signal setPasswordClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color placeholderColor: dark ? "#9e9e9e" : "#777777"
    readonly property color errRed: "#ff2600"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 17
        width: 463
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Old Password row
    Text {
        x: 18
        y: 51.5
        width: 109
        horizontalAlignment: Text.AlignRight
        text: "Old Password:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 137
        y: 48
        width: 344
        height: 23
        radius: 5.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.oldPassword.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "required"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        TextInput {
            id: oldPwdInput
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.oldPassword
            onTextEdited: root.oldPassword = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Text {
        visible: root.oldPwStatus.length > 0
        x: 142
        y: 76
        width: 336
        text: root.oldPwStatus
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Password row
    Text {
        x: 18
        y: 96
        width: 109
        horizontalAlignment: Text.AlignRight
        text: "Password:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 137
        y: 92
        width: 344
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.newPassword.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "required"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        TextInput {
            id: newPwdInput
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            onTextEdited: root.newPassword = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    Text {
        visible: root.mismatchWarning.length > 0
        x: 137
        y: 117
        width: 344
        text: root.mismatchWarning
        color: root.errRed
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Verify row
    Text {
        x: 18
        y: 140
        width: 109
        horizontalAlignment: Text.AlignRight
        text: "Verify:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 137
        y: 136
        width: 344
        height: 24
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.verifyPassword.length === 0
            x: 6
            anchors.verticalCenter: parent.verticalCenter
            text: "required"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        TextInput {
            id: verifyPwdInput
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextEdited: root.verifyPassword = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Password Hint row
    Text {
        x: 18
        y: 180
        width: 109
        horizontalAlignment: Text.AlignRight
        text: "Password Hint:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Rectangle {
        x: 137
        y: 180
        width: 344
        height: 72
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        Text {
            visible: root.passwordHint.length === 0
            x: 6
            y: 5
            text: "recommended"
            color: root.placeholderColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }

        TextEdit {
            id: hintInput
            anchors.fill: parent
            anchors.margins: 6
            text: root.passwordHint
            onTextChanged: root.passwordHint = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            wrapMode: TextEdit.Wrap
            clip: true
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
    }

    // Important notice
    Text {
        x: 137
        y: 260
        width: 344
        text: root.importantNotice
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 11 })
    }

    // Hint warning
    Text {
        visible: root.hintWarning.length > 0
        x: 137
        y: 290
        width: 344
        text: root.hintWarning
        color: root.errRed
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        font.letterSpacing: -0.15
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    // Reset Password button
    Rectangle {
        x: 20
        y: 314
        width: 120
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Reset Password"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.resetPasswordClicked()
        }
    }

    // Cancel button
    Rectangle {
        x: 299
        y: 314
        width: 66
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Set Password button
    Rectangle {
        x: 377
        y: 314
        width: 106
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Set Password"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.NativeRendering
            font.variableAxes: ({ "opsz": 13 })
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.setPasswordClicked()
        }
    }
}
