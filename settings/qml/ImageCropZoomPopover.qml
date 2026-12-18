// ImageCropZoomPopover.qml — macOS 26 ImageKit Picture Taker Crop Zoom popover
// Nib: Quartz.framework/IKPTCropView-view-126x164 (126x164)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 126
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    color: Theme.dark ? "#1e1e1e" : "#f6f6f6"

    property real zoom: 0.0 // 0..1

    readonly property color iconInk: Theme.dark ? "#9a9a9a" : "#7b7b7b"
    readonly property color minusInk: Theme.dark ? "#919191" : "#838383"
    readonly property color trackFill: Theme.dark ? "#343434" : "#dedede"
    readonly property color knobFill: "#ffffff"

    // Minus button
    Item {
        x: 20; y: 144.5; width: 12; height: 13
        Rectangle {
            x: 1.5; y: 6.0; width: 9; height: 1
            color: root.minusInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.zoom = Math.max(0.0, root.zoom - 0.1)
        }
    }

    // Zoom slider track + capsule knob
    Item {
        id: sliderTrack
        x: 40; y: 142; width: 46; height: 18

        Rectangle {
            x: 0; y: 7.0; width: 46; height: 4; radius: 2
            color: root.trackFill
        }

        Rectangle {
            id: knob
            x: root.zoom * (46 - 18)
            y: 2.0
            width: 18; height: 14; radius: 7
            color: root.knobFill
            border.width: Theme.dark ? 0 : 0.5
            border.color: Theme.dark ? "transparent" : "#d0d0d0"
        }

        MouseArea {
            anchors.fill: parent
            onPressed: function(m) { root.zoom = Math.max(0, Math.min(1, (m.x - 9) / 28)) }
            onPositionChanged: function(m) {
                if (pressed) root.zoom = Math.max(0, Math.min(1, (m.x - 9) / 28))
            }
        }
    }

    // Plus button
    Item {
        x: 94; y: 144.5; width: 12; height: 13
        Rectangle {
            x: 1.5; y: 6.0; width: 9; height: 1
            color: root.iconInk
        }
        Rectangle {
            x: 5.5; y: 2.0; width: 1; height: 9
            color: root.iconInk
        }
        MouseArea {
            anchors.fill: parent
            onClicked: root.zoom = Math.min(1.0, root.zoom + 0.1)
        }
    }
}
