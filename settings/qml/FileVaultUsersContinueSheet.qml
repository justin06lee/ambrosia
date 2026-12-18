// macOS 26 System Settings ▸ Privacy & Security ▸ FileVault Enable Users sheet.
// Pixel-matched against macOS 26 SecurityPref-win-494x361 (494×361 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 494
    implicitHeight: 361
    width: implicitWidth
    height: implicitHeight

    property var users: []
    property int selectedIndex: -1

    signal canceled()
    signal continued()

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 19
        y: 20
        width: 454
        wrapMode: Text.WordWrap
        text: "Each user must type in their password before they will be able to unlock the disk."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Medium
        lineHeight: 1.15
    }

    // Striped user table (x:20 y:64 w:454 h:237, rowHeight: 40pt)
    Rectangle {
        x: 20
        y: 64
        width: 454
        height: 237
        color: root.rowEven
        border.color: root.tblBorder
        border.width: 1

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: 6
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 40
                    width: parent.width
                    height: 40
                    color: index % 2 === 1 ? root.rowOdd : root.rowEven
                }
            }

            ListView {
                anchors.fill: parent
                model: root.users
                delegate: Rectangle {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    height: 40
                    color: index === root.selectedIndex ? Theme.accent : "transparent"
                    Text {
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData.name || ""
                        color: index === root.selectedIndex ? "#ffffff" : root.textColor
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                    }
                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Cancel (x:305 y:318 w:78.5 h:24)
    Rectangle {
        x: 305
        y: 318
        width: 78.5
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

    // Continue (x:395.5 y:318 w:78.5 h:24)
    Rectangle {
        x: 395.5
        y: 318
        width: 78.5
        height: 24
        radius: 6
        color: root.btnFill
        Text {
            anchors.centerIn: parent
            text: "Continue"
            color: root.textColor
            font.family: Theme.uiFont
            font.pixelSize: 13
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.continued()
        }
    }
}
