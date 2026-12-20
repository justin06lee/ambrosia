// ColorSyncProfileTagsPane.qml — ColorSync ICC profile tag table and inspector split pane
// Nib: ColorSync Utility.app/CSProfile-win-500x500 (500x500)
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 500
    implicitHeight: 500
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var tags: []
    property int selectedIndex: -1

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color detailBg: dark ? "#242222" : "#ffffff"
    readonly property color headerLine: dark ? "#393939" : "#e5e5e5"
    readonly property color headerSub: "#343434"
    readonly property color headerSep: dark ? "#414141" : "#e5e5e5"
    readonly property color splitLine: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color labelText: dark ? "#e5e5e5" : "#262626"

    // Top tag table
    Rectangle { x: 0; y: 0; width: 500; height: 144; color: root.tableBg }
    Rectangle { x: 0; y: 27; width: 500; height: 1; color: root.headerLine }
    Rectangle { x: 0; y: 28; width: 500; height: 0.5; visible: root.dark; color: root.headerSub }

    // Column separators
    Rectangle { x: 47; y: 6; width: 1; height: 15; color: root.headerSep }
    Rectangle { x: 115; y: 6; width: 1; height: 15; color: root.headerSep }
    Rectangle { x: 182; y: 6; width: 1; height: 15; color: root.headerSep }
    Rectangle { x: 251; y: 6; width: 1; height: 15; color: root.headerSep }
    Rectangle { x: 455; y: 6; width: 1; height: 15; color: root.headerSep }

    // Column headers
    Text {
        x: 22; y: 7
        text: "#"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelText
    }
    Text {
        x: 53; y: 7
        text: "Tag"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelText
    }
    Text {
        x: 121; y: 7
        text: "Data"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelText
    }
    Text {
        x: 223; y: 7
        text: "Size"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelText
    }
    Text {
        x: 257; y: 7
        text: "Description"
        font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
        color: root.labelText
    }

    // Split divider + bottom inspector area
    Rectangle { x: 0; y: 144; width: 500; height: 1; color: root.splitLine }
    Rectangle { x: 0; y: 145; width: 500; height: 355; color: root.detailBg }
}
