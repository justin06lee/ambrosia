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
    signal addRequested(int index)

    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color stripeBg: dark ? "#2c2c2c" : "#f4f5f5"
    readonly property color tableBorder: dark ? "#3a3a3a" : "#e8e8e8"
    readonly property color headerRule: dark ? "#3d3d3d" : "#e5e5e5"
    readonly property color headerSub: dark ? "#323232" : "#e8e8e8"
    readonly property color headerText: dark ? "#ffffff" : "#2c2c2c"
    readonly property color labelText: dark ? "#fbfbfb" : "#050505"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"

    // Available Directory Domains table box (20, 20, 442x285)
    Rectangle {
        x: 20
        y: 20
        width: 442
        height: 285
        color: root.tableBg
        border.width: 1
        border.color: root.tableBorder

        // Header bottom rule
        Rectangle {
            x: 1
            y: 28
            width: 440
            height: 1
            color: root.headerRule
        }
        Rectangle {
            x: 1
            y: 29
            width: 440
            height: 0.5
            z: 2
            color: root.headerSub
        }

        Text {
            x: 10.5
            y: 8
            text: "Available Directory Domains"
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: root.headerText
        }

        // Alternating row stripes (every 18pt starting at y=47 inside box -> y=67 in window)
        Item {
            x: 1
            y: 29
            width: 440
            height: 255
            clip: true

            Repeater {
                model: 14
                Rectangle {
                    visible: index % 2 === 1
                    x: 0
                    y: index * 18
                    width: 440
                    height: 18
                    color: root.stripeBg
                }
            }

            ListView {
                anchors.fill: parent
                model: root.domains
                delegate: Rectangle {
                    width: 440
                    height: 18
                    color: index === root.selectedIndex ? Theme.accent.bg : "transparent"

                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: index === root.selectedIndex ? "#ffffff" : root.labelText
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }

    // Cancel button (306, 325, 72x24)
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
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Add button (390, 325, 72x24)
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
            font.weight: Font.Medium
            color: root.btnText
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.addRequested(root.selectedIndex)
        }
    }
}
