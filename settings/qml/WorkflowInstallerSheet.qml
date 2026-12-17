import QtQuick
import Ambrosia

// Workflow / Quick Action Installer sheet, pixel-matched to macOS 26
// Automator.framework AMPluginInstaller.nib (522×213 pt).
Rectangle {
    id: root

    implicitWidth: 522
    implicitHeight: 213
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property real progress: 0.0

    signal openInAutomatorClicked()
    signal cancelClicked()
    signal installClicked()

    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    // Determinate progress bar (108,49 394×8, radius 4)
    Rectangle {
        x: 108; y: 49; width: 394; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0
            width: Math.max(4, Math.min(394, Math.round(394 * root.progress)))
            height: 8; radius: 4; color: "#aaaaaa"
        }
    }

    Rectangle {
        x: 108; y: 169; width: 138; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Open in Automator"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.openInAutomatorClicked() }
    }
    Rectangle {
        x: 362; y: 169; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Cancel"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }
    Rectangle {
        x: 436; y: 169; width: 66; height: 24; radius: 6; color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Install"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.installClicked() }
    }
}
