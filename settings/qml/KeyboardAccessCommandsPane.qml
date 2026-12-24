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
    color: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        x: 20
        y: 20
        width: 211
        height: 150
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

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
                    ? Theme.accent.bg
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#fbfbfb" : "#050505")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.variableAxes: ({ opsz: 12 })
                    renderType: Text.NativeRendering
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
        color: root.dark ? "#363636" : "#efefef"

        Text {
            anchors.centerIn: parent
            text: qsTr("Restore Defaults")
            color: root.dark ? "#e0e0e0" : "#242424"
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.variableAxes: ({ opsz: 13 })
            renderType: Text.NativeRendering
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.restoreDefaultsClicked()
        }
    }
}
