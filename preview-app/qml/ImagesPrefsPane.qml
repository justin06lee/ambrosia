import QtQuick
import Ambrosia

// Preview Settings Images preference pane, pixel-matched to macOS 26
// Preview's PVPreferences.nib Images tab (500×128 pt).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property bool openEachInOwnWindow: true
    property bool pixelEqualsPoint: true

    readonly property color labelInk: Theme.dark ? "#fafafa" : "#060606"
    readonly property color radioOffFill: Theme.dark ? "#3d3d3d" : "#e3e3e3"
    readonly property color radioOnFill: Theme.dark ? "#484848" : "#dbdbdb"
    readonly property color radioOnDot: Theme.dark ? "#e0e0e0" : "#353535"

    component ImgRadio: Item {
        property bool selected: false
        property string label: ""
        signal clicked()
        x: 161.5; height: 16

        Rectangle {
            width: 16; height: 16; radius: 8
            color: parent.selected ? root.radioOnFill : root.radioOffFill

            Rectangle {
                visible: parent.parent.selected
                anchors.centerIn: parent
                width: 5; height: 5; radius: 2.5
                color: root.radioOnDot
            }
        }

        Text {
            x: 22; y: 0; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 15; y: 20; width: 138; height: 16
        text: "When opening files:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    ImgRadio { y: 20; width: 290; selected: !root.openEachInOwnWindow; label: "Open groups of files in the same window"; onClicked: root.openEachInOwnWindow = false }
    ImgRadio { y: 38; width: 260; selected: root.openEachInOwnWindow; label: "Open each file in its own window"; onClicked: root.openEachInOwnWindow = true }

    Text {
        x: 15; y: 74; width: 138; height: 16
        text: "Define 100% scale as:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    ImgRadio { y: 74; width: 270; selected: root.pixelEqualsPoint; label: "1 image pixel equals 1 screen point"; onClicked: root.pixelEqualsPoint = true }
    ImgRadio { y: 92; width: 270; selected: !root.pixelEqualsPoint; label: "Size on screen equals size on printout"; onClicked: root.pixelEqualsPoint = false }
}
