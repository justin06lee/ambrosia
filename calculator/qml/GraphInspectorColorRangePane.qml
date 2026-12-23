import QtQuick
import Ambrosia

// Grapher Color List & Range inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×70 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool colorsEnabled: false
    property string rangeMode: "Automatic"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"

    implicitWidth: 300
    implicitHeight: 70

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Colors checkbox (custom color ramp hosted at 125,6 155×30)
    Item {
        x: 20; y: 14; width: 56; height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.colorsEnabled ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: root.colorsEnabled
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
            text: "Colors"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.colorsEnabled = !root.colorsEnabled
        }
    }

    Text { x: 18; y: 47; width: 42; height: 14; text: "Range:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 125; y: 44; width: 122; height: 20; radius: 6
        color: popMa.pressed ? root.popPressed : root.popFill
        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: root.rangeMode
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        Canvas {
            x: parent.width - 17; y: 4; width: 10; height: 12
            property color inkCol: root.ctlInk
            onInkColChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = inkCol
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.2); ctx.lineTo(5.0, 1.8); ctx.lineTo(7.5, 4.2)
                ctx.moveTo(2.5, 7.8); ctx.lineTo(5.0, 10.2); ctx.lineTo(7.5, 7.8)
                ctx.stroke()
            }
        }
        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.rangeMode = root.rangeMode === "Automatic" ? "Custom" : "Automatic"
        }
    }
}
