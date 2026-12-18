import QtQuick
import Ambrosia

// macOS 26 Print Paper Size Row — pixel-matched to PMPaperSizes-view-478x30 (478x30pt)
Rectangle {
    id: root
    property bool dark: Theme.dark
    property string label: "Paper Size"
    property var paperSizes: ["US Letter", "A4", "US Legal"]
    property int selectedIndex: -1
    signal paperSizeChanged(int index)

    width: 478
    height: 30
    implicitWidth: 478
    implicitHeight: 30
    color: dark ? "#1e1e1e" : "#f6f6f6"

    Text {
        x: 12
        y: 7.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#ffffff" : "#000000"
    }

    Rectangle {
        id: popupBtn
        x: 408.5
        y: 3
        width: 57.5
        height: 24
        radius: 6
        color: popupMa.pressed
            ? (root.dark ? "#444444" : "#d0d0d0")
            : (root.dark ? "#303030" : "#e3e3e3")

        Text {
            visible: root.selectedIndex >= 0 && root.selectedIndex < root.paperSizes.length
            x: 8
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 26
            elide: Text.ElideRight
            text: visible ? root.paperSizes[root.selectedIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e1e1e1" : "#202020"
        }

        Canvas {
            id: chevronCanvas
            x: 39.5
            y: 6.5
            width: 9
            height: 11
            property bool isDark: root.dark
            onIsDarkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = isDark ? "#c8c8c8" : "#262626"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.0)
                ctx.lineTo(4.5, 1.0)
                ctx.lineTo(7.5, 4.0)
                ctx.moveTo(1.5, 7.0)
                ctx.lineTo(4.5, 10.0)
                ctx.lineTo(7.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.paperSizes.length > 0) {
                    root.selectedIndex = (root.selectedIndex + 1) % root.paperSizes.length
                    root.paperSizeChanged(root.selectedIndex)
                }
            }
        }
    }
}
