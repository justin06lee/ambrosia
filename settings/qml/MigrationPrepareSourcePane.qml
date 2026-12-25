import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Migration Assistant — Select Share / Preparing source pane (286×178)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool preparing: true
    property string statusText: qsTr("Preparing source\u2026")
    property var shares: []
    property int selectedIndex: -1

    signal shareSelected(int index)

    implicitWidth: 286
    implicitHeight: 178
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    onDarkChanged: prepSpinnerCanvas.requestPaint()

    // Full-width bordered share list box (0, 22, 286×120)
    Rectangle {
        x: 0
        y: 22
        width: 286
        height: 120
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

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
                    ? Theme.accent.bg
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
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
            if (!ctx) return
            ctx.clearRect(0, 0, width, height)
            var cx = 8
            var cy = 8
            var darkPalette = ["#605f5f", "#2b2929", "#333131", "#3a3939", "#424040", "#4a4848", "#525050", "#585757"]
            var lightPalette = ["#b9b9b9", "#f7f7f7", "#eeeeee", "#e5e5e5", "#dcdcdc", "#d3d3d3", "#cacaca", "#c2c2c2"]
            var pal = root.dark ? darkPalette : lightPalette
            ctx.lineCap = "round"
            ctx.lineWidth = 1.8
            for (var i = 0; i < 8; i++) {
                var a = (i * Math.PI * 2) / 8 - Math.PI / 2
                ctx.strokeStyle = pal[i]
                ctx.beginPath()
                ctx.moveTo(cx + Math.cos(a) * 4.4, cy + Math.sin(a) * 4.4)
                ctx.lineTo(cx + Math.cos(a) * 7.1, cy + Math.sin(a) * 7.1)
                ctx.stroke()
            }
        }
    }

    Text {
        x: 22
        y: 153
        visible: root.preparing
        text: root.statusText
        color: root.dk ? "#fbfbfb" : "#050505"
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ opsz: 12 })
        renderType: Text.NativeRendering
    }
}
