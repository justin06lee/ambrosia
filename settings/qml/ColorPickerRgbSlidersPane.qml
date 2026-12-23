// ColorPickerRgbSlidersPane.qml — AppKit Color Panel RGB sliders and hex color code pane
// Nib: AppKit.framework/NSColorPickerSliders-view-220x184 (220x184)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 220
    implicitHeight: 184
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property real red: 0.5
    property real green: 0.5
    property real blue: 0.5
    property string redText: ""
    property string greenText: ""
    property string blueText: ""
    property string hexText: "023847"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelText: dark ? "#c9c9c9" : "#444444"
    readonly property color valText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component RgbRow: Item {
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
            id: rgbSl
            x: 0; y: 24; width: 162; height: 22
            Connections {
                target: root
                function onDarkChanged() { rgbSl.requestPaint() }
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
                onPressed: (m) => { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); rgbSl.requestPaint() }
                onPositionChanged: (m) => { if (pressed) { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); rgbSl.requestPaint() } }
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

    RgbRow { y: 0; label: "Red"; norm: root.red; valueText: root.redText; onMoved: (v) => { root.red = v; root.redText = String(Math.round(v * 255)) }; onEdited: (t) => root.redText = t }
    RgbRow { y: 46; label: "Green"; norm: root.green; valueText: root.greenText; onMoved: (v) => { root.green = v; root.greenText = String(Math.round(v * 255)) }; onEdited: (t) => root.greenText = t }
    RgbRow { y: 92; label: "Blue"; norm: root.blue; valueText: root.blueText; onMoved: (v) => { root.blue = v; root.blueText = String(Math.round(v * 255)) }; onEdited: (t) => root.blueText = t }

    Text {
        x: 0; y: 166; width: 162; height: 14
        horizontalAlignment: Text.AlignRight
        text: "Hex Color #"
        font.family: Theme.uiFont; font.pixelSize: 11
        color: root.labelText
    }
    Rectangle {
        x: 169; y: 161; width: 51; height: 24; radius: 6
        color: root.fieldBg
        border.width: 1; border.color: root.fieldBorder
        TextInput {
            anchors.fill: parent
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.hexText
            onTextEdited: root.hexText = text
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.valText
        }
    }
}
