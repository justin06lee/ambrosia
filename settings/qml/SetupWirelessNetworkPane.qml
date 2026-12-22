import QtQuick
import Ambrosia 1.0

// macOS 27.3 Setup Assistant.app SelectWirelessNetworkView.nib (265x245)
// Bordered wireless network picker list container for Setup Assistant.
Item {
    id: root
    implicitWidth: 265
    implicitHeight: 245
    width: implicitWidth
    height: implicitHeight

    property bool dark: Theme.dark
    property var networks: []
    property int selectedIndex: -1

    signal networkSelected(int index)

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color wellBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color wellBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color textPrimary: dark ? "#fbfbfb" : "#050505"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Rectangle {
        x: 0
        y: 5
        width: 265
        height: 220
        color: root.wellBg
        border.width: 1
        border.color: root.wellBorder
        clip: true

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            model: root.networks
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 24
                color: root.selectedIndex === index ? "#0a84ff" : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: root.selectedIndex === index ? "#ffffff" : root.textPrimary
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.networkSelected(index)
                    }
                }
            }
        }
    }
}
