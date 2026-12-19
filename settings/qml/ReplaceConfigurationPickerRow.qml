import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    readonly property bool dk: Theme.dark
    property var configurations: [""]
    property int currentIndex: 0
    signal configurationSelected(int index)

    readonly property color bg: dk ? "#1e1e1e" : "#f6f6f6"
    readonly property color ink: dk ? "#dfdfdf" : "#262626"
    readonly property color popBg: dk ? "#303030" : "#e3e3e3"
    readonly property color chevCol: dk ? "#dcdcdc" : "#262626"

    Rectangle {
        anchors.fill: parent
        color: root.bg
    }

    Text {
        x: 20
        y: 8
        width: 224
        horizontalAlignment: Text.AlignRight
        text: "Configuration to Replace:"
        color: root.ink
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 247
        y: 4
        width: 228
        height: 24
        radius: 6
        color: root.popBg

        Text {
            x: 12
            anchors.verticalCenter: parent.verticalCenter
            text: root.configurations.length > 0 ? root.configurations[root.currentIndex] : ""
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 13
            renderType: Text.QtRendering
        }

        Canvas {
            id: replChev
            x: 206.5
            y: 4
            width: 16
            height: 16
            onPaint: {
                var ctx = getContext("2d")
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.chevCol
                ctx.lineWidth = 1.4
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath(); ctx.moveTo(4.5, 6.2); ctx.lineTo(8.0, 2.8); ctx.lineTo(11.5, 6.2); ctx.stroke()
                ctx.beginPath(); ctx.moveTo(4.5, 9.8); ctx.lineTo(8.0, 13.2); ctx.lineTo(11.5, 9.8); ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                if (root.configurations.length > 1) {
                    root.currentIndex = (root.currentIndex + 1) % root.configurations.length
                    root.configurationSelected(root.currentIndex)
                }
            }
        }
    }

    onDkChanged: replChev.requestPaint()
}
