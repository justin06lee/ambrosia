import QtQuick
import Ambrosia

// Directory Utility Root User Password sheet, pixel-matched to macOS 27.3
// Directory Utility.app MainWindow.nib (333×168 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 333
    implicitHeight: 168
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property alias password: pwInput.text
    property alias verify: verifyInput.text

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    Text {
        x: 20; y: 20; width: 293; height: 16
        text: "Please enter a new password for the root user."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.QtRendering
    }

    Text { x: 18; y: 52; width: 67; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Rectangle {
        x: 92; y: 47; width: 222; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: pwInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 18; y: 84; width: 67; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.QtRendering }
    Rectangle {
        x: 92; y: 79; width: 222; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: verifyInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Rectangle {
        x: 169; y: 124; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 247; y: 124; width: 66; height: 24; radius: 7; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium; renderType: Text.QtRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
