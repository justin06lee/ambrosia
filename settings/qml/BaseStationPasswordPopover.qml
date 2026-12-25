// macOS 27.3 AirPort Base Station Enter Password popover (AUEnterPasswordPopoverViewController.nib, 300x130).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string promptText: "Enter the password to view more information\nabout this base station."
    signal enterPasswordClicked()

    // Recessed Enter Password button: x=102..198 (w=96), y=54..74 (h=20), r=5, 1pt border
    Rectangle {
        id: passBtn
        x: 102
        y: 54
        width: 96
        height: 20
        radius: 5
        color: passMa.pressed
            ? (root.dark ? "#292929" : "#e5e5e5")
            : (root.dark ? "#1e1e1e" : "#f6f6f6")
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Text {
            anchors.centerIn: parent
            text: "Enter Password"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#c7c7c7" : "#323232"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: passMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.enterPasswordClicked()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 82
        horizontalAlignment: Text.AlignHCenter
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        lineHeight: 14
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.NativeRendering
    }
}
