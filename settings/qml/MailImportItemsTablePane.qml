import QtQuick
import Ambrosia

// macOS 27.3 Golden Gate Mail — Import Assistant > Items to import table pane (323×219)
Rectangle {
    id: root

    property bool dark: Theme.dark
    property alias dk: root.dark
    property var importItems: []
    property int selectedIndex: -1

    signal itemSelected(int index)
    signal itemToggled(int index, bool checked)

    implicitWidth: 323
    implicitHeight: 219
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#ffffff"

    Rectangle {
        x: 33
        y: 20
        width: 257
        height: 179
        color: root.dk ? "#1e1e1e" : "#ffffff"
        border.width: 1
        border.color: root.dk ? "#353535" : "#e5e5e5"

        // Table header (28pt)
        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: 27

            // Check column dot (global 53.5, 34 -> local 19.5, 13)
            Rectangle {
                x: 19.5
                y: 13
                width: 3
                height: 3
                radius: 1.5
                color: root.dk ? "#fbfbfb" : "#050505"
            }

            // Column divider 1 (global x=71 -> local 37)
            Rectangle {
                x: 37
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dk ? "#424242" : "#e5e5e5"
            }

            Text {
                x: 43.5
                y: 7.5
                text: qsTr("Items to import")
                color: root.dk ? "#fbfbfb" : "#050505"
                font.family: Theme.uiFont
                font.pixelSize: 11
                font.weight: Font.Normal
                font.letterSpacing: Theme.trackingFor(11)
            }

            // Column divider 2 (global x=259 -> local 225)
            Rectangle {
                x: 225
                y: 6
                width: 1
                height: 16
                radius: 0.5
                color: root.dk ? "#424242" : "#e5e5e5"
            }
        }

        // Header bottom rule (global y=48..49)
        Rectangle {
            x: 1
            y: 28
            width: parent.width - 2
            height: 1
            color: root.dk ? "#383838" : "#e5e5e5"
        }
        Rectangle {
            x: 1
            y: 29
            width: parent.width - 2
            height: 0.5
            color: root.dk ? "#2e2e2e" : "#e5e5e5"
        }

        ListView {
            x: 1
            y: 29
            width: parent.width - 2
            height: parent.height - 30
            clip: true
            model: root.importItems
            delegate: Rectangle {
                required property int index
                required property var modelData
                width: ListView.view.width
                height: 20
                color: index === root.selectedIndex
                    ? Theme.accent.bg
                    : "transparent"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 44
                    anchors.verticalCenter: parent.verticalCenter
                    text: typeof modelData === "string" ? modelData : (modelData.name || "")
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#dfdfdf" : "#262626")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.letterSpacing: Theme.trackingFor(12)
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.itemSelected(index)
                    }
                }
            }
        }
    }
}
