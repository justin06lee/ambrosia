// macOS 26 Automator Set Folder Views options pane — pixel-matched to
// SetFolderViews main-view-510x244 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 510
    implicitHeight: 244
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property var viewModes: ["Icon View", "List View", "Column View"]
    property int viewModeIndex: 0
    property string iconSizeText: ""
    property real iconSizeRatio: 0.14
    property var textSizes: ["10 pt", "11 pt", "12 pt", "13 pt", "14 pt", "16 pt"]
    property int textSizeIndex: 0
    property int labelPosition: 0 // 0 = Bottom, 1 = Right
    property bool snapToGrid: false
    property bool showItemInfo: false
    property bool showIconPreview: false
    property bool keepArrangedBy: false
    property var arrangeModes: ["Name", "Date Modified", "Date Created", "Size", "Kind"]
    property int arrangeModeIndex: 0
    property int backgroundMode: 0 // 0 = White, 1 = Color, 2 = Picture
    property color backgroundColor: "#1537ff"
    property bool applyWindowProps: false
    property bool showToolbar: false
    property bool showStatusBar: false
    property bool setSidebarWidth: false
    property string sidebarWidthText: ""
    property real sidebarWidthRatio: 0.5
    property bool applyToSubfolders: false

    signal colorWellClicked()

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    // View mode popup
    Rectangle {
        x: 10
        y: 10
        width: 108
        height: 20
        radius: 5
        color: viewMa.pressed ? (root.dk ? "#3c3c3c" : "#d5d5d5") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.viewModes[root.viewModeIndex] || "Icon View"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: viewChev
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
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 37
        y: 53
        width: 30
        height: 24
        radius: 5.5
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.iconSizeText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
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
            color: root.dk ? "#343434" : "#dedede"
        }

        Rectangle {
            x: 0
            y: 7
            width: Math.round(root.iconSizeRatio * (parent.width - 10)) + 5
            height: 4
            radius: 2
            color: root.dk ? "#515151" : "#bfbfbf"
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
                color: root.dk ? "#4f4f4f" : "#bebebe"
            }
        }

        Rectangle {
            x: Math.round(root.iconSizeRatio * (parent.width - width))
            y: 0
            width: 10
            height: 18
            radius: 5
            color: "#ffffff"
            border.width: root.dk ? 0 : 0.5
            border.color: "#dcdcdc"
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
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 87.5
        y: 82
        width: 66
        height: 20
        radius: 5
        color: txtMa.pressed ? (root.dk ? "#3c3c3c" : "#d5d5d5") : (root.dk ? "#303030" : "#e3e3e3")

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
            id: txtChev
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
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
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
                    ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                    : (root.dk ? "#343434" : "#dedede")
                Rectangle {
                    visible: root.labelPosition === modelData.idx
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
            x: 187
            y: modelData.y
            width: 128
            height: 14

            Rectangle {
                x: 0; y: 0; width: 14; height: 14; radius: 4.5
                color: root[modelData.key]
                    ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                    : (root.dk ? "#343434" : "#dedede")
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

    // Keep arranged by popup
    Rectangle {
        x: 204
        y: 120
        width: 113.5
        height: 20
        radius: 5
        color: arrMa.pressed ? (root.dk ? "#3c3c3c" : "#d5d5d5") : (root.dk ? "#303030" : "#e3e3e3")

        Text {
            x: 10
            anchors.verticalCenter: parent.verticalCenter
            text: root.arrangeModes[root.arrangeModeIndex] || "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }

        Canvas {
            id: arrChev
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
        font.weight: Font.Medium
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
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
                    ? (root.dk ? "#3e3e3e" : "#d4d4d4")
                    : (root.dk ? "#343434" : "#dedede")
                Rectangle {
                    visible: root.backgroundMode === modelData.idx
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
        color: root.dk ? "#343434" : "#dedede"

        Rectangle {
            x: 3
            y: 3
            width: 34
            height: 17
            radius: 8.5
            color: root.backgroundColor
            border.width: 1
            border.color: root.dk ? "#3557ff" : "#0017df"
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
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.applyWindowProps ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Apply window properties"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.applyWindowProps = !root.applyWindowProps }
    }

    Item {
        x: 28
        y: 178
        width: 96
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.showToolbar ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Show toolbar"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.showToolbar = !root.showToolbar }
    }

    Item {
        x: 131
        y: 178
        width: 110
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.showStatusBar ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Show status bar"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.showStatusBar = !root.showStatusBar }
    }

    Item {
        x: 249.5
        y: 178
        width: 96
        height: 14
        Rectangle {
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.setSidebarWidth ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Sidebar width:"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.setSidebarWidth = !root.setSidebarWidth }
    }

    Rectangle {
        x: 346.5
        y: 173
        width: 30
        height: 24
        radius: 5.5
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 4
            anchors.rightMargin: 4
            verticalAlignment: TextInput.AlignVCenter
            text: root.sidebarWidthText
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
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
            color: root.dk ? "#343434" : "#dedede"
        }

        Rectangle {
            x: 0
            y: 7
            width: Math.round(root.sidebarWidthRatio * (parent.width - 10)) + 5
            height: 4
            radius: 2
            color: root.dk ? "#515151" : "#bfbfbf"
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
                color: root.dk ? "#4f4f4f" : "#bebebe"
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
            border.color: "#dcdcdc"
        }

        MouseArea {
            anchors.fill: parent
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
            x: 0; y: 0; width: 14; height: 14; radius: 4.5
            color: root.applyToSubfolders ? (root.dk ? "#3e3e3e" : "#d4d4d4") : (root.dk ? "#343434" : "#dedede")
        }
        Text {
            x: 18.5
            anchors.verticalCenter: parent.verticalCenter
            text: "Apply Changes to Sub-folders"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#dfdfdf" : "#232323"
            renderType: Text.QtRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.applyToSubfolders = !root.applyToSubfolders }
    }
}
