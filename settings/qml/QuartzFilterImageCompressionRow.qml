import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 554
    implicitHeight: 36
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var modes: ["Automatic", "Uncompressed", "JPEG", "JPEG 2000"]
    property int modeIndex: 0
    property real quality: 0.5
    signal modeSelected(int index)
    signal qualityChangedByUser(real value)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color chevCol: dark ? "#e5e5e5" : "#303030"
    readonly property color trackLeft: dark ? "#626161" : "#d0d0d0"
    readonly property color trackRight: dark ? "#403f3f" : "#ebebeb"
    readonly property color tickCol: dark ? "#5a5959" : "#bdbdbd"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text { x: 6; y: 11; text: "Mode:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // Mode popup (52, 6, 139.5x24, r=6)
    Rectangle {
        x: 52; y: 6; width: 139.5; height: 24; radius: 6; color: root.btnBg
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.modes[root.modeIndex]
            color: root.chevCol; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering
        }
        Canvas {
            id: modeChev; x: 118.5; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.modeIndex = (root.modeIndex + 1) % root.modes.length; root.modeSelected(root.modeIndex) }
        }
    }

    Text { x: 265; y: 11; text: "Quality:"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }

    // Quality ticked slider (track x=320.5, y=15, w=124, h=6, r=3; knob 20x16 r=8 at y=10)
    Item {
        x: 320.5; y: 6; width: 124; height: 24
        Rectangle { x: 0; y: 9; width: 124; height: 6; radius: 3; color: root.trackRight }
        Rectangle { x: 0; y: 9; width: Math.max(6, Math.round(10 + root.quality * 104)); height: 6; radius: 3; color: root.trackLeft }
        Repeater {
            model: 3
            delegate: Rectangle {
                x: 9 + index * 52; y: 18; width: 2; height: 2; radius: 1; color: root.tickCol
            }
        }
        Rectangle {
            x: Math.round(root.quality * 104); y: 4; width: 20; height: 16; radius: 8
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#dcdcdc"
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            function updateVal(mx) {
                var v = Math.max(0, Math.min(1, (mx - 10) / 104))
                root.quality = v
                root.qualityChangedByUser(v)
            }
            onPressed: function(e) { updateVal(e.x) }
            onPositionChanged: function(e) { if (pressed) updateVal(e.x) }
        }
    }

    onDkChanged: modeChev.requestPaint()
}
