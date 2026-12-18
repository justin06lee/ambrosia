// macOS 26 System Settings ▸ Privacy & Security ▸ FileVault Enable Users view.
// Pixel-matched against macOS 26 FDERecovery-view-496x288 (496×288 pt) in Dark & Light.
import QtQuick
import Ambrosia 1.0

Item {
    id: root
    implicitWidth: 496
    implicitHeight: 288
    width: implicitWidth
    height: implicitHeight

    property var users: []
    property int selectedIndex: -1

    signal enableUserRequested(int index)

    readonly property bool dark: Theme.dark
    readonly property color bgColor: dark ? "#1e1e1e" : "#f6f6f6"
    readonly property color textColor: dark ? "#e5e5e5" : "#222222"
    readonly property color tblBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    Text {
        x: 8
        y: 20
        width: 478
        wrapMode: Text.WordWrap
        text: "Each user must type in their password before they will be able to unlock the disk."
        color: root.textColor
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: Font.Bold
        lineHeight: 1.14
    }

    // Striped user table (x:8 y:64 w:466 h:204, rowHeight: 38pt)
    Rectangle {
        id: tableBox
        x: 8
        y: 64
        width: 466
        height: 204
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
                    y: index * 38
                    width: parent.width
                    height: 38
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
                    height: 38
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
                        onClicked: {
                            root.selectedIndex = index
                            root.enableUserRequested(index)
                        }
                    }
                }
            }
        }
    }
}
