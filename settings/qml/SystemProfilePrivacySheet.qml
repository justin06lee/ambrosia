import QtQuick
import Ambrosia

// System Information Privacy Agreement sheet, pixel-matched to macOS 26
// System Information.app SPWindow.nib (559×128 pt).
Rectangle {
    id: root

    implicitWidth: 559
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string heading: "Privacy Agreement"
    property string bodyText: ""
    property string sendTitle: "Send Diagnostics"

    signal cancelClicked()
    signal sendClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"

    // Folder icon (64×64 frame at 20,20)
    Item {
        x: 20; y: 20; width: 64; height: 64
        Rectangle { x: 3; y: 8; width: 22; height: 11; radius: 3.5; color: "#43b4ee" }
        Rectangle { x: 3; y: 12; width: 58; height: 12; radius: 3.5; color: "#43b4ee" }
        Rectangle {
            x: 3; y: 16; width: 58; height: 39; radius: 4.5
            gradient: Gradient {
                GradientStop { position: 0.0; color: "#68cef9" }
                GradientStop { position: 1.0; color: "#45b8f3" }
            }
        }
    }

    Text {
        x: 109; y: 20; width: 430; height: 16
        text: root.heading
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 109; y: 44; width: 430; height: 32
        text: root.bodyText
        color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11
        wrapMode: Text.WordWrap
    }

    Rectangle {
        x: 335.5; y: 84; width: 80; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 427.5; y: 84; width: 109.5; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: root.sendTitle; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.sendClicked() }
    }
}
