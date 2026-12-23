import QtQuick
import Ambrosia

// Grapher Find Intersection Display card, pixel-matched to macOS 27.3
// Grapher.app IntersectionFinder.nib (300×120 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool showPosition: true
    property color positionColor: "#ff2600"
    signal strokeRequested()

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color cardChkOff: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardChkOn: dark ? "#484646" : "#d5d5d5"
    readonly property color cardChkTick: dark ? "#e3e3e3" : "#212121"
    readonly property color wellRing: dark ? "#3f3e3e" : "#dfdfdf"
    readonly property color cardBtnFill: dark ? "#3b3939" : "#e4e4e4"
    readonly property color cardBtnPressed: dark ? "#4a4848" : "#d5d5d5"

    implicitWidth: 300
    implicitHeight: 120

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    Text { x: 27; y: 10; height: 16; text: "Display"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: Text.AlignVCenter }

    Rectangle {
        x: 20; y: 24; width: 260; height: 76; radius: 10
        color: root.cardFill
    }

    // Position checkbox (34,36 16×16)
    Item {
        x: 34; y: 36; width: 80; height: 16
        Rectangle {
            x: 0; y: 0; width: 16; height: 16; radius: 4.5
            color: root.showPosition ? root.cardChkOn : root.cardChkOff
            Canvas {
                anchors.fill: parent
                visible: root.showPosition
                property color tc: root.cardChkTick
                onTcChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = tc
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.0, 4.9)
                    ctx.stroke()
                }
            }
        }
        Text {
            x: 22; y: 0; height: 16
            text: "Position"
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.showPosition = !root.showPosition
        }
    }

    // Color pill (213,34 53×20 r=10)
    Rectangle {
        x: 213; y: 34; width: 53; height: 20; radius: 10
        color: root.wellRing
        Rectangle {
            x: 3; y: 3; width: 47; height: 14; radius: 7
            color: root.positionColor
            border.width: 1
            border.color: root.dark ? "#ff5239" : "#e50000"
        }
    }

    // Stroke button (113,66 74×20 r=6)
    Rectangle {
        x: 113; y: 66; width: 74; height: 20; radius: 6
        color: strokeMa.pressed ? root.cardBtnPressed : root.cardBtnFill
        Text { anchors.centerIn: parent; text: "Stroke"; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11 }
        MouseArea { id: strokeMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.strokeRequested() }
    }
}
