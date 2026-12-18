// RecoveryKeyActionsFooterPane — macOS 26 CDPiCloudPrefRecoveryKeyController-view-445x204
// iCloud recovery key preferences pane with Don't Have Key, Cancel, and Continue actions.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 445
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    signal noKeyRequested()
    signal cancelled()
    signal continued()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Rectangle {
        x: 0; y: 180; width: 117; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Don\u2019t Have Key"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.noKeyRequested()
        }
    }

    Rectangle {
        x: 282.5; y: 180; width: 66; height: 24; radius: 6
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
        x: 366.5; y: 180; width: 78.5; height: 24; radius: 6
        color: root.isDark ? "#303030" : "#e3e3e3"
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#dfdfdf" : "#232323"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
