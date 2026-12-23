import QtQuick
import Ambrosia

// Grapher Surface Contours inspector pane, pixel-matched to macOS 27.3
// Grapher.app Inspector.nib (300×90 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool contoursEnabled: false
    property real spacing: 50.0         // 0 .. 100
    property bool customEnabled: false
    property string customLevels: ""

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    implicitWidth: 300
    implicitHeight: 90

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
        x: 20; y: 6; width: 70
        label: "Contours"
        checked: root.contoursEnabled
        onToggled: function(v) { root.contoursEnabled = v }
    }

    Text { x: 126; y: 6.5; width: 46; height: 13; text: "Spacing:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 10; verticalAlignment: Text.AlignVCenter }

    Item {
        x: 178; y: 6; width: 102; height: 14
        readonly property real frac: Math.max(0, Math.min(1, root.spacing / 100.0))
        readonly property real knobX: Math.round(frac * (width - 18))

        Rectangle { x: 0; y: 5; width: parent.width; height: 4; radius: 2; color: root.trackEmpty }
        Rectangle { x: 0; y: 5; width: Math.max(4, parent.knobX + 9); height: 4; radius: 2; color: root.trackFill }
        Rectangle {
            x: parent.knobX; y: 0.5; width: 18; height: 13; radius: 6.5
            color: "#ffffff"
            border.width: root.dark ? 0 : 0.5
            border.color: "#ebebeb"
        }
        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            function setFromX(mx) {
                var f = Math.max(0, Math.min(1, (mx - 9) / Math.max(1, width - 18)))
                root.spacing = f * 100.0
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }

    SmallCheck {
        x: 127; y: 30; width: 64
        label: "Custom:"
        checked: root.customEnabled
        onToggled: function(v) { root.customEnabled = v }
    }

    Rectangle {
        x: 196; y: 25; width: 85; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1
        border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5; anchors.rightMargin: 5
            text: root.customLevels
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: TextInput.AlignVCenter
            selectByMouse: true
            onTextEdited: root.customLevels = text
        }
    }
}
