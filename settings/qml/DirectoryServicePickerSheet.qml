// DirectoryServicePickerSheet.qml — macOS 26 Directory Services picker sheet
// Nib: DirectoryService.framework/DSM-win-406x352 (406x352)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 406
    implicitHeight: 352
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property var items: []
    property int selectedIndex: -1
    signal cancelClicked()
    signal selectClicked(int index)

    readonly property color ctrlInk: Theme.dark ? "#e1e1e1" : "#202020"
    readonly property color btnFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color wellFill: Theme.dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: Theme.dark ? "#353535" : "#e5e5e5"
    readonly property color cardFill: Theme.dark ? "#252525" : "#eeeeee"

    // Upper directory service list well
    Rectangle {
        x: 20; y: 20; width: 366; height: 140
        color: root.wellFill
        border.width: 1
        border.color: root.wellBorder
    }

    // Lower details rounded group card + inner detail well
    Rectangle {
        x: 20; y: 168; width: 366; height: 120; radius: 12
        color: root.cardFill

        Rectangle {
            x: 16; y: 12; width: 334; height: 96
            color: root.wellFill
        }
    }

    // Cancel button
    Rectangle {
        x: 245.5; y: 308; width: 66; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    // Select button
    Rectangle {
        x: 323.5; y: 308; width: 62.5; height: 24; radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Select"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectClicked(root.selectedIndex) }
    }
}
