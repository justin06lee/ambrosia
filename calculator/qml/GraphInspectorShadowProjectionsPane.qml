import QtQuick
import Ambrosia

// Grapher 3D Axis Shadow Projections inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×56 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool shadowX: false
    property bool shadowY: false
    property bool shadowZ: false
    property bool linesOnly: false
    property color colorX: "#1537ff"
    property color colorY: "#1537ff"
    property color colorZ: "#1537ff"

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color wellRing: dark ? "#393838" : "#e6e6e6"

    implicitWidth: 300
    implicitHeight: 56

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    component SmallCheck: Item {
        property bool checked: false
        property string label: ""
        signal toggled(bool value)
        height: 14

        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: parent.checked ? root.chkOn : root.chkOff
            Canvas {
                anchors.fill: parent
                visible: parent.parent.checked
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
            text: parent.label
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                parent.checked = !parent.checked
                parent.toggled(parent.checked)
            }
        }
    }

    component RoundColorWell: Rectangle {
        property color swatch: "#1537ff"
        width: 22; height: 22; radius: 11
        color: root.wellRing
        Rectangle {
            x: 3; y: 3; width: 16; height: 16; radius: 8
            color: parent.swatch
            border.width: 1
            border.color: root.dark ? "#455cff" : "#000be3"
        }
    }

    Text { x: 18; y: 10; width: 52; height: 14; text: "Shadow:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    SmallCheck { x: 91; y: 10; width: 30; label: "X"; checked: root.shadowX; onToggled: function(v) { root.shadowX = v } }
    RoundColorWell { x: 125; y: 6; swatch: root.colorX }

    SmallCheck { x: 158; y: 10; width: 30; label: "Y"; checked: root.shadowY; onToggled: function(v) { root.shadowY = v } }
    RoundColorWell { x: 191.5; y: 6; swatch: root.colorY }

    SmallCheck { x: 224.5; y: 10; width: 30; label: "Z"; checked: root.shadowZ; onToggled: function(v) { root.shadowZ = v } }
    RoundColorWell { x: 258; y: 6; swatch: root.colorZ }

    SmallCheck { x: 91; y: 35; width: 78; label: "Lines Only"; checked: root.linesOnly; onToggled: function(v) { root.linesOnly = v } }
}
