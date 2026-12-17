import QtQuick
import Ambrosia

// Finder inline search-query slice, pixel-matched to macOS 26 Finder's
// SearchForSlice.nib (95×32 pt).
Rectangle {
    id: root

    implicitWidth: 95
    implicitHeight: 32
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string label: "Search for:"
    property alias text: input.text

    signal accepted(string query)

    readonly property color headingInk: Theme.dark ? "#d1d1d1" : "#3e3e3e"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color inputInk: Theme.dark ? "#fafafa" : "#060606"

    Text {
        x: 10.5; y: 8; height: 15
        text: root.label
        color: root.headingInk
        font.family: Theme.uiFont
        font.pixelSize: 12
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 78; y: 4
        width: Math.max(14, root.width - 81)
        height: 24; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.inputInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
