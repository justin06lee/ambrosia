import QtQuick
import Ambrosia

// Directory Utility Add Directory Domains sheet (AddNodes, 482x369).
// Pixel-matched against macOS 26 Directory Utility.app (AddNodes.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 482
    implicitHeight: 369
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var domains: []
    property int selectedIndex: -1

    signal cancelled()
    signal addClicked(int selectedIndex)

    readonly property color labelText: dark ? "#ffffff" : "#000000"
    readonly property color tableBase: dark ? "#1e1e1e" : "#ffffff"
    readonly property color tableAlt: dark ? "#292929" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color headerBottom: dark ? "#383838" : "#e5e5e5"
    readonly property color btnFill: dark ? "#303030" : "#e3e3e3"
    readonly property color btnText: dark ? "#dfdfdf" : "#232323"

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
                color: root.labelText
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
                visible: root.dark
                x: 0
                y: 0
                width: 440
                height: 0.5
                color: "#2e2e2e"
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
                    color: root.selectedIndex === index ? Theme.accent : "transparent"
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
