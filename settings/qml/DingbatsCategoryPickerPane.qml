// DingbatsCategoryPickerPane.qml — macOS 27.3 Character Viewer Dingbats category selector pane
// Nib: CharacterPalette.app/DingbatsCategoryView.nib (286×216 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 286
    implicitHeight: 216
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool isDark: dark
    property var categories: [""]
    property int currentIndex: 0
    signal categoryChanged(int index)

    color: isDark ? "#242222" : "#ffffff"

    onIsDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        id: popupBtn
        x: 58
        y: 6
        width: 170
        height: 16
        radius: 4
        color: popupArea.pressed
               ? (root.isDark ? "#444242" : "#dadada")
               : (root.isDark ? "#353333" : "#ebebeb")

        Text {
            x: 8.5
            y: 2
            width: parent.width - 24
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.categories.length)
                  ? root.categories[root.currentIndex]
                  : ""
            color: root.isDark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 10
            font.weight: Font.Medium
        }

        Canvas {
            id: chevronCanvas
            x: 156.5
            y: 2.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(1.5, 4.0)
                ctx.lineTo(4.0, 1.5)
                ctx.lineTo(6.5, 4.0)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(1.5, 7.0)
                ctx.lineTo(4.0, 9.5)
                ctx.lineTo(6.5, 7.0)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popupArea
            anchors.fill: parent
            onClicked: {
                if (root.categories.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.categories.length
                    root.categoryChanged(root.currentIndex)
                }
            }
        }
    }
}
