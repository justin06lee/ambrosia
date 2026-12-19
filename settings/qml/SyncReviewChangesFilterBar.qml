import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 507
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight
    clip: true

    readonly property bool dk: Theme.dark
    property var viewModes: ["Review All Changes", "Additions Only", "Modifications Only", "Deletions Only"]
    property int viewModeIndex: 0
    signal viewModeSelected(int index)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color btnBg: dk ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dk ? "#dcdcdc" : "#262626"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 105; y: 3
        text: "View:"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Popup button (160, -1, 231x24, r=6 clipped to 22pt height)
    Rectangle {
        x: 160; y: -1; width: 231; height: 24; radius: 6; color: root.btnBg
        Text {
            x: 11; anchors.verticalCenter: parent.verticalCenter
            text: root.viewModes[root.viewModeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Canvas {
            id: viewChev; x: 210; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.viewModeIndex = (root.viewModeIndex + 1) % root.viewModes.length; root.viewModeSelected(root.viewModeIndex) }
        }
    }

    onDkChanged: viewChev.requestPaint()
}
