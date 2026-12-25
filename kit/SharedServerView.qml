import QtQuick
import Ambrosia

// Shared macOS Shared Server connection pane for Open/Save panels, pixel-matched to macOS 27.3
// AppKit.framework NSNavSharedServerView.nib (256×189 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 256
    implicitHeight: 189
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string serverName: ""
    property string statusText: ""

    signal connectAsClicked()
    signal shareScreenClicked()

    readonly property color boxFill: dark ? "#2d2c2c" : "#f9f9f9"
    readonly property color btnFill: dark ? "#424141" : "#e9e9e9"
    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#8b8b8b" : "#6c6c6c"
    readonly property color btnInk: dark ? "#e5e5e5" : "#2f2f2f"
    readonly property color a11yRim: dark ? "#8e8c8a" : "#707070"
    readonly property color focusRing: dark ? "#2b6f9e" : "#93b3f7"

    Rectangle {
        anchors.fill: parent
        radius: 10
        color: root.boxFill

        // Original Ambrosia glass network globe badge (28×28)
        Canvas {
            visible: root.serverName.length > 0
            x: 114; y: 26; width: 28; height: 28
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                var cx = 14, cy = 14, r = 13.5
                var g = ctx.createRadialGradient(10, 9, 2, cx, cy, r)
                g.addColorStop(0.0, "#68a8ff")
                g.addColorStop(0.55, "#2255cc")
                g.addColorStop(1.0, "#0d2466")
                ctx.fillStyle = g
                ctx.beginPath()
                ctx.arc(cx, cy, r, 0, Math.PI * 2)
                ctx.fill()
                ctx.strokeStyle = "rgba(210, 232, 255, 0.72)"
                ctx.lineWidth = 0.9
                ctx.beginPath()
                ctx.arc(cx, cy, r - 0.5, 0, Math.PI * 2)
                ctx.stroke()
                // Crisp latitude/longitude network arcs
                ctx.beginPath()
                ctx.ellipse(cx - 12.5, cy - 5, 25, 10)
                ctx.stroke()
                ctx.beginPath()
                ctx.ellipse(cx - 6, cy - 12.5, 12, 25)
                ctx.stroke()
                // Glowing network nodes
                ctx.fillStyle = "#e6f4ff"
                var pts = [[9, 10], [18, 9], [14, 15], [20, 17], [9, 18]]
                for (var i = 0; i < pts.length; i++) {
                    ctx.beginPath()
                    ctx.arc(pts[i][0], pts[i][1], 1.35, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
        }

        Text {
            x: 16; y: 80; width: 224; height: 15
            text: root.serverName
            textFormat: Text.PlainText
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            font.weight: Font.Bold
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Text {
            x: 16; y: 103; width: 224; height: 14
            text: root.statusText
            color: root.mutedInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Rectangle {
            id: connectBtn
            x: 76; y: 125; width: 104; height: 24; radius: 7
            color: root.btnFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.a11yRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Connect As"
            Keys.onSpacePressed: event => { root.connectAsClicked(); event.accepted = true; }
            Keys.onReturnPressed: event => { root.connectAsClicked(); event.accepted = true; }
            Keys.onEnterPressed: event => { root.connectAsClicked(); event.accepted = true; }
            Rectangle { visible: connectBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: connectBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
            Text {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: -0.5
                anchors.verticalCenterOffset: 1.5
                text: "Connect As..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectAsClicked() }
        }

        Rectangle {
            id: shareBtn
            x: 76; y: 157; width: 104; height: 24; radius: 7
            color: root.btnFill
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: root.a11yRim
            activeFocusOnTab: true
            Accessible.role: Accessible.Button
            Accessible.name: "Share Screen"
            Keys.onSpacePressed: event => { root.shareScreenClicked(); event.accepted = true; }
            Keys.onReturnPressed: event => { root.shareScreenClicked(); event.accepted = true; }
            Keys.onEnterPressed: event => { root.shareScreenClicked(); event.accepted = true; }
            Rectangle { visible: shareBtn.activeFocus; anchors.fill: parent; anchors.margins: -3; radius: shareBtn.radius + 3; color: "transparent"; border.width: 2.5; border.color: root.focusRing }
            Text {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 1.5
                text: "Share Screen..."
                color: root.btnInk
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.shareScreenClicked() }
        }
    }
}
