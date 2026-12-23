// ColorPickerGrayscaleSlidersPane.qml — AppKit Color Panel Grayscale brightness slider and gray swatches
// Nib: AppKit.framework/NSColorPickerSliders-view-220x72 (220x72)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 72
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property real brightness: 0.5
    property string valueText: "100%"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelText: dark ? "#c9c9c9" : "#444444"
    readonly property color valText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    Text {
        x: 0; y: 9
        text: "Brightness"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }

    // Pill checkerboard color slider track + circular ring thumb
    Canvas {
        id: graySlider
        x: 0; y: 24; width: 162; height: 22
        Connections {
            target: root
            function onDarkChanged() { graySlider.requestPaint() }
            function onBrightnessChanged() { graySlider.requestPaint() }
        }
        onPaint: {
            const ctx = getContext("2d")
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            ctx.save()
            const r = 11
            ctx.beginPath()
            ctx.moveTo(r, 0)
            ctx.lineTo(width - r, 0)
            ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2)
            ctx.lineTo(r, height)
            ctx.arc(r, r, r, Math.PI / 2, -Math.PI / 2)
            ctx.closePath()
            ctx.clip()

            const cell = 7.5
            const c0 = root.dark ? "#ffffff" : "#e5e5e5"
            const c1 = root.dark ? "#333333" : "#ffffff"
            const cols = Math.ceil(width / cell) + 1
            for (let row = 0; row < 3; row++) {
                for (let col = 0; col < cols; col++) {
                    ctx.fillStyle = ((row + col) % 2 === 0) ? c0 : c1
                    ctx.fillRect(col * cell, row * cell, cell, cell)
                }
            }
            ctx.restore()

            // Circular ring thumb
            const tx = 11 + root.brightness * (width - 22)
            ctx.strokeStyle = "#ffffff"
            ctx.lineWidth = 2.6
            ctx.beginPath()
            ctx.arc(tx, 11, 8.6, 0, Math.PI * 2)
            ctx.stroke()
        }
        MouseArea {
            anchors.fill: parent
            onPressed: (m) => {
                root.brightness = Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))
                root.valueText = Math.round(root.brightness * 100) + "%"
            }
            onPositionChanged: (m) => {
                if (pressed) {
                    root.brightness = Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))
                    root.valueText = Math.round(root.brightness * 100) + "%"
                }
            }
        }
    }

    Rectangle {
        x: 169; y: 23; width: 51; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.valueText
            onTextEdited: root.valueText = text
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.valText
        }
    }

    // 5 grayscale preset swatches
    Repeater {
        model: [
            { x: 1.0, fill: "#000000", bd: "#3f3f3f", bl: "#000000", pct: "0%", v: 0.0 },
            { x: 38.0, fill: "#515151", bd: "#626262", bl: "#494949", pct: "25%", v: 0.25 },
            { x: 74.5, fill: "#929292", bd: "#9d9d9d", bl: "#848484", pct: "50%", v: 0.5 },
            { x: 111.5, fill: "#cbcbcb", bd: "#d0d0d0", bl: "#b7b7b7", pct: "75%", v: 0.75 },
            { x: 148.0, fill: "#ffffff", bd: "#ffffff", bl: "#bdbdbd", pct: "100%", v: 1.0 }
        ]
        delegate: Rectangle {
            required property var modelData
            x: modelData.x; y: 56.5; width: 13; height: 13; radius: 2.5
            color: modelData.fill
            border.width: 1; border.color: root.dark ? modelData.bd : modelData.bl
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    root.brightness = modelData.v
                    root.valueText = modelData.pct
                }
            }
        }
    }
}
