// CapsuleSearchFieldBar.qml — macOS 27.3 rounded capsule search field bar
// Nib: SearchManager2-view-360x31 (360x31)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 360
    implicitHeight: 31
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property alias text: searchInput.text
    property string placeholderText: "Search"
    signal accepted(string query)

    color: isDark ? "#242222" : "#ffffff"

    onIsDarkChanged: magCanvas.requestPaint()

    Rectangle {
        id: pill
        x: 3
        y: 3
        width: 354
        height: 26
        radius: 13
        color: root.isDark ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#383636" : "#d9d9d9"

        Canvas {
            id: magCanvas
            x: 8.5
            y: 6.5
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.isDark ? "#9e9e9e" : "#767676"
                ctx.lineWidth = 1.25
                ctx.lineCap = "round"
                ctx.beginPath()
                ctx.arc(6.0, 6.0, 4.1, 0, Math.PI * 2)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(9.0, 9.0)
                ctx.lineTo(12.6, 12.6)
                ctx.stroke()
            }
        }

        Text {
            x: 25.5
            y: 5.5
            visible: searchInput.text.length === 0
            text: root.placeholderText
            color: root.isDark ? "#9e9e9e" : "#767676"
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        TextInput {
            id: searchInput
            x: 25.5
            y: 5.5
            width: pill.width - 36
            height: 17
            color: root.isDark ? "#fafafa" : "#060606"
            font.family: Theme.uiFont
            font.pixelSize: 13
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
