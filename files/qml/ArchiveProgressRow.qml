import QtQuick
import Ambrosia

// Archive Utility expansion/compression progress row, pixel-matched to macOS 26
// Archive Utility.app ProgressView.nib (376×108 pt).
Rectangle {
    id: root

    implicitWidth: 376
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property string messageText: "Message Text"
    property string infoText: "Informational Text"
    property real progress: 0.0

    signal cancelClicked()
    signal skipClicked()

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: Theme.dark ? "#303030" : "#e3e3e3"
    readonly property color ctrlInk: Theme.dark ? "#e6e6e6" : "#222222"
    readonly property color trackFill: Theme.dark ? "#303030" : "#e8e8e8"
    readonly property color trackBorder: Theme.dark ? "#383838" : "#d8d8d8"

    Text {
        x: 20; y: 20; width: 252; height: 14
        text: root.messageText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 45; width: 252; height: 6; radius: 3
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(3, Math.min(parent.width, parent.width * root.progress))
            height: 6; radius: 3
            color: root.progress > 0 ? Theme.accent : "#aaaaaa"
        }
    }

    Text {
        x: 20; y: 62; width: 252; height: 14
        text: root.infoText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 282; y: 38; width: 74; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 282; y: 68; width: 74; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            text: "Skip"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.weight: Font.Medium
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.skipClicked() }
    }
}
