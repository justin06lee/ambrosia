import QtQuick
import Ambrosia

// Directory Utility remote authentication sheet, pixel-matched to macOS 27.3
// Directory Utility.app AuthDialog.nib (445×171 pt).
Rectangle {
    id: root

    implicitWidth: 445
    implicitHeight: 171
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property alias address: addrInput.text
    property alias userName: userInput.text
    property alias password: pwInput.text

    signal cancelClicked()
    signal connectClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#181818" : "#ffffff"
    readonly property color fieldBorder: dark ? "#383636" : "#d9d9d9"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"

    // Directory folder icon (64×64 at 20,20)
    Item {
        x: 20; y: 20; width: 64; height: 64
        Rectangle { x: 3; y: 8; width: 22; height: 11; radius: 3.5; color: "#43b4ee" }
        Rectangle { x: 3; y: 12; width: 58; height: 12; radius: 3.5; color: "#43b4ee" }
        Rectangle {
            x: 3; y: 16; width: 58; height: 39; radius: 4.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#68cef9" }
                GradientStop { position: 1.0; color: "#45b8f3" }
            }
        }
    }

    Text { x: 97; y: 24; width: 73.5; height: 16; text: "Address:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 177.5; y: 19; width: 248.5; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: addrInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 97; y: 56; width: 73.5; height: 16; text: "User Name:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 177.5; y: 51; width: 248.5; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: userInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Text { x: 97; y: 88; width: 73.5; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter }
    Rectangle {
        x: 177.5; y: 83; width: 248.5; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: pwInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; verticalAlignment: TextInput.AlignVCenter; clip: true }
    }

    Rectangle {
        x: 263; y: 128; width: 70; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 345; y: 128; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Connect"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.connectClicked() }
    }
}
