// macOS 27.3 Golden Gate Automator Show Location in Maps pane — pixel-matched to
// Show Location in Maps main.nib (165x38) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 165
    implicitHeight: 38
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property var mapTypes: ["map", "satellite", "hybrid", "transit"]
    property int mapTypeIndex: 0
    signal mapTypeSelected(int index)

    readonly property color bg: dk ? "#242222" : "#ffffff"
    readonly property color ink: dk ? "#e5e5e5" : "#262626"
    readonly property color btnBg: dk ? "#3b3a3a" : "#efefef"
    readonly property color btnInk: dk ? "#e5e5e5" : "#303030"
    readonly property color chevCol: dk ? "#d8d8d8" : "#303030"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 10; y: 12
        text: "Map type:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold; renderType: Text.QtRendering
    }

    // Map type popup (70.5, 9, 81x20, r=5)
    Rectangle {
        x: 70.5; y: 9; width: 81; height: 20; radius: 5; color: root.btnBg
        Text {
            x: 10; anchors.verticalCenter: parent.verticalCenter
            text: root.mapTypes[root.mapTypeIndex]
            color: root.btnInk; font.family: Theme.uiFont; font.pixelSize: 11; renderType: Text.QtRendering
        }
        Canvas {
            id: typeChev; x: 62.5; y: 2; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.3; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.0, 6.4); ctx.lineTo(7.0, 3.4); ctx.lineTo(10.0, 6.4); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.0, 9.6); ctx.lineTo(7.0, 12.6); ctx.lineTo(10.0, 9.6); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.mapTypeIndex = (root.mapTypeIndex + 1) % root.mapTypes.length; root.mapTypeSelected(root.mapTypeIndex) }
        }
    }

    onDkChanged: typeChev.requestPaint()
}
