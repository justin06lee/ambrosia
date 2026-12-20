// macOS 27.3 AirPort Utility Device Not Found popover (AUMIAPopupViewController.nib 300×102 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 102
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string titleText: "Device Not Found"
    signal forgetClicked()

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 20
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#fbfbfb" : "#050505"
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
            ? (root.dark ? "#343232" : "#efefef")
            : (root.dark ? "#242222" : "#ffffff")
        border.width: 1
        border.color: root.dark ? "#343232" : "#f5f5f5"

        Text {
            anchors.centerIn: parent
            text: "Forget"
            font.family: Theme.uiFont
            font.pixelSize: 10
            color: root.dark ? "#e3e3e3" : "#343434"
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
