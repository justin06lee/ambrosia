import QtQuick
import Ambrosia

// Preview Quick Look / Generic Inspector General Info pane, pixel-matched to
// macOS 27.3's PVInspectorQuickLookFileInfo.nib (320×115 pt) in Dark & Light.
Rectangle {
    id: root

    property bool dark: Theme.dark
    property string fileName: "-"
    property string documentType: "-"
    property string fileSize: "-"
    property string creationDate: "-"
    property string modificationDate: "-"

    width: 320
    height: 115
    color: dark ? "#242222" : "#ffffff"

    readonly property color inkPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color valInk: dark ? "#a8a8a8" : "#6b6b6b"

    readonly property var rows: [
        { label: "File name:", value: root.fileName, y: 5 },
        { label: "Document type:", value: root.documentType, y: 27 },
        { label: "File size:", value: root.fileSize, y: 49 },
        { label: "Creation date:", value: root.creationDate, y: 71 },
        { label: "Modification date:", value: root.modificationDate, y: 93 }
    ]

    Repeater {
        model: root.rows
        Item {
            width: root.width
            height: 14
            y: modelData.y

            Text {
                x: 115 - implicitWidth
                y: 0.5
                text: modelData.label
                color: root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }
            Text {
                x: 123
                y: 0.5
                width: 179
                elide: Text.ElideRight
                text: modelData.value
                color: modelData.value === "-" ? root.valInk : root.inkPrimary
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.variableAxes: ({ opsz: 11 })
                renderType: Text.NativeRendering
            }
        }
    }
}
