import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 420
    implicitHeight: 333
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property bool allowOtherUsers: false
    signal allowOtherUsersToggled(bool allowed)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color cbOff: dk ? "#343434" : "#dedede"
    readonly property color cbOn: dk ? "#3e3e3e" : "#d4d4d4"
    readonly property color cbTick: dk ? "#e1e1e1" : "#202020"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 21
        width: 380
        text: "Normally, this assistant creates a calibrated display profile that is used\nonly when you are using this computer."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    Text {
        x: 20
        y: 63
        width: 384
        text: "As an administrator of this computer, you may choose to have the\nprofile be useable as the default profile for other users of this computer."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        lineHeightMode: Text.FixedHeight
        lineHeight: 14
        renderType: Text.QtRendering
    }

    Item {
        x: 20
        y: 157
        width: 270
        height: 16

        Rectangle {
            id: cbBox
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.allowOtherUsers ? root.cbOn : root.cbOff

            Canvas {
                id: tickCanvas
                anchors.fill: parent
                visible: root.allowOtherUsers
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.cbTick
                    ctx.lineWidth = 1.75
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.1)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            verticalAlignment: Text.AlignVCenter
            text: "Allow other users to use this calibration"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.allowOtherUsers = !root.allowOtherUsers
                tickCanvas.requestPaint()
                root.allowOtherUsersToggled(root.allowOtherUsers)
            }
        }
    }

    Text {
        x: 20
        y: 300
        width: 380
        horizontalAlignment: Text.AlignRight
        text: "After you have done this step, click the Continue button."
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }

    onDkChanged: tickCanvas.requestPaint()
}
