// macOS 26 System Settings ▸ Network ▸ Manage Virtual Interfaces ▸ New Bridge sheet.
// Pixel-matched against macOS 26 ANPActionDialogs-view-410x250 (410×254 pt) in Dark & Light.
import QtQuick
import QtQuick.Controls
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 410
    implicitHeight: 254
    width: implicitWidth
    height: implicitHeight

    property string bridgeName: ""
    property var interfaces: []

    signal canceled()
    signal created(string name, var selectedInterfaces)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color fieldFill: dark ? "#161616" : "#ffffff"
    readonly property color fieldBorder: dark ? "#333333" : "#d1d1d1"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tblFill: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrVLine: dark ? "#424242" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 20
        y: 23
        text: "Bridge Name:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    Rectangle {
        x: 106.5
        y: 19
        width: 284.5
        height: 24
        radius: 6
        color: root.fieldFill
        border.color: root.fieldBorder
        border.width: 1

        TextInput {
            id: nameInput
            anchors.fill: parent
            anchors.leftMargin: 7
            anchors.rightMargin: 7
            verticalAlignment: TextInput.AlignVCenter
            text: root.bridgeName
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
            clip: true
            onTextEdited: root.bridgeName = text
        }
    }

    Text {
        x: 20
        y: 51
        text: "Check the interfaces to include in this bridge:"
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
    }

    // Interfaces table (x:19 y:74 w:371 h:120)
    Rectangle {
        id: tableBox
        x: 19
        y: 74
        width: 371
        height: 120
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
            visible: root.dark
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: "#2e2e2e"
        }

        // Vertical column dividers at table-relative x = 73 (abs 92) and x = 340 (abs 359)
        Rectangle {
            x: 73
            y: 7.5
            width: 1
            height: 14.5
            color: root.hdrVLine
        }
        Rectangle {
            x: 340
            y: 7.5
            width: 1
            height: 14.5
            color: root.hdrVLine
        }

        Text {
            x: 21
            y: 8.5
            text: "Include"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        Text {
            x: 79.5
            y: 8.5
            text: "Interfaces"
            color: root.textColor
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
            model: root.interfaces
            delegate: Item {
                required property var modelData
                required property int index
                width: ListView.view.width
                height: 20
                Text {
                    x: 78
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.name || ""
                    color: root.textColor
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                }
            }
        }
    }

    // Cancel button (x:239 y:209 w:70 h:24)
    Rectangle {
        x: 239
        y: 209
        width: 70
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.canceled()
        }
    }

    // Create button (x:321 y:209 w:69 h:24)
    Rectangle {
        x: 321
        y: 209
        width: 69
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Create"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.created(root.bridgeName, root.interfaces)
        }
    }
}
