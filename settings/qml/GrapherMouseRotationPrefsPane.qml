import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 650
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var modes: ["Pan & Tilt", "Trackball", "Free Rotation"]
    property int modeIndex: 0
    property bool inertialRotation: false
    signal modeSelected(int index)
    signal inertialToggled(bool enabled)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color cardBg: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color ink: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color popBg: dark ? "#424141" : "#e9e9e9"
    readonly property color cbOff: dark ? "#484747" : "#e5e5e5"
    readonly property color cbOn: dark ? "#525151" : "#dddddd"
    readonly property color cbTick: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color chevCol: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 31
        y: 10
        text: "Rotation with Mouse Cursor"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 24
        width: 610
        height: 72
        radius: 10
        color: root.cardBg

        Text {
            x: 15
            y: 15
            text: "Mode:"
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            renderType: Text.QtRendering
        }

        // Mode popup (pane x=78, y=34 -> card x=58, y=10, w=246, h=24)
        Rectangle {
            id: modePop
            x: 58
            y: 10
            width: 246
            height: 24
            radius: 6
            color: root.popBg

            Text {
                x: 13
                anchors.verticalCenter: parent.verticalCenter
                text: root.modes[root.modeIndex]
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.QtRendering
            }

            Canvas {
                id: chevCanvas
                x: 224
                y: 4
                width: 16
                height: 16
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.5, 6.2)
                    ctx.lineTo(8.0, 2.8)
                    ctx.lineTo(11.5, 6.2)
                    ctx.stroke()
                    ctx.beginPath()
                    ctx.moveTo(4.5, 9.8)
                    ctx.lineTo(8.0, 13.2)
                    ctx.lineTo(11.5, 9.8)
                    ctx.stroke()
                }
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.modeIndex = (root.modeIndex + 1) % root.modes.length
                    root.modeSelected(root.modeIndex)
                }
            }
        }

        // Checkbox (pane x=78, y=66 -> card x=58, y=42)
        Item {
            x: 58
            y: 42
            width: 140
            height: 16

            Rectangle {
                x: 0
                y: 0
                width: 16
                height: 16
                radius: 4.5
                color: root.inertialRotation ? root.cbOn : root.cbOff

                Canvas {
                    id: inertialTick
                    anchors.fill: parent
                    visible: root.inertialRotation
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
                x: 23
                y: 0
                height: 16
                verticalAlignment: Text.AlignVCenter
                text: "Inertial Rotation"
                color: root.ink
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    root.inertialRotation = !root.inertialRotation
                    inertialTick.requestPaint()
                    root.inertialToggled(root.inertialRotation)
                }
            }
        }
    }

    onDkChanged: {
        chevCanvas.requestPaint()
        inertialTick.requestPaint()
    }
}
