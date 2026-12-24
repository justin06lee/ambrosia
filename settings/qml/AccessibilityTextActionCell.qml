// macOS 27.3 Accessibility Text Action table cell — pixel-matched to
// ACPEActionTableCellViews-view-233x116 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 233
    implicitHeight: 116
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property string actionText: ""
    property bool stickyKey: false
    property string stickyTitle: "Treat as sticky key"
    property string stickySubtitle: "(repeat until activated again)"

    signal actionTextEdited(string value)
    signal stickyKeyToggled(bool enabled)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 8.5
        text: "Text:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 13 })
        color: root.dk ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: textFieldBox
        x: 19
        y: 31
        width: 195
        height: 26
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3f3e3e" : "#e0e0e0"

        TextInput {
            id: textInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.actionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#fbfbfb" : "#050505"
            clip: true
            renderType: Text.NativeRendering
            onTextEdited: {
                root.actionText = text
                root.actionTextEdited(text)
            }
        }
    }

    // Sticky key checkbox
    Item {
        x: 20
        y: 64
        width: 194
        height: 36

        Rectangle {
            id: cbBox
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.stickyKey
                ? (root.dk ? "#4c4b4b" : "#e2e2e2")
                : (root.dk ? "#403f3f" : "#ebebeb")

            Canvas {
                id: cbTick
                anchors.fill: parent
                visible: root.stickyKey
                onPaint: {
                    var ctx = getContext("2d")
                    if (!ctx) return
                    ctx.reset()
                    ctx.strokeStyle = root.dk ? "#e1e1e1" : "#202020"
                    ctx.lineWidth = 1.8
                    ctx.lineCap = "round"
                    ctx.lineJoin = "round"
                    ctx.beginPath()
                    ctx.moveTo(4.0, 8.3)
                    ctx.lineTo(6.8, 11.2)
                    ctx.lineTo(12.2, 4.8)
                    ctx.stroke()
                }
                Connections {
                    target: root
                    function onDkChanged() { cbTick.requestPaint() }
                    function onStickyKeyChanged() { cbTick.requestPaint() }
                }
            }
        }

        Text {
            x: 22
            y: 0.5
            width: 168
            text: root.stickyTitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        Text {
            x: 22
            y: 16.5
            width: 168
            text: root.stickySubtitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 13 })
            color: root.dk ? "#e3e3e3" : "#343434"
            elide: Text.ElideRight
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.stickyKey = !root.stickyKey
                root.stickyKeyToggled(root.stickyKey)
            }
        }
    }
}
