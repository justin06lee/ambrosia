import QtQuick
import Ambrosia

// Grapher 2D Point Set Polygon & Marks inspector pane, pixel-matched to
// macOS 27.3 Grapher.app Inspector.nib (301×78 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool polygonEnabled: false
    property string polygonMode: "Broken Lines"
    property bool marksEnabled: false
    property string markShape: "Circle"
    property real markSize: 5.0         // 0.5 .. 30.0

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color chkOff: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOn: dark ? "#434141" : "#dbdbdb"
    readonly property color chkTick: dark ? "#e3e2e2" : "#212121"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"

    implicitWidth: 301
    implicitHeight: 78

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

    component SmallPopUp: Rectangle {
        property string currentText: ""
        property var items: []
        signal selected(string value)
        height: 20
        radius: 6
        color: ma.pressed ? root.popPressed : root.popFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: parent.currentText
            color: root.ctlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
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
            id: ma
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (parent.items.length > 0) {
                    var idx = parent.items.indexOf(parent.currentText)
                    var next = parent.items[(idx + 1) % parent.items.length]
                    parent.currentText = next
                    parent.selected(next)
                }
            }
        }
    }

    SmallCheck {
        x: 27.5; y: 9; width: 66
        label: "Polygon:"
        checked: root.polygonEnabled
        onToggled: function(v) { root.polygonEnabled = v }
    }
    SmallPopUp {
        x: 99; y: 6; width: 156
        currentText: root.polygonMode
        items: ["Broken Lines", "Bezier Curves"]
        onSelected: function(v) { root.polygonMode = v }
    }

    SmallCheck {
        x: 37.5; y: 35; width: 56
        label: "Marks:"
        checked: root.marksEnabled
        onToggled: function(v) { root.marksEnabled = v }
    }
    SmallPopUp {
        x: 99; y: 32; width: 156
        currentText: root.markShape
        items: ["Circle", "Cross", "Square", "Diamond"]
        onSelected: function(v) { root.markShape = v }
    }

    Text { x: 63.5; y: 58; width: 32; height: 14; text: "Size:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

    Item {
        x: 99; y: 58; width: 156; height: 14
        readonly property real frac: Math.max(0, Math.min(1, (root.markSize - 0.5) / 29.5))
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
                root.markSize = 0.5 + f * 29.5
            }
            onPressed: function(m) { setFromX(m.x) }
            onPositionChanged: function(m) { if (pressed) setFromX(m.x) }
        }
    }
}
