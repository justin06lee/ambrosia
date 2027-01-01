import QtQuick
import Ambrosia

// PDF Encryption & Permissions viewer (Inspector tab), pixel-matched to macOS 27.3
// PDFKit.framework PDFEncryptionOptionsViewer.nib (324×414 pt).
Rectangle {
    id: root
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    implicitWidth: 324
    implicitHeight: 414
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string encryptedSummary: qsTr("Yes. Unlocked with the user password.")
    property bool canEdit: true
    property bool permissionsKnown: true
    property bool allowPrinting: true
    property bool allowCopying: true
    property bool allowChangeAttributes: true
    property bool allowModifyPages: true
    property bool allowAnnotating: true
    property bool allowAccessibility: true
    property bool allowForms: true

    signal editClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color btnInk: dark ? "#e5e5e5" : "#262626"
    readonly property color sepColor: dark ? "#474646" : "#eaeaea"
    readonly property color disFill: dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: dark ? "#6d6d6d" : "#c3c3c3"
    readonly property color checkBlue: dark ? "#0091ff" : "#0088ff"
    readonly property color deniedRed: dark ? "#ff453a" : "#d93025"
    readonly property color unknownGray: dark ? "#8e8c8a" : "#86868b"

    // Encrypted status header
    Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 20.5; width: 71; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Encrypted"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark, 700); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text { anchors.left: parent.left; anchors.leftMargin: 103; anchors.right: parent.right; anchors.rightMargin: 20; y: 20.5; height: 32; horizontalAlignment: Text.AlignLeft; text: root.encryptedSummary; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 16; wrapMode: Text.WordWrap }

    // Separator 1 (20,66.5 284×1)
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 66.5; height: 1; color: root.sepColor }

    // Permissions + Edit button
    Text { anchors.left: parent.left; anchors.leftMargin: 20; y: 87.5; width: 83.5; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Permissions"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark, 700); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        objectName: "editBtn"
        enabled: root.canEdit
        anchors.left: parent.left; anchors.leftMargin: 107.5; y: 83; width: 47.5; height: 24; radius: 7
        color: root.canEdit ? (root.dark ? "#3b3a3a" : "#efefef") : root.disFill
        Text { anchors.centerIn: parent; anchors.verticalCenterOffset: 0.5; text: qsTr("Edit"); color: root.canEdit ? root.btnInk : root.disInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark); renderType: Text.NativeRendering }
        MouseArea { enabled: root.canEdit; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.editClicked() }
    }

    // 7 Permission rows with live allowed (blue check) / denied (red cross) badges
    Repeater {
        model: [
            { y: 117, key: "printing", label: qsTr("Printing:"), ix: 78.5 },
            { y: 143, key: "copying", label: qsTr("Copying Text or Graphics:"), ix: 184 },
            { y: 169, key: "attributes", label: qsTr("Changing Document Attributes:"), ix: 218.5 },
            { y: 195, key: "pages", label: qsTr("Inserting, Rotating, or Deleting Pages:"), ix: 257 },
            { y: 221, key: "annotating", label: qsTr("Adding Annotations or Signatures:"), ix: 235 },
            { y: 247, key: "accessibility", label: qsTr("Text Extraction for Accessibility:"), ix: 221.5 },
            { y: 273, key: "forms", label: qsTr("Filling in Existing Form Fields:"), ix: 206 }
        ]
        Item {
            required property int index
            required property var modelData
            readonly property bool allowed: modelData.key === "printing" ? root.allowPrinting
                : modelData.key === "copying" ? root.allowCopying
                : modelData.key === "attributes" ? root.allowChangeAttributes
                : modelData.key === "pages" ? root.allowModifyPages
                : modelData.key === "annotating" ? root.allowAnnotating
                : modelData.key === "accessibility" ? root.allowAccessibility
                : root.allowForms
            anchors.left: parent.left; anchors.right: parent.right; y: modelData.y; height: 16
            Text { id: permLbl; anchors.left: parent.left; anchors.leftMargin: 20; y: 0.5; height: 16; horizontalAlignment: Text.AlignLeft; text: modelData.label; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
            Canvas {
                objectName: "permBadge_" + modelData.key
                anchors.left: parent.left
                anchors.leftMargin: Math.min(parent.width - 20 - width, Math.max(modelData.ix + 0.5, Math.round(20 + permLbl.implicitWidth + 8.0)))
                y: 0; width: 15; height: 15
                property bool isKnown: root.permissionsKnown
                property bool isAllowed: parent.allowed
                property color ink: !isKnown ? root.unknownGray : (isAllowed ? root.checkBlue : root.deniedRed)
                Accessible.role: Accessible.StaticText
                Accessible.name: modelData.label + " " + (!isKnown ? qsTr("Unknown") : (isAllowed ? qsTr("Allowed") : qsTr("Not allowed")))
                onIsKnownChanged: requestPaint()
                onIsAllowedChanged: requestPaint()
                onInkChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d"); if (!ctx) return; ctx.reset()
                    ctx.strokeStyle = ink; ctx.lineWidth = 1.05; ctx.lineCap = "round"; ctx.lineJoin = "round"
                    ctx.beginPath(); ctx.arc(7.5, 7.5, 5.8, 0, Math.PI * 2); ctx.stroke()
                    if (!isKnown) {
                        ctx.beginPath(); ctx.moveTo(5.0, 7.5); ctx.lineTo(10.0, 7.5); ctx.stroke()
                    } else if (isAllowed) {
                        ctx.beginPath(); ctx.moveTo(4.8, 7.7); ctx.lineTo(6.6, 9.6); ctx.lineTo(10.2, 5.4); ctx.stroke()
                    } else {
                        ctx.beginPath(); ctx.moveTo(5.2, 5.2); ctx.lineTo(9.8, 9.8); ctx.moveTo(9.8, 5.2); ctx.lineTo(5.2, 9.8); ctx.stroke()
                    }
                }
            }
        }
    }

    // Separator 2 (20,303.5 284×1)
    Rectangle { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 303.5; height: 1; color: root.sepColor }

    // Unlock as Owner footer
    Text { anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 20; y: 322.5; height: 16; horizontalAlignment: Text.AlignLeft; text: qsTr("Unlock as Owner"); color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark, 700); renderType: Text.NativeRendering; verticalAlignment: Text.AlignVCenter }
    Text {
        anchors.left: parent.left; anchors.leftMargin: 20; anchors.right: parent.right; anchors.rightMargin: 26; y: 346.5; height: 48
        horizontalAlignment: Text.AlignLeft
        text: qsTr("To enable full permissions for this document, or to edit the permissions, you must enter the owner password")
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Normal; font.letterSpacing: Theme.trackingFor(13, text); font.variableAxes: Theme.axesFor(13, root.dark); renderType: Text.NativeRendering; lineHeightMode: Text.FixedHeight; lineHeight: 16; wrapMode: Text.WordWrap
    }
}
