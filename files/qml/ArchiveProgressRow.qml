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

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#262626"
    readonly property color trackFill: dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: dark ? "#454444" : "#e5e5e5"

    Text {
        x: 20; y: 20; width: 252; height: 14
        text: root.messageText
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 11
        font.weight: Font.Bold
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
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
                ? Math.max(4, Math.min(parent.width, parent.width * root.progress))
                : 3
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
        font.variableAxes: ({ "opsz": 11 })
        renderType: Text.NativeRendering
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 282; y: 38; width: 74; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: 0.5
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelClicked() }
    }

    Rectangle {
        x: 282; y: 68; width: 74; height: 20; radius: 5
        color: root.ctrlFill
        Text {
            anchors.centerIn: parent
            anchors.horizontalCenterOffset: -0.5
            anchors.verticalCenterOffset: 0.5
            text: "Skip"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 11
            font.variableAxes: ({ "opsz": 11 })
            renderType: Text.NativeRendering
        }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.skipClicked() }
    }
}
