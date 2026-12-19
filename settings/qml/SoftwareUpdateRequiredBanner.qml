// macOS 26 Software Update required banner view (SoftwareUpdateViewController-view-422x108).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 422
    implicitHeight: 108

    property bool isDark: Theme.dark
    property string message: "A software update is required for your Mac."
    property string secondaryActionLabel: "Update Later"
    signal updateLaterRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 2
        y: 5
        width: parent.width - 4
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.isDark ? "#dfdfdf" : "#000000"
        renderType: Text.QtRendering
    }

    Text {
        x: 1
        y: 93
        text: root.secondaryActionLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.isDark ? "#dfdfdf" : "#262626"
        renderType: Text.QtRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.updateLaterRequested()
        }
    }
}
