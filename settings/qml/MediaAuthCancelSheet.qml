// MediaAuthCancelSheet — macOS 26 MGYouTubeAuthenticationViewController-view-499x488
// Media sharing authentication sheet container with bottom-left Cancel button.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 499
    implicitHeight: 488
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal cancelled()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 20; y: 444; width: 71; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }
}
