import QtQuick
import Ambrosia

// Preview Settings Images preference pane, pixel-matched to live macOS 27.3
// Preview's PVPreferences.nib Images tab (500×128 pt, true sRGB).
Rectangle {
    id: root

    implicitWidth: 500
    implicitHeight: 128
    width: implicitWidth
    height: implicitHeight
    color: dark ? "#232221" : "#ffffff"

    property bool dark: Theme.dark
    property bool openEachInOwnWindow: false
    property bool pixelEqualsPoint: true
    property bool activeControls: true

    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color radioOffFill: dark ? "#3e3d3b" : "#e9e9e9"
    readonly property color radioOnFill: activeControls
        ? (dark ? "#157dff" : "#0077fa")
        : (dark ? "#434141" : "#dbdbdb")
    readonly property color radioOnDot: activeControls
        ? "#ffffff"
        : (dark ? "#e3e2e2" : "#212121")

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
            x: 22; y: 0.5; height: 16
            text: parent.label
            color: root.labelInk
            font.family: Theme.uiFont
            font.pixelSize: 13
            font.weight: root.dark ? 500 : 400
            font.variableAxes: ({ "opsz": 13 })
            renderType: Text.NativeRendering
            verticalAlignment: Text.AlignVCenter
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.clicked()
        }
    }

    Text {
        x: 15; y: 20.5; width: 138; height: 16
        text: "When opening files:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    ImgRadio { y: 20; width: 290; selected: !root.openEachInOwnWindow; label: "Open groups of files in the same window"; onClicked: root.openEachInOwnWindow = false }
    ImgRadio { y: 38; width: 260; selected: root.openEachInOwnWindow; label: "Open each file in its own window"; onClicked: root.openEachInOwnWindow = true }

    Text {
        x: 15; y: 74.5; width: 138; height: 16
        text: "Define 100% scale as:"
        color: root.labelInk
        font.family: Theme.uiFont
        font.pixelSize: 13
        font.weight: root.dark ? 500 : 400
        font.variableAxes: ({ "opsz": 13 })
        renderType: Text.NativeRendering
        horizontalAlignment: Text.AlignRight
        verticalAlignment: Text.AlignVCenter
    }

    ImgRadio { y: 74; width: 270; selected: root.pixelEqualsPoint; label: "1 image pixel equals 1 screen point"; onClicked: root.pixelEqualsPoint = true }
    ImgRadio { y: 92; width: 270; selected: !root.pixelEqualsPoint; label: "Size on screen equals size on printout"; onClicked: root.pixelEqualsPoint = false }
}
