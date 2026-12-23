// ColorPickerHsbSlidersPane.qml — AppKit Color Panel HSB (Hue, Saturation, Brightness) sliders pane
// Nib: AppKit.framework/NSColorPickerSliders-view-220x138 (220x138)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property real hue: 0.5
    property real saturation: 0.5
    property real brightness: 0.5
    property string hueText: "359\u00b0"
    property string satText: "100%"
    property string briText: "100%"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelText: dark ? "#c9c9c9" : "#444444"
    readonly property color valText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component ChannelRow: Item {
        property string label: ""
        property real norm: 0.5
        property string valueText: ""
        signal moved(real v)
        signal edited(string t)
        width: 220; height: 46

        Text {
            x: 0; y: 9
            text: parent.label
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        Canvas {
            id: chSl
            x: 0; y: 24; width: 162; height: 22
            Connections {
                target: root
                function onDarkChanged() { chSl.requestPaint() }
            }
            onPaint: {
                const ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.save()
                const r = 11
                ctx.beginPath()
                ctx.moveTo(r, 0); ctx.lineTo(width - r, 0)
                ctx.arc(width - r, r, r, -Math.PI / 2, Math.PI / 2)
                ctx.lineTo(r, height)
                ctx.arc(r, r, r, Math.PI / 2, -Math.PI / 2)
                ctx.closePath(); ctx.clip()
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
                const tx = 11 + parent.norm * (width - 22)
                ctx.strokeStyle = "#ffffff"
                ctx.lineWidth = 2.6
                ctx.beginPath()
                ctx.arc(tx, 11, 8.6, 0, Math.PI * 2)
                ctx.stroke()
            }
            MouseArea {
                anchors.fill: parent
                onPressed: (m) => { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); chSl.requestPaint() }
                onPositionChanged: (m) => { if (pressed) { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); chSl.requestPaint() } }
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
                text: parent.parent.valueText
                onTextEdited: parent.parent.edited(text)
                font.family: Theme.uiFont; font.pixelSize: 11
                color: root.valText
            }
        }
    }

    ChannelRow { y: 0; label: "Hue"; norm: root.hue; valueText: root.hueText; onMoved: (v) => { root.hue = v; root.hueText = Math.round(v * 359) + "\u00b0" }; onEdited: (t) => root.hueText = t }
    ChannelRow { y: 46; label: "Saturation"; norm: root.saturation; valueText: root.satText; onMoved: (v) => { root.saturation = v; root.satText = Math.round(v * 100) + "%" }; onEdited: (t) => root.satText = t }
    ChannelRow { y: 92; label: "Brightness"; norm: root.brightness; valueText: root.briText; onMoved: (v) => { root.brightness = v; root.briText = Math.round(v * 100) + "%" }; onEdited: (t) => root.briText = t }
}
