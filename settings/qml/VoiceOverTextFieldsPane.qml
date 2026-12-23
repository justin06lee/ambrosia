// macOS 27.3 VoiceOver Quickstart "Type in Text Fields" training pane (TextFields.nib, 726×480).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 480

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string heading: "Type in Text Fields"
    property string userName: ""
    property string samplePassword: ""

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20; y: 20; width: 686; height: 60
        color: "#cad8ff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            color: root.dark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 85.5; width: 690; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 2.5, 0, h)
            if (root.dark) {
                grad.addColorStop(0.0, "#232121")
                grad.addColorStop(0.18, "#292828")
                grad.addColorStop(0.45, "#2c2a2a")
                grad.addColorStop(1.0, "#2d2b2b")
            } else {
                grad.addColorStop(0.0, "#d3d3d3")
                grad.addColorStop(0.15, "#e6e6e6")
                grad.addColorStop(0.42, "#efefef")
                grad.addColorStop(0.75, "#f4f4f4")
                grad.addColorStop(1.0, "#f5f5f5")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.5)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.5)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.5)
            ctx.quadraticCurveTo(1.0, 1.5, r + 1.0, 1.5)
            ctx.lineTo(w - r - 1.0, 1.5)
            ctx.quadraticCurveTo(w - 1.0, 1.5, w - 1.0, r + 1.5)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(r + 1.0, 0.0, w - 2 * r - 2.0, 0.5)
            }
        }
    }

    Rectangle {
        x: 40; y: 108; width: 646; height: 247
        color: "#ddfeea"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"
    }

    Text {
        x: 140; y: 387; width: 179
        horizontalAlignment: Text.AlignRight
        text: "Type your name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 326.5; y: 382; width: 234; height: 26; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
            onTextEdited: root.userName = text
        }
    }

    Text {
        x: 140; y: 420; width: 179
        horizontalAlignment: Text.AlignRight
        text: "Type a sample password:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 326.5; y: 415; width: 234; height: 26; radius: 6
        color: root.dark ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            Accessible.passwordEdit: true
            text: root.samplePassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
            renderType: Text.QtRendering
            onTextEdited: root.samplePassword = text
        }
    }

    Canvas {
        id: botBar
        x: 18; y: 453.5; width: 690; height: 9.0
        property bool darkMode: root.dark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            var w = width, h = height, r = 5.0
            var grad = ctx.createLinearGradient(0, 0, 0, h - 2.5)
            if (root.dark) {
                grad.addColorStop(0.0, "#2d2b2b")
                grad.addColorStop(0.72, "#2c2b2b")
                grad.addColorStop(0.90, "#2c2a2a")
                grad.addColorStop(1.0, "#252323")
            } else {
                grad.addColorStop(0.0, "#f5f5f5")
                grad.addColorStop(0.70, "#f5f5f5")
                grad.addColorStop(0.85, "#f3f3f3")
                grad.addColorStop(1.0, "#e3e3e3")
            }
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.5)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.5)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.dark ? "#6a6969" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.5)
            ctx.quadraticCurveTo(1.0, h - 1.5, r + 1.0, h - 1.5)
            ctx.lineTo(w - r - 1.0, h - 1.5)
            ctx.quadraticCurveTo(w - 1.0, h - 1.5, w - 1.0, h - r - 1.5)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()

            if (!root.dark) {
                ctx.fillStyle = "#f0f0f0"
                ctx.fillRect(r + 1.0, h - 0.5, w - 2 * r - 2.0, 0.5)
            }
        }
    }
}
