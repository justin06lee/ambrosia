import QtQuick
import Ambrosia

// macOS 27.3 ACDEClient.framework ACDSignInViewController.nib (600x257):
// Account sign-in dialog sheet with side-by-side ID/password fields, recovery links, keychain checkbox, Help, and actions.
Item {
    id: root
    implicitWidth: 600
    implicitHeight: 257

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib ? "Sign in with your Apple ID." : "Sign in with your account."
    property string detailText: matchNib
        ? "An Apple ID is your username for everything you do with Apple: Shop the iTunes Store, enable iCloud on your devices, and more."
        : "Sign in to sync your preferences, cloud files, and services across your devices."
    property string accountLabel: matchNib ? "Apple ID" : "Account"
    property string accountText: ""
    property string passwordText: ""
    property string forgotIdText: matchNib ? "Forgot your Apple ID?" : "Forgot your account?"
    property string forgotPwText: "Forgot your password?"
    property string errorText: matchNib ? "This Apple ID has been disabled for security reasons." : ""
    property bool rememberKeychain: true
    property string createBtnLabel: matchNib ? "Create Apple ID" : "Create Account"

    signal helpClicked()
    signal createAccountClicked()
    signal forgotIdClicked()
    signal forgotPasswordClicked()
    signal cancelClicked()
    signal signInClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color textSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color errColor: "#f65310"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color checkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color checkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color checkInk: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + shortcut badge emblem (64x64 at x=20, y=22).
    Canvas {
        x: 20
        y: 22
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        Component.onCompleted: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.save()

            ctx.fillStyle = "#48b6ee"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 3, 3)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
            ctx.fill()

            var grad = ctx.createLinearGradient(0, 17, 0, 55)
            grad.addColorStop(0.0, "#66cdfc")
            grad.addColorStop(1.0, "#47baf3")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
            ctx.fill()

            ctx.fillStyle = "rgba(0,0,0,0.18)"
            ctx.beginPath()
            ctx.roundedRect(4, 53.5, 56, 1.5, 1, 1)
            ctx.fill()

            ctx.beginPath()
            ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
            ctx.stroke()

            ctx.fillStyle = "#1a1a1a"
            ctx.beginPath()
            ctx.moveTo(6.8, 56.2)
            ctx.quadraticCurveTo(6.8, 50.8, 10.6, 50.4)
            ctx.lineTo(10.6, 48.2)
            ctx.lineTo(14.5, 51.3)
            ctx.lineTo(10.6, 54.4)
            ctx.lineTo(10.6, 52.3)
            ctx.quadraticCurveTo(8.2, 52.5, 7.6, 56.2)
            ctx.closePath()
            ctx.fill()

            ctx.restore()
        }
    }

    Text {
        x: 100
        y: 20
        width: 480
        text: root.headingText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        elide: Text.ElideRight
    }

    Text {
        x: 100
        y: 44
        width: 480
        text: root.detailText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
    }

    // Left column: Account ID
    Text {
        x: 100
        y: 80
        width: 230
        text: root.accountLabel
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    Rectangle {
        x: 100
        y: 100
        width: 230
        height: 22
        radius: 5.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.accountText
            onTextEdited: root.accountText = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    Text {
        x: 100
        y: 131.5
        width: 150
        text: root.forgotIdText
        color: root.textSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotIdClicked()
        }
    }

    // Right column: Password
    Text {
        x: 350
        y: 80
        width: 230
        text: "Password"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    Rectangle {
        x: 350
        y: 100
        width: 230
        height: 22
        radius: 5.5
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            onTextEdited: root.passwordText = text
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    Text {
        x: 350
        y: 131.5
        width: 150
        text: root.forgotPwText
        color: root.textSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgotPasswordClicked()
        }
    }

    Text {
        visible: root.errorText.length > 0
        x: 100
        y: 155
        width: 480
        text: root.errorText
        color: root.errColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    // Remember my password in the keychain checkbox (x=100, y=177, 16x16 box)
    Item {
        x: 100
        y: 177
        width: 480
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4
            color: root.rememberKeychain ? root.checkOnBg : root.checkOffBg

            Canvas {
                anchors.fill: parent
                visible: root.rememberKeychain
                property color ink: root.checkInk
                onInkChanged: requestPaint()
                Component.onCompleted: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            text: "Remember my password in the keychain"
            color: root.textPrimary
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.rememberKeychain = !root.rememberKeychain
        }
    }

    // Help button (?)
    Rectangle {
        x: 20
        y: 213
        width: 24
        height: 24
        radius: 12
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "?"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 14
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.helpClicked()
        }
    }

    // Create Apple ID button
    Rectangle {
        x: 100
        y: 213
        width: 119.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: root.createBtnLabel
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.createAccountClicked()
        }
    }

    // Cancel button
    Rectangle {
        x: 436.5
        y: 213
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
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    // Sign In button
    Rectangle {
        x: 514.5
        y: 213
        width: 65.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Sign In"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.signInClicked()
        }
    }
}
