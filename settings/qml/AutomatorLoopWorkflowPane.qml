import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 436
    implicitHeight: 67
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property var loopModes: ["Ask to continue", "Loop automatically"]
    property int loopModeIndex: 0
    property string stopCount: ""
    property var unitModes: ["times", "minutes"]
    property int unitIndex: 0
    property var inputModes: ["Use the original input", "Use the current results"]
    property int inputIndex: 0
    signal stopCountEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    component SmallPopup: Rectangle {
        id: sp
        property var items: []
        property int currentIndex: 0
        signal picked(int idx)

        height: 20
        radius: 5
        color: spArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Connections {
            target: root
            function onDkChanged() { spChv.requestPaint() }
        }

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
        }

        Canvas {
            id: spChv
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
                ctx.lineWidth = 1.3
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.0, 4.4)
                ctx.lineTo(5.6, 1.8)
                ctx.lineTo(8.2, 4.4)
                ctx.moveTo(3.0, 7.6)
                ctx.lineTo(5.6, 10.2)
                ctx.lineTo(8.2, 7.6)
                ctx.stroke()
            }
        }

        MouseArea {
            id: spArea
            anchors.fill: parent
            onClicked: {
                var nxt = (sp.currentIndex + 1) % sp.items.length
                sp.currentIndex = nxt
                sp.picked(nxt)
            }
        }
    }

    SmallPopup {
        x: 10; y: 11; width: 205
        items: root.loopModes
        currentIndex: root.loopModeIndex
        onPicked: function(i) { root.loopModeIndex = i }
    }

    Text {
        x: 223
        y: 14
        text: "Stop after"
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 281.5
        y: 9
        width: 42
        height: 24
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 5
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.stopCount
            color: root.dk ? "#e1e1e1" : "#212121"
            font.family: Theme.uiFont
            font.pixelSize: 11
            renderType: Text.QtRendering
            clip: true
            onTextEdited: {
                root.stopCount = text
                root.stopCountEdited(text)
            }
        }
    }

    SmallPopup {
        x: 330.5; y: 11; width: 94
        items: root.unitModes
        currentIndex: root.unitIndex
        onPicked: function(i) { root.unitIndex = i }
    }

    SmallPopup {
        x: 10; y: 38; width: 205
        items: root.inputModes
        currentIndex: root.inputIndex
        onPicked: function(i) { root.inputIndex = i }
    }
}
