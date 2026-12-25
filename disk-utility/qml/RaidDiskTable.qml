import QtQuick
import Ambrosia

// Disk Utility RAID Assistant member disks table (Name, Size, Type, Role),
// pixel-matched to macOS 27.3 Disk Utility's SUSelectDisksPaneController.nib (446×221 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 446
    implicitHeight: 221
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    property var rows: []
    property int selectedIndex: -1

    signal rowSelected(int index)

    readonly property color headerInk: dark ? "#ffffff" : "#272727"
    readonly property color vdivColor: dark ? "#414141" : "#e5e5e5"
    readonly property color hdivMain: dark ? "#393939" : "#e5e5e5"
    readonly property color rowInk: dark ? "#e5e5e5" : "#262626"

    // 28 pt column header bar
    Item {
        x: 0; y: 0; width: root.width; height: 28

        Text {
            x: 19.5; y: 7; height: 14
            text: "Name"
            color: root.headerInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 209; y: 6; width: 1; height: 16; color: root.vdivColor }
        Text {
            x: 215; y: 7; height: 14
            text: "Size"
            color: root.headerInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 277; y: 6; width: 1; height: 16; color: root.vdivColor }
        Text {
            x: 283; y: 7; height: 14
            text: "Type"
            color: root.headerInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 345; y: 6; width: 1; height: 16; color: root.vdivColor }
        Text {
            x: 350.5; y: 7; height: 14
            text: "Role"
            color: root.headerInk
            font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Normal
            font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { x: 435; y: 6; width: 1; height: 16; color: root.vdivColor }

        // Bottom hairline at y=27
        Rectangle { x: 0; y: 27; width: root.width; height: 1; color: root.hdivMain }
    }

    // Scrollable disk rows below header
    ListView {
        x: 0; y: 28.5
        width: root.width
        height: root.height - 28.5
        clip: true
        model: root.rows
        delegate: Rectangle {
            required property var modelData
            required property int index
            width: ListView.view.width
            height: 24
            color: root.selectedIndex === index
                ? (Theme.accentName === "blue" ? (Theme.dark ? "#0058d0" : "#007aff") : Theme.accent.bg)
                : (index % 2 === 1 ? (Theme.dark ? "#242424" : "#f5f5f5") : "transparent")

            readonly property color ink: root.selectedIndex === index ? "#ffffff" : root.rowInk

            Text { x: 19.5; width: 184; height: parent.height; text: modelData.name || ""; color: ink; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
            Text { x: 215; width: 58; height: parent.height; text: modelData.size || ""; color: ink; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
            Text { x: 283; width: 58; height: parent.height; text: modelData.type || ""; color: ink; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
            Text { x: 350.5; width: 88; height: parent.height; text: modelData.role || ""; color: ink; font.family: Theme.uiFont; font.pixelSize: 12; font.variableAxes: ({ opsz: 12 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

            MouseArea {
                anchors.fill: parent
                onClicked: { root.selectedIndex = index; root.rowSelected(index); }
            }
        }
    }
}
