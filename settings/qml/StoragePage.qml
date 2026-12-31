import QtQuick
import Ambrosia
import Settings

// General › Storage: the disk's use, Recommendations (Store in iCloud,
// Optimize Storage, Empty Trash automatically), and categorized storage rows
// with ⓘ details, as macOS 26 System Settings lays them out.
Page {
    id: page

    readonly property var colors: [Look.dark ? "#ff4245" : "#ff373c", Theme.color.palette.orange, Theme.color.palette.yellow, Look.dark ? "#6f6f6e" : "#9d9d9d", Theme.color.palette.blue, Theme.color.palette.purple]
    property var shownCategory: null
    Component.onCompleted: Storage.start()
    Component.onDestruction: Storage.stop()

    function isSystemCategory(name) {
        const key = (name ?? "").toLowerCase();
        return key.includes("system") || key.includes("other users") || key === "ambrosia" || key === "macos";
    }
    readonly property var userCategories: (Storage.categories ?? []).filter(c => !isSystemCategory(c.name))
    readonly property var systemCategories: (Storage.categories ?? []).filter(c => isSystemCategory(c.name))
    readonly property var knownCategories: (Storage.categories ?? []).filter(c => c.bytes > 0)
    readonly property bool anyCalculating: (Storage.categories ?? []).some(c => c.bytes < 0)
    readonly property string freeText: {
        const avail = Math.max(0, (Storage.total ?? 0) - (Storage.used ?? 0));
        if (avail <= 0) return "";
        if (avail >= 1e12) return (avail / 1e12).toFixed(2) + " TB";
        if (avail >= 1e9) return (avail / 1e9).toFixed(2) + " GB";
        if (avail >= 1e6) return (avail / 1e6).toFixed(1) + " MB";
        return Math.round(avail / 1e3) + " KB";
    }

    function iconFor(name) {
        const key = (name ?? "").toLowerCase();
        if (key.includes("application")) return { glyph: "appsA", tint: "gray" };
        if (key.includes("book")) return { glyph: "book", tint: "orange" };
        if (key.includes("developer")) return { glyph: "hammer", tint: "gray" };
        if (key.includes("document")) return { glyph: "docIcon", tint: "gray" };
        if (key.includes("icloud")) return { glyph: "cloud", tint: "white" };
        if (key.includes("mail")) return { glyph: "mailEnvelope", tint: "blue" };
        if (key.includes("message")) return { glyph: "chatBubble", tint: "green" };
        if (key.includes("music")) return { glyph: "musicNote", tint: "white" };
        if (key.includes("photo")) return { glyph: "photosIcon", tint: "white" };
        if (key.includes("trash")) return { glyph: "trashCan", tint: "gray" };
        if (key.includes("other users")) return { glyph: "users", tint: "gray" };
        if (key.includes("system")) return { glyph: "ellipsis", tint: "gray" };
        return { glyph: "general", tint: "gray" };
    }

    component CategoryRow: Item {
        id: catRow
        required property var modelData
        readonly property var iconInfo: page.iconFor(modelData.name)
        readonly property bool busy: modelData.bytes < 0
        width: parent ? parent.width : Look.boxWidth
        height: 42
        PaneIcon {
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            size: Look.icon
            glyph: catRow.iconInfo.glyph
            tint: catRow.iconInfo.tint
            glyphColor: catRow.iconInfo.tint === "white"
                ? (catRow.iconInfo.glyph === "cloud" ? "#2e9df7" : catRow.iconInfo.glyph === "photosIcon" ? "#007aff" : "#1d1d1f")
                : "white"
        }
        Label {
            anchors.left: parent.left
            anchors.leftMargin: 40
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 0.5
            text: modelData.name
        }
        Spinner {
            visible: catRow.busy
            anchors.right: sizeLabel.left
            anchors.rightMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.0
        }
        Label {
            id: sizeLabel
            anchors.right: catRow.busy ? parent.right : catInfo.left
            anchors.rightMargin: catRow.busy ? Look.boxPadding : 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: catRow.busy ? 2.0 : 1.0
            color: Theme.color.label.secondary
            text: modelData.text
        }
        InfoButton {
            id: catInfo
            objectName: "storageCatInfoBtn_" + catRow.modelData.name
            visible: !catRow.busy
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.0
            onClicked: {
                page.shownCategory = catRow.modelData;
                Storage.loadCategory(catRow.modelData.name);
                categorySheet.open = true;
            }
        }
    }

    Box {
        Item {
            width: parent.width
            height: 87.5
            Label {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 13.5
                text: Storage.volume
            }
            Label {
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 13.5
                text: Storage.usedText
                color: Theme.color.label.secondary
            }
            Rectangle {
                id: bar
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 40
                height: 21
                radius: 4
                clip: true
                color: Look.dark ? "#4f4d4c" : "#dbdbdb"
                // Immediate used-space bar fill even while categories are still calculating
                Rectangle {
                    id: usedFill
                    visible: Storage.total > 0 && Storage.used > 0
                    width: Math.min(bar.width, Math.max(4, bar.width * Storage.used / Storage.total))
                    height: bar.height
                    topLeftRadius: bar.radius
                    bottomLeftRadius: bar.radius
                    topRightRadius: width >= bar.width - 1 ? bar.radius : 0
                    bottomRightRadius: width >= bar.width - 1 ? bar.radius : 0
                    color: Look.dark ? "#6f6f6e" : "#9d9d9d"
                }
                Row {
                    Repeater {
                        model: page.knownCategories
                        Rectangle {
                            id: segRect
                            required property var modelData
                            required property int index
                            objectName: "storageBarSeg_" + index
                            visible: modelData.bytes > 0 && Storage.total > 0
                            activeFocusOnTab: visible
                            Accessible.role: Accessible.StaticText
                            Accessible.name: segRect.modelData.name + ": " + segRect.modelData.text
                            onActiveFocusChanged: {
                                if (activeFocus) {
                                    barHoverCard.hoveredCategory = segRect.modelData.name;
                                    barHoverCard.hoveredSize = segRect.modelData.text;
                                    barHoverCard.anchorX = segRect.x + segRect.width / 2;
                                    barHoverCard.shown = true;
                                } else {
                                    barHoverCard.shown = false;
                                }
                            }
                            width: Math.max(3, bar.width * modelData.bytes / Storage.total)
                            height: bar.height
                            topLeftRadius: index === 0 ? bar.radius : 0
                            bottomLeftRadius: index === 0 ? bar.radius : 0
                            color: page.colors[index % page.colors.length]
                            Rectangle {
                                visible: parent.width > 4
                                anchors.right: parent.right
                                width: 1
                                height: parent.height
                                color: Look.box
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                Accessible.role: Accessible.StaticText
                                Accessible.name: segRect.modelData.name + ": " + segRect.modelData.text
                                onEntered: {
                                    barHoverCard.hoveredCategory = segRect.modelData.name;
                                    barHoverCard.hoveredSize = segRect.modelData.text;
                                    barHoverCard.anchorX = segRect.x + segRect.width / 2;
                                    barHoverCard.shown = true;
                                }
                                onExited: barHoverCard.shown = false
                            }
                        }
                    }
                }
                Label {
                    readonly property real freeX: Storage.total > 0 ? Math.min(bar.width, bar.width * Storage.used / Storage.total) : 0
                    readonly property real freeW: bar.width - freeX
                    visible: page.freeText !== "" && freeW >= 56
                    x: freeX
                    width: freeW
                    height: bar.height
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    style: Theme.text.caption
                    font.weight: 500
                    color: Theme.color.label.primary
                    text: page.freeText
                }
                Rectangle {
                    anchors.fill: parent
                    radius: bar.radius
                    color: "transparent"
                    border.width: 0.5
                    border.color: Look.dark ? "#4c4b4a" : "#cfcfcf"
                }
            }
            StorageCategoryPopoverCard {
                id: barHoverCard
                objectName: "storageCategoryPopoverCard"
                property bool shown: false
                property string hoveredCategory: ""
                property string hoveredSize: ""
                property real anchorX: 0
                visible: shown && hoveredCategory !== ""
                dark: Look.dark
                category: hoveredCategory
                sizeText: hoveredSize
                width: Math.max(implicitWidth, Math.max(hoveredCategory.length, hoveredSize.length) * 8 + 26)
                x: bar.x + Math.max(0, Math.min(bar.width - width, anchorX - width / 2))
                y: bar.y - height - 4
                z: 20
            }
            Row {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding
                y: 68.5
                spacing: 10
                Repeater {
                    model: page.knownCategories
                    Row {
                        required property var modelData
                        required property int index
                        visible: index < 4
                        spacing: 4
                        Rectangle {
                            y: 3
                            width: 7
                            height: 7
                            radius: 3.5
                            color: page.colors[parent.index % page.colors.length]
                        }
                        Label {
                            text: parent.modelData.name
                            style: Theme.text.caption
                            font.pixelSize: 10
                            color: Theme.color.label.secondary
                        }
                    }
                }
                Row {
                    visible: page.anyCalculating
                    spacing: 4
                    Rectangle {
                        y: 3
                        width: 7
                        height: 7
                        radius: 3.5
                        color: Look.dark ? "#6f6f6e" : "#9d9d9d"
                    }
                    Label {
                        text: qsTr("Calculating…")
                        style: Theme.text.caption
                        font.pixelSize: 10
                        color: Theme.color.label.secondary
                    }
                }
            }
        }
    }

    SectionHeading { text: qsTr("Recommendations") }
    Box {
        Item {
            width: parent.width
            height: 94
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 14
                size: Look.largeRowIcon
                glyph: "cloud"
                tint: "white"
                glyphColor: "#2e9df7"
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 28 + 10
                y: 11
                anchors.right: icloudBtn.left
                anchors.rightMargin: 14
                spacing: 2
                Label { text: qsTr("Store in iCloud") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Store all files, photos, and messages in iCloud and save space by keeping only recent files and optimized photos on this computer when storage space is needed.")
                }
            }
            PushButton {
                id: icloudBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 6
                text: qsTr("Store in iCloud…")
                onClicked: page.settings.choose("appleaccount")
            }
        }
        Item {
            width: parent.width
            height: 70
            enabled: false
            opacity: 0.55
            Accessible.role: Accessible.StaticText
            Accessible.name: qsTr("Optimize Storage: Not available")
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 14
                size: Look.largeRowIcon
                glyph: "tvScreen"
                tint: "black"
                glyphColor: "white"
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 28 + 10
                y: 11
                anchors.right: optUnavailable.left
                anchors.rightMargin: 14
                spacing: 2
                Label { text: qsTr("Optimize Storage") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Save space by automatically removing movies and TV shows that you've already watched from this computer.")
                }
            }
            Label {
                id: optUnavailable
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 9
                color: Theme.color.label.secondary
                text: qsTr("Not available")
            }
        }
        Item {
            width: parent.width
            height: 70
            PaneIcon {
                anchors.left: parent.left
                anchors.leftMargin: 11
                y: 14
                size: Look.largeRowIcon
                glyph: "trashCan"
                tint: "gray"
                glyphColor: "white"
            }
            Column {
                anchors.left: parent.left
                anchors.leftMargin: Look.boxPadding + 28 + 10
                y: 12.5
                anchors.right: trashBtn.left
                anchors.rightMargin: 8
                spacing: 3
                Label { text: qsTr("Empty Trash automatically") }
                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    lineHeightMode: Text.FixedHeight
                    lineHeight: 14
                    text: qsTr("Save space by automatically erasing items that have been in the Trash for more than 30 days.")
                }
            }
            PushButton {
                id: trashBtn
                anchors.right: parent.right
                anchors.rightMargin: Look.boxPadding
                y: 9.5
                text: Storage.emptyTrash ? qsTr("Turn Off") : qsTr("Turn On…")
                onClicked: Storage.emptyTrash = !Storage.emptyTrash
            }
        }
    }

    Box {
        visible: page.userCategories.length > 0
        Repeater {
            model: page.userCategories
            CategoryRow {}
        }
    }

    Box {
        visible: page.systemCategories.length > 0
        Repeater {
            model: page.systemCategories
            CategoryRow {}
        }
    }

    Item {
        width: Look.boxWidth
        height: 24.5
        HelpButton {
            anchors.right: parent.right
            y: 0.5
        }
    }

    Sheet {
        id: categorySheet
        objectName: "storageCategorySheet"
        settings: page.settings
        sheetWidth: 460
        below: 20
        property string sortColumn: "size"
        property bool sortAsc: false
        readonly property var sortedDetails: {
            const copy = (Storage.details || []).slice();
            const col = sortColumn;
            const asc = sortAsc;
            copy.sort((a, b) => {
                if (col === "name") {
                    const cmp = String(a.name || "").localeCompare(String(b.name || ""));
                    return asc ? cmp : -cmp;
                }
                const diff = Number(a.bytes || 0) - Number(b.bytes || 0);
                return asc ? diff : -diff;
            });
            return copy;
        }
        onAccepted: close()
        readonly property bool isTrash: (page.shownCategory?.name ?? "") === qsTr("Trash")
        readonly property bool isDocuments: (page.shownCategory?.name ?? "") === qsTr("Documents")
        Row {
            width: parent.width
            spacing: 8
            Label {
                font.weight: 600
                text: page.shownCategory?.name ?? ""
            }
            Label {
                color: Theme.color.label.secondary
                text: "— " + (page.shownCategory?.text ?? "")
            }
            Spinner {
                visible: Storage.detailsLoading
                anchors.verticalCenter: parent.verticalCenter
            }
        }
        Box {
            width: parent.width
            StorageFilesTableHeader {
                id: detailsHeader
                objectName: "storageFilesTableHeader"
                visible: Storage.details.length > 0
                width: parent.width
                height: 29
                embedded: true
                dark: Look.dark
                sortColumn: categorySheet.sortColumn
                ascending: categorySheet.sortAsc
                onColumnClicked: (col) => {
                    if (categorySheet.sortColumn === col) {
                        categorySheet.sortAsc = !categorySheet.sortAsc;
                    } else {
                        categorySheet.sortColumn = col;
                        categorySheet.sortAsc = (col === "name");
                    }
                }
            }
            Item {
                visible: !Storage.detailsLoading && Storage.details.length === 0
                width: parent.width
                height: 44
                Label {
                    anchors.centerIn: parent
                    style: Theme.text.caption
                    color: Theme.color.label.secondary
                    text: categorySheet.isTrash ? qsTr("Trash is empty.") : qsTr("No large items found in this category.")
                }
            }
            Flickable {
                visible: Storage.details.length > 0
                width: parent.width
                height: Math.min(260, Storage.details.length * 44)
                contentHeight: detailsCol.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Column {
                    id: detailsCol
                    width: parent.width
                    Repeater {
                        model: categorySheet.sortedDetails
                        Item {
                            id: detRow
                            required property var modelData
                            required property int index
                            objectName: "storageDetailRow_" + index
                            width: detailsCol.width
                            height: 44
                            Rectangle {
                                visible: detRow.index > 0
                                anchors.left: parent.left
                                anchors.leftMargin: Look.boxPadding
                                width: parent.width - 2 * Look.boxPadding
                                height: 0.5
                                color: Look.hairline
                            }
                            Column {
                                anchors.left: parent.left
                                anchors.leftMargin: Look.boxPadding
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.right: detActions.left
                                anchors.rightMargin: 10
                                spacing: 1
                                Label {
                                    width: parent.width
                                    elide: Text.ElideRight
                                    text: detRow.modelData.name
                                }
                                Label {
                                    width: parent.width
                                    elide: Text.ElideMiddle
                                    style: Theme.text.caption
                                    color: Theme.color.label.secondary
                                    text: detRow.modelData.displayPath
                                }
                            }
                            Row {
                                id: detActions
                                anchors.right: parent.right
                                anchors.rightMargin: Look.boxPadding
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: 6
                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    style: Theme.text.caption
                                    color: Theme.color.label.secondary
                                    text: detRow.modelData.text
                                }
                                PushButton {
                                    text: qsTr("Show")
                                    onClicked: Storage.revealInFiles(detRow.modelData.path)
                                }
                                PushButton {
                                    visible: categorySheet.isDocuments
                                    text: qsTr("Trash")
                                    onClicked: Storage.trashItem(detRow.modelData.path, page.shownCategory?.name ?? "")
                                }
                            }
                        }
                    }
                }
            }
        }
        leading: [
            PushButton {
                visible: categorySheet.isTrash && Storage.details.length > 0
                text: qsTr("Empty Trash")
                onClicked: Storage.emptyTrashNow()
            }
        ]
        trailing: [
            PushButton {
                primary: true
                minimumWidth: 70
                text: qsTr("Done")
                onClicked: categorySheet.accepted()
            }
        ]
    }
}
