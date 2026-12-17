import QtQuick
import Ambrosia

// Bluetooth OBEX file receive progress sheet, pixel-matched to macOS 26
// IOBluetoothUI.framework OBEXObjectReceiveWindowController.nib (339×140 pt).
Rectangle {
    id: root

    implicitWidth: 339
    implicitHeight: 140
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string statusTitle: 'Receiving file "file.foo" from "target".'
    property string transferredText: "2.6 MB of 10 MB"
    property string remainingText: "6 seconds"
    property real progress: 0.0

    signal stopClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    // Folder icon (47×47 at 21,17)
    Item {
        x: 21; y: 17; width: 47; height: 47
        // Back tab
        Rectangle {
            x: 2; y: 6; width: 17; height: 9; radius: 3
            color: "#43b4ee"
        }
        Rectangle {
            x: 2; y: 9; width: 43; height: 10; radius: 3
            color: "#43b4ee"
        }
        // Front folder body
        Rectangle {
            x: 2; y: 12; width: 43; height: 29; radius: 3.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#68cef9" }
                GradientStop { position: 1.0; color: "#45b8f3" }
            }
        }
    }

    Text {
        x: 85; y: 17; width: 236; height: 44
        text: root.statusTitle
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Bold
        wrapMode: Text.WordWrap
    }

    // Progress bar (21,78 235×6, radius 3)
    Rectangle {
        x: 21; y: 78; width: 235; height: 6; radius: 3
        color: Theme.dark ? "#303030" : "#e8e8e8"
        border.width: 0.5
        border.color: Theme.dark ? "#383838" : "#d8d8d8"
        clip: true

        Rectangle {
            x: 0; y: 0; height: 6; radius: 3
            width: root.progress > 0 ? Math.max(6, Math.min(235, 235 * root.progress)) : 3
            color: root.progress > 0 ? "#0a84ff" : "#aaaaaa"
        }
    }

    Rectangle {
        x: 264; y: 69; width: 57; height: 20; radius: 5; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Stop"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stopClicked() }
    }

    Text {
        x: 21; y: 96; width: 86; height: 14
        text: "Transferred:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 109; y: 96; width: 212; height: 14
        text: root.transferredText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 21; y: 114; width: 86; height: 14
        text: "Time remaining:"
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
    Text {
        x: 109; y: 114; width: 212; height: 14
        text: root.remainingText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
    }
}
