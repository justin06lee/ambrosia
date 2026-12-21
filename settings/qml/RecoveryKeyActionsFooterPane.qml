// RecoveryKeyActionsFooterPane — macOS 27.3 CDPiCloudPrefRecoveryKeyController-view-445x204
// iCloud recovery key preferences pane with Don't Have Key, Cancel, and Continue actions.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 445
    implicitHeight: 204
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    signal noKeyRequested()
    signal cancelled()
    signal continued()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 0; y: 180; width: 117; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Don\u2019t Have Key"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.noKeyRequested()
        }
    }

    Rectangle {
        x: 282.5; y: 180; width: 66; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 366.5; y: 180; width: 78.5; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Continue"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.dark ? "#e5e5e5" : "#303030"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
