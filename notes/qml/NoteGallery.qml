import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Effects
import Qt.labs.platform as Platform
import Ambrosia
import Notes
import "notes.mjs" as Logic

// macOS 27.3 Notes Gallery View (View ▸ as Gallery, ⌘2): responsive grid of
// note preview cards grouped under Pinned & date section headers. Single click
// selects a note (gold selection ring); double-click opens it in the editor.
Item {
    id: gallery

    required property var window
    readonly property bool front: window.looksActive
    readonly property bool dark: Look.dark
    readonly property int cardWidth: 204
    readonly property int cardPreviewH: 132
    readonly property int cardGap: 18

    function localizeHeading(title) {
        switch (String(title ?? "")) {
        case "Pinned": return qsTr("Pinned");
        case "Notes": return qsTr("Notes");
        case "Today": return qsTr("Today");
        case "Yesterday": return qsTr("Yesterday");
        case "Previous 7 Days": return qsTr("Previous 7 Days");
        case "Previous 30 Days": return qsTr("Previous 30 Days");
        case "Earlier": return qsTr("Earlier");
        case "January": return qsTr("January");
        case "February": return qsTr("February");
        case "March": return qsTr("March");
        case "April": return qsTr("April");
        case "May": return qsTr("May");
        case "June": return qsTr("June");
        case "July": return qsTr("July");
        case "August": return qsTr("August");
        case "September": return qsTr("September");
        case "October": return qsTr("October");
        case "November": return qsTr("November");
        case "December": return qsTr("December");
        default: return String(title ?? "");
        }
    }
    function localizeTitle(title) {
        if (title === "New Note") return qsTr("New Note");
        if (title === "Locked Note") return qsTr("Locked Note");
        return String(title ?? "");
    }
    function localizeSnippet(snippet) {
        if (snippet === "No additional text") return qsTr("No additional text");
        if (snippet === "Locked") return qsTr("Locked");
        return String(snippet ?? "");
    }

    function take() {
        keys.forceActiveFocus();
    }

    Rectangle {
        anchors.fill: parent
        color: Look.noteFill
    }

    Item {
        id: keys
        Keys.onPressed: (event) => {
            if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
                return;
            if (event.key === Qt.Key_Left || event.key === Qt.Key_Up) {
                gallery.window.step(-1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Right || event.key === Qt.Key_Down) {
                gallery.window.step(1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Home) {
                gallery.window.step(-100000);
                event.accepted = true;
            } else if (event.key === Qt.Key_End) {
                gallery.window.step(100000);
                event.accepted = true;
            } else if (event.key === Qt.Key_Backspace || event.key === Qt.Key_Delete) {
                if (gallery.window.chosen !== "")
                    gallery.window.deleteNote(gallery.window.chosen);
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                if (gallery.window.chosen !== "")
                    gallery.window.openFromGallery(gallery.window.chosen);
                event.accepted = true;
            }
        }
    }

    Label {
        anchors.centerIn: parent
        visible: gallery.window.listed.length === 0
        text: gallery.window.found ? qsTr("No Results") : qsTr("No Notes")
        font.pixelSize: 17
        color: Look.note
    }

    GridTrashFolderHeader {
        id: deletedGalleryBanner
        objectName: "recentlyDeletedGalleryHeader"
        visible: gallery.window.folder === Logic.deleted
        width: parent.width
        dark: Look.dark
        color: Look.noteFill
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 0.5
            color: Look.rule
        }
    }

    Flickable {
        id: flick
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: deletedGalleryBanner.visible ? deletedGalleryBanner.bottom : parent.top
        anchors.bottom: parent.bottom
        contentWidth: width
        contentHeight: Math.max(height, layoutData.totalHeight + 44)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}
        Accessible.role: Accessible.List
        Accessible.name: qsTr("Notes gallery")

        readonly property real usableWidth: Math.max(gallery.cardWidth, flick.width - 48)
        readonly property int cols: Math.max(1, Math.floor((usableWidth + gallery.cardGap) / (gallery.cardWidth + gallery.cardGap)))
        readonly property int cardHeight: gallery.cardPreviewH + 46

        readonly property var layoutData: {
            if (!gallery.visible)
                return { rows: [], totalHeight: 0 };
            const parts = gallery.window.parts ?? [];
            const c = flick.cols;
            const ch = flick.cardHeight;
            const gap = gallery.cardGap;
            const out = [];
            let y = 16;
            for (let p = 0; p < parts.length; ++p) {
                const sec = parts[p];
                if (p > 0) y += 22;
                if (sec.title !== "") {
                    out.push({ kind: "header", y: y, h: 22, title: sec.title, key: "h:" + p + ":" + sec.title });
                    y += 22 + 12;
                }
                const list = sec.rows ?? [];
                for (let i = 0; i < list.length; i += c) {
                    const slice = list.slice(i, i + c);
                    out.push({ kind: "cards", y: y, h: ch, cards: slice, key: "r:" + p + ":" + i });
                    y += ch + gap;
                }
                if (list.length > 0) y -= gap;
            }
            return { rows: out, totalHeight: y };
        }

        readonly property var visibleRows: {
            const all = layoutData.rows;
            const n = all.length;
            if (n === 0) return [];
            const top = Math.max(0, flick.contentY - 320);
            const bot = flick.contentY + Math.max(flick.height, 400) + 320;
            let lo = 0, hi = n;
            while (lo < hi) {
                const mid = (lo + hi) >> 1;
                if (all[mid].y + all[mid].h < top) lo = mid + 1;
                else hi = mid;
            }
            const vis = [];
            for (let i = lo; i < n && all[i].y <= bot; ++i)
                vis.push(all[i]);
            return vis;
        }

        Item {
            id: sectionsCol
            anchors.left: parent.left
            anchors.leftMargin: 24
            y: 0
            width: flick.usableWidth
            height: flick.layoutData.totalHeight

            Repeater {
                model: flick.visibleRows
                Item {
                    id: rowWrap
                    required property var modelData
                    anchors.left: parent.left
                    anchors.right: parent.right
                    y: modelData.y
                    height: modelData.h

                    Label {
                        visible: rowWrap.modelData.kind === "header"
                        anchors.left: parent.left
                        anchors.right: parent.right
                        horizontalAlignment: Text.AlignLeft
                        elide: Text.ElideRight
                        text: rowWrap.modelData.kind === "header" ? gallery.localizeHeading(rowWrap.modelData.title) : ""
                        font.pixelSize: 15
                        font.weight: 700
                        color: Look.text
                    }

                    Row {
                        visible: rowWrap.modelData.kind === "cards"
                        anchors.left: parent.left
                        spacing: gallery.cardGap

                        Repeater {
                            model: rowWrap.modelData.kind === "cards" ? rowWrap.modelData.cards : []
                            Item {
                                id: cardItem
                                required property var modelData
                                readonly property bool chosen: modelData.key === gallery.window.chosen
                                readonly property string pic: Logic.firstImageOf(modelData.pictures)
                                width: gallery.cardWidth
                                height: gallery.cardPreviewH + 46
                                Accessible.role: Accessible.ListItem
                                Accessible.name: gallery.localizeTitle(modelData.title) || qsTr("Note")

                                // Preview sheet
                                Rectangle {
                                    id: sheet
                                    width: parent.width
                                    height: gallery.cardPreviewH
                                    radius: 11
                                    color: gallery.dark ? "#2c2b2a" : "#ffffff"
                                    border.width: cardItem.chosen ? 2 : 0.75
                                    border.color: cardItem.chosen
                                        ? (gallery.front ? Look.tint : (gallery.dark ? "#6a6968" : "#bdbdbd"))
                                        : (gallery.dark ? "#3d3c3b" : "#e2e2e2")

                                    // Optional attachment image thumbnail
                                    Image {
                                        visible: cardItem.pic !== ""
                                        anchors.fill: parent
                                        anchors.margins: 2
                                        source: cardItem.pic !== "" ? Places.url(Store.attachments + "/" + cardItem.pic) : ""
                                        sourceSize: Qt.size(400, 260)
                                        fillMode: Image.PreserveAspectCrop
                                        autoTransform: true
                                        asynchronous: true
                                    }

                                    // Locked note cover in gallery card
                                    Column {
                                        visible: !!cardItem.modelData.locked
                                        anchors.centerIn: parent
                                        spacing: 6
                                        Glyph {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            name: !!gallery.window.unlockedPasswords[cardItem.modelData.key] ? "unlock" : "lock"
                                            size: 26
                                            color: Look.tint
                                        }
                                        Label {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: qsTr("Locked")
                                            font.pixelSize: 11
                                            color: Look.note
                                        }
                                    }

                                    // Text preview when no image and not locked
                                    Column {
                                        visible: cardItem.pic === "" && !cardItem.modelData.locked
                                        anchors.fill: parent
                                        anchors.margins: 12
                                        spacing: 4
                                        clip: true

                                        Label {
                                            width: parent.width
                                            text: gallery.localizeTitle(cardItem.modelData.title)
                                            font.pixelSize: 12
                                            font.weight: 700
                                            elide: Text.ElideRight
                                            color: Look.text
                                        }
                                        Label {
                                            width: parent.width
                                            text: gallery.localizeSnippet(cardItem.modelData.snippet)
                                            font.pixelSize: 11
                                            wrapMode: Text.Wrap
                                            maximumLineCount: 4
                                            elide: Text.ElideRight
                                            color: Look.note
                                        }
                                        Flow {
                                            visible: (cardItem.modelData.tags ?? []).length > 0
                                            width: parent.width
                                            spacing: 4
                                            Repeater {
                                                model: (cardItem.modelData.tags ?? []).slice(0, 3)
                                                Rectangle {
                                                    required property string modelData
                                                    width: tagLbl.implicitWidth + 10
                                                    height: 16
                                                    radius: 4
                                                    color: gallery.dark ? "#3f3822" : "#fdf3d0"
                                                    Label {
                                                        id: tagLbl
                                                        anchors.centerIn: parent
                                                        text: "#" + parent.modelData
                                                        font.pixelSize: 10
                                                        font.weight: 500
                                                        color: Look.tint
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                // Below-card title + date/folder caption
                                Label {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 2
                                    anchors.right: parent.right
                                    anchors.rightMargin: 2
                                    y: gallery.cardPreviewH + 6
                                    text: gallery.localizeTitle(cardItem.modelData.title)
                                    font.pixelSize: 12
                                    font.weight: 600
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    color: Look.text
                                }
                                Label {
                                    anchors.left: parent.left
                                    anchors.leftMargin: 2
                                    anchors.right: parent.right
                                    anchors.rightMargin: 2
                                    y: gallery.cardPreviewH + 23
                                    text: Logic.rowDate(gallery.window.dateOf(cardItem.modelData), gallery.window.now, App.hour24)
                                        + (gallery.window.folder === Logic.everything && cardItem.modelData.folder ? (" · " + (cardItem.modelData.folder === Logic.home ? qsTr("Notes") : cardItem.modelData.folder)) : "")
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    color: Look.note
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: (mouse) => {
                                        gallery.window.choose(cardItem.modelData.key);
                                        gallery.take();
                                        if (mouse.button === Qt.RightButton) {
                                            cardMenu.about = cardItem.modelData.key;
                                            cardMenu.open();
                                        }
                                    }
                                    onDoubleClicked: (mouse) => {
                                        if (mouse.button === Qt.LeftButton)
                                            gallery.window.openFromGallery(cardItem.modelData.key);
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    Platform.Menu {
        id: cardMenu
        property string about: ""
        onAboutToShow: gallery.window.menusOpen += 1
        onAboutToHide: gallery.window.menusOpen = Math.max(0, gallery.window.menusOpen - 1)
        readonly property var row: about !== "" ? gallery.window.rowOf(about) : null
        readonly property bool gone: row?.folder === Logic.deleted
        readonly property bool locked: !!row?.locked
        Platform.MenuItem { text: qsTr("Open Note"); onTriggered: gallery.window.openFromGallery(cardMenu.about) }
        Platform.MenuItem { text: qsTr("Open Note in New Window"); onTriggered: gallery.window.openWindow(cardMenu.about) }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            visible: cardMenu.row !== null && !cardMenu.gone
            text: cardMenu.row?.pinned ? qsTr("Unpin Note") : qsTr("Pin Note")
            onTriggered: gallery.window.togglePin(cardMenu.about)
        }
        Platform.MenuItem {
            visible: cardMenu.row !== null && !cardMenu.gone && !cardMenu.locked
            text: qsTr("Duplicate Note")
            onTriggered: gallery.window.duplicateNote(cardMenu.about)
        }
        Platform.MenuItem {
            visible: cardMenu.row !== null && !cardMenu.gone
            text: cardMenu.locked ? qsTr("Remove Lock…") : qsTr("Lock Note…")
            onTriggered: cardMenu.locked ? gallery.window.removeLock(cardMenu.about) : gallery.window.lockNote(cardMenu.about)
        }
        Platform.MenuItem {
            visible: cardMenu.gone
            text: qsTr("Recover")
            onTriggered: gallery.window.recover(cardMenu.about)
        }
        Platform.Menu {
            id: galleryMoveMenu
            title: qsTr("Move to")
            visible: cardMenu.row !== null && !cardMenu.gone
            Instantiator {
                model: gallery.window.side.filter(folder => folder.key !== Logic.everything && folder.key !== Logic.deleted)
                delegate: Platform.MenuItem {
                    required property var modelData
                    text: String(modelData.name ?? "").replace(/&/g, "&&")
                    enabled: !cardMenu.row || modelData.key !== cardMenu.row.folder
                    onTriggered: gallery.window.moveNote(cardMenu.about, modelData.key)
                }
                onObjectAdded: (index, object) => galleryMoveMenu.insertItem(index, object)
                onObjectRemoved: (index, object) => galleryMoveMenu.removeItem(object)
            }
        }
        Platform.MenuSeparator { visible: cardMenu.row !== null && !cardMenu.gone }
        Platform.MenuItem { visible: cardMenu.row !== null && !cardMenu.gone && !cardMenu.locked; text: qsTr("Export as Markdown…"); onTriggered: gallery.window.exportMarkdown() }
        Platform.MenuItem { visible: cardMenu.row !== null && !cardMenu.gone; text: qsTr("Export as PDF…"); onTriggered: gallery.window.exportPdf() }
        Platform.Menu {
            title: qsTr("Share")
            visible: cardMenu.row !== null && !cardMenu.gone && !cardMenu.locked
            Platform.MenuItem { text: qsTr("Mail"); onTriggered: gallery.window.shareNote("mail") }
            Platform.MenuItem { text: qsTr("Messages"); onTriggered: gallery.window.shareNote("messages") }
        }
        Platform.MenuItem { visible: cardMenu.row !== null && !cardMenu.gone; text: qsTr("Print…"); onTriggered: gallery.window.printOut() }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: cardMenu.gone ? qsTr("Delete Note Permanently…") : qsTr("Delete Note")
            onTriggered: gallery.window.deleteNote(cardMenu.about)
        }
    }
}
