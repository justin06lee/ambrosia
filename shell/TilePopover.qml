import Quickshell
import QtQuick
import Ambrosia

// Visual macOS 26 green-light tiling popover (Move & Resize):
// hover the green traffic light to pick Halves, Quarters, Fill, Center, or
// Full Screen from crisp mini-window layout glyphs on Liquid Glass.
Item {
    id: popover

    property var request: null
    readonly property var targetWindow: request?.window ?? ({ row: -1, child: -1 })
    readonly property Region blurArea: Region { item: popover; radius: 16 }
    property string hoveredTitle: ""

    readonly property var halves: [
        { name: "Left",   where: "Window Quick Tile Left",   rx: 0,    ry: 0,   rw: 0.48, rh: 1.0 },
        { name: "Right",  where: "Window Quick Tile Right",  rx: 0.52, ry: 0,   rw: 0.48, rh: 1.0 },
        { name: "Top",    where: "Window Quick Tile Top",    rx: 0,    ry: 0,   rw: 1.0,  rh: 0.48 },
        { name: "Bottom", where: "Window Quick Tile Bottom", rx: 0,    ry: 0.52,rw: 1.0,  rh: 0.48 },
    ]
    readonly property var quarters: [
        { name: "Top Left",     where: "Window Quick Tile Top Left",     rx: 0,    ry: 0,    rw: 0.48, rh: 0.47 },
        { name: "Top Right",    where: "Window Quick Tile Top Right",    rx: 0.52, ry: 0,    rw: 0.48, rh: 0.47 },
        { name: "Bottom Left",  where: "Window Quick Tile Bottom Left",  rx: 0,    ry: 0.53, rw: 0.48, rh: 0.47 },
        { name: "Bottom Right", where: "Window Quick Tile Bottom Right", rx: 0.52, ry: 0.53, rw: 0.48, rh: 0.47 },
    ]
    readonly property var arrange: [
        { name: "Fill",   kind: "fill",   rx: 0,    ry: 0,    rw: 1.0,  rh: 1.0 },
        { name: "Center", kind: "center", rx: 0.18, ry: 0.16, rw: 0.64, rh: 0.68 },
    ]

    function chooseTile(item) {
        const win = targetWindow;
        Popups.close();
        if (item.kind === "fill")
            Apps.fillWindow(win);
        else if (item.kind === "center")
            Apps.placeWindow(win, "Window Move Center");
        else if (item.where)
            Apps.placeWindow(win, item.where);
    }

    width: 224
    height: col.implicitHeight + 20

    Glass {
        anchors.fill: parent
        material: "clear"
        radius: 16
        tint: Theme.dark ? Qt.rgba(0.11, 0.11, 0.12, 0.62) : Qt.rgba(1, 1, 1, 0.72)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.48) : Qt.rgba(1, 1, 1, 0.88)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.38) : Qt.rgba(0, 0, 0, 0.14)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    MouseArea {
        anchors.fill: parent
    }

    // One mini-screen tile preview button (44 x 30 pt).
    component TileCell: Item {
        id: cell
        required property var spec
        width: 46
        height: 32

        readonly property bool hot: cellArea.containsMouse

        Rectangle {
            anchors.fill: parent
            radius: 7
            color: cell.hot ? Theme.accent.bg : (Theme.dark ? "#16ffffff" : "#0b000000")
            border.width: 0.5
            border.color: cell.hot ? "transparent" : (Theme.dark ? "#20ffffff" : "#14000000")

            // Inner mini screen frame (34 x 20 pt)
            Item {
                anchors.centerIn: parent
                width: 34
                height: 20

                Rectangle {
                    anchors.fill: parent
                    radius: 3
                    color: "transparent"
                    border.width: 1
                    border.color: cell.hot ? Qt.rgba(1, 1, 1, 0.55) : (Theme.dark ? "#44ffffff" : "#2e000000")
                }
                Rectangle {
                    x: 2 + cell.spec.rx * (parent.width - 4)
                    y: 2 + cell.spec.ry * (parent.height - 4)
                    width: Math.max(4, cell.spec.rw * (parent.width - 4))
                    height: Math.max(4, cell.spec.rh * (parent.height - 4))
                    radius: 2
                    color: cell.hot ? "#ffffff" : (Theme.dark ? "#c8ffffff" : "#80000000")
                }
            }
        }

        MouseArea {
            id: cellArea
            anchors.fill: parent
            hoverEnabled: true
            onEntered: popover.hoveredTitle = cell.spec.name
            onExited: if (popover.hoveredTitle === cell.spec.name) popover.hoveredTitle = ""
            onClicked: popover.chooseTile(cell.spec)
        }
    }

    Column {
        id: col
        x: 10
        y: 10
        width: parent.width - 20
        spacing: 6

        Item {
            width: parent.width
            height: 16
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                text: "Move & Resize"
                style: Theme.text.caption
                font.weight: 600
                color: Theme.color.label.secondary
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: 2
                anchors.verticalCenter: parent.verticalCenter
                text: popover.hoveredTitle
                style: Theme.text.caption
                color: Theme.color.label.tertiary
            }
        }

        Row {
            spacing: 6
            Repeater {
                model: popover.halves
                TileCell { required property var modelData; spec: modelData }
            }
        }

        Row {
            spacing: 6
            Repeater {
                model: popover.quarters
                TileCell { required property var modelData; spec: modelData }
            }
        }

        Rectangle {
            width: parent.width
            height: 0.5
            color: Theme.color.separator
        }

        Row {
            width: parent.width
            spacing: 6
            Repeater {
                model: popover.arrange
                TileCell {
                    required property var modelData
                    spec: modelData
                    width: (col.width - 6) / 2
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 0.5
            color: Theme.color.separator
        }

        // Full Screen row (matches macOS menu row inside the popover).
        Rectangle {
            width: parent.width
            height: 24
            radius: 6
            color: fsArea.containsMouse ? Theme.accent.bg : "transparent"

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                text: Apps.activeFullScreen ? "Exit Full Screen" : "Enter Full Screen"
                style: Theme.text.body
                color: fsArea.containsMouse ? Theme.accent.fg : Theme.color.label.primary
            }
            MouseArea {
                id: fsArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    const win = popover.targetWindow;
                    Popups.close();
                    Apps.fullScreenWindow(win);
                }
            }
        }
    }
}
