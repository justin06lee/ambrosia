import QtQuick
import Ambrosia

// Preview Inspector General Image Info pane (320x212 pt, measured offscreen
// from macOS 27.3 Preview.app PVInspectorImageFileInfo.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string fileName: "-"
    property string documentType: "-"
    property string fileSize: "-"
    property string creationDate: "-"
    property string modificationDate: "-"
    property string imageSize: "-"
    property string imageDpi: "-"
    property string colorModel: "-"
    property string colorSyncProfile: "-"

    implicitWidth: 320
    implicitHeight: 212

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color valInk: dark ? "#a8a8a8" : "#6b6b6b"
    readonly property color divider: dark ? "#474646" : "#eaeaea"

    component InfoRow: Item {
        property string keyText: ""
        property string valText: "-"
        x: 0; width: 320; height: 14
        Text {
            x: 117 - implicitWidth
            y: 0.5
            text: parent.keyText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        Text {
            x: 125; y: 0.5; width: 186
            elide: Text.ElideRight
            text: parent.valText
            color: parent.valText === "-" ? root.valInk : root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
    }

    Rectangle {
        anchors.fill: parent
        color: root.ground

        InfoRow { y: 5; keyText: "File name:"; valText: root.fileName }
        InfoRow { y: 27; keyText: "Document type:"; valText: root.documentType }
        InfoRow { y: 49; keyText: "File size:"; valText: root.fileSize }
        InfoRow { y: 71; keyText: "Creation date:"; valText: root.creationDate }
        InfoRow { y: 93; keyText: "Modification date:"; valText: root.modificationDate }

        Rectangle { x: 10; y: 114.5; width: 300; height: 1; color: root.divider }

        InfoRow { y: 124; keyText: "Image size:"; valText: root.imageSize }
        InfoRow { y: 146; keyText: "Image DPI:"; valText: root.imageDpi }
        InfoRow { y: 168; keyText: "Color model:"; valText: root.colorModel }
        InfoRow { y: 190; keyText: "ColorSync profile:"; valText: root.colorSyncProfile }
    }
}
