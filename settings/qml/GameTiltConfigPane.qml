import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 306
    implicitHeight: 161
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property bool tiltEnabled: true
    property real neutralValue: 0.7787
    property real sensitivityValue: 0.0082
    property real rangeValue: 0.168
    property string neutralLabel: matchNib ? "Label" : Math.round(neutralValue * 100) + "%"
    property string sensitivityLabel: matchNib ? "Label" : Math.round(sensitivityValue * 100) + "%"
    property string rangeLabel: matchNib ? "Label" : Math.round(rangeValue * 100) + "%"

    signal saveClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color chkOffBg: dark ? "#393838" : "#e6e6e6"
    readonly property color chkOnBg: dark ? "#434141" : "#dbdbdb"
    readonly property color chkGlyph: dark ? "#e7e7e7" : "#2c2c2c"
    readonly property color trackFill: dark ? "#565454" : "#c5c5c5"
    readonly property color trackEmpty: dark ? "#393838" : "#e6e6e6"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressedBg: dark ? "#4c4b4b" : "#dedede"
    readonly property color primaryText: dark ? "#fbfbfb" : "#050505"
    readonly property color controlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // enabled checkbox (118, 20, 70.5, 16)
    Item {
        x: 118
        y: 20
        width: 74
        height: 16

        Rectangle {
            x: 0
            y: 1
            width: 14
            height: 14
            radius: 3.5
            color: root.tiltEnabled ? root.chkOnBg : root.chkOffBg

            Canvas {
                id: enChk
                anchors.fill: parent
                visible: root.tiltEnabled
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.chkGlyph
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.5, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDarkChanged() { enChk.requestPaint() }
                }
                Component.onCompleted: requestPaint()
            }
        }

        Text {
            x: 20
            y: 0
            height: 16
            text: "enabled"
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.tiltEnabled = !root.tiltEnabled
        }
    }

    component PillSliderRow: Item {
        id: row
        property string title: ""
        property real val: 0.5
        property string readout: "Label"
        property real titleX: 23.5
        property real titleW: 52.5
        signal moved(real nextVal)

        width: root.width
        height: 16

        Text {
            x: row.titleX
            y: 1
            width: row.titleW
            height: 16
            text: row.title
            horizontalAlignment: Text.AlignRight
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }

        Item {
            id: trackItem
            x: 82
            y: 0
            width: 142
            height: 16

            Rectangle {
                x: 0
                y: 5
                width: parent.width
                height: 6
                radius: 3
                color: root.trackEmpty
            }

            Rectangle {
                x: 0
                y: 5
                width: Math.max(6, Math.min(parent.width, row.val * (parent.width - 20) + 10))
                height: 6
                radius: 3
                color: root.trackFill
            }

            // Pill thumb (20x16, r=8)
            Rectangle {
                x: Math.round(row.val * (parent.width - 20) * 2) / 2
                y: 0
                width: 20
                height: 16
                radius: 8
                color: "#ffffff"
                border.width: root.dark ? 0 : 0.5
                border.color: "#e6e6e6"
            }

            MouseArea {
                anchors.fill: parent
                function updateFromX(mx) {
                    var v = Math.max(0, Math.min(1, (mx - 10) / (parent.width - 20)))
                    row.moved(v)
                }
                onPressed: function(mouse) { updateFromX(mouse.x) }
                onPositionChanged: function(mouse) { if (pressed) updateFromX(mouse.x) }
            }
        }

        Text {
            x: 230
            y: 1
            width: 56
            height: 16
            text: row.readout
            verticalAlignment: Text.AlignVCenter
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.primaryText
        }
    }

    PillSliderRow {
        y: 44
        title: "Neutral:"
        titleX: 23.5
        titleW: 52.5
        val: root.neutralValue
        readout: root.neutralLabel
        onMoved: function(v) { root.neutralValue = v }
    }

    PillSliderRow {
        y: 68
        title: "Sensitivity:"
        titleX: 5.5
        titleW: 70.5
        val: root.sensitivityValue
        readout: root.sensitivityLabel
        onMoved: function(v) { root.sensitivityValue = v }
    }

    PillSliderRow {
        y: 92
        title: "Range:"
        titleX: 29.5
        titleW: 46.5
        val: root.rangeValue
        readout: root.rangeLabel
        onMoved: function(v) { root.rangeValue = v }
    }

    Rectangle {
        x: 232.5
        y: 117
        width: 53.5
        height: 24
        radius: 6
        color: saveMa.pressed ? root.btnPressedBg : root.btnBg
        Text {
            anchors.centerIn: parent
            text: "Save"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlText
        }
        MouseArea {
            id: saveMa
            anchors.fill: parent
            onClicked: root.saveClicked()
        }
    }
}
