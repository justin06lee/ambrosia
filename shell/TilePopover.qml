import Quickshell
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia

// Pixel-matched macOS 26 green-light tiling popover (Move & Resize / Fill &
// Arrange / Full Screen): unified seamless top-caret speech bubble pointing at
// the green traffic light, 25x20 pt crisp mini-screen glyphs at 53.5 pt pitch,
// and Full Screen row with split-window icon and right chevron.
Item {
    id: popover

    property var request: null
    readonly property var targetWindow: request?.window ?? ({ row: -1, child: -1 })
    readonly property Region blurArea: Region { item: bodyBox; radius: 12 }
    property string hoveredTitle: ""

    readonly property int caretH: 10
    readonly property real caretTipX: 26
    readonly property real bodyW: 239
    readonly property real bodyH: 192
    readonly property real rad: 12

    readonly property var moveRow: [
        { name: "Left",   where: "Window Quick Tile Left",   kind: "left" },
        { name: "Right",  where: "Window Quick Tile Right",  kind: "right" },
        { name: "Top",    where: "Window Quick Tile Top",    kind: "top" },
        { name: "Bottom", where: "Window Quick Tile Bottom", kind: "bottom" },
    ]
    readonly property var arrangeRow: [
        { name: "Fill",            kind: "fill" },
        { name: "Left & Right",    where: "Window Quick Tile Left",     kind: "splitLR", muted: true },
        { name: "Left & Quarters", where: "Window Quick Tile Top Left", kind: "splitLQ", muted: true },
        { name: "Quarters",        where: "Window Quick Tile Top Left", kind: "quarters" },
    ]

    function chooseTile(item) {
        const win = targetWindow;
        Popups.close();
        if (item.kind === "fill")
            Apps.fillWindow(win);
        else if (item.where)
            Apps.placeWindow(win, item.where);
    }

    width: bodyW
    height: caretH + bodyH

    // Soft elevation shadow behind the popover body.
    RectangularShadow {
        x: 0
        y: popover.caretH
        width: popover.bodyW
        height: popover.bodyH
        radius: popover.rad
        blur: 28
        offset.y: 8
        color: Theme.dark ? Qt.rgba(0, 0, 0, 0.50) : Qt.rgba(0, 0, 0, 0.16)
    }

    // Invisible box tracking the rounded body for Overlay's blurArea.
    Item {
        id: bodyBox
        x: 0
        y: popover.caretH
        width: popover.bodyW
        height: popover.bodyH
    }

    // Unified seamless macOS 26 speech-bubble body + top S-curve caret.
    Shape {
        id: bubble
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        antialiasing: true

        readonly property real w: popover.bodyW - 1
        readonly property real topY: popover.caretH + 0.5
        readonly property real botY: popover.caretH + popover.bodyH - 0.5
        readonly property real r: popover.rad
        readonly property real cx: popover.caretTipX

        ShapePath {
            fillColor: Theme.dark ? Qt.rgba(0.23, 0.22, 0.215, 0.94) : Qt.rgba(0.996, 0.996, 0.996, 0.96)
            strokeColor: Theme.dark ? "#797674" : "#c8c8c8"
            strokeWidth: 1
            joinStyle: ShapePath.RoundJoin

            // Start on left edge just below top-left corner, trace clockwise.
            startX: 0.5; startY: bubble.topY + bubble.r
            // Top-left corner into smooth left shoulder of top caret.
            PathArc {
                x: 0.5 + bubble.r; y: bubble.topY
                radiusX: bubble.r; radiusY: bubble.r
            }
            // Left caret base -> smooth S-curve up to rounded tip at (cx, 1).
            PathCubic {
                control1X: bubble.cx - 6.5; control1Y: bubble.topY
                control2X: bubble.cx - 3.8; control2Y: 1.0
                x: bubble.cx; y: 1.0
            }
            // Tip down smooth S-curve to right caret base.
            PathCubic {
                control1X: bubble.cx + 3.8; control1Y: 1.0
                control2X: bubble.cx + 6.5; control2Y: bubble.topY
                x: bubble.cx + 13.5; y: bubble.topY
            }
            // Top edge to top-right corner.
            PathLine { x: 0.5 + bubble.w - bubble.r; y: bubble.topY }
            PathArc {
                x: 0.5 + bubble.w; y: bubble.topY + bubble.r
                radiusX: bubble.r; radiusY: bubble.r
            }
            // Right edge to bottom-right corner.
            PathLine { x: 0.5 + bubble.w; y: bubble.botY - bubble.r }
            PathArc {
                x: 0.5 + bubble.w - bubble.r; y: bubble.botY
                radiusX: bubble.r; radiusY: bubble.r
            }
            // Bottom edge to bottom-left corner.
            PathLine { x: 0.5 + bubble.r; y: bubble.botY }
            PathArc {
                x: 0.5; y: bubble.botY - bubble.r
                radiusX: bubble.r; radiusY: bubble.r
            }
            PathLine { x: 0.5; y: bubble.topY + bubble.r }
        }
    }

    MouseArea {
        x: 0
        y: popover.caretH
        width: popover.bodyW
        height: popover.bodyH
    }

    // One crisp 25x20 pt macOS 26 mini-screen layout glyph on an open glass cell.
    component TileCell: Item {
        id: cell
        required property var spec
        width: 48
        height: 36

        readonly property bool hot: cellArea.containsMouse
        readonly property bool mutedFrame: spec.muted === true && !hot
        readonly property color frameInk: hot
            ? "#ffffff"
            : (mutedFrame
                ? (Theme.dark ? "#969492" : "#a3a3a3")
                : (Theme.dark ? "#e2e2e2" : "#2c2c2c"))
        readonly property color primaryFill: hot
            ? "#ffffff"
            : (Theme.dark ? "#e6e6e6" : "#2c2c2c")
        readonly property color secondaryFill: hot
            ? Qt.rgba(1, 1, 1, 0.55)
            : (Theme.dark ? "#7d7b79" : "#c0c0c0")

        // Hover highlight pill (no resting box — matches real macOS 26!).
        Rectangle {
            anchors.fill: parent
            radius: 7
            color: cell.hot ? Theme.accent.bg : "transparent"
        }

        // Exact 25 x 20 pt mini-screen frame with 2 pt rounded border.
        Item {
            anchors.centerIn: parent
            width: 25
            height: 20

            Rectangle {
                anchors.fill: parent
                radius: 3
                color: "transparent"
                border.width: 1.75
                border.color: cell.frameInk
            }

            // Inner fill area: inset 3.5 pt from outer edge (1.5 pt gap inside 2 pt border) -> 18 x 13 pt.
            Item {
                x: 3.5
                y: 3.5
                width: 18
                height: 13

                // Left Half
                Rectangle {
                    visible: cell.spec.kind === "left"
                    x: 0; y: 0; width: 8.5; height: 13; radius: 1.5
                    color: cell.primaryFill
                }
                // Right Half
                Rectangle {
                    visible: cell.spec.kind === "right"
                    x: 9.5; y: 0; width: 8.5; height: 13; radius: 1.5
                    color: cell.primaryFill
                }
                // Top Half
                Rectangle {
                    visible: cell.spec.kind === "top"
                    x: 0; y: 0; width: 18; height: 6; radius: 1.5
                    color: cell.primaryFill
                }
                // Bottom Half
                Rectangle {
                    visible: cell.spec.kind === "bottom"
                    x: 0; y: 7; width: 18; height: 6; radius: 1.5
                    color: cell.primaryFill
                }
                // Fill (full inner rect)
                Rectangle {
                    visible: cell.spec.kind === "fill"
                    x: 0; y: 0; width: 18; height: 13; radius: 1.5
                    color: cell.primaryFill
                }
                // Left & Right (bright left + dimmed right)
                Item {
                    visible: cell.spec.kind === "splitLR"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 8.25; height: 13; radius: 1.5; color: cell.primaryFill }
                    Rectangle { x: 9.75; y: 0; width: 8.25; height: 13; radius: 1.5; color: cell.secondaryFill }
                }
                // Left & Quarters (bright left + two stacked dimmed right quarters)
                Item {
                    visible: cell.spec.kind === "splitLQ"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 8.25; height: 13; radius: 1.5; color: cell.primaryFill }
                    Rectangle { x: 9.75; y: 0; width: 8.25; height: 5.75; radius: 1.25; color: cell.secondaryFill }
                    Rectangle { x: 9.75; y: 7.25; width: 8.25; height: 5.75; radius: 1.25; color: cell.secondaryFill }
                }
                // Quarters (2 x 2 grid)
                Item {
                    visible: cell.spec.kind === "quarters"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 8.25; height: 5.75; radius: 1.25; color: cell.primaryFill }
                    Rectangle { x: 9.75; y: 0; width: 8.25; height: 5.75; radius: 1.25; color: cell.primaryFill }
                    Rectangle { x: 0; y: 7.25; width: 8.25; height: 5.75; radius: 1.25; color: cell.primaryFill }
                    Rectangle { x: 9.75; y: 7.25; width: 8.25; height: 5.75; radius: 1.25; color: cell.primaryFill }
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

    // Content positioned to exact macOS 26 measured coordinates inside bodyBox.
    Item {
        x: 0
        y: popover.caretH
        width: popover.bodyW
        height: popover.bodyH

        // Section 1: Move & Resize
        Label {
            x: 16
            y: 13
            text: "Move & Resize"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Theme.dark ? "#7c7a78" : "#b8b8b8"
        }

        Repeater {
            model: popover.moveRow
            TileCell {
                required property var modelData
                required property int index
                spec: modelData
                x: Math.round(14 + index * 53.5)
                y: 33
            }
        }

        // Separator 1 (y = 78 pt, x = 16..223 pt)
        Rectangle {
            x: 16
            y: 78
            width: 207
            height: 1
            color: Theme.dark ? "#575554" : "#e3e3e3"
        }

        // Section 2: Fill & Arrange
        Label {
            x: 16
            y: 92
            text: "Fill & Arrange"
            font.pixelSize: 11
            font.weight: Font.DemiBold
            color: Theme.dark ? "#7c7a78" : "#b8b8b8"
        }

        Repeater {
            model: popover.arrangeRow
            TileCell {
                required property var modelData
                required property int index
                spec: modelData
                x: Math.round(14 + index * 53.5)
                y: 112
            }
        }

        // Separator 2 (y = 157 pt, x = 16..223 pt)
        Rectangle {
            x: 16
            y: 157
            width: 207
            height: 1
            color: Theme.dark ? "#575554" : "#e3e3e3"
        }

        // Bottom row: Full Screen (y = 157..192 pt)
        Rectangle {
            x: 6
            y: 162
            width: parent.width - 12
            height: 24
            radius: 6
            color: fsArea.containsMouse ? Theme.accent.bg : "transparent"

            // Crisp 12x9.5 pt split-window icon on left (x = 10 inside row -> x = 16 in body).
            Rectangle {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 10
                radius: 2
                color: "transparent"
                border.width: 1.25
                border.color: fsArea.containsMouse ? "#ffffff" : (Theme.dark ? "#e6e6e6" : "#222222")

                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 1
                    width: 1.25
                    height: parent.height - 2
                    color: parent.border.color
                }
            }

            Label {
                x: 31
                anchors.verticalCenter: parent.verticalCenter
                text: Apps.activeFullScreen ? "Exit Full Screen" : "Full Screen"
                font.pixelSize: 13
                font.weight: Font.Normal
                color: fsArea.containsMouse ? "#ffffff" : (Theme.dark ? "#ececec" : "#1d1d1f")
            }

            // Right chevron (>) at x = 213.5 in body -> x = 207.5 in row.
            Shape {
                x: 207.5
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 9
                preferredRendererType: Shape.CurveRenderer
                antialiasing: true

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: fsArea.containsMouse ? "#ffffff" : (Theme.dark ? "#dcdcdc" : "#2b2b2b")
                    strokeWidth: 1.75
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: 1; startY: 1
                    PathLine { x: 4.5; y: 4.5 }
                    PathLine { x: 1; y: 8 }
                }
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
