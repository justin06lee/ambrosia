// macOS 27.3 Golden Gate Automator Save Note As pane — pixel-matched to
// NewiPodNote main-view-363x65 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 363
    implicitHeight: 65
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string noteName: "note"
    property bool useCurrentDate: false

    signal noteNameEdited(string value)
    signal useCurrentDateToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 13
        text: "Save as:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        color: root.dk ? "#e5e5e5" : "#262626"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 61
        y: 9
        width: 292
        height: 23
        radius: 5
        color: root.dk ? "#1a1a1a" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.noteName
            enabled: !root.useCurrentDate
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#262626"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.noteName = text
                root.noteNameEdited(text)
            }
        }
    }

    Item {
        x: 62
        y: 41
        width: 170
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.useCurrentDate
                ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cbTick
                anchors.fill: parent
                visible: root.useCurrentDate
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e5e5e5" : "#262626"
                    ctx.lineWidth = 1.65
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.5, 7.2)
                    ctx.lineTo(6.0, 9.8)
                    ctx.lineTo(10.6, 4.2)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { cbTick.requestPaint() }
                    function onUseCurrentDateChanged() { cbTick.requestPaint() }
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Use current date as name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e5e5e5" : "#262626"
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useCurrentDate = !root.useCurrentDate
                root.useCurrentDateToggled(root.useCurrentDate)
            }
        }
    }
}
