// macOS 26 Print Fax Subject row — pixel-matched to
// PrintingPrivate PMFaxInfo-view-478x48-1 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 478
    implicitHeight: 48
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string subjectText: ""

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 12.5
        y: 1.5
        text: "Subject"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 11
        y: 23
        width: 456
        height: 26
        radius: 6
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.subjectText
            onTextChanged: root.subjectText = text
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dk ? "#fafafa" : "#060606"
            renderType: Text.QtRendering
            clip: true
        }
    }
}
