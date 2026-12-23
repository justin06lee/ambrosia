// ColorPickerCmykSlidersPane.qml — AppKit Color Panel CMYK (Cyan, Magenta, Yellow, Black) sliders pane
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
    property real cyan: 0.5
    property real magenta: 0.5
    property real yellow: 0.5
    property real black: 0.5
    property string cyanText: "100%"
    property string magentaText: "100%"
    property string yellowText: "100%"
    property string blackText: "100%"

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color labelText: dark ? "#c9c9c9" : "#444444"
    readonly property color valText: dark ? "#fafafa" : "#060606"

    Rectangle { anchors.fill: parent; color: root.windowBg }

    component CmykRow: Item {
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
            id: cmSl
            x: 0; y: 24; width: 162; height: 22
            Connections {
                target: root
                function onDarkChanged() { cmSl.requestPaint() }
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
                onPressed: (m) => { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); cmSl.requestPaint() }
                onPositionChanged: (m) => { if (pressed) { parent.parent.moved(Math.max(0, Math.min(1, (m.x - 11) / (width - 22)))); cmSl.requestPaint() } }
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

    CmykRow { y: 0; label: "Cyan"; norm: root.cyan; valueText: root.cyanText; onMoved: (v) => { root.cyan = v; root.cyanText = Math.round(v * 100) + "%" }; onEdited: (t) => root.cyanText = t }
    CmykRow { y: 46; label: "Magenta"; norm: root.magenta; valueText: root.magentaText; onMoved: (v) => { root.magenta = v; root.magentaText = Math.round(v * 100) + "%" }; onEdited: (t) => root.magentaText = t }
    CmykRow { y: 92; label: "Yellow"; norm: root.yellow; valueText: root.yellowText; onMoved: (v) => { root.yellow = v; root.yellowText = Math.round(v * 100) + "%" }; onEdited: (t) => root.yellowText = t }
    CmykRow { y: 138; label: "Black"; norm: root.black; valueText: root.blackText; onMoved: (v) => { root.black = v; root.blackText = Math.round(v * 100) + "%" }; onEdited: (t) => root.blackText = t }
}
