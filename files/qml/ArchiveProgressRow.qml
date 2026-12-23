import QtQuick
import Ambrosia

// Archive Utility expansion/compression progress row, pixel-matched to macOS 27.3
// Archive Utility.app ProgressView.nib (376×108 pt).
Rectangle {
    id: root

    implicitWidth: 376
    implicitHeight: 108
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property string messageText: "Message Text"
    property string infoText: "Informational Text"
    property real progress: 0.0

    signal cancelClicked()
    signal skipClicked()

    readonly property color labelInk: dark ? "#fafafa" : "#060606"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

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
        color: root.trackBorder
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 2.5
            color: root.trackFill
        }
        Rectangle {
            x: 0; y: 0
            width: root.progress > 0
                ? Math.max(6, Math.min(parent.width, parent.width * root.progress))
                : 6
            height: 6; radius: 3
            color: root.progress > 0 ? Theme.accent.bg : "#aaaaaa"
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
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.skipClicked() }
    }
}
