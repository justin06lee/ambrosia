// MediaAuthCancelSheet — macOS 27.3 Golden Gate MGYouTubeAuthenticationViewController.nib (499x488)
// Media sharing authentication sheet container with bottom-left Cancel button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 499
    implicitHeight: 488
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal cancelled()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 20; y: 444; width: 71; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
