// macOS 26 Grapher Definition Info Functions table tab pane (DefinitionInfo-Functions_t0i1-362x208).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 208

    property bool isDark: Theme.dark
    property var functionsList: []
    property int selectedIndex: -1
    signal functionSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 11; y: 6; width: 340; height: 192
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 19.5; anchors.verticalCenter: parent.verticalCenter
                text: "Name"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
            Rectangle { x: 149; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#414141" : "#e5e5e5" }

            Text {
                x: 155.5; anchors.verticalCenter: parent.verticalCenter
                text: "Description"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.isDark ? "#e3e3e3" : "#262626"
                renderType: Text.QtRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.isDark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            visible: root.isDark
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: "#343434"
        }

        ListView {
            x: 1; y: 30; width: parent.width - 2; height: parent.height - 31
            clip: true
            model: root.functionsList
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index ? Theme.accent : "transparent"

                Text {
                    x: 19.5; width: 126; anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.name || ""
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                    renderType: Text.QtRendering
                }
                Text {
                    x: 155.5; width: parent.width - 162; anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.description || ""
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                    renderType: Text.QtRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.functionSelected(index)
                    }
                }
            }
        }
    }
}
