// macOS 27.3 VoiceOver Utility ▸ Reorder Items sheet.
// Pixel-matched against macOS 27.3 ReorderableTableSheet.nib (371×279 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 371
    implicitHeight: 279
    width: implicitWidth
    height: implicitHeight

    property var items: []
    property int selectedIndex: -1

    signal canceled()
    signal accepted()

    property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textColor: dark ? "#fafafa" : "#060606"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color tblBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 20
        width: 332
        wrapMode: Text.WordWrap
        text: "Select a checkbox to enable or disable an item.\nTo reorder the items, use ⌘↑ and ⌘↓."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 1.15
    }

    // Item Order table (x:20 y:65 w:331 h:160)
    Rectangle {
        x: 20
        y: 65
        width: 331
        height: 160
        color: root.tblFill
        border.color: root.tblBorder
        border.width: 1

        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.hdrLine
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dark ? "#323232" : "#e8e8e8"
        }

        Text {
            x: 11.5
            y: 8.5
            text: "Item Order"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.items
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex ? Theme.accent.bg : "transparent"
                Text {
                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.label || ""
                    color: index === root.selectedIndex ? "#ffffff" : root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.selectedIndex = index
                }
            }
        }
    }

    // Cancel (x:207 y:236 w:66 h:24)
    Rectangle {
        x: 207
        y: 236
        width: 66
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // OK (x:285 y:236 w:66 h:24)
    Rectangle {
        x: 285
        y: 236
        width: 66
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.accepted()
        }
    }
}
