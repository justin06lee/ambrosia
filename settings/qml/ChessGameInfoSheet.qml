import QtQuick
import Ambrosia

// Chess Edit Game Information sheet (Board-win-316x268, 316x268).
// Pixel-matched against macOS 27.3 Golden Gate Chess.app (Board.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 316
    implicitHeight: 268
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string whitePlayer: ""
    property string blackPlayer: ""
    property string city: ""
    property string country: ""
    property string eventName: ""

    signal cancelClicked()
    signal okClicked()

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text { x: 20; y: 20; width: 180; text: "Edit Game Information"; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold; color: root.labelText }

    Text { x: 16; y: 60; width: 58; horizontalAlignment: Text.AlignRight; text: "White:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 81; y: 55; width: 216; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.whitePlayer; onTextChanged: root.whitePlayer = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Text { x: 16; y: 92; width: 58; horizontalAlignment: Text.AlignRight; text: "Black:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 81; y: 87; width: 216; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.blackPlayer; onTextChanged: root.blackPlayer = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Text { x: 16; y: 124; width: 58; horizontalAlignment: Text.AlignRight; text: "City:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 81; y: 119; width: 216; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.city; onTextChanged: root.city = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Text { x: 16; y: 156; width: 58; horizontalAlignment: Text.AlignRight; text: "Country:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 81; y: 151; width: 216; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.country; onTextChanged: root.country = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Text { x: 16; y: 188; width: 58; horizontalAlignment: Text.AlignRight; text: "Event:"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText }
    Rectangle {
        x: 81; y: 183; width: 216; height: 26; radius: 7; color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.eventName; onTextChanged: root.eventName = text; font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText; clip: true }
    }

    Rectangle {
        x: 152; y: 224; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "Cancel"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 230; y: 224; width: 66; height: 24; radius: 6; color: root.btnFill
        Text { anchors.centerIn: parent; text: "OK"; font.family: Theme.uiFont; font.pixelSize: 13; color: root.btnText }
        MouseArea { anchors.fill: parent; onClicked: root.okClicked() }
    }
}
