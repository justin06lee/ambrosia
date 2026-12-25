// DowntimeCommConfirmSheet — macOS 27.3 ScreenTimeSettingsUI_STDowntimeCommunicationViewController_NSViewController-Egt-oH-91J-view-450x401
// Screen Time downtime communication sheet container with Cancel and Done actions.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 450
    implicitHeight: 397
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    readonly property bool isDark: dark
    signal cancelled()
    signal accepted()

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#242222" : "#ffffff"
    }

    Rectangle {
        x: 254; y: 353; width: 82; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    Rectangle {
        x: 348; y: 353; width: 82; height: 24; radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"
        Text {
            anchors.centerIn: parent
            text: "Done"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            color: root.dark ? "#e5e5e5" : "#262626"
            renderType: Text.NativeRendering
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
