import QtQuick
import Ambrosia 1.0

// Kerberos authentication sheet matched to macOS 27.3
// KerberosAgent.bundle/KerberosAgent.nib (492x200).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string promptText: "Please enter your Kerberos user name and password."
    property string principalText: ""
    property string passwordText: ""

    signal accepted(string principal, string password)
    signal cancelled()
    signal helpRequested()

    implicitWidth: 492
    implicitHeight: 200
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color comboBtnBg: dark ? "#2c2c2c" : "#e9e9e9"
    readonly property color comboBtnInk: dark ? "#e2e2e2" : "#1f1f1f"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 64x64 Kerberos key-ring & access-card badge
    Canvas {
        x: 20
        y: 20
        width: 64
        height: 64
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Metal key ring
            ctx.strokeStyle = "#b5b8be"
            ctx.lineWidth = 2.4
            ctx.beginPath()
            ctx.arc(34.5, 11.5, 9.0, 0, Math.PI * 2)
            ctx.stroke()

            // Back slate key card
            ctx.save()
            ctx.translate(42, 37)
            ctx.rotate(0.05)
            ctx.fillStyle = "#8f94ab"
            ctx.beginPath()
            ctx.roundedRect(-11, -22, 22, 44, 3.5, 3.5)
            ctx.fill()
            ctx.restore()

            // Middle white key card
            ctx.save()
            ctx.translate(33, 38)
            ctx.rotate(0.24)
            ctx.fillStyle = "#e6e7ec"
            ctx.beginPath()
            ctx.roundedRect(-11, -22, 22, 44, 3.5, 3.5)
            ctx.fill()
            ctx.restore()

            // Front amber key card
            ctx.save()
            ctx.translate(27, 38)
            ctx.rotate(0.38)
            var g = ctx.createLinearGradient(-11, -22, 11, 22)
            g.addColorStop(0, "#f5be54")
            g.addColorStop(1, "#e58932")
            ctx.fillStyle = g
            ctx.beginPath()
            ctx.roundedRect(-11, -22, 22, 44, 3.5, 3.5)
            ctx.fill()
            // Stylized key silhouette on front card
            ctx.fillStyle = "#fce0a6"
            ctx.beginPath()
            ctx.arc(0, 3, 4.4, 0, Math.PI * 2)
            ctx.fill()
            ctx.fillRect(-1.5, 6.5, 3.0, 11.0)
            ctx.fillRect(1.5, 11.5, 2.5, 2.0)
            ctx.fillRect(1.5, 15.0, 2.2, 2.0)
            ctx.restore()

            // Network globe pendant
            var orb = ctx.createRadialGradient(20, 18, 2, 23, 21, 12)
            orb.addColorStop(0, "#dce7f7")
            orb.addColorStop(0.55, "#839ec4")
            orb.addColorStop(1, "#4d6180")
            ctx.fillStyle = orb
            ctx.beginPath()
            ctx.arc(23.5, 21.5, 10.5, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = "#e2e6ee"
            ctx.lineWidth = 1.2
            ctx.stroke()
        }
    }

    Text {
        x: 92
        y: 20
        width: 380
        height: 16
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Name combo box row
    Text {
        x: 90
        y: 57
        width: 66
        height: 16
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 160
        y: 55
        width: 313
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.left: parent.left
            anchors.right: comboDropBtn.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.leftMargin: 6
            anchors.rightMargin: 4
            verticalAlignment: Text.AlignVCenter
            text: root.principalText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.principalText = text
        }

        Rectangle {
            id: comboDropBtn
            x: parent.width - 28.5
            y: 4
            width: 23.5
            height: 17.5
            radius: 4
            color: root.comboBtnBg

            Canvas {
                anchors.centerIn: parent
                width: 10
                height: 8
                property color ink: root.comboBtnInk
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.45
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.0, 2.2)
                    ctx.lineTo(5.0, 5.5)
                    ctx.lineTo(8.0, 2.2)
                    ctx.stroke()
                }
            }
        }
    }

    // Password row
    Text {
        x: 90
        y: 92
        width: 66
        height: 16
        text: "Password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 160
        y: 87
        width: 313
        height: 26
        radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: Text.AlignVCenter
            text: root.passwordText
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryInk
            clip: true
            onTextEdited: root.passwordText = text
        }
    }

    // Help (?) button
    Rectangle {
        x: 20
        y: 156
        width: 24
        height: 24
        radius: 12
        color: helpMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "?"
            font.family: Theme.uiFont
            font.pixelSize: 15
            color: root.btnInk
        }

        MouseArea {
            id: helpMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.helpRequested()
        }
    }

    // Cancel button
    Rectangle {
        x: 320
        y: 156
        width: 70
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.cancelled()
        }
    }

    // OK button
    Rectangle {
        x: 402
        y: 156
        width: 70
        height: 24
        radius: 6
        color: okMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.accepted(root.principalText, root.passwordText)
        }
    }
}
