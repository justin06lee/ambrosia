import QtQuick
import Ambrosia

// Wireless Diagnostics Connection Status pane, pixel-matched to macOS 26
// Wireless Diagnostics.app WDNoProblem.nib (446×306 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property int selectedAction: 0

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color bodyInk: Theme.dark ? "#dfdfdf" : "#232323"
    readonly property color radioOn: Theme.dark ? "#3e3e3e" : "#d4d4d4"
    readonly property color radioOff: Theme.dark ? "#343434" : "#dedede"
    readonly property color radioDot: Theme.dark ? "#e1e1e1" : "#202020"

    Text {
        x: 18; y: 20; width: 410; height: 16
        text: "Your Wi-Fi connection appears to be working as expected."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 18; y: 60; width: 410; height: 32
        text: "If you are experiencing problems maintaining connectivity, you can choose to monitor your Wi-Fi connection for problems."
        color: root.bodyInk
        font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Text {
        x: 18; y: 104; width: 410; height: 32
        text: "Alternatively, continue to the summary to see any problems detected in your wireless environment."
        color: root.bodyInk
        font.family: Theme.uiFont; font.pixelSize: 13
        wrapMode: Text.WordWrap
    }

    Repeater {
        model: [
            { y: 206.5, label: "Monitor my Wi-Fi connection" },
            { y: 241.5, label: "Continue to summary" }
        ]
        Item {
            x: 40; y: modelData.y; width: 320; height: 16
            Rectangle {
                x: 0; y: 0; width: 16; height: 16; radius: 8
                color: root.selectedAction === index ? root.radioOn : root.radioOff
                Rectangle {
                    visible: root.selectedAction === index
                    anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: root.radioDot
                }
            }
            Text { x: 22; anchors.verticalCenter: parent.verticalCenter; text: modelData.label; color: root.bodyInk; font.family: Theme.uiFont; font.pixelSize: 13 }
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.selectedAction = index }
        }
    }
}
