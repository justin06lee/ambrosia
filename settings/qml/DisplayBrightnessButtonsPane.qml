// macOS 27.3 Apple Display Brightness Buttons pane — pixel-matched to
// BrightnessTouchSwitchPanel-win-616x246 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 616
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool disableBrightnessButtons: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color checkLabelColor: dark ? "#e0e0e0" : "#242424"
    readonly property color sepColor: dark ? "#3f3d3d" : "#e5e5e5"
    readonly property color cbOffFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbOnFill: dark ? "#434141" : "#dbdbdb"
    readonly property color cbCheckColor: dark ? "#e3e2e2" : "#212121"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 30
        y: 20
        width: 119.5
        height: 16
        text: "Brightness Buttons"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    // Section divider rule (152.5,32.5 394.5x1)
    Rectangle {
        x: 152.5
        y: 32.5
        width: 394.5
        height: 1
        color: root.sepColor
    }

    Text {
        x: 42
        y: 46
        width: 510
        height: 14
        text: "To prevent the display's buttons from changing the brightness, select the checkbox below."
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    // Disable brightness buttons checkbox (42,73 185x16)
    Item {
        x: 42
        y: 73
        width: 220
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.disableBrightnessButtons ? root.cbOnFill : root.cbOffFill

            Canvas {
                id: brightBtnCheck
                anchors.fill: parent
                visible: root.disableBrightnessButtons
                property color ink: root.cbCheckColor
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = ink
                    ctx.lineWidth = 1.7
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.2, 8.3)
                    ctx.lineTo(6.9, 11.0)
                    ctx.lineTo(11.9, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDisableBrightnessButtonsChanged() { brightBtnCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            height: 16
            text: "Disable brightness buttons"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.checkLabelColor
            verticalAlignment: Text.AlignVCenter
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.disableBrightnessButtons = !root.disableBrightnessButtons
        }
    }
}
