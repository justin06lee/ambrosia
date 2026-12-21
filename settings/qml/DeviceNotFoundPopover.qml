// macOS 27.3 AirPort Utility Device Not Found popover (AUMIAPopupViewController.nib 300×130 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: 130
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string titleText: "Device Not Found"
    property string messageText: "%@ was previously part of your network. Check that it is still in range of your network and is plugged into a power outlet."
    signal forgetClicked()

    Text {
        x: 18; y: 20; width: 264; height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    Text {
        x: 18; y: 44; width: 264; height: 42
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: root.dark ? "#fbfbfb" : "#050505"
        renderType: Text.QtRendering
    }

    // Recessed Forget button: x=126.5..173.5 (w=47), y=94..110 (h=16), r=4
    Rectangle {
        id: forgetBtn
        x: 126.5
        y: 94
        width: 47
        height: 16
        radius: 4
        color: forgetMa.pressed
            ? (root.dark ? "#353333" : "#ebebeb")
            : (root.dark ? "#242222" : "#ffffff")
        border.width: 1
        border.color: root.dark ? "#2f2d2d" : "#f2f2f2"

        Text {
            anchors.centerIn: parent
            text: "Forget"
            font.family: Theme.uiFont
            font.pixelSize: 11
            color: root.dark ? "#e0e0e0" : "#242424"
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
