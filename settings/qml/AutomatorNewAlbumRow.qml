// macOS 27.3 Golden Gate Automator New Album name row — pixel-matched to
// NewiPhotoAlbum main.nib (336x39) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 336
    implicitHeight: 39
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property bool dk: dark
    property string albumName: "New Album"

    signal albumNameEdited(string name)

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Text {
        x: 10.5
        y: 13.5
        text: "Name:"
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dk ? "#fafafa" : "#060606"
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
    }

    Rectangle {
        x: 51
        y: 8
        width: 276
        height: 24
        radius: 6
        color: root.dk ? "#171717" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#383636" : "#d9d9d9"

        TextInput {
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 6
            anchors.bottomMargin: 1
            verticalAlignment: TextInput.AlignVCenter
            text: root.albumName
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dk ? "#fafafa" : "#060606"
            clip: true
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
            onTextEdited: {
                root.albumName = text
                root.albumNameEdited(text)
            }
        }
    }
}
