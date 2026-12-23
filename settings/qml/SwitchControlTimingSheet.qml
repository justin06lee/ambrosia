// macOS 27.3 System Settings ▸ Accessibility ▸ Switch Control ▸ Timing sheet.
// Pixel-matched against macOS 27.3 SwitchControl-win-396x206 (396×206 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 396
    implicitHeight: 206
    width: implicitWidth
    height: implicitHeight

    property string glidingSpeed: ""
    property string panelInterval: ""
    property string interfaceInterval: ""
    property string pauseFirstItem: ""

    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color btnTextColor: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color stepperDownFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color stepperSep: dark ? "#4a4848" : "#d6d6d6"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    component TimingRow: Item {
        id: rowRoot
        property string label: ""
        property string value: ""
        property real fieldHeight: 26
        property real stepperY: 1
        signal valueEdited(string v)
        signal step(int delta)

        x: 0
        width: 396
        height: fieldHeight

        Text {
            x: 16
            width: 216
            y: Math.round((rowRoot.fieldHeight - 16) / 2)
            horizontalAlignment: Text.AlignRight
            text: rowRoot.label
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        // Field (x:237.5 w:62)
        Rectangle {
            x: 237.5
            y: 0
            width: 62
            height: rowRoot.fieldHeight
            radius: 6
            color: root.fieldFill
            border.color: root.fieldBorder
            border.width: 1

            TextInput {
                anchors.fill: parent
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                verticalAlignment: TextInput.AlignVCenter
                text: rowRoot.value
                color: root.textColor
                font.family: Theme.uiFont
                font.pixelSize: 13
                clip: true
                onTextEdited: rowRoot.valueEdited(text)
            }
        }

        // Two-tone Stepper (x:301.5 w:20 h:24, top enabled, bottom dimmed at min)
        Canvas {
            id: stepCanvas
            x: 301.5
            y: rowRoot.stepperY
            width: 20
            height: 24
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var r = 6, w = width, h = height, mid = 12
                // Top half rounded pill
                ctx.fillStyle = root.ctrlFill
                ctx.beginPath()
                ctx.moveTo(0, mid)
                ctx.lineTo(0, r)
                ctx.arcTo(0, 0, r, 0, r)
                ctx.lineTo(w - r, 0)
                ctx.arcTo(w, 0, w, r, r)
                ctx.lineTo(w, mid)
                ctx.closePath()
                ctx.fill()
                // Bottom half rounded pill (dimmed at min)
                ctx.fillStyle = root.stepperDownFill
                ctx.beginPath()
                ctx.moveTo(0, mid)
                ctx.lineTo(w, mid)
                ctx.lineTo(w, h - r)
                ctx.arcTo(w, h, w - r, h, r)
                ctx.lineTo(r, h)
                ctx.arcTo(0, h, 0, h - r, r)
                ctx.closePath()
                ctx.fill()
                // Center hairline
                ctx.fillStyle = root.stepperSep
                ctx.fillRect(0, 11.5, w, 1)
                // Up & down chevrons
                ctx.strokeStyle = root.dark ? "#aaaaaa" : "#555555"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(6.2, 8.2)
                ctx.lineTo(10.0, 4.4)
                ctx.lineTo(13.8, 8.2)
                ctx.stroke()
                ctx.strokeStyle = root.dark ? "#6d6d6d" : "#999999"
                ctx.beginPath()
                ctx.moveTo(6.2, 15.8)
                ctx.lineTo(10.0, 19.6)
                ctx.lineTo(13.8, 15.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { stepCanvas.requestPaint() }
            }

            MouseArea {
                x: 0; y: 0; width: 20; height: 12
                onClicked: rowRoot.step(1)
            }
            MouseArea {
                x: 0; y: 12; width: 20; height: 12
                onClicked: rowRoot.step(-1)
            }
        }

        Text {
            x: 325
            y: Math.round((rowRoot.fieldHeight - 16) / 2)
            text: "seconds"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
    }

    TimingRow {
        y: 21
        fieldHeight: 24
        stepperY: 0
        label: "Gliding & rotating cursor speed:"
        value: root.glidingSpeed
        onValueEdited: function(v) { root.glidingSpeed = v }
    }
    TimingRow {
        y: 51
        fieldHeight: 26
        stepperY: 1
        label: "Auto scanning interval in panels:"
        value: root.panelInterval
        onValueEdited: function(v) { root.panelInterval = v }
    }
    TimingRow {
        y: 83
        fieldHeight: 26
        stepperY: 1
        label: "Auto scanning interval in interface:"
        value: root.interfaceInterval
        onValueEdited: function(v) { root.interfaceInterval = v }
    }
    TimingRow {
        y: 115
        fieldHeight: 26
        stepperY: 1
        label: "Pause on first item:"
        value: root.pauseFirstItem
        onValueEdited: function(v) { root.pauseFirstItem = v }
    }

    // OK button (x:333.5 y:162 w:42.5 h:24)
    Rectangle {
        x: 333.5
        y: 162
        width: 42.5
        height: 24
        radius: 6
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnTextColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
