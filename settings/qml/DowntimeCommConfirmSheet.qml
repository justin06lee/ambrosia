// DowntimeCommConfirmSheet — macOS 26 ScreenTimeSettingsUI_STDowntimeCommunicationViewController_NSViewController-Egt-oH-91J-view-450x397
// Screen Time downtime communication sheet container with Cancel and Done actions.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 401
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 254; y: 357; width: 82; height: 24; radius: 6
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

    Rectangle {
        x: 348; y: 357; width: 82; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
