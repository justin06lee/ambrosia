import QtQuick
import Ambrosia 1.0

// Social share compose sheet matched to macOS 27.3
// Social.framework/SLComposeServiceViewController-OSX.nib (404x240).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property string serviceName: "Service name"
    property string composeText: ""
    property string cancelLabel: "Cancel"
    property string postLabel: "Post"

    signal cancelled()
    signal posted(string text)

    implicitWidth: 404
    implicitHeight: 240
    width: implicitWidth
    height: implicitHeight

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ebebeb" : "#212121"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnHover: dark ? "#403e3e" : "#e0e0e0"
    readonly property color btnInk: dark ? "#e3e2e2" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia Canvas folder-share icon (22x22)
    Canvas {
        id: serviceIcon
        x: 87.5
        y: 7
        width: 22
        height: 22
        property bool isDark: root.dark
        onIsDarkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)

            // Back folder tab
            ctx.fillStyle = isDark ? "#3ba8df" : "#3fa9e0"
            ctx.beginPath()
            ctx.moveTo(1.5, 4.5)
            ctx.quadraticCurveTo(1.5, 2.8, 3.2, 2.8)
            ctx.lineTo(8.2, 2.8)
            ctx.lineTo(10.0, 4.7)
            ctx.lineTo(19.0, 4.7)
            ctx.quadraticCurveTo(20.6, 4.7, 20.6, 6.3)
            ctx.lineTo(20.6, 17.0)
            ctx.quadraticCurveTo(20.6, 18.8, 18.8, 18.8)
            ctx.lineTo(3.2, 18.8)
            ctx.quadraticCurveTo(1.5, 18.8, 1.5, 17.0)
            ctx.closePath()
            ctx.fill()

            // Front folder body
            var grad = ctx.createLinearGradient(0, 6.2, 0, 18.8)
            grad.addColorStop(0, "#6dcbf4")
            grad.addColorStop(1, "#54b8e8")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.moveTo(1.5, 7.6)
            ctx.quadraticCurveTo(1.5, 6.1, 3.0, 6.1)
            ctx.lineTo(19.1, 6.1)
            ctx.quadraticCurveTo(20.6, 6.1, 20.6, 7.6)
            ctx.lineTo(20.6, 17.2)
            ctx.quadraticCurveTo(20.6, 18.8, 19.0, 18.8)
            ctx.lineTo(3.1, 18.8)
            ctx.quadraticCurveTo(1.5, 18.8, 1.5, 17.2)
            ctx.closePath()
            ctx.fill()

            // Bottom-left share/alias circular badge
            ctx.fillStyle = isDark ? "#e6e6e6" : "#f4f4f4"
            ctx.beginPath()
            ctx.arc(4.2, 17.4, 3.1, 0, Math.PI * 2)
            ctx.fill()
            ctx.strokeStyle = isDark ? "#242222" : "#b8b8b8"
            ctx.lineWidth = 0.6
            ctx.stroke()

            // Tiny curved alias arrow inside badge
            ctx.strokeStyle = "#1f1f1f"
            ctx.lineWidth = 1.0
            ctx.lineCap = "round"
            ctx.beginPath()
            ctx.moveTo(3.2, 18.6)
            ctx.quadraticCurveTo(3.3, 16.5, 5.2, 16.4)
            ctx.stroke()
            ctx.beginPath()
            ctx.moveTo(4.4, 15.8)
            ctx.lineTo(5.4, 16.4)
            ctx.lineTo(4.6, 17.2)
            ctx.stroke()
        }
    }

    Text {
        x: 112.5
        y: 10
        width: 210
        height: 16
        text: root.serviceName
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Compose text area
    TextEdit {
        x: 10
        y: 51
        width: 258
        height: 132
        text: root.composeText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        wrapMode: TextEdit.Wrap
        clip: true
        onTextChanged: if (root.composeText !== text) root.composeText = text
    }

    // Cancel button
    Rectangle {
        x: 256
        y: 206
        width: 66
        height: 24
        radius: 6
        color: cancelMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.cancelLabel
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

    // Post button
    Rectangle {
        x: 328
        y: 206
        width: 66
        height: 24
        radius: 6
        color: postMa.containsMouse ? root.btnHover : root.btnBg

        Text {
            anchors.centerIn: parent
            text: root.postLabel
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnInk
        }

        MouseArea {
            id: postMa
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.posted(root.composeText)
        }
    }
}
