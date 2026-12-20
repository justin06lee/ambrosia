// ImageCropZoomPopover.qml — macOS 27.3 ImageKit Picture Taker Crop Zoom popover
// Nib: ImageKit.framework/IKPTCropView.nib (126x164)
import QtQuick
import Ambrosia 1.0

Rectangle {
    id: root
    implicitWidth: 126
    implicitHeight: 164
    width: implicitWidth
    height: implicitHeight
    property bool dark: Theme.dark
    color: dark ? "#242222" : "#ffffff"

    property real zoom: 0.0 // 0..1

    readonly property color iconInk: dark ? "#a8a8a8" : "#919191"
    readonly property color minusInk: dark ? "#8f8f8f" : "#ababab"
    readonly property color trackFill: dark ? "#403f3f" : "#ebebeb"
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
            border.width: root.dark ? 0 : 0.5
            border.color: root.dark ? "transparent" : "#d4d4d4"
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
