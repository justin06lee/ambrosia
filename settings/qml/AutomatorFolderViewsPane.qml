// macOS 27.3 Golden Gate Automator Set Folder Views options pane — pixel-matched to
// SetFolderViews main.nib (510x244) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 510
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property var viewModes: ["Icon View", "List View", "Column View"]
    property int viewModeIndex: 0
    property string iconSizeText: "48"
    property real iconSizeRatio: 20.5 / 71.0
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 2
    property int labelPosition: 0 // 0 = Bottom, 1 = Right
    property bool snapToGrid: false
    property bool showItemInfo: false
    property bool showIconPreview: true
    property bool keepArrangedBy: true
    property var arrangeModes: ["Name", "Date Modified", "Date Created", "Size", "Kind"]
    property int arrangeModeIndex: 0
    property int backgroundMode: 0 // 0 = White, 1 = Color, 2 = Picture
    property color backgroundColor: "#1537ff"
    property bool applyWindowProps: false
    property bool showToolbar: true
    property bool showStatusBar: true
    property bool setSidebarWidth: true
    property string sidebarWidthText: "100"
    property real sidebarWidthRatio: 0.5
    property bool applyToSubfolders: false

    signal colorWellClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    // View mode popup
    Rectangle {
        x: 10
        y: 10
        width: 108
        height: 20
        radius: 5
        color: viewMa.pressed ? (root.dk ? "#454343" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.viewModes[root.viewModeIndex] || "Icon View"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: viewChev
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
            Connections { target: root; function onDkChanged() { viewChev.requestPaint() } }
        }

        MouseArea {
            id: viewMa
            anchors.fill: parent
            onClicked: root.viewModeIndex = (root.viewModeIndex + 1) % root.viewModes.length
        }
    }

    // Left column: Icon size
    Text {
        x: 30.5
        y: 36.5
        text: "Icon size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 37
        y: 53
        width: 30
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 3
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.iconSizeText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.iconSizeText = text
        }
    }

    // Icon size ticked slider
    Item {
        x: 74
        y: 56
        width: 81
        height: 18

        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 4
            radius: 2
            color: root.dk ? "#393838" : "#e6e6e6"
        }

        Rectangle {
            x: 0
            y: 7
            width: Math.round(root.iconSizeRatio * (parent.width - 10) * 2) / 2 + 5
            height: 4
            radius: 2
            color: root.dk ? "#565454" : "#c5c5c5"
        }

        Repeater {
            model: 15
            delegate: Rectangle {
                required property int index
                x: 4.0 + index * (71.0 / 14.0)
                y: 14.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.dk ? "#5a5959" : "#bdbdbd"
            }
        }

        Rectangle {
            x: Math.round(root.iconSizeRatio * (parent.width - width) * 2) / 2
            y: 0
            width: 10
            height: 18
            radius: 5
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.iconSizeRatio = Math.max(0, Math.min(1, (m.x - 5) / (width - 10))) }
            onPositionChanged: function(m) {
                if (pressed) root.iconSizeRatio = Math.max(0, Math.min(1, (m.x - 5) / (width - 10)))
            }
        }
    }

    // Text size
    Text {
        x: 30
        y: 85.5
        text: "Text size:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 87.5
        y: 82
        width: 66
        height: 20
        radius: 5
        color: txtMa.pressed ? (root.dk ? "#454343" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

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
            id: txtChev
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
            Connections { target: root; function onDkChanged() { txtChev.requestPaint() } }
        }

        MouseArea {
            id: txtMa
            anchors.fill: parent
            onClicked: root.textSizeIndex = (root.textSizeIndex + 1) % root.textSizes.length
        }
    }

    // Label position
    Text {
        x: 30.5
        y: 107.5
        text: "Label position:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { idx: 0, label: "Bottom", x: 38.0, w: 58 },
            { idx: 1, label: "Right", x: 98.5, w: 52 }
        ]
        delegate: Item {
            required property var modelData
            x: modelData.x
            y: 125
            width: modelData.w
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.labelPosition === modelData.idx
                    ? (root.dk ? "#434141" : "#dbdbdb")
                    : (root.dk ? "#393838" : "#e6e6e6")
                Rectangle {
                    visible: root.labelPosition === modelData.idx
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.dk ? "#e3e2e2" : "#212121"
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
                onClicked: root.labelPosition = modelData.idx
            }
        }
    }

    // Middle column checkboxes
    Repeater {
        model: [
            { key: "snapToGrid", label: "Snap to grid", y: 36 },
            { key: "showItemInfo", label: "Show item info", y: 58 },
            { key: "showIconPreview", label: "Show icon preview", y: 80 },
            { key: "keepArrangedBy", label: "Keep arranged by", y: 102 }
        ]
        delegate: Item {
            required property var modelData
            readonly property bool checked: !!root[modelData.key]
            x: 187
            y: modelData.y
            width: 128
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4
                color: checked
                    ? (root.dk ? "#434141" : "#dbdbdb")
                    : (root.dk ? "#393838" : "#e6e6e6")

                Canvas {
                    id: midTick
                    anchors.fill: parent
                    visible: checked
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = root.dk ? "#e3e2e2" : "#212121"
                        ctx.lineWidth = 1.65
                        ctx.lineCap = "round"
                        ctx.lineJoin = "round"
                        ctx.beginPath()
                        ctx.moveTo(3.4, 7.2)
                        ctx.lineTo(5.9, 10.0)
                        ctx.lineTo(10.6, 4.1)
                        ctx.stroke()
                    }
                    Connections { target: root; function onDkChanged() { midTick.requestPaint() } }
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

    // Keep arranged by popup
    Rectangle {
        x: 204
        y: 120
        width: 113.5
        height: 20
        radius: 5
        color: arrMa.pressed ? (root.dk ? "#454343" : "#dcdcdc") : (root.dk ? "#353333" : "#ebebeb")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.arrangeModes[root.arrangeModeIndex] || "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#e0e0e0" : "#242424"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }

        Canvas {
            id: arrChev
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
            Connections { target: root; function onDkChanged() { arrChev.requestPaint() } }
        }

        MouseArea {
            id: arrMa
            anchors.fill: parent
            onClicked: root.arrangeModeIndex = (root.arrangeModeIndex + 1) % root.arrangeModes.length
        }
    }

    // Right column: Background radios + color well
    Text {
        x: 335.5
        y: 36.5
        text: "Background:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Repeater {
        model: [
            { idx: 0, label: "White", y: 54 },
            { idx: 1, label: "Color", y: 70 },
            { idx: 2, label: "Picture", y: 86 }
        ]
        delegate: Item {
            required property var modelData
            x: 343
            y: modelData.y
            width: 60
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 7
                color: root.backgroundMode === modelData.idx
                    ? (root.dk ? "#434141" : "#dbdbdb")
                    : (root.dk ? "#393838" : "#e6e6e6")
                Rectangle {
                    visible: root.backgroundMode === modelData.idx
                    anchors.centerIn: parent
                    width: 5; height: 5; radius: 2.5
                    color: root.dk ? "#e3e2e2" : "#212121"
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
                onClicked: root.backgroundMode = modelData.idx
            }
        }
    }

    // Color well
    Rectangle {
        x: 407
        y: 65.5
        width: 40
        height: 23
        radius: 11.5
        color: root.dk ? "#393838" : "#e6e6e6"

        Rectangle {
            x: 3
            y: 3
            width: 34
            height: 17
            radius: 8.5
            color: root.backgroundColor
            border.width: 1
            border.color: root.dk ? "#3e4fff" : "#032ce6"
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.colorWellClicked()
        }
    }

    // Bottom rows: Apply window properties
    Item {
        x: 10
        y: 158
        width: 165
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.applyWindowProps ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Apply window properties"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.applyWindowProps = !root.applyWindowProps }
    }

    Repeater {
        model: [
            { key: "showToolbar", label: "Show toolbar", x: 28, w: 96 },
            { key: "showStatusBar", label: "Show status bar", x: 131, w: 110 },
            { key: "setSidebarWidth", label: "Sidebar width:", x: 249.5, w: 96 }
        ]
        delegate: Item {
            required property var modelData
            readonly property bool checked: !!root[modelData.key]
            readonly property bool dis: !root.applyWindowProps
            x: modelData.x
            y: 178
            width: modelData.w
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4
                color: dis
                    ? (checked ? (root.dk ? "#343232" : "#ececec") : (root.dk ? "#2f2d2d" : "#f2f2f2"))
                    : (checked ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6"))

                Canvas {
                    id: subTick
                    anchors.fill: parent
                    visible: checked
                    onPaint: {
                        var ctx = getContext("2d")
                        if (!ctx) return
                        ctx.reset()
                        ctx.strokeStyle = dis
                            ? (root.dk ? "#888787" : "#a8a8a8")
                            : (root.dk ? "#e3e2e2" : "#212121")
                        ctx.lineWidth = 1.65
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
                        function onDkChanged() { subTick.requestPaint() }
                        function onApplyWindowPropsChanged() { subTick.requestPaint() }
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
                color: dis
                    ? (root.dk ? "#5a5959" : "#bdbdbd")
                    : (root.dk ? "#dedddd" : "#272727")
                font.variableAxes: ({ "opsz": 11 })
                renderType: Text.NativeRendering
            }
            MouseArea {
                anchors.fill: parent
                enabled: root.applyWindowProps
                onClicked: root[modelData.key] = !root[modelData.key]
            }
        }
    }

    Rectangle {
        x: 346.5
        y: 173
        width: 30
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 3
            anchors.rightMargin: 3
            horizontalAlignment: TextInput.AlignHCenter
            verticalAlignment: TextInput.AlignVCenter
            text: root.sidebarWidthText
            enabled: root.applyWindowProps
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.applyWindowProps
                ? (root.dk ? "#fafafa" : "#060606")
                : (root.dk ? "#5a5959" : "#bdbdbd")
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: root.sidebarWidthText = text
        }
    }

    // Sidebar width ticked slider
    Item {
        x: 379.5
        y: 176
        width: 100
        height: 18

        Rectangle {
            x: 0
            y: 7
            width: parent.width
            height: 4
            radius: 2
            color: root.dk ? "#393838" : "#e6e6e6"
        }

        Rectangle {
            x: 0
            y: 7
            width: Math.round(root.sidebarWidthRatio * (parent.width - 10)) + 5
            height: 4
            radius: 2
            color: root.applyWindowProps
                ? (root.dk ? "#565454" : "#c5c5c5")
                : (root.dk ? "#484646" : "#d5d5d5")
        }

        Repeater {
            model: 21
            delegate: Rectangle {
                required property int index
                x: 4.0 + index * (90.0 / 20.0)
                y: 14.5
                width: 1.5
                height: 1.5
                radius: 0.75
                color: root.applyWindowProps
                    ? (root.dk ? "#5a5959" : "#bdbdbd")
                    : (root.dk ? "#393838" : "#e6e6e6")
            }
        }

        Rectangle {
            x: Math.round(root.sidebarWidthRatio * (parent.width - width))
            y: 0
            width: 10
            height: 18
            radius: 5
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#d4d4d4"
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.applyWindowProps
            onPressed: function(m) { root.sidebarWidthRatio = Math.max(0, Math.min(1, (m.x - 5) / (width - 10))) }
            onPositionChanged: function(m) {
                if (pressed) root.sidebarWidthRatio = Math.max(0, Math.min(1, (m.x - 5) / (width - 10)))
            }
        }
    }

    Item {
        x: 10
        y: 208
        width: 185
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4
            color: root.applyToSubfolders ? (root.dk ? "#434141" : "#dbdbdb") : (root.dk ? "#393838" : "#e6e6e6")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: "Apply Changes to Sub-folders"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dedddd" : "#272727"
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.applyToSubfolders = !root.applyToSubfolders }
    }
}
