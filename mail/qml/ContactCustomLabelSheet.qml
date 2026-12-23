import QtQuick
import Ambrosia

// Contacts Add Custom Label sheet, pixel-matched to macOS 27.3
// AddressBook.framework CustomLabelEditor.nib (282×132 pt).
Rectangle {
    id: root

    implicitWidth: 282
    implicitHeight: 132
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string labelText: ""
    onLabelTextChanged: if (labelInput.text !== labelText) labelInput.text = labelText

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldFill: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color disFill: dark ? "#2d2b2b" : "#f5f5f5"
    readonly property color disInk: dark ? "#6f6e6e" : "#9a9a9a"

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
            id: labelInput
            x: 6; y: 0; width: parent.width - 12; height: parent.height
            text: root.labelText; color: root.labelInk
            font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter
            onTextChanged: root.labelText = text
        }
    }

    Rectangle {
        x: 106; y: 88; width: 72; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 190; y: 88; width: 72; height: 24; radius: 7
        color: root.labelText.length > 0 ? root.ctrlFill : root.disFill
        Text {
            anchors.centerIn: parent; text: "OK"
            color: root.labelText.length > 0 ? root.ctrlInk : root.disInk
            font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        }
        MouseArea { enabled: root.labelText.length > 0; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
