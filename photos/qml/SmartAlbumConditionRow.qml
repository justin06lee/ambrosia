import QtQuick
import Ambrosia

// Photos Smart Album condition row (criterion popup + circular minus/plus
// buttons), pixel-matched to macOS 27.3 Photos' IPXSmartAlbumConditionRowView.nib.
Rectangle {
    id: root

    implicitWidth: 650
    implicitHeight: 33
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string criterionText: ""
    property bool canRemove: true

    signal popupClicked()
    signal removeClicked()
    signal addClicked()

    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"

    // Criterion popup button (x=4, y=4.5, w=130, h=24, r=6)
    Rectangle {
        x: 4; y: 4.5; width: 130; height: 24; radius: 6
        color: root.ctrlFill

        Text {
            visible: root.criterionText.length > 0
            x: 8; y: 0; width: 100; height: 24
            text: root.criterionText
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        // Up/down chevron arrows (x=116.5..123.5 -> local x=112.5..119.5, y=7..17)
        Canvas {
            id: chevCanvas
            x: 110; y: 4.5; width: 12; height: 15
            property color ink: root.ctrlInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                // Up chevron
                ctx.beginPath()
                ctx.moveTo(3.0, 5.5)
                ctx.lineTo(6.0, 2.5)
                ctx.lineTo(9.0, 5.5)
                ctx.stroke()
                // Down chevron
                ctx.beginPath()
                ctx.moveTo(3.0, 9.5)
                ctx.lineTo(6.0, 12.5)
                ctx.lineTo(9.0, 9.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.popupClicked()
        }
    }

    // Circular minus button (x=width-46, y=7.5, 18×18, r=9)
    Rectangle {
        x: root.width - 46; y: 7.5; width: 18; height: 18; radius: 9
        color: root.ctrlFill
        opacity: root.canRemove ? 1.0 : 0.45

        Rectangle {
            anchors.centerIn: parent
            width: 10; height: 1.3; radius: 0.65
            color: root.ctrlInk
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.canRemove
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeClicked()
        }
    }

    // Circular plus button (x=width-20, y=7.5, 18×18, r=9)
    Rectangle {
        x: root.width - 20; y: 7.5; width: 18; height: 18; radius: 9
        color: root.ctrlFill

        Rectangle {
            anchors.centerIn: parent
            width: 10; height: 1.3; radius: 0.65
            color: root.ctrlInk
        }
        Rectangle {
            anchors.centerIn: parent
            width: 1.3; height: 10; radius: 0.65
            color: root.ctrlInk
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addClicked()
        }
    }
}
