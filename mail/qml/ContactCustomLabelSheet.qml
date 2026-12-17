import QtQuick
import Ambrosia

// Contacts Add Custom Label sheet, pixel-matched to macOS 26
// AddressBook.framework CustomLabelEditor.nib (282×132 pt).
Rectangle {
    id: root

    implicitWidth: 282
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string labelText: ""

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: Theme.dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#333333" : "#d1d1d1"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color disFill: Theme.dark ? "#262626" : "#ececec"
    readonly property color disInk: Theme.dark ? "#6a6a6a" : "#9c9c9c"

    Text {
        x: 19; y: 15; width: 150; height: 16
        text: "Add custom label:"; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 16; y: 43; width: 247; height: 26; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput {
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.labelText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.labelText = text
        }
    }

    Rectangle {
        x: 106; y: 88; width: 72; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 190; y: 88; width: 72; height: 24; radius: 6
        color: root.labelText.length > 0 ? root.ctrlFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "OK"
            color: root.labelText.length > 0 ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        }
        MouseArea { enabled: root.labelText.length > 0; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
