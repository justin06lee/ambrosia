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

    property bool dark: Theme.dark
    property bool dk: dark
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
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 61
        y: 9
        width: 292
        height: 23
        radius: 5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Rectangle {
            id: tokenPill
            x: 11
            y: 5.5
            width: Math.max(55, tokenLabel.implicitWidth + 28)
            height: 13
            radius: 2.5
            visible: !noteInput.activeFocus && root.noteName.length > 0
            color: root.dk ? "#0f3f63" : "#abd8ff"

            Text {
                id: tokenLabel
                anchors.centerIn: parent
                text: root.noteName
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dk ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }
        }

        TextInput {
            id: noteInput
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.noteName
            enabled: !root.useCurrentDate
            opacity: tokenPill.visible ? 0 : 1
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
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
                ? (root.dk ? "#434141" : "#dbdbdb")
                : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: cbTick
                anchors.fill: parent
                visible: root.useCurrentDate
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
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
            color: root.dk ? "#dedddd" : "#272727"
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
