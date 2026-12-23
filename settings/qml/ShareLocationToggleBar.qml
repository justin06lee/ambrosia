import QtQuick
import Ambrosia 1.0

// macOS 27.3 Social.framework SLXShareLocationController.nib (292x20)
// Share sheet footer toggle for including current location with a shared post.
Item {
    id: root
    implicitWidth: 292
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool includeLocation: false
    property string labelText: "Include Location"

    signal toggled(bool includeLocation)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#dad9d9" : "#515151"
    readonly property color activeColor: "#0a84ff"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    // Original Ambrosia 16x16 location arrow icon
    Canvas {
        id: locArrow
        x: 0
        y: 3
        width: 16
        height: 16
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.antialiasing = true
            ctx.fillStyle = root.includeLocation ? root.activeColor : (root.dark ? "#181818" : "#d8d8d8")
            ctx.strokeStyle = root.includeLocation ? root.activeColor : (root.dark ? "#9c9b9b" : "#6b6b6b")
            ctx.lineWidth = 1.1
            ctx.lineJoin = "round"
            ctx.beginPath()
            ctx.moveTo(13.5, 2.5)
            ctx.lineTo(1.5, 7.6)
            ctx.lineTo(7.4, 8.6)
            ctx.lineTo(8.4, 14.5)
            ctx.closePath()
            ctx.fill()
            ctx.stroke()
        }
        Connections {
            target: root
            function onDarkChanged() { locArrow.requestPaint() }
            function onIncludeLocationChanged() { locArrow.requestPaint() }
        }
    }

    Text {
        x: 16
        y: 3
        width: 274
        height: 15
        text: root.labelText
        color: root.includeLocation ? root.activeColor : root.labelColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.includeLocation = !root.includeLocation
            root.toggled(root.includeLocation)
        }
    }
}
