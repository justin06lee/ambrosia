import QtQuick
import Ambrosia

// ColorSync Utility ICC Description Tag inspector pane (DescTag, 487x155).
// Pixel-matched against macOS 27.3 Golden Gate ColorSync Utility.app (DescTag.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 487
    implicitHeight: 155
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string asciiName: ""
    property string unicodeName: ""
    property string macScriptName: ""
    property string macScriptCode: ""

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color fieldFill: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"

    Text { x: 60; y: 44; width: 105; horizontalAlignment: Text.AlignRight; text: "ASCII Name:"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText }
    Rectangle {
        x: 172; y: 39; width: 252; height: 25; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.asciiName; onTextChanged: root.asciiName = text; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText; clip: true }
    }

    Text { x: 60; y: 77; width: 105; horizontalAlignment: Text.AlignRight; text: "UniCode Name:"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText }
    Rectangle {
        x: 172; y: 72; width: 252; height: 25; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.unicodeName; onTextChanged: root.unicodeName = text; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText; clip: true }
    }

    Text { x: 60; y: 110; width: 105; horizontalAlignment: Text.AlignRight; text: "Mac Script Name:"; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText }
    Rectangle {
        x: 172; y: 105; width: 209; height: 25; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.macScriptName; onTextChanged: root.macScriptName = text; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText; clip: true }
    }
    Rectangle {
        x: 382; y: 105; width: 42; height: 25; radius: 7
        color: root.fieldFill; border.width: 1; border.color: root.fieldBorder
        TextInput { x: 6; width: parent.width - 12; anchors.verticalCenter: parent.verticalCenter; text: root.macScriptCode; onTextChanged: root.macScriptCode = text; font.family: Theme.uiFont; font.pixelSize: 12; color: root.labelText; clip: true }
    }
}
