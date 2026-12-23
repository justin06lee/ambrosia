import QtQuick
import Ambrosia 1.0

// macOS 27.3 Golden Gate: Photos.app IPXSmartAlbumConditionFlashView.nib (421x28).
// Smart Album camera-flash rule condition row with compact 57.5pt popup selector.
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string selectedOption: matchNib ? "" : "Yes"

    signal clicked()

    implicitWidth: 421
    implicitHeight: 28

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ctrlBg: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlPressed: dark ? "#444242" : "#dadada"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Rectangle {
        x: 2
        y: 2
        width: 57.5
        height: 24
        radius: 6
        color: popMa.pressed ? root.ctrlPressed : root.ctrlBg

        Text {
            x: 10
            y: 4
            width: parent.width - 28
            height: 16
            text: root.selectedOption
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 19
            y: 6
            width: 10
            height: 12
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.2)
                ctx.lineTo(5, 1.4)
                ctx.lineTo(8, 4.2)
                ctx.moveTo(2, 7.8)
                ctx.lineTo(5, 10.6)
                ctx.lineTo(8, 7.8)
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
