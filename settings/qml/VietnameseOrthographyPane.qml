// macOS 27.3 Vietnamese Input Method Orthography preferences — pixel-matched to
// VIMPreferencePane (VietnameseIM.app, 400x81) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 400
    implicitHeight: 81
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool useModernOrthography: false

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fafafa" : "#060606"
    readonly property color cbLabelColor: dark ? "#dedddd" : "#272727"
    readonly property color cbFill: dark ? "#393838" : "#e6e6e6"
    readonly property color cbCheckedFill: dark ? "#434141" : "#dbdbdb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 53
        y: 20
        width: 121
        height: 17
        text: "Orthographic style:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    Item {
        x: 65
        y: 45
        width: 185
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.useModernOrthography ? root.cbCheckedFill : root.cbFill

            Canvas {
                id: orthCheck
                anchors.fill: parent
                visible: root.useModernOrthography
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.2)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 5.0)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onUseModernOrthographyChanged() { orthCheck.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0
            width: 160
            height: 16
            text: "Use modern orthography"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.cbLabelColor
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.useModernOrthography = !root.useModernOrthography
        }
    }
}
