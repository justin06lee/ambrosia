import QtQuick
import Ambrosia

// Remote Desktop Text Chat window (Remote Desktop Message UIAgent, 480x246).
// Pixel-matched against macOS 26 Remote Desktop Message.app (UIAgent.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 480
    implicitHeight: 246
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string peerName: ""
    property string transcript: ""
    property string draftText: ""

    signal messageSubmitted(string message)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color boxFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color boxBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"

    Text {
        x: 18
        y: 20
        width: 90
        text: "Chatting with:"
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
    }
    Text {
        x: 110.5
        y: 20
        width: 351.5
        text: root.peerName
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.labelText
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20
        y: 44
        width: 440
        height: 150
        color: root.boxFill
        border.width: 1
        border.color: root.boxBorder

        Flickable {
            anchors.fill: parent
            anchors.margins: 6
            clip: true
            contentHeight: transcriptLabel.implicitHeight
            Text {
                id: transcriptLabel
                width: parent.width
                wrapMode: Text.WordWrap
                text: root.transcript
                font.family: Theme.uiFont
                font.pixelSize: 13
                color: root.labelText
            }
        }
    }

    // NSTextField bezel draws 1pt outside AppKit frame (20, 202, 440x24)
    Rectangle {
        x: 19
        y: 201
        width: 442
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
            text: root.draftText
            onTextEdited: root.draftText = text
            onAccepted: {
                if (text.length > 0) {
                    root.messageSubmitted(text);
                    root.draftText = "";
                }
            }
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.labelText
            clip: true
        }
    }
}
