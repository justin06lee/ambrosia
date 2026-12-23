import QtQuick
import Ambrosia

// Finder file operation progress status row, pixel-matched to macOS 27.3
// Finder's ProgressStatusView.nib (404×62 pt).
Rectangle {
    id: root

    implicitWidth: 404
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string title: ""
    property string subtitle: ""
    property string iconSource: ""
    property real progress: 0.0
    property bool showCancel: true

    signal cancelClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color subInk: dark ? "#a8a7a7" : "#6c6c6c"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color stopFill: dark ? "#9c9b9b" : "#7f7f7f"

    Image {
        x: 18; y: 15; width: 32; height: 32
        visible: root.iconSource.length > 0
        source: root.iconSource
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
    }

    Text {
        visible: root.title.length > 0
        x: 62; y: 8; width: 309; height: 14
        text: root.title
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 62; y: 26; width: 309; height: 8; radius: 4
        color: root.trackBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
        }
        Rectangle {
            x: 0; y: 0
            width: root.progress > 0
                ? Math.max(8, Math.min(parent.width, root.progress * parent.width))
                : 6
            height: 8
            radius: 4
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
        }
    }

    // Circular stop button (x=380, y=24.5, 11×11 pt)
    Rectangle {
        visible: root.showCancel
        x: 380; y: 24.5; width: 11; height: 11; radius: 5.5
        color: root.stopFill
        Canvas {
            anchors.fill: parent
            property color ink: root.color
            onInkChanged: requestPaint()
            onPaint: {
                var c = getContext("2d")
                if (!c) return
                c.reset()
                c.strokeStyle = ink
                c.lineWidth = 1.25
                c.lineCap = "round"
                c.beginPath()
                c.moveTo(3.4, 3.4); c.lineTo(7.6, 7.6)
                c.moveTo(7.6, 3.4); c.lineTo(3.4, 7.6)
                c.stroke()
            }
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Text {
        visible: root.subtitle.length > 0
        x: 62; y: 40; width: 309; height: 14
        text: root.subtitle
        color: root.subInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }
}
