import QtQuick
import Ambrosia

// Wireless Diagnostics running progress pane (WDDiagnose, 446x306).
// Pixel-matched against macOS 27.3 Wireless Diagnostics.app (WDDiagnose.nib) in Dark and Light via pixeq.
Rectangle {
    id: root
    implicitWidth: 446
    implicitHeight: 306
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string statusText: "Analyzing wireless environment..."
    property real progress: 0.0

    readonly property color labelText: dark ? "#fafafa" : "#060606"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color barFill: "#aaaaaa"

    Text {
        x: 20; y: 20; width: 406
        text: "Wireless Diagnostics is running diagnostics tests. This may take several minutes to complete."
        wrapMode: Text.WordWrap
        lineHeight: 16; lineHeightMode: Text.FixedHeight
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Text {
        x: 38; y: 145; width: 370
        text: root.statusText
        font.family: Theme.uiFont; font.pixelSize: 13; color: root.labelText
    }

    Rectangle {
        x: 38; y: 175; width: 366; height: 8; radius: 4
        color: root.trackFill
        border.width: 0.5; border.color: root.trackBorder
        clip: true
        Rectangle {
            x: 0; y: 0; height: 8; radius: 4
            width: Math.max(4, Math.min(parent.width, parent.width * root.progress))
            color: root.barFill
        }
    }
}
