import QtQuick
import Ambrosia

// Finder AirDrop empty/discovery footer pane, pixel-matched to macOS 27.3
// Finder.app AirDropInfoView.nib (836×150 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 836
    implicitHeight: 150
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string tagline: "AirDrop lets you share instantly with people nearby."
    property string searchingText: "Searching for older Macs…"
    property string discoverabilityText: "Allow me to be discovered by: Contacts Only ▾"
    property string helpLinkText: "Don't see who you're looking for?"

    signal cancelSearchClicked()
    signal discoverabilityClicked()
    signal helpClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#444242" : "#dadada"
    readonly property color btnInk: dark ? "#e0e0e0" : "#242424"
    readonly property color linkBlue: dark ? "#3395ff" : "#0070f5"

    // Original Ambrosia AirDrop concentric broadcast arcs emblem (385,14.5 66×66)
    Canvas {
        x: 385; y: 14.5; width: 66; height: 66
        property color accent: root.linkBlue
        onAccentChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
            var cx = 33, cy = 35
            ctx.strokeStyle = accent
            ctx.lineCap = "round"
            var radii = [27, 20, 13]
            var widths = [3.6, 3.4, 3.2]
            for (var i = 0; i < radii.length; i++) {
                ctx.lineWidth = widths[i]
                ctx.beginPath()
                ctx.arc(cx, cy, radii[i], Math.PI * 0.72, Math.PI * 2.28, false)
                ctx.stroke()
            }
            ctx.fillStyle = accent
            ctx.beginPath(); ctx.arc(cx, cy, 4.2, 0, Math.PI * 2); ctx.fill()
        }
    }

    // Tagline (18,95 800×14 centered)
    Text {
        x: 18; y: 95; width: 800; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.tagline
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; font.weight: Font.Medium
    }

    // Bottom horizontal control row (y=112..136)
    Text {
        x: 79.5; y: 117; width: 148.5; height: 14
        horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
        text: root.searchingText
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; font.weight: Font.Medium
    }
    Rectangle {
        x: 238; y: 112; width: 66; height: 24; radius: 7
        color: canMa.pressed ? root.btnPressed : root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ "opsz": 13 }); renderType: Text.NativeRendering }
        MouseArea { id: canMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelSearchClicked() }
    }
    Text {
        x: 316; y: 117; width: 247; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.discoverabilityText
        color: root.linkBlue
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; font.weight: Font.Medium
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.discoverabilityClicked() }
    }
    Text {
        x: 575; y: 117; width: 180; height: 14
        verticalAlignment: Text.AlignVCenter
        text: root.helpLinkText
        color: root.linkBlue
        font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ "opsz": 11 }); renderType: Text.NativeRendering; font.weight: Font.Medium
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.helpClicked() }
    }
}
