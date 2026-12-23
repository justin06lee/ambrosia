// macOS 27.3 Accessibility Script Action table cell — pixel-matched to
// ACPEActionTableCellViews-view-200x108 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string selectedScript: ""
    property var scripts: [""]

    signal scriptSelected(string script)
    signal deleteRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color labelColor: dark ? "#ffffff" : "#000000"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlText: dark ? "#e5e5e5" : "#303030"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 8
        width: 44
        height: 16
        text: "Script:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelColor
        verticalAlignment: Text.AlignVCenter
    }

    // Script popup
    Rectangle {
        x: 20
        y: 32
        width: 160
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            x: 10
            y: 0
            width: 128
            height: 24
            text: root.selectedScript
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: scriptChevron
            x: 141
            y: 6
            width: 11
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.ctrlText
                ctx.lineWidth = 1.5
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.0, 4.5)
                ctx.lineTo(5.25, 1.25)
                ctx.lineTo(8.5, 4.5)
                ctx.stroke()
                ctx.beginPath()
                ctx.moveTo(2.0, 8.0)
                ctx.lineTo(5.25, 11.25)
                ctx.lineTo(8.5, 8.0)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { scriptChevron.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (root.scripts.length > 0) {
                    var idx = (root.scripts.indexOf(root.selectedScript) + 1) % root.scripts.length
                    root.selectedScript = root.scripts[idx]
                    root.scriptSelected(root.selectedScript)
                }
            }
        }
    }

    // Delete button
    Rectangle {
        x: 20
        y: 64
        width: 63.5
        height: 24
        radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Delete"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.deleteRequested()
        }
    }
}
