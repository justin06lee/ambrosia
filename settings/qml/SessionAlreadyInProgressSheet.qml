import QtQuick
import Ambrosia 1.0

// macOS 27.3 loginwindow.app AlreadyInProgress.nib (481x118)
// Alert shown when a logout, restart, or shutdown action is already in progress.
Item {
    id: root
    implicitWidth: 481
    implicitHeight: 118
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property string messageText: "<< Do not localize >> This is place holder text for the title text for the Already in Progress UI."
    property string okText: "OK"

    signal accepted()

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"
    readonly property color buttonFill: dark ? "#353333" : "#ebebeb"
    readonly property color buttonPressed: dark ? "#464444" : "#dcdcdc"
    readonly property color buttonText: dark ? "#e5e5e5" : "#2c2c2c"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 90
        y: 20
        width: 373
        height: 34
        text: root.messageText
        color: root.textPrimary
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        wrapMode: Text.WordWrap
        lineHeight: 16
        lineHeightMode: Text.FixedHeight
    }

    Rectangle {
        x: 373
        y: 74
        width: 88
        height: 24
        radius: 6
        color: okMa.pressed ? root.buttonPressed : root.buttonFill

        Text {
            anchors.centerIn: parent
            text: root.okText
            color: root.buttonText
            font.family: Theme.uiFont
            font.pixelSize: 13
        }

        MouseArea {
            id: okMa
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
