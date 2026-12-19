import QtQuick
import Ambrosia

// macOS 26 Migration Assistant — Select Share / Preparing source pane (286×178)
Rectangle {
    id: root

    property bool dk: Theme.dark
    property bool preparing: true
    property string statusText: qsTr("Preparing source...")
    property var shares: []
    property int selectedIndex: -1

    signal shareSelected(int index)

    implicitWidth: 286
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dk ? "#1e1e1e" : "#ffffff"

    onDkChanged: prepSpinnerCanvas.requestPaint()

    // Full-width bordered share list box (0, 22, 286×120)
    Rectangle {
        x: 0
        y: 22
        width: 286
        height: 120
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#3e3e3e" : "#eaeaea"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.shares
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex
                    ? (root.dk ? "#0a58ca" : "#0064e1")
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.shareSelected(index)
                    }
                }
            }
        }
    }

    // Bottom status spinner + label
    Canvas {
        id: prepSpinnerCanvas
        x: 0
        y: 152
        width: 16
        height: 16
        visible: root.preparing
        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            ctx.lineCap = "round"
            ctx.lineWidth = 1.6
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI * 2) / 8 - Math.PI / 2
                var alpha = 0.2 + 0.55 * (i / 7)
                ctx.strokeStyle = root.dk
                    ? ("rgba(255,255,255," + (alpha * 0.55).toFixed(2) + ")")
                    : ("rgba(0,0,0," + (alpha * 0.45).toFixed(2) + ")")
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 3.4, cy + Math.sin(a) * 3.4)
                ctx.lineTo(cx + Math.cos(a) * 6.8, cy + Math.sin(a) * 6.8)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 22
        y: 153
        visible: root.preparing
        text: root.statusText
        color: root.dk ? "#dfdfdf" : "#000000"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        renderType: Text.QtRendering
    }
}
