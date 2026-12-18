// macOS 26 AirPort Utility Device Not Found popover (AUMIAPopupViewController-view-300x133).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property string titleText: "Device Not Found"
    signal forgetClicked()

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#fafafa" : "#060606"
        renderType: Text.QtRendering
    }

    // Mini recessed Forget button: x=126.5..173.5 (w=47), y=66..82 (h=16), r=4
    Rectangle {
        id: forgetBtn
        x: 126.5
        y: 66
        width: 47
        height: 16
        radius: 4
        color: forgetMa.pressed
            ? (root.dark ? "#2c2c2c" : "#e5e5e5")
            : (root.dark ? "#1e1e1e" : "#f6f6f6")
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Text {
            anchors.centerIn: parent
            text: "Forget"
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#c7c7c7" : "#323232"
            renderType: Text.QtRendering
        }

        MouseArea {
            id: forgetMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgetClicked()
        }
    }
}
