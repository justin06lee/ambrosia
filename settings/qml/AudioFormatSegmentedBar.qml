// macOS 27.3 Golden Gate Audio MIDI Setup Format segmented control — pixel-matched to
// Audio_MIDI_Setup AudioDevicePanel-view-255x20 in Dark & Light modes at 2x Retina.
import QtQuick
import Ambrosia

Item {
    id: root
    implicitWidth: 255
    implicitHeight: 20
    width: implicitWidth
    height: implicitHeight
    clip: true

    property bool dk: Theme.dark
    property int selectedIndex: 3 // 0=Channels, 1=Bit Depth, 2=Format, 3=Rate

    signal segmentSelected(int index)

    readonly property var segs: [
        { label: "Channels",  x: 0,     w: 69 },
        { label: "Bit Depth", x: 69,    w: 69.5 },
        { label: "Format",    x: 138.5, w: 57.5 },
        { label: "Rate",      x: 196,   w: 44 }
    ]

    Rectangle {
        anchors.fill: parent
        color: root.dk ? "#242222" : "#ffffff"
    }

    Rectangle {
        id: track
        x: 7.5
        y: 0
        width: 240
        height: 20
        radius: 5
        color: root.dk ? "#3b3a3a" : "#efefef"

        // Vertical dividers between unselected adjacent segments
        Rectangle {
            visible: root.selectedIndex !== 0 && root.selectedIndex !== 1
            x: 69
            y: 4
            width: 1
            height: 12
            color: root.dk ? "#717070" : "#c1c1c1"
        }
        Rectangle {
            visible: root.selectedIndex !== 1 && root.selectedIndex !== 2
            x: 138.5
            y: 4
            width: 1
            height: 12
            color: root.dk ? "#717070" : "#c1c1c1"
        }
        Rectangle {
            visible: root.selectedIndex !== 2 && root.selectedIndex !== 3
            x: 196
            y: 4
            width: 1
            height: 12
            color: root.dk ? "#717070" : "#c1c1c1"
        }

        // Selected segment highlight pill
        Rectangle {
            x: root.segs[root.selectedIndex].x
            y: 0
            width: root.segs[root.selectedIndex].w
            height: 20
            radius: 5
            color: root.dk ? "#0d7eff" : "#0078fb"
        }

        Repeater {
            model: root.segs
            Item {
                required property int index
                required property var modelData
                x: modelData.x
                y: 0
                width: modelData.w
                height: 20

                Text {
                    anchors.centerIn: parent
                    text: modelData.label
                    font.family: Theme.uiFont
                    font.pixelSize: 11
                    color: index === root.selectedIndex ? "#ffffff" : (root.dk ? "#e5e5e5" : "#303030")
                    renderType: Text.QtRendering
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        root.selectedIndex = index
                        root.segmentSelected(index)
                    }
                }
            }
        }
    }
}
