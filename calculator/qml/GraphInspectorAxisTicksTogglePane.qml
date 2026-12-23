import QtQuick
import Ambrosia

// Grapher Axis Ticks & Label Visibility inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (300×74 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool majorTicks: false
    property bool majorNumbered: false
    property bool minorTicks: false
    property bool minorNumbered: false
    property bool showLabel: false

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"

    implicitWidth: 300
    implicitHeight: 74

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

    SmallCheck { x: 20; y: 8; width: 82; label: "Major Ticks"; checked: root.majorTicks; onToggled: function(v) { root.majorTicks = v } }
    SmallCheck { x: 127.5; y: 8; width: 76; label: "Numbered"; checked: root.majorNumbered; onToggled: function(v) { root.majorNumbered = v } }

    SmallCheck { x: 20; y: 30; width: 82; label: "Minor Ticks"; checked: root.minorTicks; onToggled: function(v) { root.minorTicks = v } }
    SmallCheck { x: 127.5; y: 30; width: 76; label: "Numbered"; checked: root.minorNumbered; onToggled: function(v) { root.minorNumbered = v } }

    SmallCheck { x: 20; y: 52; width: 52; label: "Label"; checked: root.showLabel; onToggled: function(v) { root.showLabel = v } }
}
