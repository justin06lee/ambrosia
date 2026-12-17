import QtQuick
import Ambrosia

// Preview Inspector File Info pane (PVInspectorHydraFileInfo-view-320x136, 320x136).
// Pixel-matched against macOS 26 Preview.app (PVInspectorHydraFileInfo.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string fileName: "-"
    property string documentType: "-"
    property string fileSize: "-"
    property string creationDate: "-"
    property string modificationDate: "-"

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color valueText: dark ? "#9f9f9f" : "#747474"
    readonly property color divColor: dark ? "#393939" : "#dddddd"

    component InfoRow: Item {
        id: ir
        property string label: ""
        property string value: "-"
        x: 0; width: 320; height: 14
        Text {
            x: 18; y: 0; width: 97
            horizontalAlignment: Text.AlignRight
            text: ir.label
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.labelText
        }
        Text {
            x: 123; y: 0; width: 190
            text: ir.value
            font.family: Theme.uiFont; font.pixelSize: 11
            color: root.valueText
            elide: Text.ElideRight
        }
    }

    InfoRow { y: 5;  label: "File name:";         value: root.fileName }
    InfoRow { y: 27; label: "Document type:";     value: root.documentType }
    InfoRow { y: 49; label: "File size:";         value: root.fileSize }
    InfoRow { y: 71; label: "Creation date:";     value: root.creationDate }
    InfoRow { y: 93; label: "Modification date:"; value: root.modificationDate }

    Rectangle { x: 10; y: 114.5; width: 300; height: 1; color: root.divColor }
}
