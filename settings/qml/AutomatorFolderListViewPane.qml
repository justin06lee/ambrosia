// macOS 26 Automator Set Folder Views List View tab pane — pixel-matched to
// SetFolderViews main-List_t0i1-472x146 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 472
    implicitHeight: 146
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property int iconSizeMode: 0 // 0 = Small, 1 = Large
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 0
    property bool showDateModified: false
    property bool showDateCreated: false
    property bool showSize: false
    property bool showKind: false
    property bool showVersion: false
    property bool showComments: false
    property bool showLabel: false
    property bool calculateAllSizes: false
    property bool usesRelativeDates: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#ffffff"
    }

    // Small / Large icon size radios
    Repeater {
        model: [
            { idx: 0, label: "Small", x: 18.0, w: 52 },
            { idx: 1, label: "Large", x: 73.5, w: 54 }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x
            y: 6
            width: modelData.w
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.iconSizeMode === modelData.idx
                    ? (root.dk ? "#484848" : "#e2e2e2")
                    : (root.dk ? "#3d3d3d" : "#ebebeb")
                Rectangle {
                    visible: root.iconSizeMode === modelData.idx
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.dk ? "#e1e1e1" : "#202020"
                }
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
                onClicked: root.iconSizeMode = modelData.idx
            }
        }
    }

    // Text size popup
    Text {
        x: 1.5
        y: 28.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 59.5
        y: 25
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

    // Column checkboxes
    Repeater {
        model: [
            { key: "showDateModified", label: "Date Modified", x: 157.5, y: 10 },
            { key: "showDateCreated", label: "Date Created", x: 157.5, y: 30 },
            { key: "showSize", label: "Size", x: 157.5, y: 50 },
            { key: "showKind", label: "Kind", x: 157.5, y: 70 },
            { key: "showVersion", label: "Version", x: 157.5, y: 90 },
            { key: "showComments", label: "Comments", x: 157.5, y: 110 },
            { key: "showLabel", label: "Label", x: 157.5, y: 130 },
            { key: "calculateAllSizes", label: "Calculate all sizes", x: 281.5, y: 10 },
            { key: "usesRelativeDates", label: "Uses relative dates", x: 281.5, y: 30 }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x
            y: modelData.y
            width: 120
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
