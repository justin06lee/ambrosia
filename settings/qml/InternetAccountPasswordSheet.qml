import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate InternetAccounts.framework/IAPasswordUI.nib (453x191).
Item {
    id: root
    implicitWidth: 453
    implicitHeight: 191
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string titleText: "Mail can't connect to the account \u201ciCloud\u201d."
    property string descriptionText: "Enter the password for user \u201cjohn.appleseed\u201d."
    property string passwordLabel: "Password:"
    property string passwordText: ""
    property string cancelText: "Cancel"
    property string okText: "OK"
    signal helpClicked()
    signal cancelClicked()
    signal okClicked(string password)

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    onDarkChanged: iconCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + circular alias arrow emblem
    Canvas {
        id: iconCanvas
        x: 20; y: 20; width: 64; height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Back tab
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 22)
            tabGrad.addColorStop(0, "#50b8f0")
            tabGrad.addColorStop(1, "#3ba5e2")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.moveTo(4, 14)
            ctx.quadraticCurveTo(4, 9, 9, 9)
            ctx.lineTo(21, 9)
            ctx.quadraticCurveTo(24.5, 9, 27, 12.5)
            ctx.lineTo(56, 12.5)
            ctx.quadraticCurveTo(60, 12.5, 60, 16.5)
            ctx.lineTo(60, 24)
            ctx.lineTo(4, 24)
            ctx.closePath()
            ctx.fill()

            // Front body
            var bodyGrad = ctx.createLinearGradient(0, 17, 0, 56)
            bodyGrad.addColorStop(0, "#6ccbf7")
            bodyGrad.addColorStop(1, "#3faee9")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.moveTo(4, 21)
            ctx.quadraticCurveTo(4, 17, 8, 17)
            ctx.lineTo(56, 17)
            ctx.quadraticCurveTo(60, 17, 60, 21)
            ctx.lineTo(60, 51)
            ctx.quadraticCurveTo(60, 55, 56, 55)
            ctx.lineTo(8, 55)
            ctx.quadraticCurveTo(4, 55, 4, 51)
            ctx.closePath()
            ctx.fill()

            // Circular alias badge at bottom-left
            ctx.fillStyle = "#ececec"
            ctx.beginPath(); ctx.arc(10.5, 53.5, 8.2, 0, Math.PI * 2); ctx.fill()
            ctx.fillStyle = "#222222"
            ctx.beginPath()
            ctx.moveTo(13.8, 49.0)
            ctx.lineTo(13.8, 54.0)
            ctx.lineTo(11.8, 52.3)
            ctx.quadraticCurveTo(8.8, 53.2, 8.2, 57.5)
            ctx.quadraticCurveTo(7.4, 52.2, 10.6, 50.5)
            ctx.lineTo(8.8, 49.0)
            ctx.closePath(); ctx.fill()
        }
    }

    Text {
        x: 104; y: 26; width: 330; height: 16
        text: root.titleText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 104; y: 50; width: 330; height: 14
        text: root.descriptionText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 104; y: 96; width: 66; height: 16
        text: root.passwordLabel
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 173; y: 91; width: 209; height: 26; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: pwdInput
            anchors.fill: parent
            anchors.leftMargin: 6; anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.passwordText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            visible: !root.matchNib || text.length > 0
            onTextEdited: root.passwordText = text
            onAccepted: root.okClicked(root.passwordText)
        }
    }

    Rectangle {
        x: 20; y: 147; width: 24; height: 24; radius: 12
        color: root.btnFill
        Text {
            anchors.fill: parent; text: "?"; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }

    Rectangle {
        x: 265; y: 148; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.cancelText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 355; y: 148; width: 78; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.fill: parent; text: root.okText; color: root.btnInk
            font.family: Theme.uiFont; font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked(root.passwordText) }
    }
}
