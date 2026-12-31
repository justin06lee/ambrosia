import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import QtMultimedia
import Ambrosia

// Finder's column view: the folders from the columns' root down to the
// window's side by side, each greying the item that leads on; then what the
// one item selected holds, or a preview of it if it's a file. The window's
// folder is the column in focus: keys, the selection and file operations
// work there as in the other views. Each column reads its own folder, and
// the window's model takes a column's listing as it moves into it.
// As in Finder, the columns run on under the toolbar, fading, and under
// the floating sidebar, blurred where they show around it.
FocusScope {
    id: pane

    required property var finder
    readonly property var model: finder.model
    // Where the sidebar ends, left of this pane: how far the columns run on under it.
    property real sidebarEdge: 0
    readonly property bool hscroll: strip.contentWidth > strip.width

    Rectangle {
        anchors.fill: parent
        color: Finder.columnGround
        z: -1
    }

    function clean(u) { const s = u.toString(); return s === "file:///" ? "file://" : s.replace(/\/+$/, ""); }

    // The folders from the root down to the window's.
    readonly property var chain: {
        const root = clean(finder.columnRoot), here = clean(finder.url);
        if (here !== root && !here.startsWith(root + "/") && !(root === "file://" && here.startsWith("file:///")))
            return [here];
        const out = [root];
        let at = root;
        for (const part of here.slice(root.length).split("/").filter(s => s !== "")) {
            at += "/" + part;
            out.push(at);
        }
        return out;
    }
    // ... and after them the one item selected: a folder's column, or a file's preview.
    readonly property var wanted: {
        const list = chain.map(u => ({ url: u, preview: false }));
        const one = Object.keys(finder.selectedSet);
        if (one.length === 1 && finder.current >= 0 && (finder.showPreview || finder.model.isDirAt(finder.current)))
            list.push({ url: clean(one[0]), preview: !finder.model.isDirAt(finder.current) });
        return list;
    }
    readonly property int focusIndex: chain.length - 1

    // The columns shown, kept in step with wanted at the end of each change
    // (a move into a column passes through no selection on its way), so a
    // column that stays keeps its place, its scroll and its reading.
    ListModel { id: columns }
    onWantedChanged: Qt.callLater(sync)
    Component.onCompleted: sync()
    function sync() {
        let keep = 0;
        while (keep < columns.count && keep < wanted.length
               && columns.get(keep).url === wanted[keep].url && columns.get(keep).preview === wanted[keep].preview)
            ++keep;
        if (keep < columns.count)
            columns.remove(keep, columns.count - keep);
        for (let i = keep; i < wanted.length; ++i)
            columns.append({ url: wanted[i].url, preview: wanted[i].preview, w: Finder.columnWidth });
        Qt.callLater(reveal);
    }

    // A file's preview, the last column, takes the room left in the window
    // (as Finder's does) when everything fits without horizontal scrolling;
    // once scrolled horizontally, keep the full column width so Quick Actions
    // and metadata are never squeezed to previewColumnMin.
    function previewWidth(start, w) {
        const target = Math.min(w, Finder.previewColumnWidth);
        if (start + Finder.previewColumnMin > strip.width)
            return target;
        return Math.max(Math.min(target, Finder.previewColumnMin), Math.min(target, strip.width - start));
    }

    // The focused column and the one after it in view, scrolling as little
    // as it takes.
    function reveal() {
        if (columns.count === 0)
            return;
        let x = 0;
        for (let i = 0; i < Math.min(focusIndex, columns.count); ++i)
            x += columns.get(i).w;
        let end = 0;
        for (let i = 0; i < columns.count; ++i)
            end += columns.get(i).preview ? previewWidth(end, columns.get(i).w) : columns.get(i).w;
        let to = strip.contentX;
        if (pane.LayoutMirroring.enabled) {
            // In RTL, column 0 is on the physical right and the deepest column is on the physical left (x = 0).
            const maxX = Math.max(0, end - strip.width);
            const focusLeft = Math.max(0, end - (x + (focusIndex < columns.count ? columns.get(focusIndex).w : 0)));
            const focusRight = Math.max(0, end - x);
            if (focusLeft < to)
                to = focusLeft;
            if (focusRight - to > strip.width)
                to = focusRight - strip.width;
            to = Math.max(0, Math.min(to, maxX));
        } else {
            if (end - to > strip.width)
                to = end - strip.width;
            if (x < to)
                to = x;
            to = Math.max(0, Math.min(to, end - strip.width));
        }
        if (Math.abs(to - strip.contentX) > 0.5) {
            scroll.to = to;
            scroll.restart();
        }
    }
    NumberAnimation { id: scroll; target: strip; property: "contentX"; duration: Theme.reduceMotion ? 0 : Theme.fade.base; easing.type: Easing.OutCubic }

    // The window's row in the focused column.
    function positionAt(row) {
        const col = repeater.itemAt(focusIndex);
        if (col && !col.preview)
            col.positionAt(finder.model.urlAt(row));
        reveal();
    }

    // The columns that have scrolled away to the left, under the sidebar:
    // blurred, they show in the window's margin around it (and through the
    // sidebar's glass, in the desktop's place: underSidebar).
    readonly property bool underSidebar: sidebarEdge > 0 && strip.contentX > 0
    ShaderEffectSource {
        x: pane.LayoutMirroring.enabled ? pane.width : -pane.sidebarEdge
        y: Finder.windowRadius // clear of the window's rounded corner
        width: pane.sidebarEdge
        height: pane.height - y
        visible: pane.underSidebar
        sourceItem: lane
        sourceRect: Qt.rect(strip.contentX - pane.sidebarEdge, y, width, height)
        layer.enabled: visible
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 0.8
            blurMax: 24
        }
    }

    // The columns run up under the toolbar from below the window's rounded
    // corners.
    Item {
        id: view
        y: Finder.windowRadius
        width: parent.width
        height: parent.height - y
        clip: true

        Flickable {
            id: strip
            y: -view.y
            width: parent.width
            height: pane.height
            contentWidth: lane.width
            contentHeight: height
            flickableDirection: Flickable.HorizontalFlick
            boundsBehavior: Flickable.StopAtBounds
            acceptedButtons: Qt.NoButton // the mouse drags items; the touchpad scrolls
            clip: true

            Row {
                id: lane
                x: pane.LayoutMirroring.enabled ? Math.max(0, strip.width - width) : 0
                height: strip.height
                Repeater {
                    id: repeater
                    model: columns
                    delegate: Item {
                        id: slot
                        required property int index
                        required property string url
                        required property bool preview
                        required property real w
                        width: preview ? pane.previewWidth(x, w) : w
                        height: lane.height
                        function positionAt(target) { loader.item?.positionAt?.(target); }

                        Loader {
                            id: loader
                            anchors.fill: parent
                            sourceComponent: slot.preview ? previewColumn : folderColumn
                        }
                        Component {
                            id: folderColumn
                            FolderColumn {
                                owner: pane
                                index: slot.index
                                url: slot.url
                            }
                        }
                        Component {
                            id: previewColumn
                            PreviewColumn { owner: pane }
                        }

                        // macOS 26 Column View vertical gutter track (11pt pill)
                        // with bottom || two-bar resize grip (1.5x5pt bars, 2pt gap).
                        // Dragging anywhere along the gutter resizes the column
                        // (with Option, every column).
                        Rectangle {
                            id: colGutter
                            z: -1
                            visible: !slot.preview
                            anchors.right: parent.right
                            y: Finder.columnTop + 3
                            width: 11
                            height: Math.max(24, parent.height - y - 16)
                            radius: 5.5
                            color: Finder.columnGutter
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 6
                                spacing: 2
                                Rectangle { width: 1.5; height: 6; radius: 0.75; color: Finder.columnGrip }
                                Rectangle { width: 1.5; height: 6; radius: 0.75; color: Finder.columnGrip }
                            }
                        }
                        Item {
                            visible: !slot.preview
                            anchors.right: parent.right
                            anchors.rightMargin: -1
                            y: Finder.columnTop
                            width: 14
                            height: parent.height - y - 16
                            HoverHandler { cursorShape: Qt.SizeHorCursor }
                            DragHandler {
                                property real from: 0
                                target: null
                                yAxis.enabled: false
                                cursorShape: Qt.SizeHorCursor
                                onActiveChanged: if (active) from = slot.w
                                onTranslationChanged: {
                                    if (!active)
                                        return;
                                    const dx = pane.LayoutMirroring.enabled ? -translation.x : translation.x;
                                    const w = Math.max(Finder.columnMin, from + dx);
                                    if (centroid.modifiers & Qt.AltModifier) {
                                        for (let i = 0; i < columns.count; ++i)
                                            columns.setProperty(i, "w", w);
                                    } else {
                                        columns.setProperty(slot.index, "w", w);
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Controls.ScrollBar.horizontal: Controls.ScrollBar {
                policy: Controls.ScrollBar.AsNeeded
                topPadding: 3
                bottomPadding: 3.5
                leftPadding: 10.5
                rightPadding: 10.5
                contentItem: Rectangle {
                    implicitHeight: 11
                    radius: height / 2
                    color: Finder.columnScrollThumb
                    opacity: (Theme.scrollBars === "always" || parent.active) && parent.size < 1 ? 1 : 0
                    Behavior on opacity { enabled: Theme.scrollBars !== "always"; NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                }
                background: Item {
                    visible: (Theme.scrollBars === "always" || parent.active) && parent.size < 1
                    implicitHeight: 17.5
                    Rectangle {
                        x: 10.5
                        y: 3
                        width: Math.max(0, parent.width - 21)
                        height: 11
                        radius: 5.5
                        color: Finder.columnGutter
                    }
                }
            }
        }
    }

    // Finder's soft edge: the columns fade out under the toolbar.
    Rectangle {
        x: pane.LayoutMirroring.enabled ? 0 : -pane.sidebarEdge
        y: Finder.windowRadius
        width: parent.width + pane.sidebarEdge
        height: Finder.columnTop - y
        gradient: Gradient {
            GradientStop { position: 0; color: Finder.columnGround }
            GradientStop { position: 0.3; color: Qt.alpha(Finder.columnGround, 0.62) }
            GradientStop { position: 1; color: Qt.alpha(Finder.columnGround, 0) }
        }
    }

    // One folder's column.
    component FolderColumn: Item {
        id: col

        required property var owner // the ColumnPane (inline components can't see its id)
        required property int index
        required property string url
        readonly property bool focused: index === owner.focusIndex
        // In a column before the focused one, the item leading on.
        readonly property string lead: index < owner.focusIndex && index + 1 < owner.wanted.length ? owner.wanted[index + 1].url : ""

        anchors.fill: parent

        FolderModel {
            id: folder
            url: col.url
            sortColumn: owner.model.sortColumn
            ascending: owner.model.ascending
            showHidden: owner.model.showHidden
        }

        // A row in view, below the toolbar, scrolling as little as it takes.
        function positionAt(target) {
            const row = folder.rowsOf([target])[0];
            if (row < 0)
                return;
            const top = row * Finder.columnRow;
            let to = list.contentY;
            if (top < to + Finder.columnRowsTop)
                to = top - Finder.columnRowsTop;
            else if (top + Finder.columnRow > to + list.height - list.bottomMargin)
                to = top + Finder.columnRow - list.height + list.bottomMargin;
            list.contentY = Math.max(-list.topMargin, Math.min(to, list.contentHeight + list.bottomMargin - list.height));
        }
        // A row's place in the window's folder (the focused column's rows
        // are the window's, read separately).
        function windowRow(row) {
            return row < 0 ? -1 : owner.model.rowsOf([folder.urlAt(row)])[0];
        }
        // Into this column, with this row's item selected (or none).
        function take(row) {
            owner.finder.browse(col.url, row >= 0 ? folder.urlAt(row) : null);
            return windowRow(row);
        }

        // Clicks and drags on the rows, from below the toolbar (its empty
        // space above them still moves the window), and under the rows, so
        // a name being edited takes its own clicks.
        Item {
            id: hits
            y: Finder.columnTop
            width: list.width
            height: list.height - y

            function rowAt(point) { return list.indexAt(point.x, point.y + y + list.contentY); }

            // A click selects in the focused column (with Ctrl or Shift, adds
            // to the selection), and moves the window into any other; a
            // click on the name of the one item selected renames it.
            TapHandler {
                id: tap
                acceptedModifiers: Qt.KeyboardModifierMask
                onTapped: (point) => {
                    const row = hits.rowAt(point.position);
                    renameSoon.stop();
                    if (!col.focused) {
                        col.take(row);
                        return;
                    }
                    const at = col.windowRow(row);
                    if (at < 0) {
                        owner.finder.clearSelection();
                        return;
                    }
                    const again = owner.finder.selectedCount === 1 && owner.finder.selected[at] === true
                        && tap.point.modifiers === Qt.NoModifier && list.onName(row, point.position.x);
                    owner.finder.click(at, tap.point.modifiers);
                    if (again) {
                        renameSoon.row = at;
                        renameSoon.start();
                    }
                }
                onDoubleTapped: (point) => {
                    renameSoon.stop();
                    const at = col.focused ? col.windowRow(hits.rowAt(point.position)) : col.take(hits.rowAt(point.position));
                    if (at >= 0)
                        owner.finder.open(at, tap.point.modifiers);
                }
            }
            Timer {
                id: renameSoon
                property int row: -1
                interval: 600
                onTriggered: owner.finder.beginRename(row)
            }
            // The shortcut menu, for the column's item (the window moves to
            // its column first, as a click does).
            TapHandler {
                acceptedButtons: Qt.RightButton
                onTapped: (point) => {
                    renameSoon.stop();
                    const row = hits.rowAt(point.position);
                    const at = col.focused ? col.windowRow(row) : col.take(row);
                    owner.finder.contextMenu(at, point.scenePosition.x, point.scenePosition.y);
                }
            }
            DragHandler {
                target: null
                enabled: !owner.finder.renaming
                onActiveChanged: {
                    if (!active)
                        return;
                    renameSoon.stop();
                    const row = hits.rowAt(centroid.pressPosition);
                    if (row < 0)
                        return;
                    const at = col.focused ? col.windowRow(row) : col.take(row);
                    if (at >= 0)
                        owner.finder.startDrag(at);
                }
            }
        }

        // The rows, from the window's top: they scroll up under the toolbar
        // and stop cleanly above the bottom horizontal scrollbar strip.
        ListView {
            id: list
            width: parent.width
            height: parent.height - (owner.hscroll ? 17 : 0)
            topMargin: Finder.columnRowsTop
            bottomMargin: 4
            clip: true
            model: folder
            reuseItems: true
            boundsBehavior: Flickable.StopAtBounds
            acceptedButtons: Qt.NoButton
            keyNavigationEnabled: false
            // No current item: a view gives its current item the keyboard
            // whenever its rows change, which would close a name being edited.
            currentIndex: -1
            highlightFollowsCurrentItem: false

            function onName(row, x) {
                const item = itemAtIndex(row);
                return item !== null && x >= item.nameStart && x <= item.nameEnd;
            }

            Controls.ScrollBar.vertical: Controls.ScrollBar {
                policy: Controls.ScrollBar.AsNeeded
                topPadding: Finder.columnTop + 3
                bottomPadding: owner.hscroll ? 17 : 34
                rightPadding: 0
                contentItem: Rectangle {
                    implicitWidth: 11
                    radius: width / 2
                    color: Finder.columnScrollThumb
                    opacity: (Theme.scrollBars === "always" || parent.active) && parent.size < 1 ? 1 : 0
                    Behavior on opacity { enabled: Theme.scrollBars !== "always"; NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                }
                background: null
            }

            delegate: Item {
                id: rowItem
                readonly property bool isDimmed: owner.finder.dimmed(name, isDir)
                required property int index
                required property string name
                required property string displayName
                required property bool isDir
                required property string badge
                required property url url
                required property var tags
                required property string thumb
                readonly property string key: owner.clean(url)
                // Selected in the focused column; leading on in an earlier one.
                readonly property bool chosen: col.focused ? owner.finder.selectedSet[url.toString()] === true : key === col.lead
                readonly property bool lit: (chosen && col.focused && owner.finder.looksActive) || (drops.row === index && !owner.finder.springDim)
                readonly property bool renaming: col.focused && owner.finder.renaming && owner.finder.editing.toString() === url.toString()
                readonly property real nameStart: nameLabel.x
                readonly property real nameEnd: nameLabel.x + nameLabel.paintedWidth

                width: list.width
                height: Finder.columnRow

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.columnInset
                    width: parent.width - 11 - 2 * Finder.columnInset
                    height: parent.height
                    radius: Finder.rowRadius
                    visible: rowItem.chosen || drops.row === rowItem.index
                    color: rowItem.lit ? Finder.listSelection : Finder.selectionInactive
                }
                readonly property color ink: lit ? Theme.accent.fg : Finder.listPrimaryInk

                FileIcon {
                    visible: owner.finder.colShowIcons
                    opacity: rowItem.isDimmed ? 0.45 : 1
                    anchors.left: parent.left
                    anchors.leftMargin: Finder.columnIconX
                    anchors.verticalCenter: parent.verticalCenter
                    size: Finder.columnIcon
                    kind: rowItem.isDir ? "folder" : "document"
                    badge: rowItem.badge
                    thumb: owner.finder.showIconPreview ? rowItem.thumb : ""
                    tint: rowItem.isDir && rowItem.tags.length > 0 ? rowItem.tags[0] : ""
                }
                // Its tags, before the chevron.
                TagDots {
                    id: dots
                    anchors.right: parent.right
                    anchors.rightMargin: Finder.columnChevron + 24
                    anchors.verticalCenter: parent.verticalCenter
                    colors: rowItem.tags
                    ring: rowItem.lit ? Finder.listSelection : rowItem.chosen ? Finder.selectionInactive : Finder.columnGround
                }
                Label {
                    id: nameLabel
                    visible: !rowItem.renaming
                    opacity: rowItem.isDimmed ? 0.45 : 1
                    readonly property real textStart: owner.finder.colShowIcons ? Finder.columnText : Finder.columnIconX
                    anchors.left: parent.left
                    anchors.leftMargin: textStart
                    anchors.right: parent.right
                    anchors.rightMargin: Finder.columnChevron + 14 + (dots.width > 0 ? dots.width + 8 : 0)
                    horizontalAlignment: Text.AlignLeft
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -0.5
                    font.pixelSize: owner.finder.colTextSize !== undefined ? owner.finder.colTextSize : 13
                    text: rowItem.displayName
                    weight: Font.Normal
                    elide: Text.ElideMiddle
                    color: rowItem.ink
                }
                Loader {
                    active: rowItem.renaming
                    anchors.left: nameLabel.left
                    anchors.leftMargin: -5
                    width: Math.min(item ? item.implicitWidth : 0, Math.max(24, parent.width - nameLabel.textStart + 5 - Finder.columnInset - 2))
                    height: Finder.columnRow - 4
                    anchors.verticalCenter: parent.verticalCenter
                    sourceComponent: RenameField {
                        finder: owner.finder
                        name: rowItem.name
                        isDir: rowItem.isDir
                    }
                }
                Glyph {
                    visible: rowItem.isDir
                    anchors.right: parent.right
                    anchors.rightMargin: Finder.columnChevron
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: -0.5
                    name: "columnDisclosure"
                    size: 10
                    color: rowItem.lit ? Theme.accent.fg : Theme.color.label.secondary
                }
            }
        }

        // Drops: on a folder's row, into it; anywhere else in the column,
        // into the column's folder (ringed, as Finder does).
        DropArea {
            id: drops
            property int row: -1
            y: Finder.columnTop
            width: list.width
            height: list.height - y
            keys: ["text/uri-list"]
            function over(drag) {
                const at = list.indexAt(drag.x, drag.y + y + list.contentY);
                row = at >= 0 && folder.isDirAt(at) && !(owner.finder.dragging && owner.finder.selectedSet[folder.urlAt(at).toString()]) ? at : -1;
                owner.finder.springOver(row >= 0 ? folder.urlAt(row) : "");
                drag.accept(drag.supportedActions & Qt.MoveAction ? Qt.MoveAction : Qt.CopyAction);
            }
            onEntered: (drag) => over(drag)
            onPositionChanged: (drag) => over(drag)
            onExited: {
                row = -1;
                owner.finder.springLeft();
            }
            onDropped: (drop) => {
                const at = row;
                row = -1;
                drop.accept(owner.finder.dropOn(drop.urls, at >= 0 ? folder.urlAt(at) : Qt.url(col.url), drop.supportedActions));
            }
        }
        Rectangle {
            anchors.fill: drops
            anchors.margins: 2
            radius: Finder.rowRadius
            color: "transparent"
            border.width: 3
            border.color: Theme.accent.bg
            visible: drops.containsDrag && drops.row < 0 && !(owner.finder.dragging && col.focused)
        }
    }

    // The one file selected: its icon, name, kind and size, and dates.
    // The one file selected, as Finder previews it: its picture, page or
    // text large in a slot above its name and kind, then its Information
    // and Tags (scrolling when they don't fit), and the quick actions at the
    // foot.
    component PreviewColumn: Item {
        id: preview
        required property var owner
        anchors.fill: parent
        readonly property bool one: owner.finder.current >= 0 && owner.finder.selectedCount === 1
        // Read again when the folder says the item changed (it was written
        // to: a picture turned by the button below).
        property int revision: 0
        Connections {
            target: preview.owner.model
            function onDataChanged(from, to, roles) {
                const row = preview.owner.finder.current;
                if (roles.length === 0 && preview.one && row >= from.row && row <= to.row) {
                    preview.revision += 1;
                    fileInfo.refresh();
                }
            }
        }
        readonly property var info: (revision, one ? owner.model.infoAt(owner.finder.current) : ({}))
        readonly property var times: (revision, one ? owner.model.timesAt(owner.finder.current) : ({}))
        readonly property bool picture: fileInfo.preview === "image"
        readonly property bool text: fileInfo.preview === "text"
        readonly property bool isVideo: fileInfo.preview === "video"
        readonly property bool isAudio: fileInfo.preview === "audio"
        readonly property bool isMedia: isVideo || isAudio
        readonly property bool mediaPlaying: colPlayer.playbackState === MediaPlayer.PlayingState
        onVisibleChanged: if (!visible) colPlayer.stop()
        MediaPlayer {
            id: colPlayer
            source: preview.visible && preview.isMedia ? (preview.info.url ?? "") : ""
            audioOutput: AudioOutput {}
            videoOutput: colVideoOut
            onSourceChanged: stop()
        }
        // An application shows as its icon, which nothing frames.
        readonly property bool app: (info.thumb ?? "").startsWith("image://icon/")
        // A document's page (a PDF, an SVG, an office file) is ruled at its
        // edge; a picture's corners are rounded.
        readonly property bool page: !picture || /\.(pdf|svgz?)$/i.test(info.name ?? "")

        readonly property real foot: height - Finder.previewPaneFoot - 17
        readonly property real textX: 13.0
        readonly property bool scrolls: scroller.contentHeight > scroller.height
        readonly property real rightInset: scrolls ? 27.0 : Finder.previewPaneValueRight
        readonly property real slotWidth: width - textX - rightInset
        readonly property real slotHeight: Math.min(Finder.previewSlotShare * (foot - Finder.previewSlotTop), Finder.previewSlotAspect * slotWidth)
        readonly property real nameBase: Finder.previewSlotTop + slotHeight + Finder.previewNameGap

        ItemInfo {
            id: fileInfo
            url: preview.info.url ?? ""
        }
        QtObject {
            id: nameStyle
            readonly property int size: 15
            readonly property int weight: 600
            readonly property real tracking: 0
        }

        // Preview column vertical scrollbar track (11pt pill) stopping above
        // the Quick Actions divider with its bottom || two-bar grip.
        Rectangle {
            id: previewGutter
            visible: (Theme.scrollBars === "always" || previewVBar.active) && preview.scrolls
            anchors.right: parent.right
            anchors.rightMargin: 3
            y: Finder.columnTop + 3
            width: 11
            height: Math.max(24, preview.foot - y - 20.5)
            radius: 5.5
            color: Finder.columnGutter
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 5
                spacing: 2
                Rectangle { width: 1.5; height: 5; radius: 0.75; color: Finder.columnGrip }
                Rectangle { width: 1.5; height: 5; radius: 0.75; color: Finder.columnGrip }
            }
        }

        Flickable {
            id: scroller
            width: parent.width
            height: preview.foot
            contentWidth: width
            contentHeight: Math.max(height, details.implicitHeight)
            interactive: contentHeight > height
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            Controls.ScrollBar.vertical: Controls.ScrollBar {
                id: previewVBar
                policy: Controls.ScrollBar.AsNeeded
                topPadding: Finder.columnTop + 3
                bottomPadding: 35
                rightPadding: 3
                contentItem: Rectangle {
                    implicitWidth: 11
                    radius: width / 2
                    color: Finder.columnScrollThumb
                    opacity: (Theme.scrollBars === "always" || parent.active) && parent.size < 1 ? 1 : 0
                    Behavior on opacity { enabled: Theme.scrollBars !== "always"; NumberAnimation { duration: Theme.reduceMotion ? 0 : Theme.fade.base } }
                }
                background: null
            }

            Item {
                id: slot
                x: preview.textX
                y: Finder.previewSlotTop
                width: preview.slotWidth
                height: preview.slotHeight

                // A text file's start, set in a page that fills the slot.
                Rectangle {
                    visible: preview.text
                    anchors.fill: parent
                    radius: 6
                    color: Finder.infoPage
                    border.width: 1
                    border.color: Finder.infoRule
                    clip: true
                    Text {
                        x: 9
                        y: 4
                        width: parent.width - 22
                        height: parent.height - 8
                        text: preview.text ? fileInfo.text.slice(0, 4000) : ""
                        textFormat: Text.PlainText
                        wrapMode: Text.Wrap
                        clip: true
                        font.family: "monospace"
                        font.pixelSize: 11
                        lineHeightMode: Text.FixedHeight
                        lineHeight: 13
                        color: Theme.color.label.primary
                        renderType: Text.NativeRendering
                    }
                }
                // Anything else: its thumbnail fitted to the slot (a page
                // ruled at its edge), or its icon until there is one.
                Thumbnail {
                    id: big
                    visible: !preview.text && !(preview.isVideo && preview.mediaPlaying)
                    readonly property real fitWidth: Math.min(slot.width, slot.height * aspect)
                    anchors.centerIn: parent
                    width: shown ? fitWidth : Finder.previewIcon
                    height: shown ? fitWidth / aspect : Finder.previewIcon
                    box: Math.max(slot.width, slot.height)
                    iconSize: Finder.previewIcon
                    url: preview.info.url ?? ""
                    source: preview.info.thumb ?? ""
                    isDir: preview.info.isDir ?? false
                    badge: preview.info.badge ?? ""
                }
                Rectangle {
                    visible: preview.isVideo && preview.mediaPlaying
                    anchors.fill: parent
                    radius: 6
                    color: "#000000"
                    clip: true
                    VideoOutput {
                        id: colVideoOut
                        anchors.fill: parent
                        fillMode: VideoOutput.PreserveAspectFit
                    }
                }
                Rectangle {
                    visible: preview.isMedia && (colMediaHover.containsMouse || !preview.mediaPlaying)
                    anchors.centerIn: parent
                    width: 44
                    height: 44
                    radius: 22
                    color: Qt.rgba(0, 0, 0, 0.58)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, 0.28)
                    Label {
                        anchors.centerIn: parent
                        anchors.horizontalCenterOffset: preview.mediaPlaying ? 0 : 1
                        text: preview.mediaPlaying ? "❚❚" : "▶"
                        font.pixelSize: 16
                        color: "#ffffff"
                    }
                }
                Rectangle {
                    visible: preview.isMedia && colPlayer.duration > 0 && (preview.mediaPlaying || colPlayer.position > 0)
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 8 }
                    height: 4
                    radius: 2
                    color: Qt.rgba(1, 1, 1, 0.28)
                    Rectangle {
                        width: Math.max(0, Math.min(parent.width, parent.width * (colPlayer.position / Math.max(1, colPlayer.duration))))
                        height: parent.height
                        radius: 2
                        color: "#ffffff"
                    }
                }
                MouseArea {
                    id: colMediaHover
                    anchors.fill: parent
                    enabled: preview.isMedia
                    hoverEnabled: true
                    cursorShape: preview.isMedia ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (preview.mediaPlaying)
                            colPlayer.pause();
                        else
                            colPlayer.play();
                    }
                }
                // A picture's corners rounded in the column's color; a
                // page's edge ruled.
                Rectangle {
                    visible: big.visible && big.shown && !preview.app
                    x: big.x - border.width
                    y: big.y - border.width
                    width: big.width + 2 * border.width
                    height: big.height + 2 * border.width
                    radius: (preview.page ? 3 : 5.5) + border.width
                    color: "transparent"
                    border.width: 5
                    border.color: Finder.columnGround
                }
                Rectangle {
                    visible: big.visible && big.shown && preview.page && !preview.app
                    x: big.x
                    y: big.y
                    width: big.width
                    height: big.height
                    radius: 3
                    color: "transparent"
                    border.width: 1
                    border.color: Finder.infoRule
                }
            }

            Label {
                x: preview.textX
                y: preview.nameBase - baselineOffset
                width: preview.slotWidth
                style: nameStyle
                color: Finder.listPrimaryInk
                text: preview.info.displayName || preview.info.name || ""
                elide: Text.ElideMiddle
            }
            Label {
                x: preview.textX
                y: preview.nameBase + Finder.previewKindGap - baselineOffset
                width: preview.slotWidth
                font.pixelSize: 13
                text: [preview.info.kind, preview.info.sizeText].filter(s => s && s !== "--").join(" - ")
                elide: Text.ElideRight
                color: Finder.listSecondaryInk
            }
            PreviewDetails {
                id: details
                width: scroller.width
                finder: preview.owner.finder
                item: fileInfo
                infoBase: preview.nameBase + Finder.previewKindGap + Finder.previewInfoGap
                textX: preview.textX
                valueRight: preview.rightInset
                primaryInk: Finder.listPrimaryInk
                rule: Finder.previewPaneRule
                dates: [["Created", preview.times.created], ["Modified", preview.times.modified], ["Last opened", preview.times.opened]]
            }
        }

        // The quick actions, ruled off from what scrolls above them.
        Rectangle {
            y: preview.foot - 0.5
            width: parent.width
            height: 1
            color: Finder.previewPaneRule
        }
        QuickActions {
            y: preview.foot
            width: Math.max(parent.width, Finder.columnWidth)
            name: preview.info.name ?? ""
            picture: preview.picture
            item: preview.info.url ?? ""
            finder: preview.owner.finder
        }
    }
}
