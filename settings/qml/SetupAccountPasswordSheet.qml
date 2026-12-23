import QtQuick
import Ambrosia

// Setup Assistant account login password creation sheet (macOS 27.3 Customize View, 504x192).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string errorText: ""
    property string password: ""
    property string confirmPassword: ""

    signal setPasswordClicked()

    implicitWidth: 504
    implicitHeight: 192
    width: implicitWidth
    height: implicitHeight

    readonly property color bgColor: root.dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: root.dark ? "#fbfbfb" : "#050505"
    readonly property color placeholderInk: root.dark ? "#8b8b8b" : "#9e9e9e"
    readonly property color fieldBg: root.dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: root.dark ? "#383636" : "#d9d9d9"
    readonly property color disBtnBg: root.dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disBtnInk: root.dark ? "#6b6a6a" : "#b8b8b8"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia sky-blue folder + shortcut badge emblem (x=10, y=20, w=64, h=64)
    Canvas {
        x: 10
        y: 20
        width: 64
        height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            // Folder back tab
            var tabGrad = ctx.createLinearGradient(0, 8, 0, 24)
            tabGrad.addColorStop(0.0, "#66c7fa")
            tabGrad.addColorStop(1.0, "#3ea8e8")
            ctx.fillStyle = tabGrad
            ctx.beginPath()
            ctx.roundedRect(3, 8, 26, 16, 4.5, 4.5)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 43, 5, 5)
            ctx.fill()

            // Folder front body
            var bodyGrad = ctx.createLinearGradient(0, 17, 0, 56)
            bodyGrad.addColorStop(0.0, "#75d2ff")
            bodyGrad.addColorStop(1.0, "#3ea6e8")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 39, 5, 5)
            ctx.fill()

            // Subtle top highlight
            ctx.fillStyle = "rgba(255,255,255,0.28)"
            ctx.fillRect(5, 17.5, 54, 1)

            // Bottom-left circular shortcut badge
            ctx.beginPath()
            ctx.arc(10, 54, 8.5, 0, Math.PI * 2)
            ctx.fillStyle = "#e8e8e8"
            ctx.fill()
            ctx.strokeStyle = "rgba(0,0,0,0.25)"
            ctx.lineWidth = 0.75
            ctx.stroke()

            // Curved arrow inside badge
            ctx.fillStyle = "#1a1a1a"
            ctx.beginPath()
            ctx.moveTo(7.5, 57.5)
            ctx.quadraticCurveTo(7.5, 52.0, 11.5, 52.0)
            ctx.lineTo(11.5, 49.6)
            ctx.lineTo(14.8, 53.0)
            ctx.lineTo(11.5, 56.2)
            ctx.lineTo(11.5, 54.0)
            ctx.quadraticCurveTo(9.5, 54.0, 9.0, 57.5)
            ctx.closePath()
            ctx.fill()
        }
    }

    // Heading
    Text {
        x: 84
        y: 20
        width: 400
        wrapMode: Text.WordWrap
        text: root.matchNib
            ? "Please enter a password that this Account will use to log in to\nthis Mac."
            : "Please enter a password that this Account will use to log in to this Mac."
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
    }

    // Error / hint status line
    Text {
        x: 84
        y: 62
        width: 400
        height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.matchNib ? "<DNL> Error Text" : root.errorText
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 11
    }

    // Password label & field
    Text {
        x: 136
        y: 86
        text: "Password:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Canvas {
        x: 205
        y: 81
        width: 280
        height: 26
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 6.5, 6.5)
            ctx.fillStyle = root.fieldBg
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1.0
            ctx.stroke()
        }

        Text {
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            visible: root.password.length === 0
            text: "Password field can not be empty"
            color: root.placeholderInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.password
            onTextEdited: root.password = text
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Confirm Password label & field
    Text {
        x: 84
        y: 120
        text: "Confirm Password:"
        color: root.primaryInk
        font.family: Theme.uiFont
        font.pixelSize: 13
    }

    Canvas {
        x: 205
        y: 115
        width: 280
        height: 26
        property bool cDark: root.dark
        onCDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1.0, height - 1.0, 6.5, 6.5)
            ctx.fillStyle = root.fieldBg
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1.0
            ctx.stroke()
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.confirmPassword
            onTextEdited: root.confirmPassword = text
            color: root.primaryInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
        }
    }

    // Set Password button (x=378, y=148, w=106, h=24)
    Rectangle {
        x: 378
        y: 148
        width: 106
        height: 24
        radius: 6
        color: root.disBtnBg

        Text {
            anchors.centerIn: parent
            text: "Set Password"
            color: root.disBtnInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.password.length > 0 && root.password === root.confirmPassword
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            onClicked: root.setPasswordClicked()
        }
    }
}
