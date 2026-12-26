import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Finder's icon view: big icons on a grid, names centered beneath. As in
// Finder, the icons run on up under the toolbar, fading.
FocusScope {
    id: pane

    required property var finder
    readonly property var model: finder.model
    readonly property int topOffset: finder.isPanel ? 78.5 : Finder.iconTop
    readonly property bool labelRight: finder.iconLabelRight === true
    readonly property string backgroundPictureSource: {
        const p = String(finder.iconBackgroundPicture ?? "");
        if (!p) return "";
        return (p.startsWith("file://") || p.startsWith("qrc:")) ? p : ("file://" + p.split("/").map(encodeURIComponent).join("/"));
    }
    readonly property bool hasPictureBg: finder.iconBackgroundMode === "picture" && backgroundPictureSource !== ""
    function relLum(c) {
        const lin = (v) => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b);
    }
    function contrastRatio(c1, c2) {
        const l1 = relLum(c1), l2 = relLum(c2);
        return (Math.max(l1, l2) + 0.05) / (Math.min(l1, l2) + 0.05);
    }
    // Over a Picture background (or a Color background with low contrast against
    // the label or item-info ink), draw a frosted rounded backing pill behind
    // unselected labels and item info so text stays >= 5:1 legible over any hue.
    readonly property bool needsLabelPill: hasPictureBg
        || (finder.iconBackgroundMode === "color"
            && (contrastRatio(finder.iconBackgroundColor, Theme.color.label.primary) < 4.5
                || contrastRatio(finder.iconBackgroundColor, Theme.accent.bg) < 3.5))
    readonly property color labelPillFill: Theme.dark ? Qt.rgba(0.12, 0.12, 0.12, 0.80) : Qt.rgba(1, 1, 1, 0.86)
    readonly property color itemInfoInk: needsLabelPill
        ? (Theme.dark ? "#64b5ff" : "#005ecb")
        : Theme.accent.bg

    FontMetrics {
        id: labelMetrics
        font.family: Theme.uiFont
        font.pixelSize: pane.finder.viewTextSize
        font.weight: Theme.text.callout.weight
    }
    // Qt's multi-line Text ignores Text.ElideMiddle; compute macOS Finder's
    // exact 2-line wrap + middle ellipsis (breaking after spaces/'-'/'_' and
    // always preserving the file extension on Line 2).
    function middleLabel(raw, maxW) {
        if (!raw || maxW <= 0) return "";
        if (labelMetrics.advanceWidth(raw) <= maxW) return raw;
        let breakAt = raw.length, lastBreak = -1;
        for (let i = 0; i < raw.length; i++) {
            if (labelMetrics.advanceWidth(raw.slice(0, i + 1)) > maxW) {
                breakAt = lastBreak > 0 ? lastBreak : Math.max(1, i);
                break;
            }
            const ch = raw[i];
            if (ch === " ") lastBreak = i;
            else if ((ch === "-" || ch === "_") && i + 1 < raw.length) lastBreak = i + 1;
        }
        const line1 = raw.slice(0, breakAt).replace(/\s+$/, "");
        const rest = raw.slice(breakAt).replace(/^\s+/, "");
        if (!rest || labelMetrics.advanceWidth(rest) <= maxW)
            return line1 + (rest ? "\n" + rest : "");
        const ell = "…";
        const budget = maxW - labelMetrics.advanceWidth(ell) - 2;
        if (budget <= 0) return line1 + "\n" + ell;
        const tailBudget = Math.max(budget * 0.52, Math.min(budget * 0.72, labelMetrics.advanceWidth(".jpeg") + 20));
        const headBudget = Math.max(8, budget - tailBudget);
        let tail = "";
        for (let i = rest.length - 1; i >= 0; i--) {
            const next = rest[i] + tail;
            if (labelMetrics.advanceWidth(next) > tailBudget) break;
            tail = next;
        }
        let head = "";
        const lim = rest.length - tail.length;
        for (let i = 0; i < lim; i++) {
            const next = head + rest[i];
            if (labelMetrics.advanceWidth(next) > headBudget) break;
            head = next;
        }
        return line1 + "\n" + head.replace(/\s+$/, "") + ell + tail.replace(/^\s+/, "");
    }

    // An icon in view, below the toolbar, scrolling as little as it takes.
    function positionAt(row) {
        const columns = Math.max(1, Math.floor(grid.width / grid.cellWidth));
        const top = Math.floor(row / columns) * grid.cellHeight;
        let to = grid.contentY;
        if (top < to + grid.topMargin)
            to = top - grid.topMargin;
        else if (top + grid.cellHeight > to + grid.height - grid.bottomMargin)
            to = top + grid.cellHeight - grid.height + grid.bottomMargin;
        grid.contentY = Math.max(-grid.topMargin, Math.min(to, grid.contentHeight + grid.bottomMargin - grid.height));
    }

    // Drops: on a folder, into it; anywhere else, into this folder.
    property int dropCell: -1
    function dragOver(drag) {
        const cell = grid.indexAt(drag.x, drag.y + hits.y + grid.contentY);
        dropCell = cell >= 0 && model.isDirAt(cell) && !(finder.dragging && finder.selected[cell]) ? cell : -1;
        finder.springOver(dropCell >= 0 ? model.urlAt(dropCell) : "");
        drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
    }
    // A folder sprung open under the drag: the cell is another folder's now.
    Connections {
        target: pane.finder
        function onUrlChanged() { pane.dropCell = -1; }
    }

    // Clicks and drags on the icons, from below the toolbar (its empty
    // space above them still moves the window), and under the icons, so a
    // name being edited takes its own clicks.
    Item {
        id: hits
        x: grid.x
        y: pane.topOffset
        width: grid.width
        height: pane.height - y

        function cellAt(point) { return grid.indexAt(point.x, point.y + y + grid.contentY); }

        // A click on the name of the one item selected renames it, once
        // it's clear the click isn't the first of a double click.
        TapHandler {
            id: tap
            acceptedModifiers: Qt.KeyboardModifierMask
            onTapped: (point) => {
                const cell = hits.cellAt(point.position);
                renameSoon.stop();
                if (cell < 0) {
                    pane.finder.clearSelection();
                    return;
                }
                const again = pane.finder.selectedCount === 1 && pane.finder.selected[cell] === true
                    && tap.point.modifiers === Qt.NoModifier && grid.onName(cell, point.position.x, point.position.y + hits.y);
                pane.finder.click(cell, tap.point.modifiers);
                if (again) {
                    renameSoon.cell = cell;
                    renameSoon.start();
                }
            }
            onDoubleTapped: (point) => {
                renameSoon.stop();
                const cell = hits.cellAt(point.position);
                if (cell >= 0)
                    pane.finder.open(cell, tap.point.modifiers);
            }
        }
        // The shortcut menu: a right-click.
        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: (point) => {
                renameSoon.stop();
                pane.finder.contextMenu(hits.cellAt(point.position), point.scenePosition.x, point.scenePosition.y);
            }
        }
        Timer {
            id: renameSoon
            property int cell: -1
            interval: 600
            onTriggered: pane.finder.beginRename(cell)
        }
        DragHandler {
            target: null
            enabled: !pane.finder.renaming
            onActiveChanged: {
                if (!active)
                    return;
                renameSoon.stop();
                const cell = hits.cellAt(centroid.pressPosition);
                if (cell >= 0)
                    pane.finder.startDrag(cell);
            }
        }

    }

    // Optional custom Icon View background color or picture (View Options ▸ Background).
    Rectangle {
        visible: pane.finder.iconBackgroundMode === "color"
        anchors.fill: parent
        color: pane.finder.iconBackgroundColor
    }
    Image {
        id: bgPicture
        visible: pane.finder.iconBackgroundMode === "picture" && pane.backgroundPictureSource !== ""
        anchors.fill: parent
        source: visible ? pane.backgroundPictureSource : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    // The icons, from the window's top: they scroll up under the toolbar,
    // from below the window's rounded corners.
    Item {
        id: view
        y: Finder.windowRadius
        width: parent.width
        height: parent.height - y
        clip: true

        GridView {
            id: grid
            x: pane.finder.isPanel ? 3 : Finder.iconLeft
            y: -view.y
            width: pane.width - x
            height: pane.height
            topMargin: pane.topOffset
            focus: true
            model: pane.model
            reuseItems: true
            cellWidth: pane.finder.isPanel
                ? 114
                : pane.labelRight
                    ? Math.max(180, pane.finder.iconSize + 124 + Math.round((pane.finder.iconGridSpacing - 54) * 0.6))
                    : pane.finder.iconCell
            cellHeight: pane.labelRight
                ? Math.max(pane.finder.iconSize + 20, 48 + (pane.finder.iconShowItemInfo ? 14 : 0))
                : pane.finder.iconCell + (pane.finder.iconShowItemInfo ? 16 : 0)
            boundsBehavior: Flickable.StopAtBounds
            keyNavigationEnabled: false
            acceptedButtons: Qt.NoButton // the mouse drags items, not the grid

            function onName(cell, x, y) {
                const item = grid.itemAtIndex(cell);
                return item !== null && item.onName(x - item.x + grid.contentX, y - item.y + grid.contentY);
            }

            Controls.ScrollBar.vertical: Controls.ScrollBar {
                topPadding: grid.topMargin
                contentItem: Rectangle {
                    implicitWidth: Theme.size.scrollbar.thin
                    radius: width / 2
                    color: Theme.color.label.tertiary
                    opacity: parent.active && parent.size < 1 ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                }
                background: null
            }

            delegate: Item {
                id: cell
                opacity: pane.finder.dimmed(pane.finder.model.nameAt(index), isDir) ? 0.4 : 1
                required property int index
                required property string name
                required property string displayName
                required property bool isDir
                required property string badge
                required property string sizeText
                required property string kindShort
                required property url url
                required property var tags
                required property string thumb
                readonly property bool selected: pane.finder.selected[index] === true || (pane.dropCell === index && !pane.finder.springDim)
                readonly property bool renaming: pane.finder.renaming && pane.finder.editing.toString() === url.toString()
                function onName(x, y) {
                    if (y < name.y || y > name.y + name.paintedHeight)
                        return false;
                    if (pane.labelRight)
                        return x >= name.x && x <= name.x + name.leftPadding + name.paintedWidth;
                    return Math.abs(x - width / 2) <= name.paintedWidth / 2;
                }

                width: grid.cellWidth
                height: grid.cellHeight

                Rectangle {
                    // Finder's selected icon sits on a soft rounded square.
                    anchors.horizontalCenter: icon.horizontalCenter
                    anchors.verticalCenter: icon.verticalCenter
                    width: pane.finder.iconSize + 12
                    height: pane.finder.iconSize + 12
                    radius: 8
                    color: Finder.iconSelected
                    visible: cell.selected
                }
                FileIcon {
                    id: icon
                    x: pane.labelRight ? 12 : Math.round((parent.width - width) / 2)
                    y: pane.labelRight ? Math.round((parent.height - height) / 2) : 12
                    size: pane.finder.iconSize
                    kind: cell.isDir ? "folder" : "document"
                    badge: cell.badge
                    thumb: pane.finder.showIconPreview ? cell.thumb : ""
                    tint: cell.isDir && cell.tags.length > 0 ? cell.tags[0] : ""
                }
                // Its tags, before its name (the name moves over for them).
                TagDots {
                    id: dots
                    visible: !cell.renaming
                    x: pane.labelRight
                        ? name.x
                        : (name.x + name.leftPadding + (name.width - name.leftPadding - name.paintedWidth) / 2 - width - 4)
                    y: name.y + name.paintedHeight / Math.max(1, name.lineCount) / 2 - height / 2
                    colors: cell.tags
                    ring: pane.finder.iconBackgroundMode === "color" ? pane.finder.iconBackgroundColor : Finder.content
                }
                Rectangle {
                    x: pane.labelRight
                        ? (name.x + name.leftPadding - 5)
                        : (name.x + name.leftPadding + (name.width - name.leftPadding - name.paintedWidth) / 2 - 5)
                    y: name.y - 1.5
                    width: name.paintedWidth + 10
                    height: name.paintedHeight + 3
                    radius: 5
                    visible: !cell.renaming && (cell.selected || pane.needsLabelPill)
                    color: cell.selected
                        ? (pane.finder.looksActive ? Theme.accent.bg : Finder.selectionInactive)
                        : pane.labelPillFill
                }
                Rectangle {
                    x: pane.labelRight
                        ? (infoLbl.x - 4)
                        : (infoLbl.x + (infoLbl.width - infoLbl.paintedWidth) / 2 - 4)
                    y: infoLbl.y - 1
                    width: infoLbl.paintedWidth + 8
                    height: infoLbl.paintedHeight + 2
                    radius: 4
                    visible: infoLbl.visible && pane.needsLabelPill
                    color: pane.labelPillFill
                }
                Loader {
                    active: cell.renaming
                    x: pane.labelRight ? name.x : Math.round((parent.width - width) / 2)
                    y: name.y - 2
                    width: Math.min(item ? item.implicitWidth : 0, pane.labelRight ? name.width : (parent.width - 4))
                    height: name.paintedHeight / Math.max(1, name.lineCount) + 4
                    sourceComponent: RenameField {
                        finder: pane.finder
                        name: cell.name
                        isDir: cell.isDir
                        style: Theme.text.callout
                        alignment: pane.labelRight ? TextInput.AlignLeft : TextInput.AlignHCenter
                    }
                }
                Label {
                    id: name
                    visible: !cell.renaming
                    x: pane.labelRight ? (icon.x + icon.width + 14) : 4
                    y: pane.labelRight
                        ? Math.round((parent.height - paintedHeight - (infoLbl.visible ? infoLbl.implicitHeight + 2 : 0)) / 2)
                        : (icon.y + icon.height + 6)
                    width: pane.labelRight ? Math.max(40, parent.width - x - 8) : (parent.width - 8)
                    leftPadding: dots.width > 0 ? dots.width + 4 : 0
                    horizontalAlignment: pane.labelRight ? Text.AlignLeft : Text.AlignHCenter
                    wrapMode: Text.WrapAtWordBoundaryOrAnywhere
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    text: pane.middleLabel(cell.displayName, width - leftPadding)
                    style: Theme.text.callout
                    font.pixelSize: pane.finder.viewTextSize
                    color: cell.selected && pane.finder.looksActive ? Theme.accent.fg : Theme.color.label.primary
                }
                Label {
                    id: infoLbl
                    visible: pane.finder.iconShowItemInfo && !cell.renaming && (!pane.finder.isPanel || cell.isDir)
                    x: name.x
                    y: name.y + name.paintedHeight + (pane.needsLabelPill ? 4 : 2)
                    width: name.width
                    horizontalAlignment: pane.labelRight ? Text.AlignLeft : Text.AlignHCenter
                    elide: Text.ElideRight
                    font.pixelSize: 10
                    font.weight: 500
                    text: cell.isDir ? (cell.kindShort || "Folder") : (cell.sizeText !== "--" ? cell.sizeText : cell.kindShort)
                    color: pane.itemInfoInk
                }
            }
        }
    }

    // Finder's soft edge: the icons fade out under the toolbar.
    Rectangle {
        id: topFade
        visible: pane.finder.iconBackgroundMode !== "picture"
        readonly property color fadeColor: pane.finder.iconBackgroundMode === "color" ? pane.finder.iconBackgroundColor : Finder.content
        y: Finder.windowRadius
        width: parent.width
        height: Math.max(0, pane.topOffset - y)
        gradient: Gradient {
            GradientStop { position: 0; color: topFade.fadeColor }
            GradientStop { position: 0.3; color: Qt.alpha(topFade.fadeColor, 0.62) }
            GradientStop { position: 1; color: Qt.alpha(topFade.fadeColor, 0) }
        }
    }

    // Over the icons and the empty space around them, below the toolbar.
    DropArea {
        id: drops
        anchors.fill: hits
        keys: ["text/uri-list"]
        onEntered: (drag) => pane.dragOver(drag)
        onPositionChanged: (drag) => pane.dragOver(drag)
        onExited: {
            pane.dropCell = -1;
            pane.finder.springLeft();
        }
        onDropped: (drop) => {
            const cell = pane.dropCell;
            pane.dropCell = -1;
            drop.accept(pane.finder.dropOn(drop.urls, cell >= 0 ? pane.model.urlAt(cell) : pane.finder.url, drop.supportedActions));
        }
    }
    Rectangle {
        anchors.fill: hits
        anchors.margins: 2
        radius: Finder.rowRadius
        color: "transparent"
        border.width: 3
        border.color: Theme.accent.bg
        visible: drops.containsDrag && pane.dropCell < 0 && !pane.finder.dragging
    }
}
