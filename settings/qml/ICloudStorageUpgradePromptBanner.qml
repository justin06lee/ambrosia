// macOS 26 iCloud Storage upgrade prompt banner (iCloudStorageServicesUpsellView-view-643x361).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 643
    implicitHeight: 361

    property bool isDark: Theme.dark
    property string message: "You will need to upgrade your iCloud Storage plan."

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 325.5
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        color: root.isDark ? "#ffffff" : "#000000"
        renderType: Text.QtRendering
    }
}
