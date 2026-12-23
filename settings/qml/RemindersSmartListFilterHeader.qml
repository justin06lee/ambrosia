// macOS 27.3 Reminders Smart List filter editor header — pixel-matched to
// Reminders_TTRMListDetailFilterEditorViewController_TTRMListDetailFilterEditorViewController-view-450x138
// in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property string matchMode: "all"
    property var matchModes: ["all", "any"]

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fbfbfb" : "#050505"
    readonly property color popFill: dark ? "#353333" : "#ebebeb"
    readonly property color popPressed: dark ? "#444242" : "#dadada"
    readonly property color popText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 0
        y: 12
        width: 170
        height: 16
        text: "Include reminders matching"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }

    // all / any NSPopUpButton (176.5,8 69x24, r: 6)
    Rectangle {
        x: 176.5
        y: 8
        width: 69
        height: 24
        radius: 6
        color: filtModeMa.pressed ? root.popPressed : root.popFill

        Text {
            x: 12
            y: 0
            width: parent.width - 30
            height: parent.height
            text: root.matchMode
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.popText
            verticalAlignment: Text.AlignVCenter
        }

        Canvas {
            id: filtChev
            x: parent.width - 18
            y: 5
            width: 12
            height: 14
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.popText
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(3.2, 5.2)
                ctx.lineTo(6.0, 2.4)
                ctx.lineTo(8.8, 5.2)
                ctx.moveTo(3.2, 8.8)
                ctx.lineTo(6.0, 11.6)
                ctx.lineTo(8.8, 8.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDarkChanged() { filtChev.requestPaint() }
            }
        }

        MouseArea {
            id: filtModeMa
            anchors.fill: parent
            onClicked: {
                var idx = root.matchModes.indexOf(root.matchMode)
                root.matchMode = root.matchModes[(idx + 1) % root.matchModes.length]
            }
        }
    }

    Text {
        x: 253.5
        y: 12
        width: 160
        height: 16
        text: "of the following filters:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.textColor
        verticalAlignment: Text.AlignVCenter
    }
}
