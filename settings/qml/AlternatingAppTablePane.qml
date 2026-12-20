// macOS 27.3 Golden Gate Alternating-Row Application Table pane (AppTable-view-331x254).
import QtQuick
import Ambrosia

Rectangle {
    id: root
    implicitWidth: 331
    implicitHeight: 254
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"
    border.width: 0.5
    border.color: dark ? "#3e3e3e" : "#eaeaea"

    property bool dark: Theme.dark
    property var items: []
    property int selectedIndex: -1
    signal rowSelected(int index)

    Rectangle {
        x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1
        color: "transparent"
        border.width: 0.5
        border.color: root.dark ? "#3a3a3a" : "#ededed"
    }

    Item {
        x: 1
        y: 1
        width: parent.width - 2
        height: parent.height - 2
        clip: true

        // Alternating 42pt macOS zebra stripes
        Repeater {
            model: Math.ceil(parent.height / 42)
            Rectangle {
                x: 0
                y: index * 42
                width: parent.width
                height: 42
                color: index === root.selectedIndex
                    ? (root.dark ? "#2a4f8a" : "#0063e1")
                    : (index % 2 === 0
                        ? (root.dark ? "#1e1e1e" : "#ffffff")
                        : (root.dark ? "#2d2d2d" : "#f4f5f5"))

                Text {
                    visible: index < root.items.length
                    x: 12
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 24
                    elide: Text.ElideRight
                    text: index < root.items.length ? String(root.items[index]) : ""
                    font.family: Theme.uiFont
                    font.pixelSize: 13
                    color: index === root.selectedIndex
                        ? "#ffffff"
                        : (root.dark ? "#e6e6e6" : "#1d1d1d")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: index < root.items.length
                    onClicked: {
                        root.selectedIndex = index
                        root.rowSelected(index)
                    }
                }
            }
        }
    }
}
