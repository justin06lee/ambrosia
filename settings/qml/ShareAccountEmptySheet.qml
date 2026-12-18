// ShareAccountEmptySheet.qml — macOS 26 ShareKit unconfigured account sheet
// Nib: ShareKit.framework/NSSharingAccountConfigurationViewController-view-328x163 (328x166)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 328
    implicitHeight: 166
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string message: "No account is configured"
    signal cancelClicked()
    signal addAccountClicked()

    readonly property color labelInk: Theme.dark ? "#ffffff" : "#000000"
    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"

    Text {
        x: 10; y: 86; width: 308; height: 20
        text: root.message
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.labelInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignTop
    }

    Rectangle {
        x: 133.5; y: 132; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelClicked()
        }
    }

    Rectangle {
        x: 205.5; y: 132; width: 112.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Add Account\u2026"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.addAccountClicked()
        }
    }
}
