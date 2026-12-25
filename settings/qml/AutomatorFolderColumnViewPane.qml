// macOS 27.3 Golden Gate Automator Set Folder Views Column View tab pane — pixel-matched to
// SetFolderViews main.nib Column tab (472x83) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 472
    implicitHeight: 83
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 2
    property bool showIcons: true
    property bool showPreviewColumn: false
    property bool disclosePreviewPane: true

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 2
        y: 5.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 59.5
        y: 2
        width: 66
        height: 20
        radius: 5
        color: tsMa.pressed ? (root.dk ? "#454343" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.textSizes[root.textSizeIndex] || "12 pt"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: tsChev
            x: parent.width - 17
            y: 4.5
            width: 10
            height: 11
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.reset()
                ctx.strokeStyle = root.dk ? "#e0e0e0" : "#242424"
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
            { key: "showIcons", label: "Show icons", y: 27 },
            { key: "showPreviewColumn", label: "Show preview column", y: 47 },
            { key: "disclosePreviewPane", label: "Disclose preview pane", y: 67 }
        ]
        delegate: Item {
            required property var modelData
            readonly property bool checked: !!root[modelData.key]
            x: 2
            y: modelData.y
            width: 180
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4
                color: checked
                    ? "#017aff"
                    : (root.dk ? "#393838" : "#e6e6e6")

                Canvas {
                    id: chk
                    anchors.fill: parent
                    visible: checked
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = "#ffffff"
                        ctx.lineWidth = 1.7
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2)
                        ctx.lineTo(5.9, 10.0)
                        ctx.lineTo(10.6, 4.1)
                        ctx.stroke()
                    }
                    Connections {
                        target: root
                        function onDkChanged() { chk.requestPaint() }
                    }
                }
            }

            Text {
                x: 18.5
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: modelData.label
                font.family: Theme.uiFont
                font.pixelSize: 11
                color: root.dk ? "#dedddd" : "#272727"
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }

            MouseArea {
                anchors.fill: parent
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }
}
