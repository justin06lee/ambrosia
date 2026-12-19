// macOS 26 Automator Set Folder Views Column View tab pane — pixel-matched to
// SetFolderViews main-Column_t0i2-472x76 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 472
    implicitHeight: 76
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 0
    property bool showIcons: false
    property bool showPreviewColumn: false
    property bool disclosePreviewPane: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    Text {
        x: 1.5
        y: -1.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 59.5
        y: -5
        width: 66
        height: 20
        radius: 5
        color: tsMa.pressed ? (root.dk ? "#464646" : "#e0e0e0") : (root.dk ? "#363636" : "#efefef")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.textSizes[root.textSizeIndex] || "10 pt"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: tsChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#d4d4d4" : "#252525"
                ctx.lineWidth = 1.35
                ctx.lineCap = "round"
                ctx.lineJoin = "round"
                ctx.beginPath()
                ctx.moveTo(2.2, 4.1); ctx.lineTo(5.0, 1.3); ctx.lineTo(7.8, 4.1)
                ctx.moveTo(2.2, 6.9); ctx.lineTo(5.0, 9.7); ctx.lineTo(7.8, 6.9)
                ctx.stroke()
            }
            Connections { target: root; function onDkChanged() { tsChev.requestPaint() } }
        }

        MouseArea {
            id: tsMa
            anchors.fill: parent
            onClicked: root.textSizeIndex = (root.textSizeIndex + 1) % root.textSizes.length
        }
    }

    Repeater {
        model: [
            { key: "showIcons", label: "Show icons", y: 20 },
            { key: "showPreviewColumn", label: "Show preview column", y: 40 },
            { key: "disclosePreviewPane", label: "Disclose preview pane", y: 60 }
        ]
        delegate: Item {
            required property var modelData
            x: 2
            y: modelData.y
            width: 180
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4.5
                color: root[modelData.key] ? Theme.accent : (root.dk ? "#3d3d3d" : "#ebebeb")
            }

            Text {
                x: 18.5
                anchors.verticalCenter: parent.verticalCenter
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dk ? "#dfdfdf" : "#232323"
                renderType: Text.QtRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }
}
