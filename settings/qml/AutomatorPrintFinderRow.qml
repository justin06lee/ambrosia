// macOS 27.3 Golden Gate Automator Print Finder Items printer picker row — pixel-matched to
// PrintFinderItems main.nib (307x39) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 307
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var printers: ["Default Printer"]
    property int currentIndex: 0

    signal printerSelected(int index, string printer)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 12.5
        text: "Print to:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 60
        y: 9
        width: 215
        height: 20
        radius: 5
        color: ma.pressed
            ? (root.dk ? "#454343" : "#dcdcdc")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            width: parent.width - 28
            anchors.verticalCenter: parent.verticalCenter
            text: root.printers[root.currentIndex] || "Default Printer"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1)
                ctx.lineTo(5.0, 1.3)
                ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9)
                ctx.lineTo(5.0, 9.7)
                ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                if (root.printers.length > 0) {
                    root.currentIndex = (root.currentIndex + 1) % root.printers.length
                    root.printerSelected(root.currentIndex, String(root.printers[root.currentIndex]))
                }
            }
        }
    }
}
