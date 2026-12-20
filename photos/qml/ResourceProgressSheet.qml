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
    color: Theme.dark ? "#242222" : "#ffffff"

    property string message: ""
    property real progress: 0.0

    signal cancelled()

    readonly property color labelInk: Theme.dark ? "#fbfbfb" : "#050505"
    readonly property color ctrlFill: Theme.dark ? "#3b3a3a" : "#efefef"
    readonly property color ctrlInk: Theme.dark ? "#e5e5e5" : "#303030"
    readonly property color trackFill: Theme.dark ? "#3b3a3a" : "#f3f3f3"
    readonly property color trackBorder: Theme.dark ? "#454444" : "#e5e5e5"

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
        color: root.trackFill
        border.width: 0.5
        border.color: root.trackBorder
        clip: true

        Rectangle {
            x: 0; y: 0
            width: Math.max(4, root.progress * parent.width)
            height: parent.height
            radius: 4
            color: "#007aff"
        }
    }

    Rectangle {
        x: 289; y: 66; width: 66; height: 24; radius: 6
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
