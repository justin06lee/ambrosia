import QtQuick
import Ambrosia

// Preview Inspector General PDF Info pane (320x298 pt, measured offscreen
// from macOS 27.3 Preview.app PVInspectorPDFFileInfo.nib).
Item {
    id: root

    property bool dark: Theme.dark
    property string fileName: "-"
    property string documentType: "-"
    property string fileSize: "-"
    property string pdfVersion: "-"
    property string pageCount: "-"
    property string pageSize: "-"
    property string docTitle: "-"
    property string docAuthor: "-"
    property string docSubject: "-"
    property string pdfProducer: "-"
    property string contentCreator: "-"
    property string creationDate: "-"
    property string modificationDate: "-"

    implicitWidth: 320
    implicitHeight: 298

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color valInk: dark ? "#a8a8a8" : "#6b6b6b"
    readonly property color divider: dark ? "#474646" : "#eaeaea"

    component InfoRow: Item {
        property string keyText: ""
        property string valText: "-"
        x: 0; width: 320; height: 14
        Text {
            x: 16; y: 0.5; width: 99
            horizontalAlignment: Text.AlignRight
            text: parent.keyText
            color: root.ink
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        Text {
            x: 123; y: 0.5; width: 181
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

        Rectangle { x: 10; y: 68.5; width: 300; height: 1; color: root.divider }

        InfoRow { y: 78; keyText: "PDF version:"; valText: root.pdfVersion }
        InfoRow { y: 99; keyText: "Page count:"; valText: root.pageCount }
        InfoRow { y: 119; keyText: "Page size:"; valText: root.pageSize }

        Rectangle { x: 10; y: 141.5; width: 300; height: 1; color: root.divider }

        InfoRow { y: 149; keyText: "Title:"; valText: root.docTitle }
        InfoRow { y: 170; keyText: "Author:"; valText: root.docAuthor }
        InfoRow { y: 191; keyText: "Subject:"; valText: root.docSubject }
        InfoRow { y: 212; keyText: "PDF Producer:"; valText: root.pdfProducer }
        InfoRow { y: 233; keyText: "Content creator:"; valText: root.contentCreator }
        InfoRow { y: 255; keyText: "Creation date:"; valText: root.creationDate }
        InfoRow { y: 275; keyText: "Modification date:"; valText: root.modificationDate }
    }
}
