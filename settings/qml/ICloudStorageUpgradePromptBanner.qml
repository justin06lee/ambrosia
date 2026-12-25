// macOS 27.3 iCloud Storage upgrade prompt banner (Setup Assistant / iCloudStorageServicesUpsellView.nib, 643x361).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 643
    implicitHeight: 361
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property string message: "You will need to upgrade your iCloud Storage plan."

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#f6f6f6"
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: 324.5
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 14
        font.letterSpacing: Theme.trackingFor(14)
        font.weight: Font.Bold
        color: root.dark ? "#ffffff" : "#000000"
    }
}
