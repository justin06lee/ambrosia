// CsvPasswordImportAccessoryPane.qml — macOS 27.3 Safari CSV Passwords Not Imported disclosure pane
// Nib: Safari.framework/CSVCredentialImportAlertAccessoryViewController.nib (480×248 pt)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 248
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property bool expanded: false
    property string heading: "Passwords Not Imported"

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color chevInk: dark ? "#a5a5a5" : "#767676"

    Item {
        x: 0; y: 0; width: 200; height: 18

        Canvas {
            id: discChev
            x: 0; y: 0; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.chevInk
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                if (root.expanded) {
                    ctx.moveTo(3.0, 5.5); ctx.lineTo(7.0, 9.5); ctx.lineTo(11.0, 5.5)
                } else {
                    ctx.moveTo(5.0, 4.0); ctx.lineTo(9.0, 8.0); ctx.lineTo(5.0, 12.0)
                }
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { discChev.requestPaint() }
                function onExpandedChanged() { discChev.requestPaint() }
            }
        }

        Text {
            x: 21; y: 0; width: 175; height: 16
            text: root.heading
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.labelInk
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.expanded = !root.expanded
        }
    }

    // Table scroll area below disclosure row (y=24..248)
    Rectangle {
        x: 0; y: 24; width: root.width; height: root.height - 24
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }
}
