// macOS 26 VoiceOver Quickstart "Type in Text Fields" training pane (TextFields-view-726x480).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 726
    implicitHeight: 480

    property bool isDark: Theme.dark
    property string heading: "Type in Text Fields"
    property string userName: ""
    property string samplePassword: ""

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 20; width: 686; height: 60
        color: "#cbd8ff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -7.5
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 38
            color: root.isDark ? "#ffffff" : "#000000"
            renderType: Text.QtRendering
        }
    }

    Canvas {
        id: topBar
        x: 18; y: 86; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, h)
            ctx.lineTo(2.0, r + 2.0)
            ctx.quadraticCurveTo(2.0, 2.5, r + 2.0, 2.5)
            ctx.lineTo(w - r - 2.0, 2.5)
            ctx.quadraticCurveTo(w - 2.0, 2.5, w - 2.0, r + 2.0)
            ctx.lineTo(w - 2.0, h)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, h)
            ctx.lineTo(1.0, r + 1.0)
            ctx.quadraticCurveTo(1.0, 1.0, r + 1.0, 1.0)
            ctx.lineTo(w - r - 1.0, 1.0)
            ctx.quadraticCurveTo(w - 1.0, 1.0, w - 1.0, r + 1.0)
            ctx.lineTo(w - 1.0, h)
            ctx.stroke()
        }
    }

    Rectangle {
        x: 40; y: 108; width: 646; height: 247
        color: "#ddfee9"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"
    }

    Text {
        x: 140; y: 387; width: 179
        horizontalAlignment: Text.AlignRight
        text: "Type your name:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 326.5; y: 382; width: 234; height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            text: root.userName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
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
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 326.5; y: 415; width: 234; height: 26; radius: 6
        color: root.isDark ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 8; anchors.rightMargin: 8
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            text: root.samplePassword
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
            onTextEdited: root.samplePassword = text
        }
    }

    Canvas {
        id: botBar
        x: 18; y: 453.5; width: 690; height: 8.5
        property bool darkMode: root.isDark
        onDarkModeChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width, h = height, r = 5.0
            ctx.fillStyle = root.isDark ? "#272727" : "#ececec"
            ctx.beginPath()
            ctx.moveTo(2.0, 0)
            ctx.lineTo(2.0, h - r - 2.0)
            ctx.quadraticCurveTo(2.0, h - 2.5, r + 2.0, h - 2.5)
            ctx.lineTo(w - r - 2.0, h - 2.5)
            ctx.quadraticCurveTo(w - 2.0, h - 2.5, w - 2.0, h - r - 2.0)
            ctx.lineTo(w - 2.0, 0)
            ctx.closePath()
            ctx.fill()

            ctx.strokeStyle = root.isDark ? "#666666" : "#ffffff"
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(1.0, 0)
            ctx.lineTo(1.0, h - r - 1.0)
            ctx.quadraticCurveTo(1.0, h - 1.0, r + 1.0, h - 1.0)
            ctx.lineTo(w - r - 1.0, h - 1.0)
            ctx.quadraticCurveTo(w - 1.0, h - 1.0, w - 1.0, h - r - 1.0)
            ctx.lineTo(w - 1.0, 0)
            ctx.stroke()
        }
    }
}
