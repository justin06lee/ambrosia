import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate LoginUIKit.framework/LUI2PasswordHelpViewController.nib (700x535).
Item {
    id: root
    implicitWidth: 700
    implicitHeight: 535
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string messageText: "If you forgot your password, you can use your Apple Account or recovery key to reset it. Your Mac will restart to continue."
    property string resetActionText: "Reset Password"
    property string hintHeadingText: "Password Hint"
    property string hintBodyText: "<< password hint from user >>"
    signal resetPasswordClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color inkSecondary: dark ? "#d2d2d2" : "#404040"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color badgeFill: dark ? "#dedddd" : "#272727"

    onDarkChanged: arrowCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 200; y: 200; width: 300; height: 48
        text: root.messageText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        lineHeightMode: Text.FixedHeight; lineHeight: 16
    }

    Item {
        x: 291.5; y: 256; width: 117; height: 16

        Canvas {
            id: arrowCanvas
            x: 1; y: 2; width: 13; height: 13
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.fillStyle = root.badgeFill.toString()
                ctx.beginPath()
                ctx.arc(6.5, 6.5, 6.2, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = root.bgColor.toString()
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.6, 6.5)
                ctx.lineTo(9.0, 6.5)
                ctx.moveTo(6.6, 4.1)
                ctx.lineTo(9.2, 6.5)
                ctx.lineTo(6.6, 8.9)
                ctx.stroke()
            }
        }

        Text {
            x: 19; y: 0; width: 101; height: 16
            text: root.resetActionText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetPasswordClicked()
        }
    }

    Rectangle {
        x: 200; y: 284.5; width: 300; height: 1
        color: root.sepColor
    }

    Text {
        x: 200; y: 299; width: 300; height: 16
        text: root.hintHeadingText
        color: root.inkSecondary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 200; y: 319; width: 300; height: 16
        text: root.hintBodyText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
