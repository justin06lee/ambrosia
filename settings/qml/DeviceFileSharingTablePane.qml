// macOS 27.3 Device File Sharing documents table — pixel-matched to
// DeviceFileSharingViewController.nib (630×96 pt) in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 630
    implicitHeight: 96
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dark: Theme.dark
    property var items: []
    property int sortColumn: -1
    property bool sortAscending: true

    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#3e3e3e" : "#eaeaea"
    readonly property color headerRule: dark ? "#393939" : "#e5e5e5"
    readonly property color headerShadow: "#343434"
    readonly property color colSep: dark ? "#414141" : "#e5e5e5"
    readonly property color headerText: dark ? "#ffffff" : "#343434"
    readonly property color rowText: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder
    }

    // Header row (y=1..28)
    Item {
        x: 1
        y: 1
        width: parent.width - 2
        height: 27

        Text {
            x: 19
            y: 6
            width: 235
            height: 16
            text: "Name"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 262
            y: 6.5
            width: 1
            height: 15
            color: root.colSep
        }

        Text {
            x: 268
            y: 6
            width: 185
            height: 16
            text: "Size"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle {
            x: 458
            y: 6.5
            width: 1
            height: 15
            color: root.colSep
        }

        Text {
            x: 464
            y: 6
            width: 155
            height: 16
            text: "Date Modified"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
            color: root.headerText
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            x: 0; y: 0; width: 262; height: 27
            onClicked: {
                if (root.sortColumn === 0) root.sortAscending = !root.sortAscending
                else { root.sortColumn = 0; root.sortAscending = true }
            }
        }
        MouseArea {
            x: 263; y: 0; width: 195; height: 27
            onClicked: {
                if (root.sortColumn === 1) root.sortAscending = !root.sortAscending
                else { root.sortColumn = 1; root.sortAscending = true }
            }
        }
        MouseArea {
            x: 459; y: 0; width: parent.width - 459; height: 27
            onClicked: {
                if (root.sortColumn === 2) root.sortAscending = !root.sortAscending
                else { root.sortColumn = 2; root.sortAscending = true }
            }
        }
    }

    // Header bottom rule + Dark-only 0.5pt shadow
    Rectangle {
        x: 1
        y: 28
        width: parent.width - 2
        height: 1
        color: root.headerRule
    }
    Rectangle {
        visible: root.dark
        x: 1
        y: 29
        width: parent.width - 2
        height: 0.5
        color: root.headerShadow
    }

    // Optional file list rows
    ListView {
        x: 1
        y: 29.5
        width: parent.width - 2
        height: parent.height - 30.5
        clip: true
        model: root.items
        delegate: Item {
            required property var modelData
            width: ListView.view.width
            height: 22
            Text {
                x: 19; y: 3; width: 235; height: 16
                text: modelData.name || ""
                font.family: Theme.uiFont; font.pixelSize: 12; color: root.rowText
                elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 268; y: 3; width: 185; height: 16
                text: modelData.size || ""
                font.family: Theme.uiFont; font.pixelSize: 12; color: root.rowText
                elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
            }
            Text {
                x: 464; y: 3; width: 155; height: 16
                text: modelData.modified || ""
                font.family: Theme.uiFont; font.pixelSize: 12; color: root.rowText
                elide: Text.ElideRight; verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
