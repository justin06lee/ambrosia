// DingbatsCategoryPickerPane.qml — macOS 26 Character Viewer Dingbats category selector pane
// Nib: CharacterPicker / DingbatsCategoryView-view-286x216 (286x216)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 286
    implicitHeight: 216
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var categories: ["No Value"]
    property int currentIndex: 0
    signal categoryChanged(int index)

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    onIsDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        id: popupBtn
        x: 58
        y: 6
        width: 170
        height: 16
        radius: 4
        color: popupArea.pressed
               ? (root.isDark ? "#3c3c3c" : "#d5d5d5")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            x: 8.5
            y: 2
            width: parent.width - 24
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.categories.length)
                  ? root.categories[root.currentIndex]
                  : "No Value"
            color: root.isDark ? "#dfdfdf" : "#232323"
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
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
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
