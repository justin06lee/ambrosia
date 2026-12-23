import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate PrintingPrivate.framework/SupplyBarMultiColor.nib (478x20).
Item {
    id: root
    implicitWidth: 478
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: true
    property string supplyName: "<Supply Name>"
    property bool lowWarning: true
    property real level: 0.72
    property color inkColor: "#007aff"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color inkPrimary: dark ? "#fafafa" : "#060606"
    readonly property color warnYellow: dark ? "#ffd601" : "#ffcc00"
    readonly property color barTrack: dark ? "#353333" : "#ebebeb"

    onDarkChanged: warnCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 16; y: 2; width: 260; height: 16
        text: root.supplyName
        color: root.inkPrimary
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    // Original Ambrosia caution badge triangle
    Canvas {
        id: warnCanvas
        x: 283.5; y: 2.5; width: 17; height: 15
        visible: root.lowWarning
        onPaint: {
            var ctx = getContext("2d")
            if (!ctx) return
            ctx.reset()
            ctx.fillStyle = root.warnYellow.toString()
            ctx.beginPath()
            ctx.moveTo(8.5, 1.3)
            ctx.lineTo(15.2, 13.0)
            ctx.quadraticCurveTo(15.6, 14.0, 14.4, 14.0)
            ctx.lineTo(2.6, 14.0)
            ctx.quadraticCurveTo(1.4, 14.0, 1.8, 13.0)
            ctx.closePath()
            ctx.fill()

            // Exclamation mark
            ctx.fillStyle = "#181818"
            ctx.fillRect(7.9, 5.2, 1.2, 4.4)
            ctx.beginPath(); ctx.arc(8.5, 11.4, 0.85, 0, Math.PI * 2); ctx.fill()
        }
    }

    // Live supply level bar (hidden when matchNib matches blank container)
    Rectangle {
        x: 302; y: 5; width: 160; height: 10; radius: 5
        visible: !root.matchNib
        color: root.barTrack
        Rectangle {
            x: 0; y: 0; width: Math.max(8, parent.width * root.level); height: 10; radius: 5
            color: root.inkColor
        }
    }
}
