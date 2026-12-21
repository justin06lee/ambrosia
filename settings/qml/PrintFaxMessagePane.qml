import QtQuick
import Ambrosia

// Print Dialog Fax Cover Page Message pane (PMFaxInfo, 478x104).
// Pixel-matched against macOS 27.3 PrintingPrivate.framework (PMFaxInfo.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 478
    implicitHeight: 104
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string messageText: ""

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text {
        x: 10
        y: 0
        width: 70
        text: "Message"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }

    // NSTextField bezel draws 1pt outside AppKit frame (12, 24, 454x80)
    Rectangle {
        x: 11
        y: 23
        width: 456
        height: 82
        radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextEdit {
            anchors.fill: parent
            anchors.margins: 6
            wrapMode: TextEdit.Wrap
            text: root.messageText
            onTextChanged: root.messageText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }
}
