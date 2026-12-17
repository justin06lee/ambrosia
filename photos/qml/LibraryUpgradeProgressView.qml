import QtQuick
import Ambrosia

// Full-pane library update progress view, pixel-matched to macOS 26 Photos'
// IPXLibraryUpgradeProgressViewController.nib (970×711 pt).
Rectangle {
    id: view

    property bool activeControls: true
    property bool matchNib: false
    property string heading: "Updating Library…"
    property string statusText: ""
    property real progress: 0.0
    property string footerText: "iCloud Photos is not turned on. You can turn on iCloud Photos in Photos Preferences."

    readonly property color ground: Theme.dark ? "#1e1e1e" : "#ececec"
    readonly property color accentBlue: Theme.dark ? "#067eff" : "#0078f9"
    readonly property color labelInk: Theme.dark ? "#fafafa" : "#0f0f0f"

    width: 970
    height: 711
    color: ground

    // Centered 24pt heading (x=286, y=309, w=398, h=28)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((parent.height - 93) / 2)
        width: 398
        height: 28
        text: view.heading
        color: view.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 24
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Centered progress bar (w=260, h=8, y=363)
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((parent.height - 93) / 2) + 54
        width: 260
        height: 8
        radius: 4
        color: Theme.dark ? "#303030" : "#dedede"
        border.width: 0.5
        border.color: Theme.dark ? "#383838" : "#cecece"

        Rectangle {
            x: 0
            y: 0
            width: Math.max(4, Math.round(260 * Math.max(0, Math.min(1, view.progress))))
            height: 8
            radius: 4
            color: view.activeControls ? view.accentBlue : "#aaaaaa"
        }
    }

    // Optional centered 13pt status subtitle
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round((parent.height - 93) / 2) + 77
        width: 398
        height: 16
        text: view.statusText
        color: view.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }

    // Centered 9pt footer note (20pt above bottom)
    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height - 31
        width: 604
        height: 11
        text: view.footerText
        color: view.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 9
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
