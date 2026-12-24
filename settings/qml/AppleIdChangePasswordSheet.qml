// AppleIdChangePasswordSheet — Apple ID change account password sheet (macOS 27.3 Golden Gate ChangeAccountPassword-win-487x307).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 487
    implicitHeight: 307
    width: 487
    height: 307
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property int accountIndex: 0
    property var accounts: [""]
    property string currentPassword: ""
    property string newPassword: ""
    property string verifyPassword: ""
    property string passwordHint: ""

    signal cancelled()
    signal changePassword(string account, string currentPwd, string newPwd, string hint)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color controlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color controlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color dividerInk: dark ? "#474646" : "#eaeaea"

    // Header 2-line prompt
    Text {
        x: 20
        y: 20.5
        width: 400
        text: "Please enter your Apple ID and password in order to change your account password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    // Apple ID: [PopUpButton]
    Text {
        x: 18
        y: 78.5
        width: 101.5
        height: 16
        text: "Apple ID:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 128.5
        y: 72
        width: 338.5
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.accounts.length > 0 ? root.accounts[root.accountIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.controlInk
        }

        Canvas {
            id: acctChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.accounts.length > 1)
                    root.accountIndex = (root.accountIndex + 1) % root.accounts.length
            }
        }
    }

    // Password:
    Text {
        x: 18
        y: 108.5
        width: 101.5
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127.5
        y: 103
        width: 340.5
        height: 26
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.currentPassword
            onTextChanged: root.currentPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Horizontal divider
    Rectangle {
        x: 12
        y: 135.5
        width: 463
        height: 1
        color: root.dividerInk
    }

    // New Password:
    Text {
        x: 18
        y: 149.5
        width: 101.5
        height: 16
        text: "New Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127.5
        y: 144
        width: 340.5
        height: 26
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.newPassword
            onTextChanged: root.newPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Verify Password:
    Text {
        x: 18
        y: 189.5
        width: 101.5
        height: 16
        text: "Verify Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127.5
        y: 184
        width: 340.5
        height: 26
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.verifyPassword
            onTextChanged: root.verifyPassword = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Hint:
    Text {
        x: 18
        y: 223.5
        width: 101.5
        height: 16
        text: "Hint:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 127.5
        y: 218
        width: 340.5
        height: 26
        radius: 7.5
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            text: root.passwordHint
            onTextChanged: root.passwordHint = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.labelInk
            verticalAlignment: TextInput.AlignVCenter
            clip: true
        }
    }

    // Cancel button
    Rectangle {
        x: 232
        y: 263
        width: 84
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Change Password button
    Rectangle {
        x: 328
        y: 263
        width: 139
        height: 24
        radius: 6
        color: root.controlFill

        Text {
            anchors.centerIn: parent
            text: "Change Password"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
            color: root.controlInk
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.changePassword(
                root.accounts.length > 0 ? root.accounts[root.accountIndex] : "",
                root.currentPassword,
                root.newPassword,
                root.passwordHint
            )
        }
    }
}
