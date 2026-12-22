import QtQuick
import QtQuick.Controls.Basic as Controls
import Ambrosia
import Preview

// The inspector (Tools ▸ Show Inspector, ⌘I): macOS 27.3 Preview's 270 pt
// right-hand sidebar pane verified in true sRGB against live macOS 27.3 Dark &
// Light captures (out/ref/r764-preview-inspector-27/): top full-pill segmented
// control (250×28, radius 14, #107fff/#0074fb active pill) over grouped rounded
// cards (radius 10, #37332f/#e9e9e9, 36 pt single-line / 56 pt wrapped rows
// with 1 pt internal hairlines). Supports General Info and More Info tabs.
Item {
    id: panel

    required property var window
    readonly property bool pdf: window.pdf
    readonly property url file: window.files[pdf ? 0 : window.index] ?? ""
    readonly property int page: window.view?.currentPage ?? 0
    property string tab: "general"
    readonly property var tabs: [
        { key: "general", glyph: "pageBlank", name: "General Info" },
        { key: "more", glyph: "infoSerif", name: "More Info" },
        { key: "keywords", glyph: "search", name: "Keywords" },
        { key: "annotations", glyph: "highlighter", name: "Annotations" },
    ]
    readonly property var keywords: pdf
        ? (window.doc.pageCount >= 0 ? window.doc.keywords() : [])
        : []
    property string copiedRow: ""
    Timer { id: copiedClear; interval: 1100; onTriggered: panel.copiedRow = "" }
    function copyField(label, value) {
        if (!value || value === "-")
            return;
        App.copy(value);
        copiedRow = label;
        copiedClear.restart();
    }
    onPdfChanged: tab = "general"

    readonly property var general: pdf
        ? (window.doc.pageCount >= 0 ? window.doc.info(page) : [])
        : (App.revision >= 0 ? App.info(file) : [])
    readonly property var more: tab === "more"
        ? (pdf ? (window.doc.pageCount >= 0 ? window.doc.moreInfo(page) : []) : (App.revision >= 0 ? App.moreInfo(file) : []))
        : []
    property int group: 0
    onMoreChanged: if (group >= more.length) group = 0

    // Split flat `general` array (with [] dividers) into macOS 26 grouped cards.
    readonly property var cards: {
        const out = [];
        let cur = [];
        for (const row of general) {
            if (row.length === 0) {
                if (cur.length > 0) {
                    out.push(cur);
                    cur = [];
                }
            } else {
                const rawLabel = String(row[0] ?? "");
                const cleanLabel = rawLabel.endsWith(":") ? rawLabel.slice(0, -1) : rawLabel;
                cur.push({ label: cleanLabel, value: String(row[1] ?? "") });
            }
        }
        if (cur.length > 0)
            out.push(cur);
        return out;
    }

    readonly property color bg: Look.dark ? "#302b27" : "#f0efee"
    readonly property color leftRule: Look.dark ? "#4e4945" : "#dbdad9"
    readonly property color topRule: Look.dark ? "#413c39" : "#dbdad9"
    readonly property color segTrack: Look.dark ? "#4e4946" : "#e0e0e0"
    readonly property color segActive: Look.dark ? "#107fff" : "#0074fb"
    readonly property color segDivider: Look.dark ? "#6a6561" : "#c9c8c7"
    readonly property color cardFill: Look.dark ? "#37332f" : "#e9e9e9"
    readonly property color rowRule: Look.dark ? "#4e4a46" : "#e0e0e0"
    readonly property color labelInk: Look.dark ? "#ffffff" : "#000000"
    readonly property color valueInk: Look.dark ? "#898481" : "#8c8b8a"

    width: 270
    clip: true

    Rectangle { anchors.fill: parent; color: panel.bg }
    Rectangle { width: 0.5; height: parent.height; color: panel.leftRule }
    Rectangle { width: parent.width; height: 0.5; color: panel.topRule }

    // Block clicks/scrolls from leaking into the document canvas.
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        onWheel: (wheel) => wheel.accepted = true
    }

    // Top full-pill segmented control (x=10, y=10, 250×28, radius 14).
    Rectangle {
        id: segments
        x: 10
        y: 10
        width: panel.width - 20
        height: 28
        radius: 14
        color: panel.segTrack

        Row {
            anchors.fill: parent
            Repeater {
                model: panel.tabs
                Item {
                    id: segItem
                    required property var modelData
                    required property int index
                    readonly property bool chosen: panel.tab === modelData.key
                    width: segments.width / Math.max(1, panel.tabs.length)
                    height: segments.height

                    Rectangle {
                        visible: segItem.chosen
                        anchors.fill: parent
                        radius: 14
                        color: panel.segActive
                    }
                    Rectangle {
                        visible: segItem.index > 0 && !segItem.chosen && panel.tab !== panel.tabs[segItem.index - 1].key
                        x: 0
                        y: 6
                        width: 1
                        height: 16
                        color: panel.segDivider
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: segItem.modelData.glyph
                        size: 16
                        color: segItem.chosen ? "#ffffff" : (Look.dark ? "#d6d4d2" : "#1d1d1d")
                    }
                    TapHandler { onTapped: panel.tab = segItem.modelData.key }
                    Accessible.role: Accessible.PageTab
                    Accessible.name: segItem.modelData.name
                }
            }
        }
    }

    // General Info: grouped rounded cards (20 pt below segmented pill, 10 pt gap).
    Flickable {
        visible: panel.tab === "general"
        x: 0
        y: 58
        width: parent.width
        height: parent.height - y
        contentHeight: cardColumn.height + 16
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb {}

        Column {
            id: cardColumn
            x: 10
            width: panel.width - 20
            spacing: 10

            Repeater {
                model: panel.cards
                Rectangle {
                    id: card
                    required property var modelData
                    width: cardColumn.width
                    height: rowsCol.height
                    radius: 10
                    color: panel.cardFill

                    Column {
                        id: rowsCol
                        width: parent.width

                        Repeater {
                            model: card.modelData
                            Item {
                                id: infoRow
                                required property var modelData
                                required property int index
                                readonly property bool wrapped: labelMetrics.advanceWidth + valueMetrics.advanceWidth > card.width - 30
                                width: rowsCol.width
                                height: (index > 0 ? 1 : 0) + (wrapped ? 56 : 36)

                                TextMetrics {
                                    id: labelMetrics
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    font.weight: 500
                                    text: infoRow.modelData.label
                                }
                                TextMetrics {
                                    id: valueMetrics
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    text: infoRow.modelData.value
                                }

                                Rectangle {
                                    visible: infoRow.index > 0
                                    x: 10
                                    y: 0
                                    width: parent.width - 20
                                    height: 1
                                    color: panel.rowRule
                                }

                                Text {
                                    x: 10
                                    y: (infoRow.index > 0 ? 1 : 0) + (infoRow.wrapped ? 10 : Math.round((36 - height) / 2))
                                    text: infoRow.modelData.label
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    font.weight: 500
                                    color: panel.labelInk
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    x: infoRow.wrapped ? 10 : Math.max(10 + labelMetrics.advanceWidth + 8, parent.width - 10 - width)
                                    width: infoRow.wrapped ? parent.width - 20 : Math.min(implicitWidth, parent.width - 20 - labelMetrics.advanceWidth - 8)
                                    y: (infoRow.index > 0 ? 1 : 0) + (infoRow.wrapped ? 32 : Math.round((36 - height) / 2))
                                    horizontalAlignment: Text.AlignRight
                                    elide: Text.ElideMiddle
                                    text: panel.copiedRow === infoRow.modelData.label ? "Copied" : infoRow.modelData.value
                                    font.family: Theme.uiFont
                                    font.pixelSize: 12
                                    color: panel.copiedRow === infoRow.modelData.label ? panel.segActive : panel.valueInk
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: infoRow.modelData.value !== "-" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: panel.copyField(infoRow.modelData.label, infoRow.modelData.value)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // More Info: group selector + grouped key/value card.
    Item {
        visible: panel.tab === "more"
        x: 0
        y: 50
        width: parent.width
        height: parent.height - y

        Rectangle {
            id: groups
            anchors.horizontalCenter: parent.horizontalCenter
            y: 4
            width: Math.min(panel.width - 20, groupRow.width + 4)
            height: 22
            radius: 11
            color: panel.segTrack
            visible: panel.more.length > 0
            Row {
                id: groupRow
                x: 2
                y: 2
                Repeater {
                    model: panel.more
                    Rectangle {
                        required property var modelData
                        required property int index
                        width: Math.max(48, grpName.implicitWidth + 16)
                        height: 18
                        radius: 9
                        color: panel.group === index ? (Look.dark ? "#6e6d6c" : "#ffffff") : "transparent"
                        Text {
                            id: grpName
                            anchors.centerIn: parent
                            text: parent.modelData.title
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.weight: 500
                            color: panel.labelInk
                            renderType: Text.NativeRendering
                        }
                        TapHandler { onTapped: panel.group = parent.index }
                    }
                }
            }
        }

        Flickable {
            id: moreTable
            x: 10
            y: panel.more.length > 0 ? 34 : 8
            width: panel.width - 20
            height: parent.height - y - 10
            contentHeight: moreCard.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: ScrollThumb {}

            Rectangle {
                id: moreCard
                width: moreTable.width
                height: moreCol.height
                radius: 10
                color: panel.cardFill
                visible: (panel.more[panel.group]?.rows ?? []).length > 0

                Column {
                    id: moreCol
                    width: parent.width
                    Repeater {
                        model: panel.more[panel.group]?.rows ?? []
                        Item {
                            id: mRow
                            required property var modelData
                            required property int index
                            width: moreCol.width
                            height: (index > 0 ? 1 : 0) + 32

                            Rectangle {
                                visible: mRow.index > 0
                                x: 10
                                y: 0
                                width: parent.width - 20
                                height: 1
                                color: panel.rowRule
                            }
                            Text {
                                x: 10
                                y: (mRow.index > 0 ? 1 : 0) + Math.round((32 - height) / 2)
                                width: parent.width * 0.46
                                elide: Text.ElideRight
                                text: mRow.modelData[0]
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: 500
                                color: panel.labelInk
                                renderType: Text.NativeRendering
                            }
                            Text {
                                x: parent.width * 0.48
                                y: (mRow.index > 0 ? 1 : 0) + Math.round((32 - height) / 2)
                                width: parent.width * 0.52 - 10
                                horizontalAlignment: Text.AlignRight
                                elide: Text.ElideRight
                                text: panel.copiedRow === mRow.modelData[0] ? "Copied" : mRow.modelData[1]
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                color: panel.copiedRow === mRow.modelData[0] ? panel.segActive : panel.valueInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: mRow.modelData[1] !== "-" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: panel.copyField(mRow.modelData[0], mRow.modelData[1])
                            }
                        }
                    }
                }
            }
        }
    }

    // Keywords tab: document keywords list (matching macOS 26 Preview Inspector tab 3).
    Item {
        visible: panel.tab === "keywords"
        x: 0
        y: 58
        width: parent.width
        height: parent.height - y

        Rectangle {
            x: 10
            width: parent.width - 20
            height: Math.max(120, kwCol.height + 16)
            radius: 10
            color: panel.cardFill

            Text {
                visible: panel.keywords.length === 0
                anchors.centerIn: parent
                text: "No Keywords"
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: panel.valueInk
                renderType: Text.NativeRendering
            }
            Column {
                id: kwCol
                x: 10
                y: 8
                width: parent.width - 20
                Repeater {
                    model: panel.keywords
                    Text {
                        required property string modelData
                        height: 26
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        font.family: Theme.uiFont
                        font.pixelSize: 12
                        color: panel.labelInk
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }

    // Annotations tab: lists Markup items on the active image/document (tab 4).
    Item {
        visible: panel.tab === "annotations"
        x: 0
        y: 58
        width: parent.width
        height: parent.height - y

        readonly property var items: (panel.window.view && panel.window.view.marks) ? panel.window.view.marks : []

        Rectangle {
            x: 10
            width: parent.width - 20
            height: Math.max(120, annCol.height + 16)
            radius: 10
            color: panel.cardFill

            Text {
                visible: parent.parent.items.length === 0
                anchors.centerIn: parent
                text: "No Annotations"
                font.family: Theme.uiFont
                font.pixelSize: 12
                color: panel.valueInk
                renderType: Text.NativeRendering
            }
            Column {
                id: annCol
                x: 10
                y: 8
                width: parent.width - 20
                Repeater {
                    model: parent.parent.items
                    Rectangle {
                        id: annRow
                        required property var modelData
                        required property int index
                        readonly property bool chosen: (panel.window.view?.chosen ?? -1) === index
                        width: annCol.width
                        height: 28
                        radius: 6
                        color: chosen ? panel.segActive : "transparent"

                        Text {
                            anchors { left: parent.left; leftMargin: 6; right: delBtn.left; rightMargin: 4; verticalCenter: parent.verticalCenter }
                            text: (annRow.modelData.kind ?? "Annotation") + (annRow.modelData.text ? ": " + annRow.modelData.text : " #" + (annRow.index + 1))
                            font.family: Theme.uiFont
                            font.pixelSize: 12
                            color: annRow.chosen ? "#ffffff" : panel.labelInk
                            elide: Text.ElideRight
                            renderType: Text.NativeRendering
                        }
                        MouseArea {
                            anchors { left: parent.left; top: parent.top; bottom: parent.bottom; right: delBtn.left }
                            cursorShape: Qt.PointingHandCursor
                            onClicked: if (panel.window.view) panel.window.view.chosen = annRow.index
                        }
                        Text {
                            id: delBtn
                            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                            text: "×"
                            font.family: Theme.uiFont
                            font.pixelSize: 14
                            color: annRow.chosen ? "#ffffff" : panel.valueInk
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (panel.window.view && panel.window.view.deleteMark)
                                        panel.window.view.deleteMark(annRow.index);
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
