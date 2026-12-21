// DeviceHeaderActionBar — macOS 27.3 DeviceHeaderViewController.nib (890×78 pt)
// Device management header bar with device silhouette, Manage Storage…, Sync Settings…, Sync, and bottom hairline.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 890
    implicitHeight: 78
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property bool isDark: dark
    signal manageStorageRequested()
    signal syncSettingsRequested()
    signal syncRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#242222" : "#ffffff"
    }

    // Geometric device bezel + screen silhouette
    Rectangle {
        x: 22.5; y: 15; width: 33.5; height: 48; radius: 2
        color: root.isDark ? "#121010" : "#9f9f9f"

        Rectangle {
            x: 2; y: 4; width: 29.5; height: 40
            color: root.isDark ? "#242222" : "#ffffff"

            Rectangle {
                x: 1; y: 1; width: 27.5; height: 38
                color: root.isDark ? "#1d1b1b" : "#d6d6d6"
            }
        }
    }

    // Manage Storage... button
    Rectangle {
        x: 548; y: 27; width: 134; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Manage Storage..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.manageStorageRequested()
        }
    }

    // Sync Settings... button
    Rectangle {
        x: 690; y: 27; width: 118; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Sync Settings..."
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.syncSettingsRequested()
        }
    }

    // Sync button
    Rectangle {
        x: 816; y: 27; width: 54; height: 24; radius: 6
        color: root.isDark ? "#353333" : "#ebebeb"
        Text {
            anchors.centerIn: parent
            text: "Sync"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.isDark ? "#e0e0e0" : "#242424"
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.syncRequested()
        }
    }

    // Bottom divider hairline
    Rectangle {
        x: 0; y: 76.5; width: parent.width; height: 1
        color: root.isDark ? "#3f3d3d" : "#e5e5e5"
    }
}
