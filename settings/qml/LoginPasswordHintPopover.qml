import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate LoginUIKit.framework/LUI2PasswordHintViewController.nib (330x149).
Item {
    id: root
    implicitWidth: 330
    implicitHeight: 149
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string hintHeadingText: "Password Hint"
    property string hintBodyText: "<< password hint from user >>"
    property string resetIntroText: "If you forgot your password, you can\u2026"
    property string resetAccountText: "Reset it using your Apple\u00a0Account"
    property string resetRestartText: "Restart and show password reset options"
    signal resetWithAccountClicked()
    signal restartResetClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color badgeFill: dark ? "#dedddd" : "#272727"

    onDarkChanged: {
        arrow1Canvas.requestPaint()
        arrow2Canvas.requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 15; y: 10; width: 300; height: 16
        text: root.hintHeadingText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 15; y: 34; width: 300; height: 16
        text: root.hintBodyText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 15; y: 60.5; width: 300; height: 1
        color: root.sepColor
    }

    Text {
        x: 15; y: 73; width: 300; height: 16
        text: root.resetIntroText
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 52; y: 97; width: 226; height: 16

        Canvas {
            id: arrow1Canvas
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
            x: 19; y: 0; width: 210; height: 16
            text: root.resetAccountText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.resetWithAccountClicked()
        }
    }

    Item {
        x: 29.5; y: 121; width: 271; height: 16

        Canvas {
            id: arrow2Canvas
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
            x: 19; y: 0; width: 255; height: 16
            text: root.resetRestartText
            color: root.inkPrimary
            font.family: Theme.uiFont; font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.restartResetClicked()
        }
    }
}
