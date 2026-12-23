// MailFontFamilyInspectorPopup.qml — macOS 27.3 Golden Gate Mail compose inspector bar Font Family popup button
// Nib: Mail.app / MailInspectorBarItemController.nib (100x22)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 100
    implicitHeight: 22
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var families: ["Font Family", "Helvetica", "Inter", "SF Pro", "Georgia", "Menlo"]
    property int currentIndex: 0
    signal familyChanged(int index)

    color: dark ? "#242222" : "#ffffff"

    onDarkChanged: chevCanvas.requestPaint()

    Rectangle {
        x: 0
        y: 1
        width: parent.width
        height: parent.height - 2
        radius: 5
        color: btnArea.pressed
               ? (root.dark ? "#444242" : "#dadada")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 10
            y: 3
            width: parent.width - 26
            elide: Text.ElideRight
            text: (root.currentIndex >= 0 && root.currentIndex < root.families.length)
                  ? root.families[root.currentIndex]
                  : "Font Family"
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Normal
        }

        Canvas {
            id: chevCanvas
            x: 84.5
            y: 4.5
            width: 8
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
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
