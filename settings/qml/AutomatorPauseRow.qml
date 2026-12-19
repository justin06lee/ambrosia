// macOS 26 Automator Pause workflow row — pixel-matched to
// Pause main-view-179x40 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 179
    implicitHeight: 40
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string durationText: ""
    property var units: ["seconds", "minutes"]
    property int unitIndex: 0

    signal durationEdited(string value)
    signal unitSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 11
        y: 13
        text: "for"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 32
        y: 8
        width: 36
        height: 24
        radius: 5.5
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.durationText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.durationText = text
                root.durationEdited(text)
            }
        }
    }

    Rectangle {
        x: 75
        y: 10.5
        width: 94
        height: 20
        radius: 5
        color: ma.pressed
            ? (root.dk ? "#3c3c3c" : "#d5d5d5")
            : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.units[root.unitIndex] || "seconds"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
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
                root.unitIndex = (root.unitIndex + 1) % root.units.length
                root.unitSelected(root.unitIndex, root.units[root.unitIndex])
            }
        }
    }
}
