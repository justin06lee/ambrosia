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
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

    Rectangle { anchors.fill: parent; color: root.bg }

    Text {
        x: 28; y: 7
        text: "Destination Paper Size"
        color: root.ink; font.family: Theme.uiFont; font.pixelSize: 13
        renderType: Text.QtRendering
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 442.5, 5)
    Item {
        x: 200; y: 3; width: 266; height: 24
        Text {
            x: 0; width: 230.5; anchors.verticalCenter: parent.verticalCenter
            horizontalAlignment: Text.AlignRight
            text: root.paperSizes[root.paperSizeIndex]
            color: root.chevCol; font.family: Theme.uiFont; font.pixelSize: 13
            renderType: Text.QtRendering
        }
        Rectangle {
            x: 242.5; y: 2; width: 20; height: 20; radius: 10; color: root.btnBg
            Canvas {
                id: sizeChev; x: 3; y: 2; width: 14; height: 16
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = root.chevCol; ctx.lineWidth = 1.4; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.moveTo(3.5, 6.2); ctx.lineTo(7.0, 2.8); ctx.lineTo(10.5, 6.2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(3.5, 9.8); ctx.lineTo(7.0, 13.2); ctx.lineTo(10.5, 9.8); ctx.stroke()
                }
            }
        }
        MouseArea {
            anchors.fill: parent; cursorShape: Qt.PointingHandCursor
            onClicked: { root.paperSizeIndex = (root.paperSizeIndex + 1) % root.paperSizes.length; root.paperSizeSelected(root.paperSizeIndex) }
        }
    }

    onDarkChanged: sizeChev.requestPaint()
}
