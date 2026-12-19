import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 364
    implicitHeight: 177
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string holdPerformDuration: ""
    property string ignoreRepeatsDuration: ""
    property string holdRepeatDuration: ""
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    component DurationRow: Item {
        id: dRow
        property string label: ""
        property string value: ""
        property real fieldY: 0
        property real fieldH: 26
        property real stepperY: 1
        signal valueEdited(string v)
        signal step(int delta)

        x: 0
        width: 364
        height: 28

        Connections {
            target: root
            function onDkChanged() { stpCanvas.requestPaint() }
        }

        Text {
            x: 10
            width: 190
            y: dRow.stepperY + 4
            horizontalAlignment: Text.AlignRight
            text: dRow.label
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Rectangle {
            x: 205.5
            y: dRow.fieldY
            width: 62
            height: dRow.fieldH
            radius: 6
            color: root.dk ? "#161616" : "#ffffff"
            border.width: 1
            border.color: root.dk ? "#333333" : "#d1d1d1"

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: dRow.value
                color: root.dk ? "#e1e1e1" : "#212121"
                font.family: Theme.uiFont
                font.pixelSize: 13
                renderType: Text.QtRendering
                clip: true
                onTextEdited: {
                    dRow.value = text
                    dRow.valueEdited(text)
                }
            }
        }

        Item {
            x: 269.5
            y: dRow.stepperY
            width: 20
            height: 24

            Canvas {
                id: stpCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    var w = width, h = height, r = 6
                    // Top half
                    ctx.save()
                    ctx.beginPath()
                    ctx.rect(0, 0, w, h / 2)
                    ctx.clip()
                    ctx.beginPath()
                    ctx.roundedRect(0, 0, w, h, r, r)
                    ctx.fillStyle = root.dk ? "#303030" : "#e3e3e3"
                    ctx.fill()
                    ctx.restore()
                    // Bottom half
                    ctx.save()
                    ctx.beginPath()
                    ctx.rect(0, h / 2, w, h / 2)
                    ctx.clip()
                    ctx.beginPath()
                    ctx.roundedRect(0, 0, w, h, r, r)
                    ctx.fillStyle = root.dk ? "#262626" : "#ececec"
                    ctx.fill()
                    ctx.restore()
                    // Center divider
                    ctx.fillStyle = root.dk ? "#464646" : "#cccccc"
                    ctx.fillRect(0, h / 2 - 0.5, w, 1)
                    // Up chevron
                    ctx.strokeStyle = root.dk ? "#a2a2a2" : "#727272"
                    ctx.lineWidth = 1.4
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(6.3, 7.6)
                    ctx.lineTo(10.0, 4.1)
                    ctx.lineTo(13.7, 7.6)
                    ctx.stroke()
                    // Down chevron
                    ctx.strokeStyle = root.dk ? "#9d9d9d" : "#767676"
                    ctx.beginPath()
                    ctx.moveTo(6.3, 16.4)
                    ctx.lineTo(10.0, 19.9)
                    ctx.lineTo(13.7, 16.4)
                    ctx.stroke()
                }
            }

            MouseArea {
                x: 0; y: 0; width: 20; height: 12
                onClicked: dRow.step(1)
            }
            MouseArea {
                x: 0; y: 12; width: 20; height: 12
                onClicked: dRow.step(-1)
            }
        }

        Text {
            x: 292.5
            y: dRow.stepperY + 4
            text: "seconds"
            color: root.dk ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }
    }

    DurationRow {
        y: 23
        fieldY: 0
        fieldH: 24
        stepperY: 0
        label: "Hold before perform duration:"
        value: root.holdPerformDuration
        onValueEdited: function(v) { root.holdPerformDuration = v }
    }

    DurationRow {
        y: 53
        fieldY: 0
        fieldH: 26
        stepperY: 1
        label: "Ignore switch repeats:"
        value: root.ignoreRepeatsDuration
        onValueEdited: function(v) { root.ignoreRepeatsDuration = v }
    }

    DurationRow {
        y: 85
        fieldY: 0
        fieldH: 26
        stepperY: 1
        label: "Hold before repeat duration:"
        value: root.holdRepeatDuration
        onValueEdited: function(v) { root.holdRepeatDuration = v }
    }

    Rectangle {
        x: 301.5
        y: 133
        width: 42.5
        height: 24
        radius: 6
        color: okArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        MouseArea {
            id: okArea
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
