// CsvPasswordImportAccessoryPane.qml — macOS 26 Safari CSV Passwords Not Imported disclosure pane
// Nib: Safari.framework/CSVCredentialImportAlertAccessoryViewController-view-480x248 (480x248)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 248
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool expanded: false
    property string heading: "Passwords Not Imported"

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color chevInk: Theme.dark ? "#9b9b9b" : "#6e6e6e"

    Item {
        x: 0; y: 0; width: 200; height: 18

        Canvas {
            id: discChev
            x: 0; y: 0; width: 14; height: 16
            onPaint: {
                var ctx = getContext("2d")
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
                target: Theme
                function onDarkChanged() { discChev.requestPaint() }
            }
            Connections {
                target: root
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
        color: Theme.dark ? "#1e1e1e" : "#ffffff"
    }
}
