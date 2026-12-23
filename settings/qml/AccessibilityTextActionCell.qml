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
        font.weight: Font.Medium
        color: root.dk ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }

    Rectangle {
        id: textFieldBox
        x: 19
        y: 31
        width: 195
        height: 26
        radius: 7.5
        color: root.dk ? "#181818" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            id: textInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.actionText
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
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
                ? (root.dk ? "#434141" : "#dbdbdb")
                : (root.dk ? "#393838" : "#e6e6e6")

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
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Text {
            x: 22
            y: 16.5
            width: 168
            text: root.stickySubtitle
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#dfdfdf" : "#232323"
            elide: Text.ElideRight
            renderType: Text.QtRendering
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
