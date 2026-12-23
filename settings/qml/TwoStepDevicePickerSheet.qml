import QtQuick
import Ambrosia

// macOS 27.3 ACDEClient.framework ACDDeviceListViewController.nib (600x215):
// Two-step verification trusted device picker sheet with popup, recovery link, error line, and Cancel/Continue.
Item {
    id: root
    implicitWidth: 600
    implicitHeight: 215

    property bool dark: Theme.dark
    property bool matchNib: false

    property string headingText: matchNib
        ? "Two-step verification is enabled for this Apple ID."
        : "Two-step verification is enabled for this account."
    property string detailText: "The device you select below will be sent a temporary code that you can use to verify your identity."
    property string selectedDevice: matchNib ? "Janet's iPhone 5s" : "Personal Phone"
    property string unableLinkText: "Unable to receive messages at any of your devices?"
    property string errorText: matchNib ? "This Apple ID has been disabled for security reasons." : ""

    signal unableLinkClicked()
    signal cancelClicked()
    signal continueClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color textSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color errColor: "#f65310"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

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

            // Back folder tab + body
            ctx.fillStyle = "#48b6ee"
            ctx.beginPath()
            ctx.roundedRect(3, 8, 22, 12, 3, 3)
            ctx.fill()
            ctx.beginPath()
            ctx.roundedRect(3, 12, 58, 42, 4.5, 4.5)
            ctx.fill()

            // Front folder face gradient
            var grad = ctx.createLinearGradient(0, 17, 0, 55)
            grad.addColorStop(0.0, "#66cdfc")
            grad.addColorStop(1.0, "#47baf3")
            ctx.fillStyle = grad
            ctx.beginPath()
            ctx.roundedRect(3, 17, 58, 37, 4.5, 4.5)
            ctx.fill()

            // Subtle bottom shadow line
            ctx.fillStyle = "rgba(0,0,0,0.18)"
            ctx.beginPath()
            ctx.roundedRect(4, 53.5, 56, 1.5, 1, 1)
            ctx.fill()

            // Bottom-left circular alias arrow badge
            ctx.beginPath()
            ctx.arc(10, 52, 8.5, 0, Math.PI * 2)
            ctx.fillStyle = isDark ? "#e6e6e6" : "#ffffff"
            ctx.fill()
            ctx.lineWidth = 0.8
            ctx.strokeStyle = isDark ? "rgba(0,0,0,0.4)" : "rgba(0,0,0,0.22)"
            ctx.stroke()

            // Curved shortcut arrow inside badge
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

    Text {
        x: 165.5
        y: 84
        width: 88.5
        horizontalAlignment: Text.AlignRight
        text: "Send Code to:"
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
    }

    // NSPopUpButton (x=262, y=80, w=156, h=24)
    Rectangle {
        x: 262
        y: 80
        width: 156
        height: 24
        radius: 6
        color: root.btnBg

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            text: root.selectedDevice
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 5
            width: 14
            height: 14
            property color ink: root.btnText
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 5.2)
                ctx.lineTo(7.0, 2.2)
                ctx.lineTo(10.0, 5.2)
                ctx.moveTo(4.0, 8.8)
                ctx.lineTo(7.0, 11.8)
                ctx.lineTo(10.0, 8.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 262
        y: 113.5
        width: 280
        text: root.unableLinkText
        color: root.textSecondary
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unableLinkClicked()
        }
    }

    Text {
        visible: root.errorText.length > 0
        x: 100
        y: 137
        width: 480
        text: root.errorText
        color: root.errColor
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        elide: Text.ElideRight
    }

    // Cancel button
    Rectangle {
        x: 423.5
        y: 171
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

    // Continue button
    Rectangle {
        x: 501.5
        y: 171
        width: 78.5
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continueClicked()
        }
    }
}
