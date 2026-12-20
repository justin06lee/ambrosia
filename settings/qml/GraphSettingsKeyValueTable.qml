// macOS 27.3 GraphFoundation key-value settings table (GFSettingsView.nib, 300×100).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 100

    property bool dark: Theme.dark
    property alias isDark: root.dark
    property var rows: []
    property int selectedIndex: -1

    Rectangle {
        anchors.fill: parent
        color: root.dark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dark ? "#3e3e3e" : "#eaeaea"

        // Header
        Item {
            x: 1
            y: 1
            width: 298
            height: 27

            Text {
                x: 10
                y: 6.5
                text: "Setting"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }

            Text {
                x: 63
                y: 6.5
                text: "Value"
                font.family: Theme.uiFont
                font.pixelSize: 12
                font.weight: Font.Normal
                color: root.isDark ? "#fafafa" : "#060606"
                renderType: Text.QtRendering
            }

            Repeater {
                model: [58, 111, 124, 137, 150, 167]
                Item {
                    required property int modelData
                    x: modelData - 1
                    y: 0
                    width: 1
                    height: 27
                    Rectangle {
                        anchors.fill: parent
                        color: root.dark ? "#252525" : "#eaeaea"
                    }
                    Rectangle {
                        x: 0; y: 6; width: 1; height: 16
                        color: root.dark ? "#474747" : "#d0d0d0"
                    }
                }
            }
        }

        // Header divider
        Rectangle {
            x: 1
            y: 28
            width: 298
            height: 1
            color: root.dark ? "#393939" : "#e5e5e5"
        }

        // Zebra body + column gridlines
        Item {
            x: 1
            y: 29
            width: 298
            height: 70
            clip: true

            Repeater {
                model: 5
                Rectangle {
                    id: rowRect
                    required property int index
                    x: 0
                    y: index * 16
                    width: 298
                    height: 16
                    color: (root.selectedIndex === index && index < root.rows.length)
                           ? "#0a84ff"
                           : (index % 2 === 0
                              ? (root.dark ? "#1e1e1e" : "#ffffff")
                              : (root.dark ? "#2d2d2d" : "#f4f5f5"))

                    Rectangle {
                        visible: index === 0 && root.dark && root.selectedIndex !== 0
                        x: 0
                        y: 0
                        width: 298
                        height: 0.5
                        color: "#343434"
                    }

                    Repeater {
                        model: [58, 111, 124, 137, 150, 167]
                        Rectangle {
                            required property int modelData
                            x: modelData - 1
                            y: 0
                            width: 1
                            height: 16
                            color: rowRect.index % 2 === 0
                                   ? (root.dark ? "#424242" : "#eaeaea")
                                   : (root.dark ? "#4e4e4e" : "#dfe0e0")
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: index < root.rows.length
                        onClicked: root.selectedIndex = index
                    }
                }
            }
        }
    }
}
