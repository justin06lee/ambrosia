import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 Mail.app MessageListColumnLayoutViewController.nib (1172x47).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property int sortColumn: -1

    signal columnClicked(int index, string title)

    implicitWidth: 1172
    implicitHeight: 47

    readonly property color bg: dark ? "#1e1e1e" : "#ffffff"
    readonly property color ink: dark ? "#ffffff" : "#272727"
    readonly property color divColor: dark ? "#424242" : "#e5e5e5"
    readonly property color bottomRule: dark ? "#383838" : "#e5e5e5"
    readonly property color cornerFill: dark ? "#2b2b2b" : "#fafafa"
    readonly property color cornerBorder: dark ? "#363636" : "#ededed"

    readonly property var columns: [
        { x: 14, w: 28, title: "T", tx: 9 },
        { x: 42, w: 28, title: "Flags", tx: 6 },
        { x: 70, w: 28, title: "U", tx: 6 },
        { x: 98, w: 28, title: "VIP", tx: 6 },
        { x: 126, w: 153, title: "From", tx: 6 },
        { x: 279, w: 153, title: "To", tx: 6 },
        { x: 432, w: 253, title: "Subject", tx: 6 },
        { x: 685, w: 103, title: "Date Sent", tx: 6 },
        { x: 788, w: 123, title: "Remind Me", tx: 6 },
        { x: 911, w: 123, title: "Send Later", tx: 6 },
        { x: 1034, w: 103, title: "Date Received", tx: 6 },
        { x: 1137, w: 153, title: "Mailbox", tx: 6 }
    ]

    Rectangle { anchors.fill: parent; color: root.bg }

    // Clipped header strip (0..1155, height 27)
    Item {
        x: 0; y: 0; width: 1155; height: 27
        clip: true

        Repeater {
            model: root.columns
            delegate: Item {
                required property int index
                required property var modelData
                x: modelData.x; y: 0; width: modelData.w; height: 27

                Text {
                    x: modelData.tx; y: 0; width: parent.width - modelData.tx - 2; height: 27
                    text: modelData.title
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    font.weight: Font.Medium
                    color: root.ink
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                    renderType: Text.NativeRendering
                    font.variableAxes: ({ "opsz": 12 })
                }

                Rectangle {
                    visible: index < root.columns.length - 1
                    x: parent.width; y: 6; width: 1; height: 15
                    color: root.divColor
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { root.sortColumn = index; root.columnClicked(index, modelData.title); }
                }
            }
        }
    }

    // Header bottom hairline
    Rectangle {
        x: 0; y: 27; width: parent.width; height: 1
        color: root.bottomRule
    }

    // Bottom-right scroll corner box (1156..1171, 31..46)
    Rectangle {
        x: 1156; y: 31; width: 15; height: 15
        color: root.cornerFill
        border.width: 0.5
        border.color: root.cornerBorder
    }
}
