import QtQuick
import Ambrosia

// Wireless Diagnostics Report Generation pane, pixel-matched to macOS 26
// Wireless Diagnostics.app WDCreateReport.nib (446×306 pt).
Rectangle {
    id: root

    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property real progress: 0.0
    property string statusText: "Creating diagnostics report..."

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color subInk: Theme.dark ? "#b4b4b4" : "#666666"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        x: 18; y: 20; width: 410; height: 48
        text: "Wireless Diagnostics is gathering information about your system and collecting relevant files. This may take several minutes to complete."
        color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        wrapMode: Text.WordWrap
    }

    Text {
        x: 18; y: 80; width: 410; height: 16
        text: "When finished, a diagnostics report will be created in /var/tmp."
        color: root.subInk
        font.family: Theme.uiFont; font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
    }

    Text {
        x: 38; y: 136; width: 370; height: 16
        text: root.statusText; color: root.labelInk
        font.family: Theme.uiFont; font.pixelSize: 13; font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter
    }

    Rectangle {
        x: 40; y: 166; width: 366; height: 8; radius: 4
        color: root.trackFill; border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0; width: Math.max(4, parent.width * Math.min(1, Math.max(0, root.progress))); height: 8; radius: 4
            color: root.progress > 0 ? "#0088ff" : "#aaaaaa"
        }
    }
}
