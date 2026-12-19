import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 200
    implicitHeight: 100
    width: implicitWidth
    height: implicitHeight

    property bool dk: Theme.dark
    property string heading: "Dwell Triggers:"
    property var triggers: ["", "Left Click", "Right Click", "Double Click", "Drag"]
    property int currentIndex: 0
    property bool onlyOneTime: false
    signal triggerSelected(int index, string name)
    signal onlyOneTimeToggled(bool value)

    onDkChanged: chevronCanvas.requestPaint()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 20
        y: 8.5
        text: root.heading
        color: root.dk ? "#fafafa" : "#060606"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 20
        y: 32
        width: 160
        height: 24
        radius: 6
        color: popupArea.pressed
               ? (root.dk ? "#3c3c3c" : "#d6d6d6")
               : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 30
            elide: Text.ElideRight
            text: root.triggers[root.currentIndex] || ""
            color: root.dk ? "#dfdfdf" : "#232323"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Canvas {
            id: chevronCanvas
            x: parent.width - 19
            y: 6
            width: 12
            height: 12
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#dfdfdf" : "#232323"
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
                   ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                   : (root.dk ? "#343434" : "#dedede")
        }

        Text {
            x: 22.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Only One Time"
            color: root.dk ? "#dddddd" : "#262626"
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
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
