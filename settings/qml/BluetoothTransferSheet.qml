import QtQuick
import Ambrosia

// Bluetooth File Exchange transfer progress sheet, pixel-matched to macOS 27.3
// Bluetooth File Exchange.app FileTransferClientWindow.nib (323×120 pt).
Rectangle {
    id: root

    implicitWidth: 323
    implicitHeight: 120
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property string heading: "Sending file \"file.foo\" to \"recipient\"."
    property string transferredText: "2.6 MB of 10 MB"
    property string remainingText: "6 seconds"
    property real progress: 0.0

    signal stopClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        x: 19; y: 20; width: 282; height: 14
        text: root.heading
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 19; y: 55; width: 217; height: 6; radius: 3
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(3, Math.min(parent.width, parent.width * root.progress))
            height: 6; radius: 3
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
        }
    }

    Rectangle {
        x: 244; y: 47; width: 57; height: 20; radius: 5
        color: root.ctrlFill
        Text { anchors.centerIn: parent; text: "Stop"; color: root.ctrlInk; font.family: Theme.uiFont; font.pixelSize: 11; font.weight: Font.Medium }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.stopClicked() }
    }

    Text { x: 21; y: 69; width: 84; height: 14; text: "Transferred:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 113; y: 69; width: 188; height: 14; text: root.transferredText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }

    Text { x: 21; y: 86; width: 84; height: 14; text: "Time remaining:"; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
    Text { x: 113; y: 86; width: 188; height: 14; text: root.remainingText; color: root.labelInk; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter; elide: Text.ElideRight }
}
