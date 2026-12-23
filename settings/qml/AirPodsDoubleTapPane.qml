// AirPodsDoubleTapPane — Bluetooth headphones double-tap action selectors (macOS 27.3 Golden Gate AudioOptionsViewDoubleTapExtended-view-259x58).
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 259
    implicitHeight: 58
    width: 259
    height: 58
    color: dark ? "#242222" : "#ffffff"

    property int leftActionIndex: 0
    property int rightActionIndex: 0
    property var actions: ["Siri", "Play/Pause", "Next Track", "Previous Track", "Off"]

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color popupFill: dark ? "#353333" : "#ebebeb"
    readonly property color popupInk: dark ? "#e5e5e5" : "#303030"

    // Left Double-Tap:
    Text {
        x: 11.5
        y: 4
        width: 103
        height: 16
        text: "Left Double-Tap:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 122.5
        y: 0
        width: 136.5
        height: 24
        radius: 7
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.actions[root.leftActionIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: leftChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.leftActionIndex = (root.leftActionIndex + 1) % root.actions.length
        }
    }

    // Right Double-Tap:
    Text {
        x: 3.5
        y: 38
        width: 111
        height: 16
        text: "Right Double-Tap:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelInk
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 122.5
        y: 34
        width: 136.5
        height: 24
        radius: 7
        color: root.popupFill

        Text {
            x: 11
            anchors.verticalCenter: parent.verticalCenter
            text: root.actions[root.rightActionIndex]
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popupInk
        }

        Canvas {
            id: rightChevron
            x: parent.width - 17
            y: 6
            width: 10
            height: 12
            property bool darkMode: root.dark
            onDarkModeChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.popupInk
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2, 4.5); ctx.lineTo(5, 1.5); ctx.lineTo(8, 4.5)
                ctx.moveTo(2, 7.5); ctx.lineTo(5, 10.5); ctx.lineTo(8, 7.5)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.rightActionIndex = (root.rightActionIndex + 1) % root.actions.length
        }
    }
}
