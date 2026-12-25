import QtQuick
import Ambrosia

// Calendar Delegates / Manage Account Access sheet, pixel-matched to macOS 27.3
// Calendar's PreferencesPanel.nib Manage Account Access panel (382×271 pt).
Rectangle {
    id: root

    implicitWidth: 382
    implicitHeight: 271
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: true
    property string sheetTitle: "Manage Account Access"
    property string statusText: "<Do not localize>"
    property bool loading: true
    property var delegates: []

    signal addClicked()
    signal removeClicked()
    signal doneClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color tableFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color zebraFill: dark ? "#2d2d2d" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#3a3939" : "#e5e5e5"
    readonly property color headerLine: dark ? "#383838" : "#e5e5e5"
    readonly property color headerShadow: dark ? "#2e2e2e" : "#e5e5e5"
    readonly property color colDivider: dark ? "#424242" : "#e5e5e5"
    readonly property color headerInk: dark ? "#ffffff" : "#343434"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color segDiv: dark ? "#696767" : "#b4b4b4"
    readonly property color spinInk: dark ? "#7a7a7a" : "#8a8a8a"
    readonly property color accentBlue: "#017aff"

    Text {
        x: 20; y: 20; width: 342; height: 15
        text: root.sheetTitle
        color: root.labelInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        verticalAlignment: Text.AlignVCenter
    }

    // Alternating-row bordered table (x=20, y=42, w=342, h=178)
    Rectangle {
        x: 20; y: 42; width: 342; height: 178
        color: root.tableFill
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1; y: 1; width: 340; height: 27

            Text { x: 10; y: 6.5; width: 220; height: 15; text: "Name"; color: root.headerInk; renderType: Text.NativeRendering; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 240.5; y: 6; width: 1; height: 16; color: root.colDivider }
            Text { x: 247; y: 6.5; width: 60; height: 15; text: "Allow W..."; color: root.headerInk; renderType: Text.NativeRendering; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal; font.variableAxes: ({ "opsz": 11 }); verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 310; y: 6; width: 1; height: 16; color: root.colDivider }
        }

        Rectangle { x: 1; y: 28; width: 340; height: 1; color: root.headerLine }
        Rectangle { x: 1; y: 29; width: 340; height: 0.5; color: root.headerShadow }

        // Zebra alternating rows (y=48, 86, 124, 162 inside table, h=19, last clipped at 177)
        Item {
            x: 1; y: 29.5; width: 340; height: 147.5
            clip: true
            Repeater {
                model: 4
                Rectangle {
                    x: 0; y: 18.5 + index * 38; width: 340; height: 19
                    color: root.zebraFill
                }
            }
        }
    }

    // Segmented + | - control (x=19, y=227, w=48, h=24, r=7)
    Rectangle {
        x: 19; y: 227; width: 48; height: 24; radius: 7
        color: root.btnFill

        Item {
            x: 0; y: 0; width: 24; height: 24
            Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
            Rectangle { anchors.centerIn: parent; width: 1.25; height: 10; radius: 0.6; color: root.btnInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.addClicked() }
        }

        Rectangle { x: 24; y: 5; width: 1; height: 14; color: root.segDiv }

        Item {
            x: 24; y: 0; width: 24; height: 24
            Rectangle { anchors.centerIn: parent; width: 10; height: 1.25; radius: 0.6; color: root.btnInk }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.removeClicked() }
        }
    }

    // 16×16 8-spoke spinner (x=72, y=231)
    Canvas {
        visible: root.loading
        x: 72; y: 231; width: 16; height: 16
        property color ink: root.spinInk
        onInkChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.translate(8, 8)
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                ctx.save()
                ctx.rotate(i * Math.PI / 4)
                var t = ((8 - i) % 8) / 7.0
                ctx.globalAlpha = 0.25 + 0.75 * (1.0 - t)
                ctx.strokeStyle = ink
                ctx.beginPath()
                ctx.moveTo(0, -3.5); ctx.lineTo(0, -6.8)
                ctx.stroke()
                ctx.restore()
            }
        }
    }

    Text {
        x: 96; y: 231; width: 185; height: 16
        text: root.statusText
        color: root.labelInk
        renderType: Text.NativeRendering
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Small Done button (x=290, y=229, w=72, h=20, r=5)
    Rectangle {
        x: 290; y: 229; width: 72; height: 20; radius: 5
        color: root.activeControls ? root.accentBlue : root.btnFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Done"
            color: root.activeControls ? "#ffffff" : root.btnInk
            renderType: Text.NativeRendering
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.activeControls ? Font.Medium : Font.Normal
            font.variableAxes: ({ "opsz": 11 })
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.doneClicked() }
    }
}
