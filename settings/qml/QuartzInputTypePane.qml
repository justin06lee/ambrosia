// QuartzInputTypePane.qml — macOS 26 Quartz Input Type selector pane
// Nib: Quartz.framework/QCWatcherUI-view-300x400 (300x400)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 400
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string inputType: "Virtual"
    property var inputTypes: ["Virtual", "Boolean", "Index", "Number", "Color", "String", "Image", "Structure"]

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 17; y: 22; width: 90; height: 14
        text: "Input Type:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 111; y: 20; width: 126; height: 20; radius: 5
        color: root.btnFill

        Text {
            x: 10; y: 0; width: parent.width - 26; height: parent.height
            text: root.inputType
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.ctrlInk
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        Canvas {
            id: typeChev
            x: parent.width - 15; y: 5; width: 10; height: 10
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.ctrlInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 3.8); ctx.lineTo(5, 1.2); ctx.lineTo(8, 3.8)
                ctx.moveTo(2, 6.2); ctx.lineTo(5, 8.8); ctx.lineTo(8, 6.2)
                ctx.stroke()
            }
            Connections {
                target: Theme
                function onDarkChanged() { typeChev.requestPaint() }
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                var idx = (root.inputTypes.indexOf(root.inputType) + 1) % root.inputTypes.length
                root.inputType = root.inputTypes[idx]
            }
        }
    }
}
