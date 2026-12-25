import QtQuick
import Ambrosia

// AirDrop discoverability popover, pixel-matched to macOS 27.3 Finder's
// AirDropDiscoverableModePopoverView.nib (117×66 pt).
Rectangle {
    id: popover

    property bool dark: Theme.dark
    property bool matchNib: false
    // 0 = No One, 1 = Contacts Only, 2 = Everyone
    property int mode: 2
    signal modePicked(int nextMode)

    readonly property color ground: dark ? "#242222" : "#ffffff"
    readonly property color checkInk: dark ? "#989797" : "#8c8c8c"
    readonly property color labelInk: dark ? "#e5e5e5" : "#262626"
    readonly property color hoverBg: dark ? "#3b3a3a" : "#efefef"

    width: 117
    height: 66
    color: ground

    readonly property var options: ["No One", "Contacts Only", "Everyone"]

    Repeater {
        model: popover.options
        Item {
            required property string modelData
            required property int index
            x: 0
            y: 5 + index * 20
            width: popover.width
            height: 16

            Rectangle {
                anchors.fill: parent
                radius: 4
                color: rowArea.containsMouse && !popover.matchNib ? popover.hoverBg : "transparent"
            }

            // Checkmark (x=5.5, y=1.5, 14×13)
            Canvas {
                x: 5.5
                y: 1.5
                width: 14
                height: 13
                visible: popover.matchNib || popover.mode === index
                property color ink: popover.checkInk
                onInkChanged: requestPaint()
                onVisibleChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d");
                    if (!c) return;
                    c.clearRect(0, 0, width, height);
                    c.strokeStyle = ink;
                    c.lineWidth = 1.4;
                    c.lineCap = "round";
                    c.lineJoin = "round";
                    c.beginPath();
                    c.moveTo(2.0, 7.2);
                    c.lineTo(5.5, 11.7);
                    c.lineTo(11.8, 2.2);
                    c.stroke();
                }
            }

            // Option label (x=21, y=0.5, w=91, h=16, 13pt)
            Text {
                x: 21
                y: 0.5
                width: parent.width - 25
                height: 16
                text: modelData
                color: popover.labelInk
                font.family: Theme.uiFont
                font.pixelSize: 13
                font.variableAxes: ({ opsz: 13 })
                renderType: Text.NativeRendering
                verticalAlignment: Text.AlignVCenter
            }

            MouseArea {
                id: rowArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    popover.mode = index;
                    popover.modePicked(index);
                }
            }
        }
    }
}
