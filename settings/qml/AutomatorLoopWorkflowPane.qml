// macOS 27.3 Golden Gate Automator Loop Workflow pane — pixel-matched to
// Loop.action main.nib (436x67) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 436
    implicitHeight: 67
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool dk: dark
    property var loopModes: ["Ask to continue", "Loop automatically"]
    property int loopModeIndex: 0
    property string stopCount: "0"
    property var unitModes: ["times", "minutes"]
    property int unitIndex: 1
    property var inputModes: ["Use the original input", "Use the current results"]
    property int inputIndex: 0
    readonly property bool stopEnabled: loopModeIndex === 1
    signal stopCountEdited(string value)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    component SmallPopup: Rectangle {
        id: sp
        property var items: []
        property int currentIndex: 0
        property bool active: true
        signal picked(int idx)

        height: 20
        radius: 5
        color: !sp.active
               ? (root.dk ? "#2d2b2b" : "#f5f5f5")
               : (spArea.pressed
                  ? (root.dk ? "#454343" : "#dcdcdc")
                  : (root.dk ? "#353333" : "#ebebeb"))

        Connections {
            target: root
            function onDkChanged() { spChv.requestPaint() }
            function onStopEnabledChanged() { spChv.requestPaint() }
        }

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 28
            elide: Text.ElideRight
            text: sp.items[sp.currentIndex] || ""
            color: sp.active
                ? (root.dk ? "#e0e0e0" : "#242424")
                : (root.dk ? "#5a5959" : "#bdbdbd")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: spChv
            x: parent.width - 17
            y: 4
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = sp.active
                    ? (root.dk ? "#e0e0e0" : "#242424")
                    : (root.dk ? "#5a5959" : "#bdbdbd")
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
            enabled: sp.active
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
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 281.5
        y: 9
        width: 42
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 5
            verticalAlignment: TextInput.AlignVCenter
            text: root.stopCount
            enabled: root.stopEnabled
            color: root.stopEnabled
                ? (root.dk ? "#fafafa" : "#060606")
                : (root.dk ? "#5a5959" : "#bdbdbd")
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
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
        active: root.stopEnabled
        onPicked: function(i) { root.unitIndex = i }
    }

    SmallPopup {
        x: 10; y: 38; width: 205
        items: root.inputModes
        currentIndex: root.inputIndex
        onPicked: function(i) { root.inputIndex = i }
    }
}
