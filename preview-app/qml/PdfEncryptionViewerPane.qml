import QtQuick
import Ambrosia

// PDF Encryption & Permissions viewer (Inspector tab), pixel-matched to macOS 26
// PDFKit.framework PDFEncryptionOptionsViewer.nib (324×414 pt).
Rectangle {
    id: root

    implicitWidth: 324
    implicitHeight: 414
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string encryptedSummary: "Yes. Unlocked with the user password."
    property bool canEdit: false

    signal editClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color sepColor: Theme.dark ? "#393939" : "#dddddd"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#5f5f5f" : "#a3a3a3"
    readonly property color checkBlue: Theme.dark ? "#0091ff" : "#0088ff"

    // Encrypted status header
    Text { x: 18; y: 20; width: 71; height: 16; text: "Encrypted"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text { x: 101; y: 20; width: 205; height: 32; text: root.encryptedSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap }

    // Separator 1 (20,66.5 284×1)
    Rectangle { x: 20; y: 66.5; width: 284; height: 1; color: root.sepColor }

    // Permissions + Edit button
    Text { x: 18; y: 87; width: 83.5; height: 20; text: "Permissions"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 107.5; y: 83; width: 47.5; height: 24; radius: 6
        color: root.canEdit ? (Theme.dark ? "#303030" : "#e3e3e3") : root.disFill
        Text { anchors.centerIn: parent; text: "Edit"; color: root.canEdit ? (Theme.dark ? "#dfdfdf" : "#232323") : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13 }
        MouseArea { enabled: root.canEdit; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editClicked() }
    }

    // 7 Permission rows with blue checkmark-in-circle indicators
    Repeater {
        model: [
            { y: 117, label: "Printing:", ix: 79 },
            { y: 143, label: "Copying Text or Graphics:", ix: 184.5 },
            { y: 169, label: "Changing Document Attributes:", ix: 219 },
            { y: 195, label: "Inserting, Rotating, or Deleting Pages:", ix: 257.5 },
            { y: 221, label: "Adding Annotations or Signatures:", ix: 235.5 },
            { y: 247, label: "Text Extraction for Accessibility:", ix: 222 },
            { y: 273, label: "Filling in Existing Form Fields:", ix: 206.5 }
        ]
        Item {
            x: 0; y: modelData.y; width: root.width; height: 16
            Text { x: 18; y: 0; height: 16; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; verticalAlignment: Text.AlignVCenter }
            Canvas {
                x: modelData.ix; y: 0.5; width: 15; height: 15
                onPaint: {
                    var ctx = getContext("2d"); ctx.reset()
                    ctx.strokeStyle = root.checkBlue; ctx.lineWidth = 1.2; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.arc(7.5, 7.5, 6.2, 0, Math.PI * 2); ctx.stroke()
                    ctx.beginPath(); ctx.moveTo(4.6, 7.7); ctx.lineTo(6.6, 9.8); ctx.lineTo(10.5, 5.2); ctx.stroke()
                }
            }
        }
    }

    // Separator 2 (20,303.5 284×1)
    Rectangle { x: 20; y: 303.5; width: 284; height: 1; color: root.sepColor }

    // Unlock as Owner footer
    Text { x: 18; y: 322; width: 130; height: 16; text: "Unlock as Owner"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; verticalAlignment: Text.AlignVCenter }
    Text {
        x: 18; y: 346; width: 288; height: 48
        text: "To enable full permissions for this document, or to edit the permissions, you must enter the owner password"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; wrapMode: Text.WordWrap
    }
}
