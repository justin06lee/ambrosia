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

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#ffffff" : "#000000"
    readonly property color btnBg: dark ? "#3b3a3a" : "#efefef"
    readonly property color chevCol: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 28; y: 7
        text: "Destination Paper Size"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // Popup button (408.5, 3, 57.5x24, r=6)
    Rectangle {
        x: 408.5; y: 3; width: 57.5; height: 24; radius: 6; color: root.btnBg
        Text {
            x: 8; anchors.verticalCenter: parent.verticalCenter
            text: root.paperSizes[root.paperSizeIndex]
            color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Canvas {
            id: sizeChev; x: 37.5; y: 4; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d"); ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.paperSizeIndex = (root.paperSizeIndex + 1) % root.paperSizes.length; root.paperSizeSelected(root.paperSizeIndex) }
        }
    }

    onDarkChanged: sizeChev.requestPaint()
}
