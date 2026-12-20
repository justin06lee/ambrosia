import QtQuick
import Ambrosia

// Optical Disc Burn missing device prompt (devicePrompt.nib, 403x138pt).
// Measured against macOS 27.3 Golden Gate Burn A Disc devicePrompt in Dark and Light modes.
Item {
    id: root
    implicitWidth: 403
    implicitHeight: 138
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string promptText: "The device you selected cannot be found,\nplease choose another device:"

    signal cancelRequested()
    signal okRequested()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color primaryText: dark ? "#e5e5e5" : "#242424"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color btnPress: dark ? "#4a4949" : "#d6d6d6"
    readonly property color btnText: dark ? "#e5e5e5" : "#242424"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 103
        y: 15
        width: 282
        text: root.promptText
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
        color: root.primaryText
    }

    Rectangle {
        x: 231
        y: 95
        width: 70
        height: 24
        radius: 6
        color: cancelMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: cancelMa
            anchors.fill: parent
            onClicked: root.cancelRequested()
        }
    }

    Rectangle {
        x: 313
        y: 95
        width: 70
        height: 24
        radius: 6
        color: okMa.pressed ? root.btnPress : root.btnFill

        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.okRequested()
        }
    }
}
