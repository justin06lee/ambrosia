import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 370
    implicitHeight: 43
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string label: "If events are recurring, delete"
    property var modes: ["all events, past & future", "this occurrence only", "this and future occurrences"]
    property int currentIndex: 0
    signal modeSelected(int index, string name)

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 10
        y: 16.5
        text: root.label
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 177
        y: 10
        width: 183
        height: 24
        radius: 6
        color: popArea.pressed
               ? (root.dark ? "#454343" : "#dcdcdc")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            width: parent.width - 30
            elide: Text.ElideRight
            text: root.modes[root.currentIndex] || ""
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 19
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dark ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.5, 4.3)
                ctx.lineTo(5.5, 1.4)
                ctx.lineTo(8.5, 4.3)
                ctx.moveTo(2.5, 7.7)
                ctx.lineTo(5.5, 10.6)
                ctx.lineTo(8.5, 7.7)
                ctx.stroke()
            }
        }

        MouseArea {
            id: popArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.modes.length
                root.modeSelected(root.currentIndex, root.modes[root.currentIndex])
            }
        }
    }
}
