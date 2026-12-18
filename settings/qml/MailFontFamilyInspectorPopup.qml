// MailFontFamilyInspectorPopup.qml — macOS 26 Mail compose inspector bar Font Family popup button
// Nib: Mail / MailInspectorBarItemController-view-100x22 (110x20 opaque)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 110
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property var families: ["Font Family", "Helvetica", "Inter", "SF Pro", "Georgia", "Menlo"]
    property int currentIndex: 0
    signal familyChanged(int index)

    color: isDark ? "#1e1e1e" : "#f6f6f6"

    onIsDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        radius: 5
        color: btnArea.pressed
               ? (root.isDark ? "#3c3c3c" : "#d5d5d5")
               : (root.isDark ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            y: 3
            width: parent.width - 26
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.families.length)
                  ? root.families[root.currentIndex]
                  : "Font Family"
            color: root.isDark ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        Canvas {
            id: chevCanvas
            x: 94.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.25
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
            id: btnArea
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.families.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.families.length
                    root.familyChanged(root.currentIndex)
                }
            }
        }
    }
}
