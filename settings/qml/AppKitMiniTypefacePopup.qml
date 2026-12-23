import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: AppKit.framework NSInspectorBarItems_mini.nib (97x16).
// Compact 16pt mini-size inspector bar typeface popup selector with 9pt label and double chevron.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string selectedTypeface: matchNib ? "Typeface" : "Regular"

    signal clicked()

    implicitWidth: 97
    implicitHeight: 16

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg

        Text {
            x: 8
            y: 2
            width: parent.width - 22
            height: 12
            text: root.selectedTypeface
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 9
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 14
            y: 3
            width: 9
            height: 10
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.2
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 3.6)
                ctx.lineTo(4.5, 1.2)
                ctx.lineTo(7.0, 3.6)
                ctx.moveTo(2.0, 6.4)
                ctx.lineTo(4.5, 8.8)
                ctx.lineTo(7.0, 6.4)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            onClicked: root.clicked()
        }
    }
}
