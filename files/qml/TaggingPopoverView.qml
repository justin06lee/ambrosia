import QtQuick
import Ambrosia

// Inline tag assignment popover content, pixel-matched to macOS 27.3 Finder's
// TaggingPopoverContentView.nib (238×165 pt).
Rectangle {
    id: root

    implicitWidth: 238
    implicitHeight: 165
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string itemName: "foo"
    property string heading: "Assign tags to '" + itemName + "'"
    property alias text: input.text
    property bool editable: true

    signal accepted(string tagText)

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"

    Text {
        x: 6; y: 4.5; width: root.width - 12; height: 15
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Normal
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        elide: Text.ElideMiddle
    }

    Rectangle {
        x: 4; y: 24; width: root.width - 8; height: 26; radius: 7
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
            font.weight: Font.Normal
            font.variableAxes: ({ "opsz": 12 })
            renderType: Text.NativeRendering
            readOnly: !root.editable
            selectByMouse: true
            clip: true
            onAccepted: root.accepted(text)
        }
    }
}
