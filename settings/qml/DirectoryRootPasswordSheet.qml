import QtQuick
import Ambrosia

// Directory Utility Root User Password sheet, pixel-matched to macOS 27.3
// Directory Utility.app MainWindow.nib (333×168 pt).
Rectangle {
    id: root

    property bool dark: Theme.dark
    implicitWidth: 333
    implicitHeight: 162
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property alias password: pwInput.text
    property alias verify: verifyInput.text

    signal cancelClicked()
    signal okClicked()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color fieldBg: dark ? "#171717" : "#ffffff"
    readonly property color fieldBorder: dark ? "#3f3e3e" : "#e0e0e0"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"

    Text {
        x: 20; y: 14; width: 293; height: 16
        text: "Please enter a new password for the root user."
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        renderType: Text.NativeRendering
    }

    Text { x: 18; y: 46; width: 67; height: 16; text: "Password:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 92; y: 41; width: 222; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: pwInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: TextInput.AlignVCenter; clip: true; renderType: Text.NativeRendering }
    }

    Text { x: 18; y: 78; width: 67; height: 16; text: "Verify:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); horizontalAlignment: Text.AlignRight; verticalAlignment: Text.AlignVCenter; renderType: Text.NativeRendering }
    Rectangle {
        x: 92; y: 73; width: 222; height: 26; radius: 6; color: root.fieldBg; border.width: 1; border.color: root.fieldBorder
        TextInput { id: verifyInput; anchors.fill: parent; anchors.leftMargin: 6; anchors.rightMargin: 6; echoMode: TextInput.Password; Accessible.passwordEdit: true; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); verticalAlignment: TextInput.AlignVCenter; clip: true; renderType: Text.NativeRendering }
    }

    Rectangle {
        x: 169; y: 118; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 247; y: 118; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "OK"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.variableAxes: ({ opsz: 13 }); font.weight: Font.Normal; renderType: Text.NativeRendering }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.okClicked() }
    }
}
