import QtQuick
import Ambrosia

// Print Dialog Save as PDF Metadata Accessory pane (PMSavePDFAccessory, 390x207).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMSavePDFAccessory.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 390
    implicitHeight: 207
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string pdfTitle: ""
    property string pdfAuthor: ""
    property string pdfSubject: ""
    property string pdfKeywords: ""

    signal securityOptionsClicked()

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: dark ? "#1a1a1a" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnText: dark ? "#e5e5e5" : "#262626"

    component FieldBox: Rectangle {
        id: fb
        property string value: ""
        signal edited(string v)
        x: 90
        width: 281
        height: 26
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: fb.value
            onTextEdited: fb.edited(text)
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }

    Text { x: 18; y: 24; width: 67; horizontalAlignment: Text.AlignRight; text: "Title:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    FieldBox { y: 19; value: root.pdfTitle; onEdited: function(v) { root.pdfTitle = v; } }

    Text { x: 18; y: 58; width: 67; horizontalAlignment: Text.AlignRight; text: "Author:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    FieldBox { y: 53; value: root.pdfAuthor; onEdited: function(v) { root.pdfAuthor = v; } }

    Text { x: 18; y: 92; width: 67; horizontalAlignment: Text.AlignRight; text: "Subject:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    FieldBox { y: 87; value: root.pdfSubject; onEdited: function(v) { root.pdfSubject = v; } }

    Text { x: 18; y: 123; width: 67; horizontalAlignment: Text.AlignRight; text: "Keywords:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    // NSTokenField bezel draws 1pt outside (91, 120, 279x23)
    FieldBox { y: 119; height: 25; value: root.pdfKeywords; onEdited: function(v) { root.pdfKeywords = v; } }

    Rectangle {
        x: 91
        y: 163
        width: 135.5
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Security Options..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.securityOptionsClicked() }
    }
}
