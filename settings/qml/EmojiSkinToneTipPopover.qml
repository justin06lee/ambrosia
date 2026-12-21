// EmojiSkinToneTipPopover — macOS 27.3 CPKDiversityAlertView-view-290x371
// Character Picker emoji skin tone education tip with centered OK dismissal button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 371
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal dismissed()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 106.5
        width: 240
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "You can change the skin tone of certain emoji by clicking and holding the emoji."
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.dark ? "#dad9d9" : "#515151"
    }

    Rectangle {
        x: 109; y: 238.5; width: 72; height: 24; radius: 6
        color: root.dark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.dismissed()
        }
    }
}
