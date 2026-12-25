// macOS 27.3 AirPort Utility Device Not Found popover (AUMIAPopupViewController.nib 300×102 pt).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 300
    implicitHeight: root.messageText.length > 0 ? 130 : 102
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property string titleText: "Device Not Found"
    property string messageText: ""
    signal forgetClicked()

    Text {
        x: 18; y: 20; width: 264; height: 16
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: root.titleText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        font.variableAxes: ({ opsz: 13 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    Text {
        visible: root.messageText.length > 0
        x: 18; y: 44; width: 264; height: 42
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: root.messageText
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.variableAxes: ({ opsz: 11 })
        color: root.dark ? "#ffffff" : "#000000"
        renderType: Text.NativeRendering
    }

    // Recessed Forget button: x=126.5..173.5 (w=47), y=66..82 (h=16), r=4
    Rectangle {
        id: forgetBtn
        x: 126.5
        y: root.messageText.length > 0 ? 94 : 66
        width: 47
        height: 16
        radius: 4
        color: forgetMa.pressed
            ? (root.dark ? "#292929" : "#e5e5e5")
            : (root.dark ? "#1e1e1e" : "#f6f6f6")
        border.width: 1
        border.color: root.dark ? "#292929" : "#e9e9e9"

        Text {
            anchors.centerIn: parent
            text: "Forget"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ opsz: 11 })
            color: root.dark ? "#c7c7c7" : "#323232"
            renderType: Text.NativeRendering
        }

        MouseArea {
            id: forgetMa
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.forgetClicked()
        }
    }
}
