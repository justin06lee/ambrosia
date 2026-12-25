import QtQuick
import Ambrosia

// Notes list cell with shared participants info, pixel-matched to macOS 27.3
// Notes' ICMNoteListCellWithParticipantsInfoView.nib (300×68 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 300
    implicitHeight: 68
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property string title: "Shared Note"
    property string dateText: "Today"
    property string snippet: "No additional text"
    property string participantsText: "Shared"

    readonly property color titleInk: dark ? "#fbfbfb" : "#050505"
    readonly property color dateInk: dark ? "#fbfbfb" : "#050505"
    readonly property color mutedInk: dark ? "#d9d9d9" : "#4e4e4e"

    Text {
        x: 19; y: 8.5; width: 245; height: 16
        text: root.title
        color: root.titleInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    Text {
        x: 19; y: 27.5; width: 84; height: 15
        text: root.dateText
        color: root.dateInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 111; y: 27.5; width: 156; height: 15
        text: root.snippet
        color: root.mutedInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }

    Text {
        x: 19; y: 45.5; width: 245; height: 15
        text: root.participantsText
        color: root.mutedInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 12 })
    }
}
