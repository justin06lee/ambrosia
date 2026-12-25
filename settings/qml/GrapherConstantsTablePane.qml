// macOS 27.3 Grapher Definition Info Constants table tab pane (DefinitionInfo.nib, 362×204).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 362
    implicitHeight: 204

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var constantsList: []
    property int selectedIndex: -1
    signal constantSelected(int index)

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
    }

    Rectangle {
        x: 11; y: 6; width: 340; height: 188
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#3e3e3e" : "#eaeaea"

        Item {
            x: 1; y: 1; width: parent.width - 2; height: 27

            Text {
                x: 19.5; anchors.verticalCenter: parent.verticalCenter
                text: "Name"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.isDark ? "#ffffff" : "#343434"
                renderType: Text.NativeRendering
            }
            Rectangle { x: 73; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#444444" : "#e5e5e5" }

            Text {
                x: 79; anchors.verticalCenter: parent.verticalCenter
                text: "Value"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.isDark ? "#ffffff" : "#343434"
                renderType: Text.NativeRendering
            }
            Rectangle { x: 163; y: 6; width: 1; height: 16; radius: 0.5; color: root.isDark ? "#444444" : "#e5e5e5" }

            Text {
                x: 169.5; anchors.verticalCenter: parent.verticalCenter
                text: "Description"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium; font.variableAxes: ({ opsz: 11 })
                color: root.isDark ? "#ffffff" : "#343434"
                renderType: Text.NativeRendering
            }
        }

        Rectangle {
            x: 1; y: 28; width: parent.width - 2; height: 1
            color: root.isDark ? "#393939" : "#e5e5e5"
        }

        Rectangle {
            x: 1; y: 29; width: parent.width - 2; height: 0.5
            color: root.isDark ? "#343434" : "#e8e8e8"
        }

        ListView {
            x: 1; y: 30; width: parent.width - 2; height: parent.height - 31
            clip: true
            model: root.constantsList
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: root.selectedIndex === index ? Theme.accent.bg : "transparent"

                Text {
                    x: 19.5; width: 50; anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.name || ""
                    font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                    renderType: Text.NativeRendering
                }
                Text {
                    x: 79; width: 80; anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.value || ""
                    font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                    renderType: Text.NativeRendering
                }
                Text {
                    x: 169.5; width: parent.width - 176; anchors.verticalCenter: parent.verticalCenter
                    elide: Text.ElideRight
                    text: modelData.description || ""
                    font.family: Theme.uiFont; font.pixelSize: 11; font.variableAxes: ({ opsz: 11 })
                    color: root.selectedIndex === index ? "#ffffff" : (root.isDark ? "#e3e3e3" : "#262626")
                    renderType: Text.NativeRendering
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.constantSelected(index)
                    }
                }
            }
        }
    }
}
