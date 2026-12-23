import QtQuick
import Ambrosia

// Grapher 3D Surface Orientation & Closure inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×45 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool smoothOrientation: false
    property bool closedDirection1: false
    property bool closedDirection2: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 300
    implicitHeight: 45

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

    SmallCheck {
        x: 20; y: 6; width: 170
        label: "Smooth Surface Orientation"
        checked: root.smoothOrientation
        onToggled: function(v) { root.smoothOrientation = v }
    }

    Text {
        x: 36; y: 26; width: 142; height: 13
        text: "Closed Surface in Direction:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 10
        verticalAlignment: Text.AlignVCenter
    }

    SmallCheck { x: 185; y: 25.5; width: 26; label: "1"; checked: root.closedDirection1; onToggled: function(v) { root.closedDirection1 = v } }
    SmallCheck { x: 218.5; y: 25.5; width: 26; label: "2"; checked: root.closedDirection2; onToggled: function(v) { root.closedDirection2 = v } }
}
