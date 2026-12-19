// macOS 26 Automator New Album name row — pixel-matched to
// NewiPhotoAlbum main-view-336x39 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 336
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property string albumName: ""

    signal albumNameEdited(string name)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 10.5
        y: 13.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    Rectangle {
        x: 51
        y: 8
        width: 276
        height: 24
        radius: 5.5
        color: root.dk ? "#161616" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#333333" : "#d1d1d1"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            text: root.albumName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            renderType: Text.QtRendering
            onTextEdited: {
                root.albumName = text
                root.albumNameEdited(text)
            }
        }
    }
}
