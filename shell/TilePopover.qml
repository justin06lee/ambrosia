import Quickshell
import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Ambrosia

// Pixel-matched macOS 27 green-light tiling popover (Move & Resize / Fill &
// Arrange / Full Screen): unified seamless top-caret speech bubble pointing at
// the green traffic light, 25.5x20 pt crisp mini-screen glyphs at 53.5 pt pitch,
// and Full Screen row with split-window icon and right chevron.
Item {
    id: popover

    property var request: null
    readonly property var targetWindow: request?.window ?? ({ row: -1, child: -1 })
    readonly property Region blurArea: Region { item: bodyBox; radius: 15 }
    property string hoveredTitle: ""
    property int hoveredSection: -1
    property int selectedIndex: -1
    property bool optionHeld: false

    onVisibleChanged: {
        selectedIndex = -1;
        hoveredTitle = "";
        hoveredSection = -1;
        optionHeld = false;
    }
    onRequestChanged: {
        selectedIndex = -1;
        hoveredTitle = "";
        hoveredSection = -1;
        optionHeld = false;
    }

    readonly property int caretH: 10
    readonly property real caretTipX: request ? Math.max(27.0, Math.min(bodyW - 28.5, request.x - x + 3.0)) : 27.0
    readonly property real bodyW: 242
    readonly property real bodyH: 194
    readonly property real rad: 15

    readonly property var moveRow: optionHeld ? optionMoveRow : defaultMoveRow
    readonly property var arrangeRow: optionHeld ? optionArrangeRow : defaultArrangeRow

    readonly property var defaultMoveRow: [
        { name: "Left",   where: "Ambrosia Tile Left",   kind: "left" },
        { name: "Right",  where: "Ambrosia Tile Right",  kind: "right" },
        { name: "Top",    where: "Ambrosia Tile Top",    kind: "top" },
        { name: "Bottom", where: "Ambrosia Tile Bottom", kind: "bottom" },
    ]
    readonly property var optionMoveRow: [
        { name: "Top Left",     where: "Ambrosia Tile Top Left",     kind: "tl" },
        { name: "Top Right",    where: "Ambrosia Tile Top Right",    kind: "tr" },
        { name: "Bottom Left",  where: "Ambrosia Tile Bottom Left",  kind: "bl" },
        { name: "Bottom Right", where: "Ambrosia Tile Bottom Right", kind: "br" },
    ]
    readonly property var defaultArrangeRow: [
        { name: "Fill",            kind: "fill" },
        { name: "Left & Right",    where: "Ambrosia Arrange Left Right",    kind: "splitLR", muted: true },
        { name: "Left & Quarters", where: "Ambrosia Arrange Left Quarters", kind: "splitLQ", muted: true },
        { name: "Quarters",        where: "Ambrosia Arrange Quarters",      kind: "quarters" },
    ]
    readonly property var optionArrangeRow: [
        { name: "Center",            where: "Ambrosia Tile Center",           kind: "center" },
        { name: "Right & Left",      where: "Ambrosia Arrange Right Left",    kind: "splitRL", muted: true },
        { name: "Right & Quarters",  where: "Ambrosia Arrange Right Quarters", kind: "splitRQ", muted: true },
        { name: "Previous Size",     where: "Ambrosia Return Previous Size",  kind: "restore" },
    ]

    readonly property string activeMoveSubtitle: {
        if (selectedIndex >= 0 && selectedIndex < 4) return moveRow[selectedIndex]?.name ?? "";
        return hoveredSection === 0 ? hoveredTitle : "";
    }
    readonly property string activeArrangeSubtitle: {
        if (selectedIndex >= 4 && selectedIndex < 8) return arrangeRow[selectedIndex - 4]?.name ?? "";
        return hoveredSection === 1 ? hoveredTitle : "";
    }

    function move(dx, dy) {
        if (selectedIndex < 0) {
            selectedIndex = dy < 0 ? 8 : (dx < 0 ? 3 : 0);
            return;
        }
        if (selectedIndex === 8) {
            if (dy < 0) selectedIndex = 4;
            else if (dy > 0) selectedIndex = 0;
            return;
        }
        const row = selectedIndex < 4 ? 0 : 1;
        const col = selectedIndex % 4;
        if (dx !== 0) {
            selectedIndex = row * 4 + ((col + dx + 4) % 4);
        } else if (dy !== 0) {
            if (row === 0 && dy > 0) selectedIndex = 4 + col;
            else if (row === 1 && dy < 0) selectedIndex = col;
            else if (row === 1 && dy > 0) selectedIndex = 8;
            else if (row === 0 && dy < 0) selectedIndex = 8;
        }
    }
    function activateSelected() {
        if (selectedIndex < 0) return;
        if (selectedIndex < 4) chooseTile(moveRow[selectedIndex]);
        else if (selectedIndex < 8) chooseTile(arrangeRow[selectedIndex - 4]);
        else activateFooter();
    }
    function stepLinear(delta) {
        if (selectedIndex < 0) selectedIndex = delta >= 0 ? 0 : 8;
        else selectedIndex = (selectedIndex + delta + 9) % 9;
    }
    function jump(first) {
        selectedIndex = first ? 0 : 8;
    }
    function chooseSlot(index) {
        if (index >= 0 && index < 4) chooseTile(moveRow[index]);
        else if (index >= 4 && index < 8) chooseTile(arrangeRow[index - 4]);
    }
    function activateFooter() {
        const win = targetWindow;
        const zoom = optionHeld;
        Popups.close();
        if (zoom) Apps.zoomWindow(win);
        else Apps.fullScreenWindow(win);
    }

    function chooseTile(item) {
        if (!item) return;
        const win = targetWindow;
        Popups.close();
        if (item.kind === "fill")
            Apps.fillWindow(win);
        else if (item.where)
            Apps.placeWindow(win, item.where);
    }

    width: bodyW
    height: caretH + bodyH
    Accessible.role: Accessible.Dialog
    Accessible.name: Tr.t("Window Tiling Options")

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

    // Unified seamless macOS 27 speech-bubble body + top S-curve caret.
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
            fillColor: Theme.dark ? "#434140" : "#fefefe"
            strokeColor: Theme.increaseContrast
                ? (Theme.dark ? "#a8a5a3" : "#5e5e5e")
                : (Theme.dark ? "#666361" : "#d0d0d0")
            strokeWidth: Theme.increaseContrast ? 1.5 : 0.75
            joinStyle: ShapePath.RoundJoin

            // Start on left edge just below top-left corner, trace clockwise.
            startX: 0.5; startY: bubble.topY + bubble.r
            // Top-left corner into smooth left shoulder of top caret.
            PathArc {
                x: 0.5 + bubble.r; y: bubble.topY
                radiusX: bubble.r; radiusY: bubble.r
            }
            PathLine { x: Math.max(0.5 + bubble.r, bubble.cx - 13.0); y: bubble.topY }
            // Left caret base -> smooth macOS 27 rounded bell-curve dome at (cx, 1.5).
            PathCubic {
                control1X: bubble.cx - 7.0; control1Y: bubble.topY
                control2X: bubble.cx - 3.8; control2Y: 1.5
                x: bubble.cx; y: 1.5
            }
            // Smooth rounded dome down to right caret base.
            PathCubic {
                control1X: bubble.cx + 3.8; control1Y: 1.5
                control2X: bubble.cx + 7.0; control2Y: bubble.topY
                x: bubble.cx + 13.0; y: bubble.topY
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
        acceptedButtons: Qt.AllButtons
    }

    // One crisp 25x20 pt macOS 26 mini-screen layout glyph on an open glass cell.
    component TileCell: Item {
        id: cell
        required property var spec
        required property int flatIndex
        required property int sectionIndex
        width: 48
        height: 36
        Accessible.role: Accessible.Button
        Accessible.name: Tr.t(spec.name)

        readonly property bool hot: cellArea.containsMouse || popover.selectedIndex === cell.flatIndex
        readonly property bool mutedFrame: spec.muted === true && !hot
        readonly property color frameInk: hot
            ? "#ffffff"
            : (mutedFrame
                ? (Theme.dark ? "#999897" : "#9d9d9d")
                : (Theme.dark ? "#e5e5e4" : "#2c2c2c"))
        readonly property color primaryFill: hot
            ? "#ffffff"
            : (Theme.dark ? "#e5e5e4" : "#2c2c2c")
        readonly property color secondaryFill: hot
            ? Qt.rgba(1, 1, 1, 0.55)
            : (Theme.dark ? "#787675" : "#c5c5c5")

        // Hover highlight pill (no resting box — matches real macOS 26!).
        Rectangle {
            anchors.fill: parent
            radius: 7
            color: cell.hot ? Theme.accent.bg : "transparent"
            border.width: (Theme.increaseContrast || Theme.showBorders) && cell.hot ? 1 : 0
            border.color: Theme.dark ? "#ffffff" : "#000000"
        }

        // Exact 25.0 x 20 pt mini-screen frame with 2.0 pt rounded border (macOS 27.3).
        // Keep physical screen-side geometry LTR even in Arabic RTL so Left/Right match the physical display.
        Item {
            LayoutMirroring.enabled: false
            LayoutMirroring.childrenInherit: true
            anchors.centerIn: parent
            width: 25.0
            height: 20

            Rectangle {
                anchors.fill: parent
                radius: 3.5
                color: "transparent"
                border.width: 2.0
                border.color: cell.frameInk
            }

            // Inner fill area: inset 3.0 pt from outer edge -> 19.0 x 14 pt (matches macOS 27.3 1px gap).
            Item {
                x: 3.0
                y: 3.0
                width: 19.0
                height: 14.0

                // Left Half
                Rectangle {
                    visible: cell.spec.kind === "left"
                    x: 0; y: 0; width: 9.5; height: 14.0; radius: 1.0
                    color: cell.primaryFill
                }
                // Right Half
                Rectangle {
                    visible: cell.spec.kind === "right"
                    x: 9.5; y: 0; width: 9.5; height: 14.0; radius: 1.0
                    color: cell.primaryFill
                }
                // Top Half
                Rectangle {
                    visible: cell.spec.kind === "top"
                    x: 0; y: 0; width: 19.0; height: 6.5; radius: 1.0
                    color: cell.primaryFill
                }
                // Bottom Half
                Rectangle {
                    visible: cell.spec.kind === "bottom"
                    x: 0; y: 7.5; width: 19.0; height: 6.5; radius: 1.0
                    color: cell.primaryFill
                }
                // Fill (full inner rect)
                Rectangle {
                    visible: cell.spec.kind === "fill"
                    x: 0; y: 0; width: 19.0; height: 14.0; radius: 1.0
                    color: cell.primaryFill
                }
                // Left & Right (bright left + dimmed right)
                Item {
                    visible: cell.spec.kind === "splitLR"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.primaryFill }
                    Rectangle { x: 10.0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.secondaryFill }
                }
                // Left & Quarters (bright left + two stacked dimmed right quarters)
                Item {
                    visible: cell.spec.kind === "splitLQ"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.primaryFill }
                    Rectangle { x: 10.0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.secondaryFill }
                    Rectangle { x: 10.0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.secondaryFill }
                }
                // Quarters (2 x 2 grid with crisp 1 pt gaps)
                Item {
                    visible: cell.spec.kind === "quarters"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill }
                    Rectangle { x: 10.0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill }
                    Rectangle { x: 0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill }
                    Rectangle { x: 10.0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill }
                }
                // Option-mode single quarters (Top Left / Top Right / Bottom Left / Bottom Right)
                Rectangle {
                    visible: cell.spec.kind === "tl"
                    x: 0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill
                }
                Rectangle {
                    visible: cell.spec.kind === "tr"
                    x: 10.0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill
                }
                Rectangle {
                    visible: cell.spec.kind === "bl"
                    x: 0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill
                }
                Rectangle {
                    visible: cell.spec.kind === "br"
                    x: 10.0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.primaryFill
                }
                // Option-mode Center (centered inner window)
                Rectangle {
                    visible: cell.spec.kind === "center"
                    x: 3.75; y: 2.75; width: 11.5; height: 8.5; radius: 1.0; color: cell.primaryFill
                }
                // Option-mode Right & Left (dimmed left + bright right)
                Item {
                    visible: cell.spec.kind === "splitRL"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.secondaryFill }
                    Rectangle { x: 10.0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.primaryFill }
                }
                // Option-mode Right & Quarters (two stacked dimmed left quarters + bright right)
                Item {
                    visible: cell.spec.kind === "splitRQ"
                    anchors.fill: parent
                    Rectangle { x: 0; y: 0; width: 9.0; height: 6.5; radius: 1.0; color: cell.secondaryFill }
                    Rectangle { x: 0; y: 7.5; width: 9.0; height: 6.5; radius: 1.0; color: cell.secondaryFill }
                    Rectangle { x: 10.0; y: 0; width: 9.0; height: 14.0; radius: 1.0; color: cell.primaryFill }
                }
                // Option-mode Return to Previous Size (hollow dashed/inset frame)
                Rectangle {
                    visible: cell.spec.kind === "restore"
                    x: 2.0; y: 1.75; width: 15.0; height: 10.5; radius: 1.5
                    color: "transparent"
                    border.width: 1.5
                    border.color: cell.primaryFill
                }
            }
        }

        MouseArea {
            id: cellArea
            anchors.fill: parent
            hoverEnabled: true
            onEntered: {
                popover.hoveredTitle = cell.spec.name;
                popover.hoveredSection = cell.sectionIndex;
                popover.selectedIndex = cell.flatIndex;
            }
            onExited: {
                if (popover.hoveredTitle === cell.spec.name) {
                    popover.hoveredTitle = "";
                    popover.hoveredSection = -1;
                }
                if (popover.selectedIndex === cell.flatIndex)
                    popover.selectedIndex = -1;
            }
            onClicked: popover.chooseTile(cell.spec)
        }
    }

    // Content positioned to exact macOS 26 measured coordinates inside bodyBox.
    Item {
        id: bodyContent
        LayoutMirroring.enabled: Tr.isRtl
        LayoutMirroring.childrenInherit: true
        x: 0
        y: popover.caretH
        width: popover.bodyW
        height: popover.bodyH

        // Section 1: Move & Resize
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 13.5
            text: Tr.t("Move & Resize")
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: Theme.increaseContrast
                ? (Theme.dark ? "#d2d0ce" : "#424242")
                : (Theme.dark ? "#7c7a78" : "#c4c4c4")
        }
        Label {
            visible: popover.activeMoveSubtitle !== ""
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 13.5
            text: Tr.t(popover.activeMoveSubtitle)
            font.pixelSize: 11
            font.weight: Font.Medium
            font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: Theme.dark ? "#b4b2b0" : "#6e6e73"
        }

        Repeater {
            model: popover.moveRow
            TileCell {
                required property var modelData
                required property int index
                spec: modelData
                flatIndex: index
                sectionIndex: 0
                x: 15.25 + index * 53.5
                y: 34.0
            }
        }

        // Separator 1 (y = 79 pt, x = 16..224 pt)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 79.0
            height: 1
            color: Theme.increaseContrast
                ? (Theme.dark ? "#9c9997" : "#8c8c8c")
                : (Theme.dark ? "#625e5d" : "#e7e7e7")
        }

        // Section 2: Fill & Arrange
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 16
            y: 92.0
            text: Tr.t("Fill & Arrange")
            font.pixelSize: 11
            font.weight: Font.DemiBold
            font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: Theme.increaseContrast
                ? (Theme.dark ? "#d2d0ce" : "#424242")
                : (Theme.dark ? "#7c7a78" : "#c4c4c4")
        }
        Label {
            visible: popover.activeArrangeSubtitle !== ""
            anchors.right: parent.right
            anchors.rightMargin: 16
            y: 92.0
            text: Tr.t(popover.activeArrangeSubtitle)
            font.pixelSize: 11
            font.weight: Font.Medium
            font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(11, text)
            font.variableAxes: Theme.axesFor(11, Theme.dark)
            color: Theme.dark ? "#b4b2b0" : "#6e6e73"
        }

        Repeater {
            model: popover.arrangeRow
            TileCell {
                required property var modelData
                required property int index
                spec: modelData
                flatIndex: 4 + index
                sectionIndex: 1
                x: 15.25 + index * 53.5
                y: 113.0
            }
        }

        // Separator 2 (y = 158 pt, x = 16..224 pt)
        Rectangle {
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 158.0
            height: 1
            color: Theme.increaseContrast
                ? (Theme.dark ? "#9c9997" : "#8c8c8c")
                : (Theme.dark ? "#625e5d" : "#e7e7e7")
        }

        // Bottom row: Full Screen (or Zoom when Option is held)
        Rectangle {
            id: fsRow
            readonly property bool fsHot: fsArea.containsMouse || popover.selectedIndex === 8
            anchors.left: parent.left
            anchors.leftMargin: 6
            anchors.right: parent.right
            anchors.rightMargin: 6
            y: 164
            height: 24
            radius: 6
            Accessible.role: Accessible.Button
            Accessible.name: popover.optionHeld ? Tr.t("Zoom") : (Apps.activeFullScreen ? Tr.t("Exit Full Screen") : Tr.t("Full Screen"))
            color: fsRow.fsHot ? Theme.accent.bg : "transparent"
            border.width: (Theme.increaseContrast || Theme.showBorders) && fsRow.fsHot ? 1 : 0
            border.color: Theme.dark ? "#ffffff" : "#000000"

            // Crisp 12x9.5 pt split-window icon on leading edge (x = 10.5 inside row -> x = 16.5 in body).
            Rectangle {
                anchors.left: parent.left
                anchors.leftMargin: 10.5
                anchors.verticalCenter: parent.verticalCenter
                width: 12
                height: 9.5
                radius: 2
                color: "transparent"
                border.width: 1.25
                border.color: fsRow.fsHot ? "#ffffff" : (Theme.dark ? "#e6e6e6" : "#222222")

                Rectangle {
                    visible: !popover.optionHeld
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 1
                    width: 1.25
                    height: parent.height - 2
                    color: parent.border.color
                }
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 31
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                text: popover.optionHeld ? Tr.t("Zoom") : (Apps.activeFullScreen ? Tr.t("Exit Full Screen") : Tr.t("Full Screen"))
                font.pixelSize: 13
                font.weight: 400
                font.letterSpacing: Tr.isArabic ? 0 : Theme.trackingFor(13, text)
                font.variableAxes: Theme.axesFor(13, Theme.dark)
                color: fsRow.fsHot ? "#ffffff" : (Theme.dark ? "#e5e5e4" : "#2c2c2c")
            }

            // Trailing chevron (>) at x = 213.75 in body -> x = 207.75 in row (rightMargin = 16.25).
            Shape {
                id: fsChevron
                visible: !popover.optionHeld
                anchors.right: parent.right
                anchors.rightMargin: 16.25
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: 0.5
                width: 6
                height: 9.5
                preferredRendererType: Shape.CurveRenderer
                antialiasing: true
                transform: Scale { origin.x: fsChevron.width / 2; xScale: Tr.isRtl ? -1 : 1 }

                ShapePath {
                    fillColor: "transparent"
                    strokeColor: fsRow.fsHot ? "#ffffff" : (Theme.dark ? "#dcdcdc" : "#2b2b2b")
                    strokeWidth: 1.85
                    capStyle: ShapePath.RoundCap
                    joinStyle: ShapePath.RoundJoin
                    startX: 1; startY: 1
                    PathLine { x: 4.5; y: 4.75 }
                    PathLine { x: 1; y: 8.5 }
                }
            }

            MouseArea {
                id: fsArea
                anchors.fill: parent
                hoverEnabled: true
                onEntered: popover.selectedIndex = 8
                onExited: if (popover.selectedIndex === 8) popover.selectedIndex = -1
                onClicked: popover.activateFooter()
            }
        }
    }
}
