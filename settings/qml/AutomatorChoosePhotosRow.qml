// macOS 27 Automator Ask for Photos prompt row — pixel-matched to
// AskforPhotos main-view-560x42 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 560
    implicitHeight: 42
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property string promptText: ""
    property bool allowMultiple: true

    signal promptTextEdited(string text)
    signal allowMultipleToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 14.5
        text: "Prompt:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 59
        y: 9
        width: 342
        height: 24
        radius: 5.5
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        Text {
            visible: root.promptText.length === 0
            x: 7
            anchors.verticalCenter: parent.verticalCenter
            text: "Choose Photos"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#9e9e9e" : "#777777"
            renderType: Text.NativeRendering
        }

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.promptText
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.promptText = text
                root.promptTextEdited(text)
            }
        }
    }

    Item {
        x: 408
        y: 14
        width: 145
        height: 14

        Rectangle {
            x: 0
            y: 0
            width: 14
            height: 14
            radius: 4.5
            color: root.allowMultiple
                ? "#017aff"
                : (root.dk ? "#393838" : "#e6e6e6")

            Canvas {
                id: mulTick
                anchors.fill: parent
                visible: root.allowMultiple
                property bool on: root.allowMultiple
                property bool dkMode: root.dk
                onOnChanged: requestPaint()
                onDkModeChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = "#ffffff"
                    ctx.lineWidth = 1.6
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(3.4, 7.2); ctx.lineTo(5.9, 9.7); ctx.lineTo(10.6, 4.3)
                    ctx.stroke()
                }
            }
        }

        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Allow multiple selection"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dk ? "#dedddd" : "#272727"
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.allowMultiple = !root.allowMultiple
                root.allowMultipleToggled(root.allowMultiple)
            }
        }
    }
}
