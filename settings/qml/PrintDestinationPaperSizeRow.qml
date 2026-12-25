import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var paperSizes: ["", "US Letter", "US Legal", "A4", "A5", "B5"]
    property int paperSizeIndex: 0
    signal paperSizeSelected(int index)

    readonly property color bg: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 28; y: 7
        text: "Destination Paper Size"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    // macOS 27.3 rounded-rect popup pill (right-anchored at x+w=466; 57.5x24 when empty)
    Rectangle {
        id: popPill
        readonly property bool hasVal: root.paperSizeIndex >= 0 && root.paperSizeIndex < root.paperSizes.length && root.paperSizes[root.paperSizeIndex].length > 0
        readonly property real pillW: hasVal ? Math.min(266, Math.max(57.5, valueText.implicitWidth + 34)) : 57.5
        x: 466 - pillW; y: 3; width: pillW; height: 24; radius: 6; color: root.btnBg
        Text {
            id: valueText
            visible: popPill.hasVal
            x: 10; width: Math.max(0, parent.width - 32); anchors.verticalCenter: parent.verticalCenter
            elide: Text.ElideRight
            text: popPill.hasVal ? root.paperSizes[root.paperSizeIndex] : ""
            color: root.chevCol; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }
        Canvas {
            id: sizeChev; x: parent.width - 20.5; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 6.0); ctx.lineTo(6.5, 3.0); ctx.lineTo(9.5, 6.0); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 10.0); ctx.lineTo(6.5, 13.0); ctx.lineTo(9.5, 10.0); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.paperSizeIndex = (root.paperSizeIndex + 1) % root.paperSizes.length; root.paperSizeSelected(root.paperSizeIndex) }
        }
    }

    onDarkChanged: sizeChev.requestPaint()
}
