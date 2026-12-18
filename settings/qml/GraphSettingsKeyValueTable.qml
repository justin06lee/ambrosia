// macOS 26 GraphFoundation key-value settings table (GFSettingsView-view-300x100).
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 300
    implicitHeight: 100

    property bool isDark: Theme.dark
    property var rows: []
    property int selectedIndex: -1

    Rectangle {
        anchors.fill: parent
        color: root.isDark ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.isDark ? "#353535" : "#e5e5e5"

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
                Rectangle {
                    required property int modelData
                    x: modelData - 1
                    y: 6
                    width: 1
                    height: 16
                    color: root.isDark ? "#464646" : "#cbcbcb"
                }
            }
        }

        // Header divider
        Rectangle {
            x: 1
            y: 28
            width: 298
            height: 1
            color: root.isDark ? "#383838" : "#e5e5e5"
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
                              ? (root.isDark ? "#1e1e1e" : "#ffffff")
                              : (root.isDark ? "#292929" : "#f4f5f5"))

                    Rectangle {
                        visible: index === 0 && root.isDark && root.selectedIndex !== 0
                        x: 0
                        y: 0
                        width: 298
                        height: 0.5
                        color: "#2e2e2e"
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
                                   ? (root.isDark ? "#393939" : "#e5e5e5")
                                   : (root.isDark ? "#434343" : "#dbdcdc")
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
