import QtQuick
import Ambrosia

// ColorSync Utility Numbers Tag table pane (NumsTag-view-240x190, 240x190).
// Pixel-matched against macOS 26 ColorSync Utility.app (NumsTag.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 240
    implicitHeight: 190
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#1e1e1e" : "#f6f6f6"

    property bool dark: Theme.dark
    property var values: []
    property int selectedIndex: -1

    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color tableBg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color hdrLine: dark ? "#383838" : "#e5e5e5"
    readonly property color hdrShadow: "#2e2e2e"
    readonly property color colDiv: dark ? "#424242" : "#e5e5e5"
    readonly property color hdrText: dark ? "#dfdfdf" : "#262626"
    readonly property color rowText: dark ? "#ffffff" : "#000000"
    readonly property color selBg: dark ? "#0a58ca" : "#0063e1"

    Rectangle {
        x: 20; y: 20; width: 200; height: 150
        color: root.tableBg
        border.width: 1; border.color: root.tableBorder

        // Table header (28pt)
        Item {
            x: 1; y: 1; width: 198; height: 28

            Text {
                x: 4; y: 7; width: 50
                horizontalAlignment: Text.AlignRight
                text: "#"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.hdrText
            }
            Rectangle { x: 57; y: 6; width: 1; height: 16; color: root.colDiv }
            Text {
                x: 63; y: 7; width: 120
                text: "Value"
                font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium
                color: root.hdrText
            }
            Rectangle { x: 0; y: 27; width: 198; height: 1; color: root.hdrLine }
            Rectangle { visible: root.dark; x: 0; y: 28; width: 198; height: 0.5; color: root.hdrShadow }
        }

        // Scrollable numeric rows
        ListView {
            x: 1; y: 29; width: 198; height: 120
            clip: true
            model: root.values
            delegate: Rectangle {
                required property var modelData
                required property int index
                width: 198; height: 19
                color: index === root.selectedIndex ? root.selBg : "transparent"
                Text {
                    x: 4; width: 50; anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignRight
                    text: String(index + 1)
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : root.rowText
                }
                Text {
                    x: 63; width: 128; anchors.verticalCenter: parent.verticalCenter
                    text: String(modelData)
                    font.family: Theme.uiFont; font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : root.rowText
                    elide: Text.ElideRight
                }
                MouseArea { anchors.fill: parent; onClicked: root.selectedIndex = index }
            }
        }
    }
}
