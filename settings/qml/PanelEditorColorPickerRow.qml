import QtQuick
import Ambrosia 1.0

// Assistive Control Panel Editor color picker row — macOS 27.3 Golden Gate
// Panel Editor.app/ACPEColorPickerViewController.nib (120x48).
Item {
    id: root
    implicitWidth: 120
    implicitHeight: 48

    property bool dark: Theme.dark
    property bool matchNib: false
    property string labelText: "Label:"
    property string selectedItem: "Item 1"

    signal activated()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryInk: dark ? "#ffffff" : "#000000"
    readonly property color popBg: dark ? "#353333" : "#ebebeb"
    readonly property color popPress: dark ? "#454343" : "#dcdcdc"
    readonly property color popInk: dark ? "#e5e5e5" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 0
        width: 41
        height: 16
        text: root.labelText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.primaryInk
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 0
        y: 24
        width: 120
        height: 24
        radius: 7
        color: popMa.pressed ? root.popPress : root.popBg

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 34
            text: root.selectedItem
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popInk
            elide: Text.ElideRight
        }

        Canvas {
            x: parent.width - 20
            y: 4
            width: 14
            height: 16
            property color ink: root.popInk
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4, 6.2)
                ctx.lineTo(7, 3.2)
                ctx.lineTo(10, 6.2)
                ctx.moveTo(4, 9.8)
                ctx.lineTo(7, 12.8)
                ctx.lineTo(10, 9.8)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.activated()
        }
    }
}
