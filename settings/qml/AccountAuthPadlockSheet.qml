import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 236
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: "iCloud wants to make changes to your account. Type your password to allow this."
    property string messageText: matchNib ? "<< Do not localize - message text field >>" : "Enter an administrator name and password to allow this."
    property string userName: ""
    property string password: ""
    property string statusNote: matchNib ? "Deprecated UI: File a bug report to the component presenting this UI!" : ""

    signal cancelClicked()
    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldRim: dark ? "#383636" : "#d9d9d9"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"
    readonly property color noteText: dark ? "#9e9e9e" : "#777777"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Original Ambrosia brushed-steel & ribbed-brass padlock emblem (20, 20, 64x64)
    Canvas {
        id: padlockCanvas
        x: 20
        y: 20
        width: 64
        height: 64
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()

            // Soft drop shadow under lock body
            ctx.fillStyle = root.dark ? "rgba(0,0,0,0.38)" : "rgba(0,0,0,0.18)"
            ctx.beginPath()
            ctx.roundedRect(10, 56, 44, 6, 3, 3)
            ctx.fill()

            // Brushed steel U-shackle (outer arch)
            var shackleGrad = ctx.createLinearGradient(16, 4, 48, 30)
            shackleGrad.addColorStop(0.0, "#c8ccd0")
            shackleGrad.addColorStop(0.35, "#f5f7f9")
            shackleGrad.addColorStop(0.65, "#aeb4ba")
            shackleGrad.addColorStop(1.0, "#7c8288")
            ctx.strokeStyle = shackleGrad
            ctx.lineWidth = 6.5
            ctx.lineCap = "butt"
            ctx.beginPath()
            ctx.moveTo(17.5, 30)
            ctx.lineTo(17.5, 19.5)
            ctx.arc(32, 19.5, 14.5, Math.PI, 0, false)
            ctx.lineTo(46.5, 30)
            ctx.stroke()

            // Inner shackle specular highlight
            ctx.strokeStyle = "rgba(255,255,255,0.55)"
            ctx.lineWidth = 1.4
            ctx.beginPath()
            ctx.moveTo(16.2, 29)
            ctx.lineTo(16.2, 19.5)
            ctx.arc(32, 19.5, 15.8, Math.PI, 0, false)
            ctx.stroke()

            // Warm ribbed gold lock body
            var bodyGrad = ctx.createLinearGradient(9, 27, 55, 27)
            bodyGrad.addColorStop(0.0, "#b87412")
            bodyGrad.addColorStop(0.14, "#f4b938")
            bodyGrad.addColorStop(0.5, "#ffd566")
            bodyGrad.addColorStop(0.86, "#ecab28")
            bodyGrad.addColorStop(1.0, "#a8670c")
            ctx.fillStyle = bodyGrad
            ctx.beginPath()
            ctx.roundedRect(9, 27, 46, 33, 3, 3)
            ctx.fill()

            // Horizontal metallic machining ribs across brass body
            for (var ry = 30.5; ry <= 56.5; ry += 2.6) {
                ctx.fillStyle = "rgba(155,86,8,0.28)"
                ctx.fillRect(10, ry, 44, 1.0)
                ctx.fillStyle = "rgba(255,244,196,0.32)"
                ctx.fillRect(10, ry + 1.0, 44, 0.8)
            }

            // Top specular bevel & bottom rim
            ctx.fillStyle = "rgba(255,246,204,0.65)"
            ctx.fillRect(10, 27.5, 44, 1.2)
            ctx.strokeStyle = "#945a0a"
            ctx.lineWidth = 0.8
            ctx.beginPath()
            ctx.roundedRect(9.4, 27.4, 45.2, 32.2, 2.8, 2.8)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { padlockCanvas.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    // Bold heading (102, 20, 380, 32)
    Text {
        x: 102
        y: 20
        width: 380
        text: root.headingText
        wrapMode: Text.WordWrap
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.primaryText
    }

    // Message line (102, 64, 380, 16)
    Text {
        x: 102
        y: 64
        width: 380
        height: 16
        text: root.messageText
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    // User Name row
    Text {
        x: 102
        y: 96
        width: 75.5
        height: 16
        text: "User Name:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Canvas {
        id: userFieldBg
        x: 182.5
        y: 91
        width: 298.5
        height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { userFieldBg.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 187.5
        y: 96
        width: 288.5
        height: 16
        text: root.userName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextEdited: root.userName = text
    }

    // Password row
    Text {
        x: 102
        y: 128
        width: 75.5
        height: 16
        text: "Password:"
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
    }

    Canvas {
        id: passFieldBg
        x: 182.5
        y: 123
        width: 298.5
        height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { passFieldBg.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    TextInput {
        x: 187.5
        y: 128
        width: 288.5
        height: 16
        text: root.password
        echoMode: TextInput.Password
        Accessible.passwordEdit: true
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryText
        clip: true
        onTextEdited: root.password = text
    }

    // Cancel & OK buttons
    Rectangle {
        x: 336
        y: 168
        width: 66
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 414
        y: 168
        width: 66
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }

    // Optional bottom status strip (20, 212, 460, 24)
    Canvas {
        id: statusStripBg
        visible: root.statusNote.length > 0
        x: 19
        y: 211
        width: 462
        height: 26
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.fieldBg
            ctx.beginPath()
            ctx.roundedRect(1, 1, width - 2, height - 2, 6, 6)
            ctx.fill()
            ctx.strokeStyle = root.fieldRim
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.roundedRect(0.5, 0.5, width - 1, height - 1, 6.5, 6.5)
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { statusStripBg.requestPaint() }
        }
        Component.onCompleted: requestPaint()
    }

    Text {
        visible: root.statusNote.length > 0
        x: 22
        y: 216
        width: 456
        height: 16
        text: root.statusNote
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.DemiBold
        color: root.noteText
    }
}
