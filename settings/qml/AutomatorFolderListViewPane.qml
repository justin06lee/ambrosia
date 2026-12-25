// macOS 27.3 Golden Gate Automator Set Folder Views List View tab pane — pixel-matched to
// SetFolderViews main.nib List tab (472x160) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 472
    implicitHeight: 160
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property int iconSizeMode: 0 // 0 = Small, 1 = Large
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 2
    property bool showDateModified: true
    property bool showDateCreated: true
    property bool showSize: true
    property bool showKind: false
    property bool showVersion: false
    property bool showComments: false
    property bool showLabel: false
    property bool calculateAllSizes: false
    property bool usesRelativeDates: false

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 2
        y: 2.5
        text: "Icon size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Text {
        x: 157.5
        y: 2.5
        text: "Show columns:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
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
            y: 20
            width: modelData.w
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.iconSizeMode === modelData.idx
                    ? "#017aff"
                    : (root.dk ? "#393838" : "#e6e6e6")
                Rectangle {
                    visible: root.iconSizeMode === modelData.idx
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: "#ffffff"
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
                onClicked: root.iconSizeMode = modelData.idx
            }
        }
    }

    // Text size popup
    Text {
        x: 2
        y: 42.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 59.5
        y: 39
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

    // Column checkboxes
    Repeater {
        model: [
            { key: "showDateModified", label: "Date Modified", x: 157.5, y: 24 },
            { key: "showDateCreated", label: "Date Created", x: 157.5, y: 44 },
            { key: "showSize", label: "Size", x: 157.5, y: 64 },
            { key: "showKind", label: "Kind", x: 157.5, y: 84 },
            { key: "showVersion", label: "Version", x: 157.5, y: 104 },
            { key: "showComments", label: "Comments", x: 157.5, y: 124 },
            { key: "showLabel", label: "Label", x: 157.5, y: 144 },
            { key: "calculateAllSizes", label: "Calculate all sizes", x: 281.5, y: 24 },
            { key: "usesRelativeDates", label: "Uses relative dates", x: 281.5, y: 44 }
        ]
        delegate: Item {
            required property var modelData
            readonly property bool checked: !!root[modelData.key]
            x: modelData.x
            y: modelData.y
            width: 120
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
