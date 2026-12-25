import QtQuick
import Ambrosia

// Preview Inspector Annotations pane, pixel-matched to macOS 27.3
// Preview's PVInspectorAnnotations.nib (320×433 pt).
Rectangle {
    id: root

    implicitWidth: 320
    implicitHeight: 433
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property var annotations: []

    readonly property color borderColor: dark ? "#414040" : "#eaeaea"
    readonly property color hdrRule: dark ? "#3e3d3d" : "#e5e5e5"
    readonly property color colDiv: dark ? "#414040" : "#eaeaea"
    readonly property color hdrInk: dark ? "#e5e5e5" : "#262626"
    readonly property color bodyInk: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        x: 0; y: 0; width: root.width; height: 413
        color: root.color
        border.width: 1
        border.color: root.borderColor

        // Table header
        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text { x: 20; y: 0; width: 36; height: 27; text: "Page"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 57; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 63; y: 0; width: 68; height: 27; text: "Type"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 132.5; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 138.5; y: 0; width: 64; height: 27; text: "Author"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 204; y: 6; width: 1; height: 16; color: root.colDiv }

            Text { x: 210; y: 0; width: 67; height: 27; text: "Date"; color: root.hdrInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Rectangle { x: 278.5; y: 6; width: 1; height: 16; color: root.colDiv }
        }

        Rectangle { x: 1; y: 28; width: parent.width - 2; height: 1; color: root.hdrRule }

        ListView {
            x: 1; y: 29; width: parent.width - 2; height: parent.height - 30
            clip: true
            model: root.annotations
            delegate: Item {
                width: ListView.view.width; height: 20
                Text { x: 20; width: 36; height: 20; text: modelData.page || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
                Text { x: 63; width: 68; height: 20; text: modelData.type || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
                Text { x: 138.5; width: 64; height: 20; text: modelData.author || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
                Text { x: 210; width: 67; height: 20; text: modelData.date || ""; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: root.dark ? 500 : 400; font.variableAxes: ({ opsz: 11 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
            }
        }
    }
}
