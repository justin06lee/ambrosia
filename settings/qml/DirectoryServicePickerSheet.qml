// DirectoryServicePickerSheet.qml — macOS 27.3 Directory Services picker sheet
// Nib: TWAIN.framework/DSM-win-406x352 (406x352)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    property bool dark: Theme.dark
    implicitWidth: 406
    implicitHeight: 352
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property var items: []
    property int selectedIndex: -1
    signal cancelClicked()
    signal selectClicked(int index)

    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color btnFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color wellFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color cardFill: dark ? "#2d2c2c" : "#f9f9f9"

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
        x: 245.5; y: 308; width: 66; height: 24; radius: 7
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelClicked() }
    }

    // Select button
    Rectangle {
        x: 323.5; y: 308; width: 62.5; height: 24; radius: 7
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Select"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.ctrlInk
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; onClicked: root.selectClicked(root.selectedIndex) }
    }
}
