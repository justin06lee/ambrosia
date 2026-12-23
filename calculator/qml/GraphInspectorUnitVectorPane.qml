import QtQuick
import Ambrosia

// Grapher Unit Vector & Arrow Color inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×78 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool unitVector: false
    property color vectorColor: "#ffffff"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color wellRing: dark ? "#393838" : "#e6e6e6"

    implicitWidth: 300
    implicitHeight: 78

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Item {
        x: 20; y: 14; width: 82; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.unitVector ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.unitVector
                property color tc: root.chkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.3)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 19; y: 0; height: 14
            text: "Unit Vector"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.unitVector = !root.unitVector
        }
    }

    Rectangle {
        x: 124; y: 6; width: 60; height: 30; radius: 15
        color: root.wellRing
        Rectangle {
            x: 3; y: 3; width: 54; height: 24; radius: 12
            color: root.vectorColor
            border.width: 1
            border.color: root.dark ? "#ffffff" : "#e3e3e3"
        }
    }

    Text {
        x: 79.5; y: 50; width: 38.5; height: 14
        text: "Arrow:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 11
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }
}
