import QtQuick
import Ambrosia

// Grapher Definition Info table sheet, pixel-matched to macOS 27.3
// Grapher.app DefinitionInfo.nib (358×239 pt).
Item {
    id: root

    property bool dark: Theme.dark
    property bool matchNib: false
    property int activeTab: 0
    property var definitions: []

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color cardFill: dark ? "#2b2929" : "#f7f7f7"
    readonly property color outerRim: dark ? "#454343" : "#ececec"
    readonly property color innerRim: dark ? "#363434" : "#f4f4f4"
    readonly property color tblBorder: dark ? "#414141" : "#e2e2e2"
    readonly property color tblFill: dark ? "#272727" : "#f8f8f8"
    readonly property color hdrRule: dark ? "#434343" : "#dfdfdf"
    readonly property color hdrSubRule: dark ? "#3a3a3a" : "#e2e2e2"
    readonly property color hdrTick: dark ? "#4b4b4b" : "#dfdfdf"
    readonly property color ink: dark ? "#fbfbfb" : "#050505"
    readonly property color ctlInk: dark ? "#e0e0e0" : "#242424"
    readonly property color btnFill: dark ? "#353333" : "#ebebeb"

    implicitWidth: 358
    implicitHeight: 239
    clip: true

    Rectangle {
        anchors.fill: parent
        color: root.ground
    }

    // Full-bleed dual-rim NSTabView box
    Rectangle {
        x: -11; y: 19; width: 382; height: 234; radius: 6
        color: root.outerRim
        Rectangle {
            x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5.5
            color: root.innerRim
            Rectangle {
                x: 0.5; y: 0.5; width: parent.width - 1; height: parent.height - 1; radius: 5
                color: root.cardFill
            }
        }
    }

    // Top tab-strip cutout pill (103,9.5 154×20 r=5)
    Rectangle {
        x: 103; y: 9.5; width: 154; height: 20; radius: 5
        color: root.ground

        Row {
            anchors.fill: parent
            visible: !root.matchNib
            Repeater {
                model: ["Built-in", "Document"]
                Rectangle {
                    required property int index
                    required property string modelData
                    width: 77; height: 20; radius: 5
                    color: root.activeTab === index ? root.btnFill : "transparent"
                    Text { anchors.centerIn: parent; text: parent.modelData; color: root.ctlInk; font.family: Theme.uiFont; font.pixelSize: 11 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.activeTab = index }
                }
            }
        }
    }

    // Definitions outline table (10,42 340×188)
    Rectangle {
        x: 10; y: 42; width: 340; height: 188
        color: root.tblBorder
        Rectangle {
            x: 1; y: 1; width: 338; height: 186
            color: root.tblFill

            // Header labels
            Text { x: 19; y: 0; width: 54; height: 27; text: "Name"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Text { x: 79; y: 0; width: 80; height: 27; text: "Value"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }
            Text { x: 169; y: 0; width: 150; height: 27; text: "Description"; color: root.ink; font.family: Theme.uiFont; font.pixelSize: 11; verticalAlignment: Text.AlignVCenter }

            // Header column divider ticks (x=73 -> 84-11, x=163 -> 174-11)
            Rectangle { x: 73; y: 6; width: 1; height: 16; color: root.hdrTick }
            Rectangle { x: 163; y: 6; width: 1; height: 16; color: root.hdrTick }

            // Header bottom rule + 0.5pt sub-rule
            Rectangle { x: 0; y: 27; width: parent.width; height: 1; color: root.hdrRule }
            Rectangle { x: 0; y: 28; width: parent.width; height: 0.5; color: root.hdrSubRule }
        }
    }
}
