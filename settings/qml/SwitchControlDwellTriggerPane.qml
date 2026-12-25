import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property string heading: "Dwell Triggers:"
    property var triggers: ["", "Left Click", "Right Click", "Double Click", "Drag"]
    property int currentIndex: 0
    property bool onlyOneTime: false
    signal triggerSelected(int index, string name)
    signal onlyOneTimeToggled(bool value)

    onDarkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        x: 20
        y: 8.5
        text: root.heading
        color: root.dark ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 20
        y: 32
        width: 160
        height: 24
        radius: 6
        color: popupArea.pressed
               ? (root.dark ? "#4c4b4b" : "#dedede")
               : (root.dark ? "#353333" : "#ebebeb")

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            elide: Text.ElideRight
            text: root.triggers[root.currentIndex] || ""
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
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
            id: popupArea
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.triggers.length
                root.triggerSelected(root.currentIndex, root.triggers[root.currentIndex])
            }
        }
    }

    Item {
        x: 20
        y: 64
        width: 160
        height: 16

        Rectangle {
            x: 0
            y: 0
            width: 16
            height: 16
            radius: 4.5
            color: root.onlyOneTime
                   ? (root.dark ? "#434141" : "#dbdbdb")
                   : (root.dark ? "#393838" : "#e6e6e6")
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Only One Time"
            color: root.dark ? "#dedddd" : "#272727"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.onlyOneTime = !root.onlyOneTime
                root.onlyOneTimeToggled(root.onlyOneTime)
            }
        }
    }
}
