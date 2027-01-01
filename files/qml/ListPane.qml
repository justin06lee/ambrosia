import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia

// Finder's list view: sortable column headers, then one row per item on
// alternating stripes that run on down the empty space below. As in
// Finder, the rows slide up under the headers and the toolbar.
FocusScope {
    id: pane

    required property var finder
    readonly property var model: finder.model
    readonly property real stripeLeft: Finder.rowInsetLeft
    readonly property real stripeRight: width - Finder.rowInsetRight
    readonly property bool isPanel: finder.isPanel === true
    readonly property bool largeIcon: !isPanel && finder.listLargeIcon === true
    readonly property real rowH: largeIcon ? 36 : Finder.row
    readonly property int rowTextSize: finder.listTextSize !== undefined ? finder.listTextSize : 13
    readonly property real headerTopY: isPanel ? 64 : Finder.headerTop
    readonly property real headerH: isPanel ? 28.5 : Finder.headerHeight
    readonly property real listTopMargin: isPanel ? 98.5 : Finder.rowsTop
    readonly property color panelGround: isPanel ? (Theme.dark ? "#232221" : "#ffffff") : Finder.listGround
    readonly property color panelStripe: isPanel ? (Theme.dark ? "#30302e" : "#f4f5f5") : Finder.stripe
    // Column widths, as the header's dividers set them; Name takes the rest.
    property real dateW: isPanel ? 187 : Finder.dateColumn
    property real sizeW: Finder.sizeColumn
    property real kindW: isPanel ? 115 : Finder.kindColumn
    readonly property real effKindW: (searchColumns || finder.listShowKind) ? kindW : 0
    readonly property real effSizeW: (!searchColumns && finder.listShowSize) ? sizeW : 0
    readonly property real effDateW: (searchColumns || finder.listShowDate) ? dateW : 0
    // Keep Name readable (matching macOS Finder's list view on narrow / half-tile
    // windows): when secondary columns would crush Name below minNameEnd, extend
    // the table width and allow horizontal scrolling instead of squeezing Name.
    readonly property real minNameEnd: Finder.nameText + 180
    readonly property real secondaryW: searchColumns ? (dateW + kindW) : (effDateW + effSizeW + effKindW)
    readonly property real tableRight: Math.max(stripeRight - 1, minNameEnd + secondaryW)
    readonly property real tableStripeRight: tableRight + 1
    readonly property real tableW: tableStripeRight + Finder.rowInsetRight
    readonly property real maxScrollX: Math.max(0, tableW - width)
    property real scrollX: 0
    onMaxScrollXChanged: if (scrollX > maxScrollX) scrollX = maxScrollX
    readonly property real scrollOffsetX: Theme.isRtl ? (width - tableW + scrollX) : (-scrollX)
    // In Open/Save panels macOS 27.3 orders columns: Name | Size | Kind | Date Added.
    readonly property real dateX: isPanel ? (tableRight - effDateW) : (sizeX - effDateW)
    readonly property real kindX: isPanel ? (dateX - effKindW) : (tableRight - effKindW)
    readonly property real sizeX: isPanel ? (kindX - effSizeW) : (kindX - effSizeW)
    // Search results take Finder's columns instead: Name, Kind and Date
    // Last Opened (the Date column's width, with what it shows changed).
    readonly property bool searchColumns: finder.searching
    readonly property real openedX: tableRight - dateW
    readonly property real kindSearchX: openedX - kindW
    readonly property real nameEnd: searchColumns ? kindSearchX : (isPanel ? sizeX : dateX)
    readonly property var columns: searchColumns ? [
        { column: "name", title: qsTr("Name"), left: 0, textX: Finder.nameHeaderText, end: kindSearchX },
        { column: "kind", title: qsTr("Kind"), left: kindSearchX, textX: kindSearchX + 7, end: openedX },
        { column: "opened", title: qsTr("Date Last Opened"), left: openedX, textX: openedX + 7, end: tableRight },
    ] : isPanel ? [
        { column: "name", title: qsTr("Name"), left: 0, textX: Finder.nameHeaderText, end: sizeX },
    ].concat(
        finder.listShowSize ? [{ column: "size", title: qsTr("Size"), left: sizeX, textX: sizeX + 6.5, end: kindX }] : [],
        finder.listShowKind ? [{ column: "kind", title: qsTr("Kind"), left: kindX, textX: kindX + 7, end: dateX }] : [],
        finder.listShowDate ? [{ column: "date", title: qsTr("Date Added"), left: dateX, textX: dateX + 7, end: tableRight }] : []
    ) : [
        { column: "name", title: qsTr("Name"), left: 0, textX: Finder.nameHeaderText, end: dateX },
    ].concat(
        finder.listShowDate ? [{ column: "date", title: qsTr("Date Modified"), left: dateX, textX: dateX + 5.5, end: sizeX }] : [],
        finder.listShowSize ? [{ column: "size", title: qsTr("Size"), left: sizeX, textX: sizeX + 6.0, end: kindX }] : [],
        finder.listShowKind ? [{ column: "kind", title: qsTr("Kind"), left: kindX, textX: kindX + 5.5, end: tableRight }] : []
    )

    // A divider trades width between the columns either side of it; the
    // first one, between Name and Date Modified, takes it from Name.
    readonly property var minWidth: ({ name: 120, date: 82, size: 56, kind: 70 })
    property var resizeFrom: ({})
    function startResize() { resizeFrom = { date: dateW, size: sizeW, kind: kindW }; }
    function resize(divider, dx) {
        const from = resizeFrom, min = minWidth;
        const clamp = (v, lo, hi) => Math.max(lo, Math.min(hi, v));
        if (searchColumns) {
            if (divider === 1) {
                const room = tableStripeRight - from.date - Finder.nameText - min.name;
                kindW = clamp(from.kind - dx, min.kind, Math.max(min.kind, room));
            } else {
                const d = clamp(dx, min.kind - from.kind, from.date - min.date);
                kindW = from.kind + d;
                dateW = from.date - d;
            }
            return;
        }
        if (divider === 1) {
            const room = tableStripeRight - from.kind - from.size - Finder.nameText - min.name;
            dateW = clamp(from.date - dx, min.date, Math.max(min.date, room));
        } else if (divider === 2) {
            const d = clamp(dx, min.date - from.date, from.size - min.size);
            dateW = from.date + d;
            sizeW = from.size - d;
        } else {
            const d = clamp(dx, min.size - from.size, from.kind - min.kind);
            sizeW = from.size + d;
            kindW = from.kind - d;
        }
    }

    // A row in view, below the headers, scrolling as little as it takes.
    function positionAt(row) {
        if (pane.model.groupBy !== "none") {
            list.positionViewAtIndex(row, ListView.Contain);
            return;
        }
        const top = row * pane.rowH;
        let to = list.contentY;
        if (top < to + list.topMargin)
            to = top - list.topMargin;
        else if (top + pane.rowH > to + list.height - list.bottomMargin)
            to = top + pane.rowH - list.height + list.bottomMargin;
        list.contentY = Math.max(-list.topMargin, Math.min(to, list.contentHeight + list.bottomMargin - list.height));
    }

    // Drops: on a folder's row, into it; anywhere else, into this folder.
    property int dropRow: -1
    function dragOver(drag) {
        const row = list.indexAt(drag.x, drag.y + hits.y + list.contentY);
        dropRow = row >= 0 && model.isDirAt(row) && !(finder.dragging && finder.selected[row]) ? row : -1;
        finder.springOver(dropRow >= 0 ? model.urlAt(dropRow) : "");
        drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
    }
    // A folder sprung open under the drag: the row is another folder's now.
    Connections {
        target: pane.finder
        function onUrlChanged() { pane.dropRow = -1; }
    }

    // A narrow date column takes a shorter date, as Finder's does.
    readonly property real dateWidth: dateW - 12
    Label { id: dateProbe0; visible: false; text: "Sep 28, 2026 at 10:59 PM" }
    Label { id: dateProbe1; visible: false; text: "12/28/26, 10:59 PM" }
    Binding {
        target: pane.model
        property: "dateLevel"
        value: dateProbe0.implicitWidth <= pane.dateWidth ? 0 : dateProbe1.implicitWidth <= pane.dateWidth ? 1 : 2
    }

    // List ground behind rows and empty space below.
    Rectangle {
        anchors.fill: parent
        color: pane.panelGround
    }

    // Column headers
    Item {
        id: header
        y: pane.headerTopY
        z: 1 // over the rows sliding under it
        width: parent.width
        height: pane.headerH

        // macOS 26 raised toolbar+header surface (#312e2d Dark / #ffffff Light)
        // extending to the window top so scrolled rows sit cleanly underneath;
        // inside Open/Save panels, sits cleanly beneath the 64pt toolbar on panelGround.
        Rectangle {
            y: pane.isPanel ? 0 : -pane.headerTopY
            width: parent.width
            height: pane.isPanel ? parent.height : (parent.height + pane.headerTopY)
            color: pane.isPanel ? pane.panelGround : Finder.listHeaderFill
        }

        Item {
            id: headerColumnsClip
            anchors.fill: parent
            clip: true

            Item {
                x: pane.scrollOffsetX
                width: pane.tableW
                height: parent.height

                Repeater {
                    model: pane.columns
                    Item {
                        id: column
                        required property var modelData
                        required property int index
                        readonly property bool sorted: pane.model.sortColumn === modelData.column
                        readonly property real textX: modelData.textX
                        readonly property real end: modelData.end
                        anchors.left: parent.left
                        anchors.leftMargin: modelData.left
                        width: end - modelData.left
                        height: header.height
                        activeFocusOnTab: true
                        Accessible.role: Accessible.ColumnHeader
                        Accessible.name: sorted
                    ? (pane.model.ascending ? qsTr("%1, sorted ascending").arg(modelData.title) : qsTr("%1, sorted descending").arg(modelData.title))
                    : modelData.title
                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                const col = column.modelData.column;
                                if (pane.finder && typeof pane.finder.sortBy === "function") {
                                    const asc = column.sorted ? !pane.model.ascending : (col === "name" || col === "kind");
                                    pane.finder.sortBy(col, asc);
                                } else if (column.sorted) {
                                    pane.model.ascending = !pane.model.ascending;
                                } else {
                                    pane.model.sortColumn = col;
                                }
                                event.accepted = true;
                            }
                        }
                        Rectangle {
                            visible: column.activeFocus && column.focusReason === Qt.TabFocusReason
                            anchors.fill: parent
                            anchors.margins: 2
                            radius: 4
                            color: "transparent"
                            border.width: 2
                            border.color: Theme.accent.bg
                        }

                        Label {
                            anchors.left: parent.left
                            anchors.leftMargin: column.textX - column.modelData.left
                            anchors.right: parent.right
                            anchors.rightMargin: column.sorted ? 20 : 4
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 1.5
                            horizontalAlignment: Text.AlignLeft
                            text: column.modelData.title
                            style: Theme.text.caption
                            elide: Text.ElideRight
                            font.weight: column.sorted ? 700 : 600
                            color: column.sorted ? Finder.listHeaderSortedInk : Finder.listHeaderInk
                        }
                        Glyph {
                            visible: column.sorted
                            anchors.right: parent.right
                            anchors.rightMargin: 6
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.verticalCenterOffset: 1.5
                            name: pane.model.ascending ? "sortUp" : "sortDown"
                            size: 12
                            color: Finder.listHeaderSortedInk
                        }
                        Rectangle {
                            visible: column.index > 0
                            anchors.left: parent.left
                            y: 8
                            width: 1
                            height: 16
                            color: Finder.listHeaderDivider
                        }
                        TapHandler {
                            onTapped: (point) => {
                                if (column.index > 0 && (Theme.isRtl ? (column.width - point.position.x < 5) : (point.position.x < 5)))
                                    return; // the divider
                                const col = column.modelData.column;
                                if (pane.finder && typeof pane.finder.sortBy === "function") {
                                    const asc = column.sorted ? !pane.model.ascending : (col === "name" || col === "kind");
                                    pane.finder.sortBy(col, asc);
                                } else if (column.sorted) {
                                    pane.model.ascending = !pane.model.ascending;
                                } else {
                                    pane.model.sortColumn = col;
                                }
                            }
                        }
                        // The divider on the column's leading edge: drag to resize.
                        Item {
                            visible: column.index > 0
                            anchors.left: parent.left
                            anchors.leftMargin: -4
                            width: 9
                            height: parent.height
                            HoverHandler { cursorShape: Qt.SizeHorCursor }
                            DragHandler {
                                target: null
                                yAxis.enabled: false
                                cursorShape: Qt.SizeHorCursor
                                onActiveChanged: if (active) pane.startResize()
                                onTranslationChanged: if (active) pane.resize(column.index, Theme.isRtl ? -translation.x : translation.x)
                            }
                        }
                    }
                }
                // Trailing column edge divider (end of Kind column, logical offset = tableRight).
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: pane.tableRight
                    y: 8
                    width: 1
                    height: 16
                    color: Finder.listHeaderDivider
                }
            }
        }
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Finder.listHeaderRule
        }
        Rectangle {
            anchors.top: parent.bottom
            width: parent.width
            height: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
            color: Finder.listHeaderRuleLip
        }
    }

    // Clicks and drags on the rows, from below the headers (the toolbar's
    // empty space still moves the window), and under the rows, so a name
    // being edited takes its own clicks.
    Item {
        id: hits
        y: pane.headerTopY + pane.headerH
        width: list.width
        height: pane.height - y

        function rowAt(point) { return list.indexAt(point.x, point.y + y + list.contentY); }

        // One handler for the whole list: a row's click selects it (with
        // Ctrl or Shift, adds to the selection), a double click opens it,
        // and a click below the rows clears the selection. A click on a
        // folder's triangle opens it in place (with Option, everything in
        // it too) and leaves the selection alone.
        // A click on the name of the one item selected renames it, once
        // it's clear the click isn't the first of a double click.
        TapHandler {
            id: tap
            acceptedModifiers: Qt.KeyboardModifierMask
            onTapped: (point) => {
                const row = hits.rowAt(point.position);
                renameSoon.stop();
                if (list.onTriangle(row, point.position.x)) {
                    pane.model.setExpanded(row, !pane.model.isExpanded(row), tap.point.modifiers & Qt.AltModifier);
                } else if (row < 0) {
                    pane.finder.clearSelection();
                } else {
                    const again = pane.finder.selectedCount === 1 && pane.finder.selected[row] === true
                        && tap.point.modifiers === Qt.NoModifier && list.onName(row, point.position.x);
                    pane.finder.click(row, tap.point.modifiers);
                    if (again) {
                        renameSoon.row = row;
                        renameSoon.start();
                    }
                }
            }
            onDoubleTapped: (point) => {
                renameSoon.stop();
                const row = hits.rowAt(point.position);
                if (row >= 0 && !list.onTriangle(row, point.position.x))
                    pane.finder.open(row, tap.point.modifiers);
            }
        }
        Timer {
            id: renameSoon
            property int row: -1
            interval: 600
            onTriggered: pane.finder.beginRename(row)
        }
        // The shortcut menu: a right-click, or a Control-click as on a Mac.
        TapHandler {
            acceptedButtons: Qt.RightButton
            onTapped: (point) => {
                renameSoon.stop();
                pane.finder.contextMenu(hits.rowAt(point.position), point.scenePosition.x, point.scenePosition.y);
            }
        }
        // Pressing an item and dragging takes the selection along (the item
        // is selected first if it wasn't).
        DragHandler {
            target: null
            enabled: !pane.finder.renaming
            onActiveChanged: {
                if (!active)
                    return;
                renameSoon.stop();
                const p = centroid.pressPosition;
                const row = hits.rowAt(p);
                if (row >= 0 && !list.onTriangle(row, p.x))
                    pane.finder.startDrag(row);
            }
        }
    }

    // The rows, from the window's top: they scroll up under the headers and
    // the toolbar, from below the window's rounded corners.
    Item {
        id: view
        y: Finder.windowRadius
        width: parent.width
        height: parent.height - y
        clip: true

        // Stripes, behind the rows and down through the empty space (hidden when
        // Use Groups section headers break the uniform row pitch, as in Finder).
        Item {
            visible: pane.model.groupBy === "none"
            anchors.fill: list
            Repeater {
                model: Math.ceil(list.height / pane.rowH / 2) + 2
                Rectangle {
                    required property int index
                    readonly property real phase: (list.contentY + list.topMargin - list.originY) % (2 * pane.rowH)
                    anchors.left: parent.left
                    anchors.leftMargin: pane.stripeLeft
                    width: pane.stripeRight - pane.stripeLeft
                    y: list.topMargin + (2 * index + 1) * pane.rowH - phase
                    height: pane.rowH
                    radius: Finder.rowRadius
                    color: pane.panelStripe
                }
            }
        }

        ListView {
            id: list
            y: -view.y
            width: pane.width
            height: pane.height
            topMargin: pane.listTopMargin
            focus: true
            model: pane.model
            reuseItems: true
            boundsBehavior: Flickable.StopAtBounds
            Accessible.role: Accessible.Table
            Accessible.name: qsTr("%1 list").arg(pane.finder.title || qsTr("Files"))
            acceptedButtons: Qt.NoButton // the mouse drags items, not the list
            currentIndex: pane.finder.current
            highlightFollowsCurrentItem: false
            keyNavigationEnabled: false
            section.property: pane.model.groupBy !== "none" ? "group" : ""
            section.criteria: ViewSection.FullString
            section.delegate: Item {
                required property string section
                width: list.width
                height: 26
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: pane.stripeLeft
                    width: pane.stripeRight - pane.stripeLeft
                    height: parent.height
                    color: Finder.listGround
                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: section
                        font.pixelSize: 12
                        font.weight: 600
                        color: Theme.color.label.secondary
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: 1 / Math.max(0.5, Screen.devicePixelRatio || 1)
                        color: Finder.listHeaderRule
                    }
                }
            }

            // Whether a point in a row is on its disclosure triangle, or its name.
            function logicalX(x) {
                return Theme.isRtl ? (list.width - x + pane.scrollX) : (x + pane.scrollX);
            }
            function onTriangle(row, x) {
                if (row < 0 || !pane.model.isDirAt(row))
                    return false;
                const depth = list.itemAtIndex(row)?.depth ?? 0;
                return Math.abs(logicalX(x) - (Finder.disclosureX + depth * Finder.indent)) <= 9;
            }
            function onName(row, x) {
                const item = list.itemAtIndex(row);
                const sx = logicalX(x);
                return item !== null && sx >= item.nameStart && sx <= item.nameEnd;
            }

            Controls.ScrollBar.vertical: Controls.ScrollBar {
                policy: Controls.ScrollBar.AsNeeded
                topPadding: list.topMargin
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
                id: rowItem
                // In another app's panel, what can't be chosen is dimmed.
                opacity: pane.finder.dimmed(name, isDir) ? 0.4 : 1
                required property int index
                required property string name
                required property string displayName
                required property string dateText
                required property string openedText
                required property string sizeText
                required property string kind
                required property string kindShort
                required property int depth
                required property bool expanded
                required property bool isDir
                required property string badge
                required property url url
                required property var tags
                required property string thumb
                readonly property bool selected: pane.finder.selected[index] === true || (pane.dropRow === index && !pane.finder.springDim)
                readonly property bool renaming: pane.finder.renaming && pane.finder.editing.toString() === url.toString()
                readonly property real nameStart: Finder.nameText + (pane.largeIcon ? 16 : 0) + rowItem.indent
                readonly property real nameEnd: nameStart + nameLabel.paintedWidth

                width: list.width
                height: pane.rowH
                clip: true

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: pane.stripeLeft
                    width: pane.stripeRight - pane.stripeLeft
                    height: parent.height
                    radius: Finder.rowRadius
                    visible: rowItem.selected
                    color: pane.finder.looksActive ? Finder.listSelection : Finder.selectionInactive
                }
                readonly property color ink: selected && pane.finder.looksActive ? Theme.accent.fg : Finder.listPrimaryInk
                readonly property color softInk: selected && pane.finder.looksActive ? Theme.accent.fg : Finder.listSecondaryInk

                readonly property real indent: depth * Finder.indent

                Item {
                    id: rowScroll
                    x: pane.scrollOffsetX
                    width: pane.tableW
                    height: parent.height

                Glyph {
                    visible: rowItem.isDir
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.disclosureX + rowItem.indent - width / 2
                    anchors.verticalCenter: parent.verticalCenter
                    name: "disclosure"
                    size: 14
                    color: rowItem.softInk
                    rotation: rowItem.expanded ? 90 : (Theme.isRtl ? 180 : 0)
                    Behavior on rotation {
                        enabled: !list.moving
                        NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.OutCubic }
                    }
                }
                FileIcon {
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.nameText - 21 + rowItem.indent
                    anchors.verticalCenter: parent.verticalCenter
                    size: pane.largeIcon ? 32 : Finder.listIcon
                    kind: rowItem.isDir ? "folder" : "document"
                    thumb: pane.finder.showIconPreview ? rowItem.thumb : ""
                    tint: rowItem.isDir && rowItem.tags.length > 0 ? rowItem.tags[0] : ""
                }
                // Its tags, at the trailing end of the Name column.
                TagDots {
                    id: dots
                    anchors.left: parent.left
                    anchors.leftMargin: pane.nameEnd - 8.5 - width
                    anchors.verticalCenter: parent.verticalCenter
                    colors: rowItem.tags
                    ring: rowItem.selected ? (pane.finder.looksActive ? Theme.accent.bg : Finder.selectionInactive)
                        : rowItem.index % 2 ? Finder.stripe : Finder.content
                }
                Label {
                    id: nameLabel
                    visible: !rowItem.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: rowItem.nameStart
                    width: Math.max(0, pane.nameEnd - rowItem.nameStart - 8 - (dots.width > 0 ? dots.width + 8 : 0))
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    font.pixelSize: pane.rowTextSize
                    font.weight: 400
                    text: rowItem.displayName
                    elide: Text.ElideMiddle
                    color: rowItem.ink
                }
                Loader {
                    active: rowItem.renaming
                    anchors.left: parent.left
                    anchors.leftMargin: rowItem.nameStart - 5
                    width: Math.min(item ? item.implicitWidth : 0, Math.max(0, pane.nameEnd - (rowItem.nameStart - 5) - 4))
                    height: Math.min(Finder.row, pane.rowH) - 2
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: RenameField {
                        finder: pane.finder
                        name: rowItem.name
                        isDir: rowItem.isDir
                    }
                }
                Label {
                    visible: pane.searchColumns || pane.finder.listShowDate
                    anchors.left: parent.left
                    anchors.leftMargin: (pane.searchColumns ? pane.openedX : pane.dateX) + (pane.isPanel ? 7.5 : 8.5)
                    width: Math.max(0, pane.dateW - 14)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    font.pixelSize: pane.rowTextSize
                    font.weight: 400
                    text: pane.searchColumns ? rowItem.openedText : rowItem.dateText
                    elide: Text.ElideRight
                    color: rowItem.softInk
                }
                Label {
                    visible: !pane.searchColumns && pane.finder.listShowSize
                    anchors.left: parent.left
                    anchors.leftMargin: pane.sizeX + 6
                    width: Math.max(0, pane.sizeW - 12)
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignRight
                    elide: Text.ElideRight
                    font.pixelSize: pane.rowTextSize
                    font.weight: 400
                    text: rowItem.sizeText
                    color: rowItem.softInk
                }
                // Finder cuts a kind in the middle, after trying its short name.
                Label {
                    id: kindLabel
                    visible: pane.searchColumns || pane.finder.listShowKind
                    anchors.left: parent.left
                    anchors.leftMargin: (pane.searchColumns ? pane.kindSearchX : pane.kindX) + 8
                    width: pane.kindW - 12
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    horizontalAlignment: Text.AlignLeft
                    font.pixelSize: pane.rowTextSize
                    font.weight: 400
                    text: kindFull.width > width ? rowItem.kindShort : rowItem.kind
                    elide: Text.ElideMiddle
                    color: rowItem.softInk
                    TextMetrics { id: kindFull; font: kindLabel.font; text: rowItem.kind }
                }
                }
            }
        }
        // Horizontal scrolling when the window is narrower than Name + secondary columns.
        WheelHandler {
            enabled: pane.maxScrollX > 0
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: (event) => {
                let dx = event.pixelDelta.x !== 0 ? -event.pixelDelta.x
                    : (event.angleDelta.x !== 0 ? -event.angleDelta.x / 2
                        : ((event.modifiers & Qt.ShiftModifier) && event.angleDelta.y !== 0 ? -event.angleDelta.y / 2 : 0));
                if (dx === 0) {
                    event.accepted = false;
                    return;
                }
                pane.scrollX = Math.max(0, Math.min(pane.maxScrollX, pane.scrollX + dx));
                hBarFade.restart();
                event.accepted = true;
            }
        }
        Timer {
            id: hBarFade
            interval: 800
        }
        Item {
            id: hScrollBar
            visible: pane.maxScrollX > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 8; rightMargin: 8; bottomMargin: 3 }
            height: 8
            z: 3
            HoverHandler { id: hBarHover }
            Rectangle {
                readonly property real totalW: pane.tableStripeRight + Finder.rowInsetRight
                readonly property real thumbW: Math.max(36, Math.round(parent.width * Math.min(1, pane.width / Math.max(1, totalW))))
                x: pane.maxScrollX > 0 ? Math.round((parent.width - thumbW) * (pane.scrollX / pane.maxScrollX)) : 0
                y: 1
                width: thumbW
                height: 6
                radius: 3
                color: Theme.color.label.tertiary
                opacity: (hBarHover.hovered || hBarDrag.active || hBarFade.running) ? 0.85 : 0
                Behavior on opacity { NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                DragHandler {
                    id: hBarDrag
                    target: null
                    yAxis.enabled: false
                    property real startScrollX: 0
                    onActiveChanged: if (active) startScrollX = pane.scrollX
                    onTranslationChanged: {
                        if (!active || pane.maxScrollX <= 0) return;
                        const track = Math.max(1, hScrollBar.width - parent.width);
                        pane.scrollX = Math.max(0, Math.min(pane.maxScrollX, startScrollX + (translation.x / track) * pane.maxScrollX));
                    }
                }
            }
        }
    }
    // Over the rows and the empty space below them (not inside the list,
    // whose content ends with its last row).
    DropArea {
        id: drops
        anchors.fill: hits
        keys: ["text/uri-list"]
        onEntered: (drag) => pane.dragOver(drag)
        onPositionChanged: (drag) => pane.dragOver(drag)
        onExited: {
            pane.dropRow = -1;
            pane.finder.springLeft();
        }
        onDropped: (drop) => {
            const row = pane.dropRow;
            pane.dropRow = -1;
            drop.accept(pane.finder.dropOn(drop.urls, row >= 0 ? pane.model.urlAt(row) : pane.finder.url, drop.supportedActions));
        }
    }
    // Into this folder: Finder rings the whole list.
    Rectangle {
        anchors.fill: hits
        anchors.margins: 2
        radius: Finder.rowRadius
        color: "transparent"
        border.width: 3
        border.color: Theme.accent.bg
        visible: drops.containsDrag && pane.dropRow < 0 && !pane.finder.dragging
    }
}
