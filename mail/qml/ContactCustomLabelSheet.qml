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
    color: Theme.dark ? "#242222" : "#ffffff"

    property string labelText: ""

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color fieldFill: Theme.dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: Theme.dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color disFill: Theme.dark ? "#2f2f2f" : "#f7f7f7"
    readonly property color disInk: Theme.dark ? "#6f6e6e" : "#9a9a9a"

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
