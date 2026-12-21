// SafariStartImportCard.qml — macOS 27.3 Safari Start Page Import Browser Data card
// Nib: Safari.framework/StartPageFeatureAvailabilityImportBrowserDataCollectionViewItem-view-692x394 (692x394)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 692
    implicitHeight: 394
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    signal importSettingsClicked()
    signal notNowClicked()

    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color linkInk: dark ? "#419cff" : "#0168da"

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
