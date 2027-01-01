import QtQuick
import Ambrosia

// A Dock stack, opened: the folder's items as a Liquid Glass grid of icons
// with middle-ellided 2-line names, drag-out support, right-click actions,
// and an "Open in Files" pill button.
Item {
    id: grid

    Accessible.role: Accessible.PopupMenu
    Accessible.name: Tr.fmt("%1 Stack", grid.folderName)

    // Rows of { name, path, url, icon, spare }.
    property var items: []
    property bool loading: false
    property string folderName: "Downloads"
    property bool canGoBack: false
    property int selectedIndex: -1
    signal hovered(int index)
    signal opened(int index, bool revealOnly)
    signal backRequested
    signal folderOpened
    signal itemMenuRequested(int index, real gx, real gy)

    function ensureVisible(index) {
        if (index >= 0 && index < items.length)
            view.positionViewAtIndex(index, GridView.Contain);
    }

    readonly property int columns: Theme.size.stack.columns
    readonly property int cell: Theme.size.stack.cell
    readonly property int pad: Theme.size.stack.padding
    readonly property int cellHeight: Theme.size.stack.icon + Theme.space.s2 + 2 * Theme.text.caption.line + Theme.space.s3
    readonly property int shownRows: Math.max(1, Math.min(Theme.size.stack.rows, Math.ceil(items.length / columns)))

    FontMetrics {
        id: nameMetrics
        font.family: Theme.uiFont
        font.pixelSize: Theme.text.caption.size
    }
    function middleLabel(raw, maxW) {
        if (!raw || maxW <= 0) return "";
        if (nameMetrics.advanceWidth(raw) <= maxW) return raw;
        // Prefer breaking at spaces, hyphens, or underscores (keeping '-'/'_' at
        // the end of Line 1, as macOS Finder does) so extensions like '.pdf' never split.
        let breakAt = raw.length, lastBreak = -1;
        for (let i = 0; i < raw.length; i++) {
            if (nameMetrics.advanceWidth(raw.slice(0, i + 1)) > maxW) {
                breakAt = lastBreak > 0 ? lastBreak : Math.max(1, i);
                break;
            }
            const ch = raw[i];
            if (ch === " ") lastBreak = i;
            else if ((ch === "-" || ch === "_") && i + 1 < raw.length) lastBreak = i + 1;
        }
        const line1 = raw.slice(0, breakAt).replace(/\s+$/, "");
        const rest = raw.slice(breakAt).replace(/^\s+/, "");
        if (!rest || nameMetrics.advanceWidth(rest) <= maxW)
            return line1 + (rest ? "\n" + rest : "");
        const ell = "…";
        const budget = maxW - nameMetrics.advanceWidth(ell) - 2;
        if (budget <= 0) return line1 + "\n" + ell;
        const tailBudget = Math.max(budget * 0.52, Math.min(budget * 0.72, nameMetrics.advanceWidth(".jpeg") + 18));
        const headBudget = Math.max(8, budget - tailBudget);
        let tail = "";
        for (let i = rest.length - 1; i >= 0; i--) {
            const next = rest[i] + tail;
            if (nameMetrics.advanceWidth(next) > tailBudget) break;
            tail = next;
        }
        let head = "";
        const lim = rest.length - tail.length;
        for (let i = 0; i < lim; i++) {
            const next = head + rest[i];
            if (nameMetrics.advanceWidth(next) > headBudget) break;
            head = next;
        }
        return line1 + "\n" + head.replace(/\s+$/, "") + ell + tail.replace(/^\s+/, "");
    }

    readonly property int headerHeight: canGoBack ? 32 : 0
    implicitWidth: columns * cell + 2 * pad
    implicitHeight: pad + headerHeight + shownRows * cellHeight + Theme.space.s2 + button.height + pad

    Glass {
        anchors.fill: parent
        material: "regular"
        radius: 22
        tint: Theme.dark ? Qt.rgba(0.12, 0.12, 0.14, 0.62) : Qt.rgba(0.98, 0.98, 0.99, 0.72)
        rimColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.36) : Qt.rgba(1, 1, 1, 0.86)
        edgeColor: Theme.dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(0, 0, 0, 0.08)
        shadow: Theme.color.shadow.popover
        ring: true
    }

    // Clicks between the icons stay here.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
    }

    // Subfolder breadcrumb header when drilled into a folder inside the Grid Stack.
    Item {
        visible: grid.canGoBack
        x: grid.pad
        y: grid.pad - 4
        width: grid.columns * grid.cell
        height: 28

        Rectangle {
            id: backBtn
            anchors.verticalCenter: parent.verticalCenter
            width: 26
            height: 24
            radius: 7
            Accessible.role: Accessible.Button
            Accessible.name: Tr.t("Back")
            color: backArea.pressed ? Theme.color.fill.primary : backArea.containsMouse ? Theme.color.fill.secondary : "transparent"
            border.width: (Theme.increaseContrast || Theme.showBorders) ? 1 : 0
            border.color: Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28)
            Icon {
                anchors.centerIn: parent
                name: "right"
                rotation: 180
                size: 13
                color: Theme.color.label.primary
            }
            MouseArea {
                id: backArea
                anchors.fill: parent
                hoverEnabled: true
                onClicked: grid.backRequested()
            }
        }
        Label {
            anchors.centerIn: parent
            width: parent.width - 72
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideMiddle
            text: grid.folderName
            style: Theme.text.headline
        }
        Rectangle {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
            height: 0.5
            color: Theme.increaseContrast
                ? (Theme.dark ? Qt.rgba(1, 1, 1, 0.34) : Qt.rgba(0, 0, 0, 0.28))
                : (Theme.dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.10))
        }
    }

    GridView {
        id: view
        x: grid.pad
        y: grid.pad + grid.headerHeight
        width: grid.columns * grid.cell
        height: grid.shownRows * grid.cellHeight
        cellWidth: grid.cell
        cellHeight: grid.cellHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: grid.items

        delegate: Item {
            id: thing

            required property int index
            required property var modelData

            width: grid.cell
            height: grid.cellHeight
            Accessible.role: Accessible.MenuItem
            Accessible.name: String(thing.modelData.name ?? "")

            readonly property bool selected: grid.selectedIndex === thing.index

            Rectangle {
                anchors.fill: parent
                anchors.margins: 2
                radius: 10
                color: area.pressed ? Theme.color.fill.primary : Theme.color.fill.secondary
                border.width: thing.selected ? 1.5 : 0
                border.color: Theme.accent.bg
                visible: area.containsMouse || thing.selected
            }

            Image {
                id: art
                anchors.horizontalCenter: parent.horizontalCenter
                y: Theme.space.s2
                width: Theme.size.stack.icon
                height: Theme.size.stack.icon
                source: thing.modelData.icon
                sourceSize: Qt.size(2 * width, 2 * height)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                onStatusChanged: if (status === Image.Error && thing.modelData.spare) source = thing.modelData.spare
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: art.y + art.height + Theme.space.s1
                width: parent.width - Theme.space.s2
                height: 2 * Theme.text.caption.line
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignTop
                wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                maximumLineCount: 2
                elide: Text.ElideRight
                lineHeight: Theme.text.caption.line
                lineHeightMode: Text.FixedHeight
                text: grid.middleLabel(thing.modelData.name, width)
                style: Theme.text.caption
            }

            // Drag straight out of the Dock stack into any app window.
            Item {
                id: dragCarrier
                Drag.active: area.drag.active
                Drag.dragType: Drag.Automatic
                Drag.supportedActions: Qt.MoveAction | Qt.CopyAction
                Drag.mimeData: ({ "text/uri-list": thing.modelData.url || "" })
                Drag.hotSpot.x: thing.width / 2
                Drag.hotSpot.y: Theme.size.stack.icon / 2
                Drag.onDragFinished: { x = 0; y = 0; }
            }

            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                drag.target: (pressedButtons & Qt.LeftButton) ? dragCarrier : null
                onEntered: grid.hovered(thing.index)
                onPressed: mouse => {
                    if (mouse.button === Qt.LeftButton)
                        thing.grabToImage(res => dragCarrier.Drag.imageSource = res.url);
                }
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        const pt = thing.mapToItem(null, mouse.x, mouse.y);
                        grid.itemMenuRequested(thing.index, pt.x, pt.y - Settings.menuBarHeight);
                        return;
                    }
                    grid.opened(thing.index, !!(mouse.modifiers & (Qt.ControlModifier | Qt.MetaModifier)));
                }
            }
        }
    }

    Label {
        anchors.centerIn: view
        visible: grid.items.length === 0 && !grid.loading
        text: Tr.t("No Items")
        color: Theme.color.label.secondary
    }

    PushButton {
        id: button
        anchors.horizontalCenter: parent.horizontalCenter
        y: view.y + view.height + Theme.space.s2
        text: Tr.t("Open in Files")
        onClicked: grid.folderOpened()
    }
}
