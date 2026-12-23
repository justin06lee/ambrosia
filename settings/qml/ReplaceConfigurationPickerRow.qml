import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 636
    implicitHeight: 30
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var configurations: [""]
    property int currentIndex: 0
    signal configurationSelected(int index)

    readonly property color bg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color popBg: dark ? "#353333" : "#ebebeb"
    readonly property color chevCol: dark ? "#e0e0e0" : "#242424"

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
                if (!ctx) return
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

    onDarkChanged: replChev.requestPaint()
}
