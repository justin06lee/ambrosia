import QtQuick
import Ambrosia

// Photos Asset Resource Progress sheet, pixel-matched to macOS 27.3
// Photos' IPXAssetResourceProgressViewController.nib (375×110 pt).
Rectangle {
    id: root

    implicitWidth: 375
    implicitHeight: 110
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#242222" : "#ffffff"

    property bool dark: Theme.dark
    property bool activeControls: false
    property string message: ""
    property real progress: 0.0

    signal cancelled()

    readonly property color labelInk: dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: dark ? "#353333" : "#ebebeb"
    readonly property color ctrlInk: dark ? "#e5e5e5" : "#303030"
    readonly property color trackFill: dark ? "#353333" : "#f0f0f0"
    readonly property color trackBorder: dark ? "#3d3b3b" : "#dfdfdf"

    Text {
        visible: root.message.length > 0
        x: 20; y: 20; width: 335; height: 16
        text: root.message
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        x: 20; y: 48; width: 335; height: 8; radius: 4
        color: root.trackBorder
        clip: true
        Rectangle {
            anchors.fill: parent
            anchors.margins: 0.5
            radius: 3.5
            color: root.trackFill
        }

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, root.progress * parent.width)
            height: parent.height
            radius: 4
            color: root.activeControls ? Theme.accent.bg : "#aaaaaa"
        }
    }

    Rectangle {
        x: 289; y: 66; width: 66; height: 24; radius: 7
        color: root.ctrlFill

        Text {
            anchors.centerIn: parent
            text: "Cancel"
            color: root.ctrlInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: Font.Medium
        }

        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.cancelled() }
    }
}
