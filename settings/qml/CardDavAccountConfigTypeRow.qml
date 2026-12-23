// macOS 27.3 Contacts CardDAV Account Configuration Type popup row — pixel-matched to
// CardDAVAccountConfigurationTypeView-view-252x26 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 252
    implicitHeight: 26
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property alias dark: root.dk
    property var configTypes: ["Automatic", "Manual", "Advanced"]
    property int currentIndex: 0

    signal configTypeSelected(int index, string label)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0
        y: 1
        width: parent.width
        height: 24
        radius: 6
        color: ma.pressed
            ? (root.dk ? "#434141" : "#dbdbdb")
            : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 12
            width: parent.width - 32
            anchors.verticalCenter: parent.verticalCenter
            text: root.configTypes[root.currentIndex] || "Automatic"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#e0e0e0" : "#242424"
            elide: Text.ElideRight
            renderType: Text.QtRendering
        }

        Canvas {
            id: chev
            x: parent.width - 19
            y: 6.5
            width: 11
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.45
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.4, 4.2)
                ctx.lineTo(5.5, 1.1)
                ctx.lineTo(8.6, 4.2)
                ctx.moveTo(2.4, 6.8)
                ctx.lineTo(5.5, 9.9)
                ctx.lineTo(8.6, 6.8)
                ctx.stroke()
            }
            Connections {
                target: root
                function onDkChanged() { chev.requestPaint() }
            }
        }

        MouseArea {
            id: ma
            anchors.fill: parent
            onClicked: {
                root.currentIndex = (root.currentIndex + 1) % root.configTypes.length
                root.configTypeSelected(root.currentIndex, root.configTypes[root.currentIndex])
            }
        }
    }
}
