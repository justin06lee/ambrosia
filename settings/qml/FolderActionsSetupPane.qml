import QtQuick
import Ambrosia

// macOS 27.3 Folder Actions Setup — Main pane (MainMenu.nib, 480×346)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property bool folderActionsEnabled: false
    property var folders: []
    property var scripts: []
    property int selectedFolderIndex: -1
    property int selectedScriptIndex: -1

    signal folderActionsToggled(bool enabled)
    signal folderAdded()
    signal folderRemoved(int index)
    signal showFolderClicked(int index)
    signal scriptAdded()
    signal scriptRemoved(int index)
    signal editScriptClicked(int index)

    implicitWidth: 480
    implicitHeight: 346
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    onDarkChanged: {
        faEnableTick.requestPaint()
        seg1Canvas.requestPaint()
        seg2Canvas.requestPaint()
    }
    onFolderActionsEnabledChanged: faEnableTick.requestPaint()

    // Enable Folder Actions checkbox (20, 20, 16×16)
    Rectangle {
        x: 20
        y: 20
        width: 16
        height: 16
        radius: 4.5
        color: root.folderActionsEnabled
            ? (root.dark ? "#434141" : "#dbdbdb")
            : (root.dark ? "#393838" : "#e6e6e6")

        Canvas {
            id: faEnableTick
            anchors.fill: parent
            visible: root.folderActionsEnabled
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                ctx.strokeStyle = root.dark ? "#e3e2e2" : "#212121"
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
                root.folderActionsEnabled = !root.folderActionsEnabled
                root.folderActionsToggled(root.folderActionsEnabled)
            }
        }
    }

    Text {
        x: 42.5
        y: 20
        text: qsTr("Enable Folder Actions")
        color: root.dark ? "#e0e0e0" : "#242424"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            onClicked: {
                root.folderActionsEnabled = !root.folderActionsEnabled
                root.folderActionsToggled(root.folderActionsEnabled)
            }
        }
    }

    // Left table: On | Folders with Actions (20, 52, 217×243)
    Rectangle {
        x: 20
        y: 52
        width: 217
        height: 243
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 0
                y: 7.5
                width: 47
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("On")
                color: root.dark ? "#ffffff" : "#2c2c2c"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // vdiv1 global x=68 -> local 47
            Rectangle {
                x: 47
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dark ? "#444444" : "#e5e5e5"
            }

            Text {
                x: 53
                y: 7.5
                text: qsTr("Folders with Actions")
                color: root.dark ? "#ffffff" : "#2c2c2c"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // vdiv2 global x=206 -> local 185
            Rectangle {
                x: 185
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dark ? "#444444" : "#e5e5e5"
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#3d3d3d" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }
    }

    // Right table: On | Script (246, 52, 214×243)
    Rectangle {
        x: 246
        y: 52
        width: 214
        height: 243
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e8e8e8"

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            Text {
                x: 0
                y: 7.5
                width: 47
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("On")
                color: root.dark ? "#ffffff" : "#2c2c2c"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // vdiv1 global x=294 -> local 47
            Rectangle {
                x: 47
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dark ? "#444444" : "#e5e5e5"
            }

            Text {
                x: 53
                y: 7.5
                text: qsTr("Script")
                color: root.dark ? "#ffffff" : "#2c2c2c"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }

            // vdiv2 global x=429 -> local 182
            Rectangle {
                x: 182
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dark ? "#444444" : "#e5e5e5"
            }
        }

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dark ? "#3d3d3d" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }
    }

    // Left +|- rounded segmented control (20, 308, 46×24, r=6)
    Rectangle {
        x: 20
        y: 308
        width: 46
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Canvas {
            id: seg1Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var dk = root.dark
                ctx.fillStyle = dk ? "#646363" : "#b4b4b4"
                ctx.fillRect(23, 5, 1, 14)
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.3
                ctx.beginPath()
                ctx.moveTo(11.5, 6.8)
                ctx.lineTo(11.5, 17.2)
                ctx.moveTo(6.3, 12.0)
                ctx.lineTo(16.7, 12.0)
                ctx.moveTo(29.3, 12.0)
                ctx.lineTo(39.7, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 23; height: 24
            onClicked: root.folderAdded()
        }
        MouseArea {
            x: 23; y: 0; width: 23; height: 24
            onClicked: if (root.selectedFolderIndex >= 0) root.folderRemoved(root.selectedFolderIndex)
        }
    }

    // Show Folder button (disabled default: 74, 308, 99.5×24, r=6)
    Rectangle {
        x: 74
        y: 308
        width: 99.5
        height: 24
        radius: 6
        color: root.selectedFolderIndex >= 0
            ? (root.dark ? "#353333" : "#ebebeb")
            : (root.dark ? "#2d2b2b" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: qsTr("Show Folder")
            color: root.selectedFolderIndex >= 0
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#616060" : "#b6b6b6")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.selectedFolderIndex >= 0
            onClicked: root.showFolderClicked(root.selectedFolderIndex)
        }
    }

    // Right +|- rounded segmented control (246, 308, 46×24, r=6)
    Rectangle {
        x: 246
        y: 308
        width: 46
        height: 24
        radius: 6
        color: root.dark ? "#353333" : "#ebebeb"

        Canvas {
            id: seg2Canvas
            anchors.fill: parent
            onPaint: {
                var ctx = getContext("2d")
                if (!ctx) return
                ctx.clearRect(0, 0, width, height)
                var dk = root.dark
                ctx.fillStyle = dk ? "#646363" : "#b4b4b4"
                ctx.fillRect(23, 5, 1, 14)
                ctx.strokeStyle = dk ? "#e0e0e0" : "#242424"
                ctx.lineWidth = 1.3
                ctx.beginPath()
                ctx.moveTo(11.5, 6.8)
                ctx.lineTo(11.5, 17.2)
                ctx.moveTo(6.3, 12.0)
                ctx.lineTo(16.7, 12.0)
                ctx.moveTo(29.3, 12.0)
                ctx.lineTo(39.7, 12.0)
                ctx.stroke()
            }
        }

        MouseArea {
            x: 0; y: 0; width: 23; height: 24
            onClicked: root.scriptAdded()
        }
        MouseArea {
            x: 23; y: 0; width: 23; height: 24
            onClicked: if (root.selectedScriptIndex >= 0) root.scriptRemoved(root.selectedScriptIndex)
        }
    }

    // Edit Script button (disabled default: 300, 308, 87×24, r=6)
    Rectangle {
        x: 300
        y: 308
        width: 87
        height: 24
        radius: 6
        color: root.selectedScriptIndex >= 0
            ? (root.dark ? "#353333" : "#ebebeb")
            : (root.dark ? "#2d2b2b" : "#f5f5f5")

        Text {
            anchors.centerIn: parent
            text: qsTr("Edit Script")
            color: root.selectedScriptIndex >= 0
                ? (root.dark ? "#e0e0e0" : "#242424")
                : (root.dark ? "#616060" : "#b6b6b6")
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            enabled: root.selectedScriptIndex >= 0
            onClicked: root.editScriptClicked(root.selectedScriptIndex)
        }
    }
}
