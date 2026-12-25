import QtQuick
import Ambrosia

// List sharing "Share With…" participant row, pixel-matched to macOS 27.3 Reminders'
// TTRMListSharingAddParticipantCell.nib (450×32 pt).
Rectangle {
    id: row

    property bool dark: Theme.dark
    property bool matchNib: false
    property string participantText: ""
    signal participantSubmitted(string value)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color plusInk: dark ? "#a8a8a8" : "#919191"
    readonly property color placeholderInk: dark ? "#dadada" : "#515151"
    readonly property color textInk: dark ? "#fbfbfb" : "#050505"

    implicitWidth: 450
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: ground

    // Leading plus icon (x=17..30, y=8.5..21.5, 13×13 pt)
    Item {
        x: 17
        y: 8.5
        width: 13
        height: 13
        Rectangle { anchors.centerIn: parent; width: 13; height: 1.35; radius: 0.65; color: row.plusInk }
        Rectangle { anchors.centerIn: parent; width: 1.35; height: 13; radius: 0.65; color: row.plusInk }
    }

    // Placeholder / text input (45+2=47, y=8, w=width-55, h=16, 13pt bold)
    Text {
        x: 47
        y: 8
        width: Math.max(0, row.width - 55)
        height: 16
        visible: row.participantText === ""
        text: "Share With…"
        color: row.placeholderInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }

    TextInput {
        x: 47
        y: 8
        width: Math.max(0, row.width - 55)
        height: 16
        text: row.participantText
        onTextEdited: row.participantText = text
        color: row.textInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        verticalAlignment: TextInput.AlignVCenter
        clip: true
        Keys.onReturnPressed: {
            if (row.participantText.trim() !== "")
                row.participantSubmitted(row.participantText.trim());
        }
        renderType: Text.NativeRendering
        font.variableAxes: ({ "opsz": 13 })
    }
}
