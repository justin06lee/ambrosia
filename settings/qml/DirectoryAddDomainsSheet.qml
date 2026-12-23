import QtQuick
import Ambrosia

// Directory Utility Add Directory Domains sheet (AddNodes.nib, 482×369 pt).
// Pixel-matched against macOS 27.3 Directory Utility.app (AddNodes.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 482
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property var domains: []
    property int selectedIndex: -1

    signal cancelled()
    signal addClicked(int selectedIndex)

    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color headerText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerBottom: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSub: dark ? "#323232" : "#e8e8e8"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    Rectangle {
        x: 20
        y: 20
        width: 442
        height: 285
        color: root.tableBase
        border.width: 1
        border.color: root.tableBorder

        // Table header (27pt + 1pt bottom line)
        Item {
            x: 1
            y: 1
            width: 440
            height: 27

            Text {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: "Available Directory Domains"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Medium
                color: root.headerText
            }
        }
        Rectangle {
            x: 1
            y: 28
            width: 440
            height: 1
            color: root.headerBottom
        }

        Item {
            x: 1
            y: 29
            width: 440
            height: 255
            clip: true

            // Striped background rows (18pt pitch)
            Repeater {
                model: 15
                Rectangle {
                    required property int index
                    x: 0
                    y: index * 18
                    width: 440
                    height: 18
                    color: (index % 2 === 1) ? root.tableAlt : root.tableBase
                }
            }

            Rectangle {
                x: 0
                y: 0
                width: 440
                height: 0.5
                color: root.headerSub
            }

            ListView {
                anchors.fill: parent
                clip: true
                model: root.domains
                delegate: Rectangle {
                    required property int index
                    required property var modelData
                    width: ListView.view.width
                    height: 18
                    color: root.selectedIndex === index ? Theme.accent.bg : "transparent"
                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: String(modelData)
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: root.selectedIndex === index ? "#ffffff" : root.labelText
                    }
                    MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
                }
            }
        }
    }

    Rectangle {
        x: 306
        y: 325
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.cancelled() }
    }

    Rectangle {
        x: 390
        y: 325
        width: 72
        height: 24
        radius: 6
        color: root.btnFill

        Text {
            anchors.centerIn: parent
            text: "Add"
            font.family: Theme.uiFont
            font.pixelSize: 13
            color: root.btnText
        }
        MouseArea { anchors.fill: parent; onClicked: root.addClicked(root.selectedIndex) }
    }
}
