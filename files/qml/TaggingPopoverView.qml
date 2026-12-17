import QtQuick
import Ambrosia

// Inline tag assignment popover content, pixel-matched to macOS 26 Finder's
// TaggingPopoverContentView.nib (133.5×62 pt).
Rectangle {
    id: root

    implicitWidth: 133.5
    implicitHeight: 62
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string itemName: "foo"
    property string heading: "Assign tags to '" + itemName + "'"
    property alias text: input.text
    property bool editable: true

    signal accepted(string tagText)

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"

    Text {
        x: 6; y: 5; width: root.width - 12; height: 14
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        elide: Text.ElideMiddle
    }

    Rectangle {
        x: 4; y: 24; width: root.width - 8; height: 26; radius: 6
        color: root.fieldFill
        border.width: 1
        border.color: root.fieldBorder

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            verticalAlignment: TextInput.AlignVCenter
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 12
            readOnly: !root.editable
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
