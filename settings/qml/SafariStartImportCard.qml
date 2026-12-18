// SafariStartImportCard.qml — macOS 26 Safari Start Page Import Browser Data card
// Nib: Safari.framework/StartPageFeatureAvailabilityImportBrowserDataCollectionViewItem-view-692x394 (692x394)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 692
    implicitHeight: 394
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    signal importSettingsClicked()
    signal notNowClicked()

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color linkInk: Theme.dark ? "#419cff" : "#0068da"

    Rectangle {
        x: 285.5; y: 318; width: 121.5; height: 28; radius: 14
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Import Settings"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            color: root.ctrlInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.importSettingsClicked()
        }
    }

    Text {
        x: 313.5; y: 358; width: 65; height: 16
        text: "Not Now"
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        color: root.linkInk
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        MouseArea {
            anchors.fill: parent
            onClicked: root.notNowClicked()
        }
    }
}
