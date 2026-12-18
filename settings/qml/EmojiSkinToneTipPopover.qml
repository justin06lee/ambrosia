// EmojiSkinToneTipPopover — macOS 26 CPKDiversityAlertView-view-290x371
// Character Picker emoji skin tone education tip with centered OK dismissal button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 290
    implicitHeight: 371
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal dismissed()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 107
        width: 240
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        text: "You can change the skin tone of certain emoji by clicking and holding the emoji."
        font.family: Theme.uiFont
        font.pixelSize: 12
        lineHeight: 15
        lineHeightMode: Text.FixedHeight
        color: root.isDark ? "#d1d1d1" : "#3e3e3e"
    }

    Rectangle {
        x: 109; y: 238.5; width: 72; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "OK"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.dismissed()
        }
    }
}
