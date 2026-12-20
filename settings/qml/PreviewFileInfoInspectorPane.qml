import QtQuick
import Ambrosia

// Preview Inspector File Info pane (PVInspectorHydraFileInfo-view-320x136, 320x136).
// Pixel-matched against macOS 27.3 Preview.app (PVInspectorHydraFileInfo.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 320
    implicitHeight: 136
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string fileName: "<<DO NOT LOCAL>>"
    property string documentType: "<<DO NOT LOCAL>>"
    property string fileSize: "<<DO NOT LOCAL>>"
    property string creationDate: "<<DO NOT LOCAL>>"
    property string modificationDate: "<<DO NOT LOCAL>>"

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color valueText: dark ? "#ffffff" : "#000000"
    readonly property color divColor: dark ? "#474646" : "#eaeaea"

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
            x: 121; y: 0; width: 192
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
