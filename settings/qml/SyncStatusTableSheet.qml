import QtQuick
import Ambrosia

// macOS 27.3 syncuid.app SyncStatus.nib (560x309):
// Sync status report sheet with alternating 52pt status message table and OK button.
Item {
    id: root
    implicitWidth: 560
    implicitHeight: 309

    property bool dark: Theme.dark
    property bool matchNib: false

    property var statusItems: []

    signal okClicked()

    readonly property color bgColor: dark ? "#242222" : "#ffffff"
    readonly property color textPrimary: dark ? "#fafafa" : "#060606"
    readonly property color btnBg: dark ? "#353333" : "#ebebeb"
    readonly property color btnText: dark ? "#e0e0e0" : "#242424"
    readonly property color tableBorder: dark ? "#353535" : "#e5e5e5"
    readonly property color rowEven: dark ? "#1e1e1e" : "#ffffff"
    readonly property color rowOdd: dark ? "#292929" : "#f4f5f5"

    Rectangle {
        anchors.fill: parent
        color: root.bgColor
    }

    // Bordered alternating status table (x=20, y=93, w=520, h=156; 3x52pt rows)
    Rectangle {
        x: 20
        y: 93
        width: 520
        height: 156
        color: root.rowEven
        border.width: 1
        border.color: root.tableBorder

        Item {
            x: 1
            y: 1
            width: parent.width - 2
            height: parent.height - 2
            clip: true

            Repeater {
                model: Math.max(3, root.statusItems.length)
                Rectangle {
                    x: 0
                    y: index * 52
                    width: parent.width
                    height: 52
                    color: (index % 2 === 0) ? root.rowEven : root.rowOdd

                    Text {
                        visible: index < root.statusItems.length
                        x: 56
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 68
                        text: index < root.statusItems.length ? root.statusItems[index] : ""
                        color: root.textPrimary
                        font.family: Theme.uiFont
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }
                }
            }
        }
    }

    // OK button
    Rectangle {
        x: 439
        y: 269
        width: 107
        height: 24
        radius: 6
        color: root.btnBg
        Text {
            anchors.centerIn: parent
            text: "OK"
            color: root.btnText
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Normal
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.okClicked()
        }
    }
}
