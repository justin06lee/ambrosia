import QtQuick
import Ambrosia 1.0

// VFX Framework Array Inspector pane — macOS 27.3 Golden Gate
// VFX.framework/VFXUIArrayInspector.nib (250x77).
Item {
    id: root
    implicitWidth: 250
    implicitHeight: 77

    property bool dark: Theme.dark
    property bool matchNib: false

    signal addClicked()
    signal removeClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color glyphInk: dark ? "#9e9e9e" : "#707070"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered 4-row zebra list well (250x57)
    Rectangle {
        x: 0
        y: 0
        width: parent.width
        height: 57
        color: root.wellBorder

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Column {
                anchors.fill: parent
                Repeater {
                    model: 4
                    Rectangle {
                        width: parent.width
                        height: 14
                        color: (index % 2 === 0) ? root.rowEven : root.rowOdd
                    }
                }
            }
        }
    }

    // Add (+) button
    Item {
        x: 0
        y: 56
        width: 16
        height: 16

        Canvas {
            anchors.fill: parent
            property color ink: root.glyphInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(8, 3.5); ctx.lineTo(8, 12.5)
                ctx.moveTo(3.5, 8); ctx.lineTo(12.5, 8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.addClicked()
        }
    }

    // Remove (-) button
    Item {
        x: 14
        y: 56
        width: 16
        height: 16

        Canvas {
            anchors.fill: parent
            property color ink: root.glyphInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(3.5, 8); ctx.lineTo(12.5, 8)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.removeClicked()
        }
    }
}
