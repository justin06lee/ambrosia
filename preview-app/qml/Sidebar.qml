import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import Preview
import "view.mjs" as View

// The sidebar, flush and full height as Preview's: a PDF's pages (or a
// window's pictures) as thumbnails 159 across, the one in view on a
// highlight, each with its number (or name) under it; or the PDF's table
// of contents. A click goes there.
Item {
    id: sidebar
    LayoutMirroring.enabled: Theme.isRtl
    LayoutMirroring.childrenInherit: true

    required property Window window
    readonly property var view: window.view
    readonly property bool pdf: window.pdf

    function escapeHtml(text) {
        return String(text ?? "")
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;");
    }

    ListView {
        id: thumbs
        anchors.fill: parent
        visible: !sidebar.window.showingSearch && sidebar.window.sidebarMode === "thumbnails"
        clip: true
        bottomMargin: 10
        boundsBehavior: Flickable.StopAtBounds
        model: !visible ? 0 : sidebar.pdf ? sidebar.window.doc.pageCount : sidebar.window.files.length
        // The list keeps the one in view in sight.
        currentIndex: sidebar.view?.currentPage ?? 0
        highlight: null
        highlightMoveDuration: 0
        Controls.ScrollBar.vertical: ScrollThumb {}

        delegate: Item {
            id: cell
            required property int index
            readonly property bool current: sidebar.pdf && sidebar.view && (sidebar.view.shownPages ?? []).length === 2
                ? (index >= sidebar.view.shownPages[0] && index <= sidebar.view.shownPages[1])
                : ListView.isCurrentItem
            readonly property int quarter: sidebar.view?.turns[index] ?? 0
            readonly property size natural: sidebar.pdf ? (sidebar.window.doc.pageSizes[index] ?? Qt.size(612, 792)) : App.revision >= 0 ? App.imageSize(sidebar.window.files[index]) : Qt.size(0, 0)
            readonly property var shown: View.turned(natural, quarter)
            // As tall as its shape makes it, within reason for a very long or very wide one.
            readonly property int thumbHeight: shown.width > 0 ? View.clamp(Math.round(Look.thumbWidth * shown.height / shown.width), 40, 280) : 120
            readonly property color under: current ? Look.highlight(sidebar.window.looksActive) : Look.sidebarFill

            width: thumbs.width
            height: Look.thumbPad + thumbHeight + Look.thumbLabel + Look.thumbGap

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Look.thumbWidth + 2 * Look.thumbPad
                height: parent.height - Look.thumbGap
                radius: Look.thumbHighlightRadius
                color: cell.under
                visible: cell.current
            }
            // Subtle elevation halo behind unselected Light thumbnails.
            Rectangle {
                visible: !Look.dark && !cell.current
                anchors.left: frame.left
                anchors.leftMargin: -1
                y: frame.y
                width: frame.width + 2
                height: frame.height + 2
                radius: Look.thumbRadius + 1
                color: "#0c000000"
            }
            Item {
                id: frame
                anchors.horizontalCenter: parent.horizontalCenter
                y: Look.thumbPad
                width: Look.thumbWidth
                height: cell.thumbHeight
                clip: true

                Rectangle { anchors.fill: parent; color: "white"; visible: sidebar.pdf }
                Image {
                    anchors.centerIn: parent
                    width: cell.quarter % 2 !== 0 ? parent.height : parent.width
                    height: cell.quarter % 2 !== 0 ? parent.width : parent.height
                    rotation: cell.quarter * 90
                    // A picture changed here shows as it stands (edits.h).
                    source: sidebar.pdf ? "image://page/" + sidebar.window.doc.id + "/" + cell.index : App.revision >= 0 ? App.shownAs(sidebar.window.files[cell.index]) : ""
                    sourceSize.width: Math.round(Look.thumbWidth * Screen.devicePixelRatio * (cell.quarter % 2 !== 0 ? cell.thumbHeight / Look.thumbWidth : 1))
                    fillMode: Image.PreserveAspectFit
                    autoTransform: true
                    asynchronous: true
                    mipmap: true
                }
            }
            // The thumbnail's corners, rounded by what it lies on.
            Rectangle {
                anchors.fill: frame
                anchors.margins: -3
                radius: Look.thumbRadius + 3
                color: "transparent"
                border.width: 3
                border.color: cell.under
            }
            // Red macOS bookmark ribbon badge on bookmarked PDF page thumbnails
            Rectangle {
                visible: sidebar.pdf && (Prefs.bookmarks, Prefs.isBookmarked(sidebar.window.activeFile, cell.index))
                anchors.right: frame.right
                anchors.rightMargin: 6
                y: frame.y
                width: 9
                height: 14
                bottomLeftRadius: 2
                bottomRightRadius: 2
                color: "#ff3b30"
            }
            Label {
                anchors.left: frame.left
                y: frame.y + frame.height
                width: frame.width
                height: Look.thumbLabel
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideMiddle
                text: sidebar.pdf ? sidebar.window.pageLabelFor(cell.index) : App.name(sidebar.window.files[cell.index])
                style: Theme.text.footnote
                font.weight: cell.current ? 600 : 400
                color: cell.current ? "#ffffff" : Look.thumbLabelColor
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onPressed: (mouse) => {
                    if (mouse.button === Qt.RightButton)
                        sidebar.window.openThumbMenu(cell.index);
                }
                onClicked: (mouse) => {
                    if (mouse.button === Qt.LeftButton) {
                        sidebar.view.goToPage(cell.index);
                        sidebar.window.takeKeys();
                    }
                }
            }
        }
    }

    ListView {
        id: outline
        anchors.fill: parent
        anchors.topMargin: 4
        visible: !sidebar.window.showingSearch && sidebar.window.sidebarMode === "outline"
        clip: true
        bottomMargin: 10
        boundsBehavior: Flickable.StopAtBounds
        model: visible ? sidebar.window.doc.outline : []
        // The entry the page in view belongs to: the last at or before it.
        readonly property int here: {
            const page = sidebar.view?.currentPage ?? 0;
            const entries = sidebar.window.doc.outline;
            let at = -1;
            for (let i = 0; i < entries.length && entries[i].page <= page; ++i)
                at = i;
            return at;
        }
        Controls.ScrollBar.vertical: ScrollThumb {}

        delegate: Item {
            id: entry
            required property var modelData
            required property int index
            readonly property bool current: outline.here === index
            width: outline.width
            height: 28

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 10
                anchors.rightMargin: 10
                height: parent.height
                radius: 8
                color: Look.highlight(sidebar.window.looksActive)
                visible: entry.current
            }
            Label {
                anchors.left: parent.left
                anchors.leftMargin: 20 + entry.modelData.level * 14
                anchors.right: parent.right
                anchors.rightMargin: 20
                anchors.verticalCenter: parent.verticalCenter
                horizontalAlignment: Text.AlignLeft
                elide: Text.ElideRight
                text: entry.modelData.title
                color: entry.current && sidebar.window.looksActive ? Theme.accent.fg : Theme.color.label.primary
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    sidebar.view.jump(entry.modelData.page, entry.modelData.y);
                    sidebar.window.takeKeys();
                }
            }
        }
    }

    // Highlights and Notes list (View ▸ Highlights and Notes, ⌥⌘4).
    Item {
        id: highlightsPanel
        anchors.fill: parent
        visible: !sidebar.window.showingSearch && sidebar.window.sidebarMode === "highlights"

        function swatchFor(style) {
            if (style === "green") return "#34c759";
            if (style === "blue") return "#007aff";
            if (style === "pink") return "#ff2d55";
            if (style === "purple") return "#af52de";
            if (style === "underline" || style === "strike") return "#ff3b30";
            return "#ffcc00";
        }

        Column {
            visible: sidebar.window.currentHighlights.length === 0
            anchors.centerIn: parent
            width: parent.width - 24
            spacing: 4
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("No Highlights")
                style: Theme.text.headline
                color: Theme.color.label.secondary
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: qsTr("Select text and right-click or press ⌃⌘H to highlight.")
                style: Theme.text.footnote
                color: Theme.color.label.tertiary
            }
        }

        ListView {
            id: highlightsList
            anchors.fill: parent
            anchors.topMargin: 6
            bottomMargin: 10
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: highlightsPanel.visible ? sidebar.window.currentHighlights : []
                ScrollKeeper { scopeKey: "highlights" }
            Controls.ScrollBar.vertical: ScrollThumb {}

            delegate: Item {
                id: hlRow
                required property var modelData
                required property int index
                readonly property bool current: (sidebar.view?.currentPage ?? -1) === modelData.page
                readonly property bool lit: current && sidebar.window.looksActive
                width: highlightsList.width
                height: 54

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    height: parent.height - 4
                    radius: 8
                    color: hlRow.current ? Look.highlight(sidebar.window.looksActive)
                        : (hlArea.containsMouse ? (Look.dark ? "#16ffffff" : "#0c000000") : "transparent")
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    y: 10
                    width: 4
                    height: 30
                    radius: 2
                    color: hlRow.lit ? "#ffffff" : highlightsPanel.swatchFor(hlRow.modelData.style)
                }

                Column {
                    anchors.left: parent.left
                    anchors.leftMargin: 28
                    anchors.right: parent.right
                    anchors.rightMargin: 26
                    y: 7
                    spacing: 2
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: qsTr("Page %1").arg(sidebar.window.pageLabelFor(hlRow.modelData.page)) + (hlRow.modelData.style === "underline" ? (" · " + qsTr("Underline")) : hlRow.modelData.style === "strike" ? (" · " + qsTr("Strikethrough")) : "")
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                        color: hlRow.lit ? "#e6ffffff" : Theme.color.label.secondary
                    }
                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: hlRow.modelData.text || qsTr("Highlighted Text")
                        font.pixelSize: 12
                        color: hlRow.lit ? "#ffffff" : Theme.color.label.primary
                    }
                }

                MouseArea {
                    id: hlArea
                    anchors.fill: parent
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    hoverEnabled: true
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            highlightMenu.target = hlRow.modelData;
                            highlightMenu.open();
                            return;
                        }
                        if (sidebar.view)
                            sidebar.view.goToPage(hlRow.modelData.page);
                        sidebar.window.takeKeys();
                    }
                }

                Rectangle {
                    visible: hlArea.containsMouse || rmHlArea.containsMouse
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 18
                    height: 18
                    radius: 9
                    color: rmHlArea.containsMouse ? (hlRow.lit ? "#44ffffff" : "#22ff3b30") : "transparent"
                    Label {
                        anchors.centerIn: parent
                        text: "×"
                        font.pixelSize: 13
                        color: hlRow.lit ? "#ffffff" : Theme.color.label.secondary
                    }
                    MouseArea {
                        id: rmHlArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Prefs.removeHighlight(sidebar.window.activeFile, hlRow.modelData.id)
                    }
                }
            }
        }
    }

    // Bookmarks list (View ▸ Bookmarks, ⌥⌘5; Tools ▸ Add Bookmark, ⌘D).
    Item {
        id: bookmarksPanel
        anchors.fill: parent
        visible: !sidebar.window.showingSearch && sidebar.window.sidebarMode === "bookmarks"

        Column {
            visible: sidebar.window.currentBookmarks.length === 0
            anchors.centerIn: parent
            width: parent.width - 24
            spacing: 4
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("No Bookmarks")
                style: Theme.text.headline
                color: Theme.color.label.secondary
            }
            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                text: qsTr("Press ⌘D to bookmark a page.")
                style: Theme.text.footnote
                color: Theme.color.label.tertiary
            }
        }

        ListView {
            id: bookmarksList
            anchors.fill: parent
            anchors.topMargin: 6
            bottomMargin: 10
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: bookmarksPanel.visible ? sidebar.window.currentBookmarks : []
                ScrollKeeper { scopeKey: "bookmarks" }
            Controls.ScrollBar.vertical: ScrollThumb {}

            delegate: Item {
                id: bmRow
                required property var modelData
                required property int index
                readonly property bool current: (sidebar.view?.currentPage ?? -1) === modelData.page
                readonly property bool lit: current && sidebar.window.looksActive
                width: bookmarksList.width
                height: 36

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    height: parent.height - 2
                    radius: 8
                    color: bmRow.current ? Look.highlight(sidebar.window.looksActive)
                        : (bmArea.containsMouse ? (Look.dark ? "#16ffffff" : "#0c000000") : "transparent")
                }

                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: 6
                    height: 11
                    radius: 1.5
                    color: bmRow.lit ? "#ffffff" : "#ff3b30"
                }

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 28
                    anchors.right: parent.right
                    anchors.rightMargin: 26
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: bmRow.modelData.label
                    style: Theme.text.callout
                    color: bmRow.lit ? Theme.accent.fg : Theme.color.label.primary
                }

                Label {
                    visible: bmArea.containsMouse || rmBmArea.containsMouse
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    text: "×"
                    font.pixelSize: 14
                    color: bmRow.lit ? Theme.accent.fg : Theme.color.label.secondary
                    MouseArea {
                        id: rmBmArea
                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: Prefs.removeBookmark(sidebar.window.activeFile, bmRow.modelData.page)
                    }
                }

                MouseArea {
                    id: bmArea
                    anchors.fill: parent
                    anchors.rightMargin: 26
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    hoverEnabled: true
                    onClicked: (mouse) => {
                        if (mouse.button === Qt.RightButton) {
                            bookmarkMenu.target = bmRow.modelData;
                            bookmarkMenu.open();
                            return;
                        }
                        sidebar.view.goToPage(bmRow.modelData.page);
                        sidebar.window.takeKeys();
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: highlightMenu
        property var target: null
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Go to Page")
            enabled: highlightMenu.target !== null && sidebar.view !== null
            onTriggered: if (highlightMenu.target && sidebar.view) sidebar.view.goToPage(highlightMenu.target.page)
        }
        Platform.MenuItem {
            text: qsTr("Copy Highlighted Text")
            enabled: highlightMenu.target !== null && Boolean(highlightMenu.target.text)
            onTriggered: if (highlightMenu.target && highlightMenu.target.text) App.copy(highlightMenu.target.text)
        }
        Platform.MenuSeparator {}
        Platform.Menu {
            title: qsTr("Change Style")
            Platform.MenuItem { text: qsTr("Yellow"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "yellow"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "yellow") }
            Platform.MenuItem { text: qsTr("Green"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "green"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "green") }
            Platform.MenuItem { text: qsTr("Blue"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "blue"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "blue") }
            Platform.MenuItem { text: qsTr("Pink"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "pink"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "pink") }
            Platform.MenuItem { text: qsTr("Purple"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "purple"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "purple") }
            Platform.MenuSeparator {}
            Platform.MenuItem { text: qsTr("Underline"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "underline"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "underline") }
            Platform.MenuItem { text: qsTr("Strikethrough"); checkable: true; checked: (highlightMenu.target?.style ?? "") === "strike"; onTriggered: if (highlightMenu.target) Prefs.setHighlightStyle(sidebar.window.activeFile, highlightMenu.target.id, "strike") }
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Remove Highlight")
            enabled: highlightMenu.target !== null
            onTriggered: if (highlightMenu.target) Prefs.removeHighlight(sidebar.window.activeFile, highlightMenu.target.id)
        }
        Platform.MenuItem {
            text: qsTr("Remove All Highlights")
            enabled: sidebar.window.currentHighlights.length > 0
            onTriggered: Prefs.clearHighlights(sidebar.window.activeFile)
        }
    }

    Platform.Menu {
        id: bookmarkMenu
        property var target: null
        onAboutToShow: sidebar.window.menusOpen += 1
        onAboutToHide: sidebar.window.menusOpen = Math.max(0, sidebar.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Go to Page")
            enabled: bookmarkMenu.target !== null && sidebar.view !== null
            onTriggered: if (bookmarkMenu.target && sidebar.view) sidebar.view.goToPage(bookmarkMenu.target.page)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Remove Bookmark")
            enabled: bookmarkMenu.target !== null
            onTriggered: if (bookmarkMenu.target) Prefs.removeBookmark(sidebar.window.activeFile, bookmarkMenu.target.page)
        }
        Platform.MenuItem {
            text: qsTr("Remove All Bookmarks")
            enabled: sidebar.window.currentBookmarks.length > 0
            onTriggered: Prefs.clearBookmarks(sidebar.window.activeFile)
        }
    }

    // Search Results list: shown automatically while a PDF search query is active.
    Item {
        id: searchPanel
        anchors.fill: parent
        visible: sidebar.window.showingSearch

        Item {
            id: searchHeader
            width: parent.width
            height: 30

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.right: parent.right
                anchors.rightMargin: 60
                horizontalAlignment: Text.AlignLeft
                anchors.verticalCenter: parent.verticalCenter
                elide: Text.ElideRight
                text: sidebar.window.doc.searching
                    ? (sidebar.window.doc.matchCount > 0 ? qsTr("%1 matches…").arg(sidebar.window.doc.matchCount) : qsTr("Searching…"))
                    : (sidebar.window.doc.matchCount === 0 ? qsTr("No matches found")
                        : (sidebar.window.doc.matchCount === 1 ? qsTr("1 match") : qsTr("%1 matches").arg(sidebar.window.doc.matchCount)))
                style: Theme.text.footnote
                font.weight: 600
                color: Theme.color.label.secondary
            }

            Row {
                visible: sidebar.window.doc.matchCount > 0
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Repeater {
                    model: [
                        { dir: -1, label: sidebar.LayoutMirroring.enabled ? "›" : "‹", name: "Previous Match" },
                        { dir: 1, label: sidebar.LayoutMirroring.enabled ? "‹" : "›", name: "Next Match" }
                    ]
                    Rectangle {
                        required property var modelData
                        width: 22
                        height: 20
                        radius: 5
                        color: stepMouse.pressed ? Look.pressed : (stepMouse.containsMouse ? (Look.dark ? "#16ffffff" : "#10000000") : "transparent")
                        Accessible.role: Accessible.Button
                        Accessible.name: modelData.name
                        Label {
                            anchors.centerIn: parent
                            text: parent.modelData.label
                            font.pixelSize: 14
                            font.weight: 600
                            color: Theme.color.label.primary
                        }
                        MouseArea {
                            id: stepMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: sidebar.view.findNext(parent.modelData.dir)
                        }
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 0.5
                color: Look.sidebarRule
            }
        }

        ListView {
            id: searchList
            objectName: "searchResultsList"
            anchors.top: searchHeader.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.topMargin: 4
            bottomMargin: 10
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: searchPanel.visible ? (sidebar.window.searchSortMode, sidebar.window.doc.matchRevision, sidebar.window.sortedMatchSummaries()) : []
            currentIndex: sidebar.view?.currentMatch ?? -1
            onCurrentIndexChanged: {
                if (currentIndex >= 0 && currentIndex < count)
                    positionViewAtIndex(currentIndex, ListView.Contain);
            }
            Controls.ScrollBar.vertical: ScrollThumb {}

            delegate: Item {
                id: hit
                required property var modelData
                required property int index
                readonly property bool current: (sidebar.view?.currentMatch ?? -1) === modelData.index
                readonly property bool lit: current && sidebar.window.looksActive
                width: searchList.width
                height: hitCol.implicitHeight + 14

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    y: 2
                    height: parent.height - 4
                    radius: 8
                    color: Look.highlight(sidebar.window.looksActive)
                    visible: hit.current
                }
                Column {
                    id: hitCol
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    y: 7
                    spacing: 2

                    Label {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        text: qsTr("Page %1").arg(sidebar.window.pageLabelFor(hit.modelData.page))
                        font.pixelSize: 11
                        font.weight: 600
                        color: hit.lit ? Theme.accent.fg : Theme.color.label.secondary
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignLeft
                        textFormat: Text.RichText
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: hit.lit ? Theme.accent.fg : Theme.color.label.primary
                        text: sidebar.escapeHtml(hit.modelData.before)
                            + (hit.modelData.before !== "" ? " " : "")
                            + "<b>" + sidebar.escapeHtml(hit.modelData.term) + "</b>"
                            + (hit.modelData.after !== "" ? " " : "")
                            + sidebar.escapeHtml(hit.modelData.after)
                    }
                }
                Rectangle {
                    visible: !hit.current && hit.index < searchList.count - 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.bottom: parent.bottom
                    height: 0.5
                    color: Look.sidebarRule
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        sidebar.view.showMatch(hit.modelData.index);
                        sidebar.window.takeKeys();
                    }
                }
            }
        }
    }
}
