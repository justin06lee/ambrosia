// StartupDiskVolumeTile.qml — macOS 27.3 Startup Disk selectable volume tile
// Nib: StartupDisk.appex/SDDiskView.nib (156x179)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 156
    implicitHeight: 179
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool matchNib: false

    property string volumeName: matchNib ? "<<DNL>>" : "Ambrosia HD"
    property string osVersion: matchNib ? "<<DNL>>" : "Ambrosia 1.0"
    property bool selected: false

    signal clicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color iconColor: dark ? "#a09f9f" : "#7b7b7b"
    readonly property color labelColor: dark ? "#fbfbfb" : "#050505"

    color: bgColor

    Rectangle {
        x: 3; y: 0; width: 150; height: 179; radius: 10
        color: root.cardFill
        border.width: root.selected ? 2 : 0
        border.color: Theme.accent.bg

        Canvas {
            id: emblem
            x: 27; y: 15; width: 96; height: 96
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.iconColor
                ctx.fillStyle = root.iconColor
                ctx.lineWidth = 6.2
                ctx.beginPath()
                ctx.arc(48, 48, 37.8, 0, Math.PI * 2)
                ctx.stroke()
                for (var i = -1; i <= 1; i++) {
                    ctx.beginPath()
                    ctx.arc(48 + i * 18.5, 48, 5.5, 0, Math.PI * 2)
                    ctx.fill()
                }
            }
            Connections {
                target: root
                function onDarkChanged() { emblem.requestPaint() }
            }
        }

        Text {
            x: 14; y: 128; width: 122
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.volumeName
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }

        Text {
            x: 14; y: 147; width: 122
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: root.osVersion
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelColor
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.clicked()
        }
    }
}
