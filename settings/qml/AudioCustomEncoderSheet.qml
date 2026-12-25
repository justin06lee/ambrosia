// macOS 27.3 Golden Gate CoreAudioAUUI AppleAACConverter Custom Encoder Settings sheet (314x231).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 314
    implicitHeight: 231
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property alias dark: root.dk
    property var types: ["AAC", "HE-AAC", "AAC (High Efficiency v2)"]
    property int typeIndex: 0
    property var strategies: ["Average Bit Rate", "Constant Bit Rate", "Variable Bit Rate", "Variable Bit Rate Constrained"]
    property int strategyIndex: 0
    property var bitRates: ["64", "96", "128", "160", "192", "256", "320"]
    property int bitRateIndex: 2
    property int qualityStep: 4 // 0..9 (1..10)
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 5.5
        text: "Custom Encoder Settings"
        color: root.dk ? "#808080" : "#8b8b8b"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    component PopupRow: Item {
        id: pRow
        property string label: ""
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)

        x: 0
        width: 314
        height: 24

        Connections {
            target: root
            function onDkChanged() { pChv.requestPaint() }
        }

        Text {
            x: 10
            width: 123.5
            anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: pRow.label
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        Rectangle {
            x: 143.5
            y: 0
            width: 150.5
            height: 24
            radius: 6
            color: pArea.pressed
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#303030" : "#e3e3e3")

            Text {
                x: 12
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - 32
                elide: Text.ElideRight
                text: pRow.items[pRow.currentIndex] || ""
                color: root.dk ? "#dfdfdf" : "#232323"
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
            }

            Canvas {
                id: pChv
                x: parent.width - 19
                y: 6
                width: 12
                height: 12
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(2.5, 4.3)
                    ctx.lineTo(5.5, 1.4)
                    ctx.lineTo(8.5, 4.3)
                    ctx.moveTo(2.5, 7.7)
                    ctx.lineTo(5.5, 10.6)
                    ctx.lineTo(8.5, 7.7)
                    ctx.stroke()
                }
            }

            MouseArea {
                id: pArea
                anchors.fill: parent
                onClicked: {
                    var nxt = (pRow.currentIndex + 1) % pRow.items.length
                    pRow.currentIndex = nxt
                    pRow.picked(nxt)
                }
            }
        }
    }

    PopupRow {
        y: 41
        label: "Type:"
        items: root.types
        currentIndex: root.typeIndex
        onPicked: function(i) { root.typeIndex = i }
    }

    PopupRow {
        y: 73
        label: "Encoding Strategy:"
        items: root.strategies
        currentIndex: root.strategyIndex
        onPicked: function(i) { root.strategyIndex = i }
    }

    PopupRow {
        y: 105
        label: "Bit Rate (kbps):"
        items: root.bitRates
        currentIndex: root.bitRateIndex
        onPicked: function(i) { root.bitRateIndex = i }
    }

    // Quality slider row
    Text {
        x: 10
        width: 123.5
        y: 137.0
        horizontalAlignment: Text.AlignRight
        text: "Quality:"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Item {
        id: sliderWrap
        x: 143.5
        y: 138.5
        width: 150.5
        height: 22

        readonly property real knobCenterX: 5 + (root.qualityStep / 9.0) * (width - 10)

        // Inactive right track
        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 4
            radius: 2
            color: root.dk ? "#343434" : "#dedede"
        }

        // Active left track
        Rectangle {
            x: 0
            y: 7
            width: sliderWrap.knobCenterX
            height: 4
            radius: 2
            color: root.dk ? "#515151" : "#bfbfbf"
        }

        // 10 tick marks below track
        Repeater {
            model: 10
            Rectangle {
                x: 4 + index * ((sliderWrap.width - 10) / 9.0)
                y: 14
                width: 2
                height: 2
                radius: 1
                color: root.dk ? "#5a5959" : "#bdbdbd"
            }
        }

        // Vertical pill knob
        Rectangle {
            x: sliderWrap.knobCenterX - 5
            y: 0
            width: 10
            height: 18
            radius: 5
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(mouse) { updateStep(mouse.x) }
            onPositionChanged: function(mouse) { if (pressed) updateStep(mouse.x) }
            function updateStep(mx) {
                var frac = Math.max(0, Math.min(1, (mx - 5) / (sliderWrap.width - 10)))
                root.qualityStep = Math.round(frac * 9)
            }
        }
    }

    Text {
        x: 143.5
        y: 155.5
        text: "1"
        color: root.dk ? "#808080" : "#8b8b8b"
        font.family: Theme.uiFont
        font.pixelSize: 9
        font.variableAxes: ({ opsz: 9 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 283.5
        y: 155.5
        text: "10"
        color: root.dk ? "#808080" : "#8b8b8b"
        font.family: Theme.uiFont
        font.pixelSize: 9
        font.variableAxes: ({ opsz: 9 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 150
        y: 187
        width: 66
        height: 24
        radius: 6
        color: cancelArea.pressed
               ? (root.dk ? "#3e3e3e" : "#d4d4d4")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: cancelArea
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 228
        y: 187
        width: 66
        height: 24
        radius: 6
        color: okArea.pressed
               ? (root.dk ? "#3e3e3e" : "#d4d4d4")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
