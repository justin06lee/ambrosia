import QtQuick
import Ambrosia 1.0

// Matches macOS 27.3 AVB Configuration.app AACAssistantExecuteSequenceViewController.nib (480x272).
Item {
    id: root
    property bool dark: Theme.dark
    property bool matchNib: false
    property string headingText: "Label"
    property string statusText: "Label"
    property real progress: 0.5

    implicitWidth: 480
    implicitHeight: 272

    readonly property color windowBg: dark ? "#242222" : "#ffffff"
    readonly property color ink: dark ? "#fafafa" : "#060606"
    readonly property color trackRim: dark ? "#3d3b3b" : "#dfdfdf"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"

    Rectangle {
        anchors.fill: parent
        color: root.windowBg
    }

    Text {
        x: 20; y: 94.5; width: 440; height: 31
        text: root.headingText
        font.family: Theme.uiFont
        font.pixelSize: 26
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }

    // macOS 27.3 nested 0.5pt rim pill progress bar (440x8 at y=139.5)
    Rectangle {
        x: 20; y: 139.5; width: 440; height: 8; radius: 4
        color: root.trackRim
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
            clip: true
        }
        Rectangle {
            x: 0; y: 0
            width: Math.max(0, Math.min(parent.width, parent.width * root.progress))
            height: parent.height
            radius: 4
            color: "#aaaaaa"
        }
    }

    Text {
        x: 20; y: 161.5; width: 440; height: 16
        text: root.statusText
        font.family: Theme.uiFont
        font.pixelSize: 13
        color: root.ink
        verticalAlignment: Text.AlignVCenter
    }
}
