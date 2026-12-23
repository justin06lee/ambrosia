import QtQuick
import Ambrosia

// macOS 27.3 Print Paper Size Row — pixel-matched to PMPaperSizes-view-478x30 (478x30pt)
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
    color: dark ? "#242222" : "#ffffff"

    Text {
        x: 12
        y: 7.5
        text: root.label
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dark ? "#fbfbfb" : "#050505"
    }

    // macOS 27.3 borderless PMPopUpButton (right-aligned value + 20x20 circular chevron badge at 442.5, 5)
    Item {
        id: popupBtn
        x: 200
        y: 3
        width: 266
        height: 24

        Text {
            visible: root.selectedIndex >= 0 && root.selectedIndex < root.paperSizes.length
            x: 0
            anchors.verticalCenter: parent.verticalCenter
            width: 230.5
            horizontalAlignment: Text.AlignRight
            elide: Text.ElideRight
            text: visible ? root.paperSizes[root.selectedIndex] : ""
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }

        Rectangle {
            x: 242.5
            y: 2
            width: 20
            height: 20
            radius: 10
            color: popupMa.pressed
                ? (root.dark ? "#444242" : "#dadada")
                : (root.dark ? "#353333" : "#ebebeb")

            Canvas {
                id: chevronCanvas
                x: 5.5
                y: 4.5
                width: 9
                height: 11
                property bool isDark: root.dark
                onIsDarkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.clearRect(0, 0, width, height)
                    ctx.strokeStyle = isDark ? "#e0e0e0" : "#242424"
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
