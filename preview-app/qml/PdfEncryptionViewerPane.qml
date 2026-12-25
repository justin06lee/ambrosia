import QtQuick
import Ambrosia

// PDF Encryption & Permissions viewer (Inspector tab), pixel-matched to macOS 27.3
// PDFKit.framework PDFEncryptionOptionsViewer.nib (324×414 pt).
Rectangle {
    id: root

    implicitWidth: 324
    implicitHeight: 414
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string encryptedSummary: "Yes. Unlocked with the user password."
    property bool canEdit: true

    signal editClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color checkBlue: dark ? "#0091ff" : "#0088ff"

    // Encrypted status header
    Text { x: 20; y: 20.5; width: 71; height: 16; text: "Encrypted"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text { x: 103; y: 20.5; width: 158; height: 32; text: root.encryptedSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 16; wrapMode: Text.WordWrap }

    // Separator 1 (20,66.5 284×1)
    Rectangle { x: 20; y: 66.5; width: 284; height: 1; color: root.sepColor }

    // Permissions + Edit button
    Text { x: 20; y: 87.5; width: 83.5; height: 16; text: "Permissions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 107.5; y: 83; width: 47.5; height: 24; radius: 7
        color: root.canEdit ? (root.dark ? "#3b3a3a" : "#efefef") : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: "Edit"; color: root.canEdit ? root.btnInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canEdit; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editClicked() }
    }

    // 7 Permission rows with blue checkmark-in-circle indicators
    Repeater {
        model: [
            { y: 117, label: "Printing:", ix: 78.5 },
            { y: 143, label: "Copying Text or Graphics:", ix: 184 },
            { y: 169, label: "Changing Document Attributes:", ix: 218.5 },
            { y: 195, label: "Inserting, Rotating, or Deleting Pages:", ix: 257 },
            { y: 221, label: "Adding Annotations or Signatures:", ix: 235 },
            { y: 247, label: "Text Extraction for Accessibility:", ix: 221.5 },
            { y: 273, label: "Filling in Existing Form Fields:", ix: 206 }
        ]
        Item {
            x: 0; y: modelData.y; width: root.width; height: 16
            Text { id: permLbl; x: 20; y: 0.5; height: 16; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Canvas {
                x: Math.max(modelData.ix + 0.5, Math.round(permLbl.x + permLbl.implicitWidth + 8.0)); y: 0; width: 15; height: 15
                property color ink: root.checkBlue
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.05; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.arc(7.5, 7.5, 5.8, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4.8, 7.7); ctx.lineTo(6.6, 9.6); ctx.lineTo(10.2, 5.4); ctx.stroke()
                }
            }
        }
    }

    // Separator 2 (20,303.5 284×1)
    Rectangle { x: 20; y: 303.5; width: 284; height: 1; color: root.sepColor }

    // Unlock as Owner footer
    Text { x: 20; y: 322.5; width: 130; height: 16; text: "Unlock as Owner"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 20; y: 346.5; width: 278; height: 48
        text: "To enable full permissions for this document, or to edit the permissions, you must enter the owner password"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.variableAxes: ({ opsz: 13 }); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 16; wrapMode: Text.WordWrap
    }
}
