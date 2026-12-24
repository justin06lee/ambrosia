import QtQuick
import Ambrosia

// Notes List Cell with Thumbnail & Participants Info (ICMNoteListCellWithImageAndParticipantsInfoView.nib, 300x68).
// Pixel-matched against macOS 27.3 Golden Gate Notes.app in Dark and Light via pixeq.
Item {
    id: root
    implicitWidth: 300
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property alias dk: root.dark

    property string titleText: "Do not localize"
    property string dateText: "Do not localize"
    property string snippetText: "Do not localize"
    property string participantsText: "Do not localize"

    readonly property color bgColor: dk ? "#242222" : "#ffffff"
    readonly property color textPrimary: dk ? "#fbfbfb" : "#050505"
    readonly property color textSecondary: dk ? "#b6b5b5" : "#6c6c6c"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bold note title (x=19, y=8, w=95, h=16)
    Text {
        x: 19
        y: 8
        width: 218
        height: 16
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 13 })
        color: root.textPrimary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Timestamp (x=17, y=27, w=86, h=15, right-aligned)
    Text {
        x: 17
        y: 27
        width: 86
        height: 15
        text: root.dateText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 12 })
        color: root.textPrimary
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Snippet preview (x=110, y=27, w=120, h=15)
    Text {
        x: 110
        y: 27
        width: 120
        height: 15
        text: root.snippetText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 12 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Participants row (x=19, y=45, w=210, h=15)
    Text {
        x: 19
        y: 45
        width: 210
        height: 15
        text: root.participantsText
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 12 })
        color: root.textSecondary
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
    }

    // Right 53x53 attachment thumbnail host (matches nib NSView at 244, 7)
    Item {
        id: thumbnailHost
        x: 244
        y: 7
        width: 53
        height: 53
    }
}
