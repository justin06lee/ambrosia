// macOS 27.3 Software Update required banner view (Setup Assistant.app/SoftwareUpdateViewController, 422x108).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 422
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight

    property bool isDark: Theme.dark
    property alias dark: root.isDark
    property string message: "A software update is required for your Mac."
    property string secondaryActionLabel: "Update Later"
    signal updateLaterRequested()

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        x: 2
        y: 4
        width: parent.width - 4
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#fbfbfb" : "#050505"
        renderType: Text.NativeRendering
    }

    Text {
        x: 1
        y: 92
        text: root.secondaryActionLabel
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.variableAxes: ({ opsz: 13 })
        color: root.isDark ? "#e5e5e5" : "#303030"
        renderType: Text.NativeRendering

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: root.updateLaterRequested()
        }
    }
}
