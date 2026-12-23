// StartupDiskOwnerPickerRow.qml — macOS 27.3 Startup Disk authorized owner user picker row
// Nib: StartupDisk.appex/SDOwnerUserPickerView.nib (285x56)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 285
    implicitHeight: 56
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string selectedUser: matchNib ? "<DNL>" : "Administrator"

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"
    readonly property color controlTextColor: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnPressed: dark ? "#4c4b4b" : "#dedede"

    color: bgColor

    Text {
        x: 18; y: 20
        text: "Users:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
    }

    Rectangle {
        x: 67; y: 16; width: 198; height: 24; radius: 6
        color: popMa.pressed ? root.btnPressed : root.btnFill

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.selectedUser
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.controlTextColor
        }

        Canvas {
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.controlTextColor
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.3)
                ctx.lineTo(5.0, 1.5)
                ctx.lineTo(7.8, 4.3)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.2, 7.7)
                ctx.lineTo(5.0, 10.5)
                ctx.lineTo(7.8, 7.7)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { parent.requestPaint() }
            }
        }

        MouseArea {
            id: popMa
            anchors.fill: parent
        }
    }
}
