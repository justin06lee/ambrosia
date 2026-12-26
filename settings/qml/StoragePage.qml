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

    function iconFor(name) {
        const key = (name ?? "").toLowerCase();
        if (key.includes("application")) return { glyph: "appsA", tint: "gray" };
        if (key.includes("book")) return { glyph: "book", tint: "orange" };
        if (key.includes("developer")) return { glyph: "hammer", tint: "gray" };
        if (key.includes("document")) return { glyph: "docIcon", tint: "gray" };
        if (key.includes("trash")) return { glyph: "trashCan", tint: "gray" };
        return { glyph: "general", tint: "gray" };
    }

    Box {
        Item {
            width: parent.width
            height: 87.5
            Label {
                x: Look.boxPadding
                y: 13.5
                text: Storage.volume
            }
            Label {
                x: parent.width - Look.boxPadding - width
                y: 13.5
                text: Storage.usedText
                color: Theme.color.label.secondary
            }
            Rectangle {
                id: bar
                x: Look.boxPadding
                y: 40
                width: parent.width - 2 * x
                height: 21
                radius: 4
                clip: true
                color: Look.dark ? "#4f4d4c" : "#dbdbdb"
                // Immediate used-space bar fill even while categories are still calculating
                Rectangle {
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
                        model: Storage.categories
                        Rectangle {
                            required property var modelData
                            required property int index
                            visible: modelData.bytes > 0 && Storage.total > 0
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
                        }
                    }
                }
                Rectangle {
                    anchors.fill: parent
                    radius: bar.radius
                    color: "transparent"
                    border.width: 0.5
                    border.color: Look.dark ? "#4c4b4a" : "#cfcfcf"
                }
            }
            Row {
                x: Look.boxPadding
                y: 68.5
                spacing: 14
                Repeater {
                    model: Storage.categories
                    Row {
                        required property var modelData
                        required property int index
                        visible: index < 4
                        spacing: 5
                        Rectangle {
                            y: 3.5
                            width: 8
                            height: 8
                            radius: 4
                            color: page.colors[parent.index % page.colors.length]
                        }
                        Label {
                            text: parent.modelData.name
                            style: Theme.text.caption
                            color: Theme.color.label.secondary
                        }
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
                x: Look.boxPadding
                y: 13
                size: 28
                glyph: "cloud"
                tint: "white"
                glyphColor: "#2e9df7"
            }
            Column {
                x: Look.boxPadding + 28 + 10
                y: 11
                width: icloudBtn.x - x - 14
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
                x: parent.width - Look.boxPadding - width
                y: 8
                text: qsTr("Store in iCloud…")
                onClicked: page.settings.choose("appleaccount")
            }
        }
        Item {
            width: parent.width
            height: 70
            PaneIcon {
                x: Look.boxPadding
                y: 13
                size: 28
                glyph: "tvScreen"
                tint: "black"
                glyphColor: "white"
            }
            Column {
                x: Look.boxPadding + 28 + 10
                y: 11
                width: optBtn.x - x - 14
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
            PushButton {
                id: optBtn
                x: parent.width - Look.boxPadding - width
                y: 8
                text: (Preferences.all.optimizeStorage ?? false) ? qsTr("Turn Off") : qsTr("Optimize…")
                onClicked: optimizeSheet.open = true
            }
        }
        Item {
            width: parent.width
            height: 70
            PaneIcon {
                x: Look.boxPadding
                y: 13
                size: 28
                glyph: "trashCan"
                tint: "gray"
                glyphColor: "white"
            }
            Column {
                x: Look.boxPadding + 28 + 10
                y: 11
                width: trashBtn.x - x - 14
                spacing: 2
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
                x: parent.width - Look.boxPadding - width
                y: 8
                text: Storage.emptyTrash ? qsTr("Turn Off") : qsTr("Turn On…")
                onClicked: Storage.emptyTrash = !Storage.emptyTrash
            }
        }
    }

    Box {
        Repeater {
            model: Storage.categories
            Item {
                id: catRow
                required property var modelData
                required property int index
                readonly property var iconInfo: page.iconFor(modelData.name)
                readonly property bool busy: modelData.bytes < 0
                width: parent ? parent.width : Look.boxWidth
                height: 42
                PaneIcon {
                    x: 9.5
                    anchors.verticalCenter: parent.verticalCenter
                    size: 22
                    glyph: catRow.iconInfo.glyph
                    tint: catRow.iconInfo.tint
                }
                Label {
                    x: 40
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.verticalCenterOffset: 0.5
                    text: modelData.name
                }
                Spinner {
                    visible: catRow.busy
                    anchors.right: sizeLabel.left
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                }
                Label {
                    id: sizeLabel
                    anchors.right: catRow.busy ? parent.right : catInfo.left
                    anchors.rightMargin: catRow.busy ? Look.boxPadding : 8
                    anchors.verticalCenter: parent.verticalCenter
                    color: Theme.color.label.secondary
                    text: modelData.text
                }
                InfoButton {
                    id: catInfo
                    visible: !catRow.busy
                    x: parent.width - Look.boxPadding - width - 2
                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: {
                        page.shownCategory = catRow.modelData;
                        Storage.loadCategory(catRow.modelData.name);
                        categorySheet.open = true;
                    }
                }
            }
        }
    }

    Sheet {
        id: optimizeSheet
        settings: page.settings
        sheetWidth: 380
        below: 20
        onAccepted: {
            Preferences.set("optimizeStorage", !(Preferences.all.optimizeStorage ?? false));
            close();
        }
        Label {
            font.weight: 600
            text: qsTr("Optimize Storage")
        }
        Label {
            width: parent.width
            wrapMode: Text.WordWrap
            style: Theme.text.caption
            color: Theme.color.label.secondary
            text: qsTr("Automatically remove watched movies and TV shows when storage space is needed.")
        }
        trailing: [
            PushButton {
                text: qsTr("Cancel")
                onClicked: optimizeSheet.close()
            },
            PushButton {
                primary: true
                text: (Preferences.all.optimizeStorage ?? false) ? qsTr("Turn Off") : qsTr("Optimize")
                onClicked: optimizeSheet.accepted()
            }
        ]
    }

    Sheet {
        id: categorySheet
        settings: page.settings
        sheetWidth: 460
        below: 20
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
                        model: Storage.details
                        Item {
                            id: detRow
                            required property var modelData
                            required property int index
                            width: detailsCol.width
                            height: 44
                            Rectangle {
                                visible: detRow.index > 0
                                x: Look.boxPadding
                                width: parent.width - 2 * Look.boxPadding
                                height: 0.5
                                color: Look.hairline
                            }
                            Column {
                                x: Look.boxPadding
                                anchors.verticalCenter: parent.verticalCenter
                                width: detActions.x - x - 10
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
