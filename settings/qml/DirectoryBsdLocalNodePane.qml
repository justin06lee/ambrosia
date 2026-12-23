import QtQuick
import Ambrosia

// macOS 27.3 Directory Utility — BSD Flat File & NIS > BSD local node pane (445×66)
Rectangle {
    id: root

    property bool dark: Theme.dark
    readonly property bool dk: dark
    property bool useLocalNode: false

    signal optionToggled(bool enabled)

    implicitWidth: 445
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 20
        y: 8
        width: 16
        height: 16
        radius: 4.5
        color: root.useLocalNode
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: bsdTickCanvas
            anchors.fill: parent
            visible: root.useLocalNode
            property color ink: root.dark ? "#e3e2e2" : "#212121"
            onInkChanged: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = ink
                ctx.lineWidth = 1.8
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(4.0, 8.3)
                ctx.lineTo(6.8, 11.2)
                ctx.lineTo(12.2, 5.2)
                ctx.stroke()
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useLocalNode = !root.useLocalNode
                root.optionToggled(root.useLocalNode)
            }
        }
    }

    Text {
        x: 42.5
        y: 8
        text: qsTr("Use User and Group records in BSD local node")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.useLocalNode = !root.useLocalNode
                root.optionToggled(root.useLocalNode)
            }
        }
    }

    Text {
        x: 40
        y: 33
        width: 400
        wrapMode: Text.WordWrap
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        text: qsTr("Enabling use of user and group records in the BSD local node will allow\nthe authentication search policy access to those records.")
        color: root.dark ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.DemiBold
        renderType: Text.QtRendering
    }
}
