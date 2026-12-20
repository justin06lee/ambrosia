import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Accessibility — Full Keyboard Access > Commands tab (251×234)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var commands: []
    property int selectedIndex: -1

    signal commandSelected(int index)
    signal restoreDefaultsClicked()

    implicitWidth: 251
    implicitHeight: 234
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    Rectangle {
        x: 20
        y: 20
        width: 211
        height: 150
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3a3a3a" : "#e9e9e9"

        ListView {
            anchors.fill: parent
            anchors.margins: 1
            clip: true
            model: root.commands
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 22
                color: index === root.selectedIndex
                    ? (root.dk ? "#0a58ca" : "#0064e1")
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.commandSelected(index)
                    }
                }
            }
        }
    }

    // Restore Defaults button (106.5, 190, 124.5×24, r=6)
    Rectangle {
        x: 106.5
        y: 190
        width: 124.5
        height: 24
        radius: 6
        color: root.dark ? "#3b3a3a" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Restore Defaults")
            color: root.dark ? "#e5e5e5" : "#303030"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
            renderType: Text.QtRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.restoreDefaultsClicked()
        }
    }
}
