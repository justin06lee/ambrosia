import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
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
    readonly property var tabs: pdf
        ? [
            { key: "general", glyph: "pageBlank", name: qsTr("General Info") },
            { key: "more", glyph: "infoSerif", name: qsTr("More Info") },
            { key: "keywords", glyph: "search", name: qsTr("Keywords") },
            { key: "annotations", glyph: "highlighter", name: qsTr("Annotations") },
            { key: "security", glyph: "lock", name: qsTr("Encryption") },
        ]
        : [
            { key: "general", glyph: "pageBlank", name: qsTr("General Info") },
            { key: "more", glyph: "infoSerif", name: qsTr("More Info") },
            { key: "keywords", glyph: "search", name: qsTr("Keywords") },
            { key: "annotations", glyph: "highlighter", name: qsTr("Annotations") },
        ]
    readonly property var pdfPerms: (pdf && window.doc && window.doc.permissions)
        ? window.doc.permissions
        : ({})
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
    function copyAllVisibleInfo() {
        const lines = [];
        if (tab === "general") {
            for (const c of cards)
                for (const r of c)
                    if (r.value && r.value !== "-")
                        lines.push(r.label + ": " + r.value);
        } else if (tab === "more") {
            const rows = more[group]?.rows ?? [];
            for (const r of rows)
                if (r[1] && r[1] !== "-")
                    lines.push(r[0] + ": " + r[1]);
        }
        if (lines.length > 0)
            App.copy(lines.join("\n"));
    }

    Platform.Menu {
        id: rowMenu
        property string rowLabel: ""
        property string rowValue: ""
        onAboutToShow: panel.window.menusOpen += 1
        onAboutToHide: panel.window.menusOpen = Math.max(0, panel.window.menusOpen - 1)
        Platform.MenuItem {
            text: qsTr("Copy Value")
            enabled: rowMenu.rowValue !== "" && rowMenu.rowValue !== "-"
            onTriggered: panel.copyField(rowMenu.rowLabel, rowMenu.rowValue)
        }
        Platform.MenuItem {
            text: qsTr("Copy Row")
            enabled: rowMenu.rowLabel !== "" && rowMenu.rowValue !== "" && rowMenu.rowValue !== "-"
            onTriggered: App.copy(rowMenu.rowLabel + ": " + rowMenu.rowValue)
        }
        Platform.MenuSeparator {}
        Platform.MenuItem {
            text: qsTr("Copy All Info")
            onTriggered: panel.copyAllVisibleInfo()
        }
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

    readonly property color bg: Look.dark ? Theme.tintGround("#2e2e2e") : "#efefee"
    readonly property color leftRule: Theme.increaseContrast ? (Look.dark ? "#8a8581" : "#8c8b8a") : (Look.dark ? "#4b4b4b" : "#dbdad9")
    readonly property color topRule: Theme.increaseContrast ? (Look.dark ? "#827d7a" : "#8c8b8a") : (Look.dark ? "#404040" : "#dbdad9")
    readonly property color segTrack: Look.dark ? Theme.tintGround("#4a4a4a") : "#e0e0e0"
    readonly property color segActive: Look.dark ? "#107fff" : "#0074fb"
    readonly property color segDivider: Look.dark ? "#8c8784" : "#bfbfbf"
    readonly property color cardFill: Look.dark ? Theme.tintGround("#363636") : "#e9e9e8"
    readonly property color rowRule: Theme.increaseContrast ? (Look.dark ? "#888480" : "#969696") : (Look.dark ? "#4b4b4b" : "#e0e0e0")
    readonly property color labelInk: Look.dark ? "#ffffff" : "#000000"
    readonly property color valueInk: Look.dark ? "#8c8c8c" : "#8c8b8a"

    width: 270
    clip: true

    Rectangle { anchors.fill: parent; color: panel.bg }
    Rectangle { anchors.left: parent.left; width: 0.5; height: parent.height; color: panel.leftRule }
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
        anchors.left: parent.left
        anchors.leftMargin: 10
        anchors.right: parent.right
        anchors.rightMargin: 10
        y: 10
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
                    objectName: "inspectorTab_" + modelData.key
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
                        anchors.left: parent.left
                        y: 5
                        width: 1
                        height: 18
                        color: panel.segDivider
                    }
                    Glyph {
                        anchors.centerIn: parent
                        name: segItem.modelData.glyph
                        size: 17
                        color: segItem.chosen ? "#ffffff" : (Look.dark ? "#f2f2f0" : "#1d1d1d")
                    }
                    TapHandler { onTapped: panel.tab = segItem.modelData.key }
                    Accessible.role: Accessible.PageTab
                    Accessible.name: segItem.modelData.name
                }
            }
        }
    }

    // General Info: grouped rounded cards (20 pt below segmented pill, 10 pt gap;
    // Flickable starts at y=48 so macOS 27.3's inspector scroller begins at y=51.5).
    Flickable {
        visible: panel.tab === "general"
        x: 0
        y: 48
        width: parent.width
        height: parent.height - y
        contentHeight: cardColumn.height + 28
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Controls.ScrollBar.vertical: ScrollThumb { inspectorOverlay: true }

        Column {
            id: cardColumn
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: 10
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
                                readonly property bool wrapped: labelMetrics.advanceWidth + valueMetrics.advanceWidth > card.width - 36
                                width: rowsCol.width
                                height: (index > 0 ? 1 : 0) + (wrapped ? 56 : 36)

                                TextMetrics {
                                    id: labelMetrics
                                    font.family: Theme.uiFont
                                    font.pixelSize: 11
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(11, text)
                                    font.variableAxes: Theme.axesFor(11, Look.dark)
                                    text: infoRow.modelData.label
                                }
                                TextMetrics {
                                    id: valueMetrics
                                    font.family: Theme.uiFont
                                    font.pixelSize: 11
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(11, text)
                                    font.variableAxes: Theme.axesFor(11, Look.dark)
                                    text: infoRow.modelData.value
                                }

                                Rectangle {
                                    visible: infoRow.index > 0
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    anchors.right: parent.right
                                    anchors.rightMargin: 10
                                    y: 0
                                    height: 1
                                    color: panel.rowRule
                                }

                                Text {
                                    id: rowLabel
                                    anchors.left: parent.left
                                    anchors.leftMargin: 10
                                    y: (infoRow.index > 0 ? 1 : 0) + (infoRow.wrapped ? 10.5 : Math.round((36 - height) / 2) - 0.5)
                                    text: infoRow.modelData.label
                                    font.family: Theme.uiFont
                                    font.pixelSize: 11
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(11, text)
                                    font.variableAxes: Theme.axesFor(11, Look.dark)
                                    color: panel.labelInk
                                    renderType: Text.NativeRendering
                                }
                                Text {
                                    anchors.left: infoRow.wrapped ? parent.left : rowLabel.right
                                    anchors.leftMargin: infoRow.wrapped ? 10 : 6
                                    anchors.right: parent.right
                                    anchors.rightMargin: 10
                                    y: (infoRow.index > 0 ? 1 : 0) + (infoRow.wrapped ? 32.5 : Math.round((36 - height) / 2) - 0.5)
                                    horizontalAlignment: (infoRow.wrapped === Theme.isRtl) ? Text.AlignRight : Text.AlignLeft
                                    elide: Text.ElideMiddle
                                    text: panel.copiedRow === infoRow.modelData.label ? qsTr("Copied") : infoRow.modelData.value
                                    textFormat: Text.PlainText
                                    font.family: Theme.uiFont
                                    font.pixelSize: 11
                                    font.weight: 400
                                    font.letterSpacing: Theme.trackingFor(11, text)
                                    font.variableAxes: Theme.axesFor(11, Look.dark)
                                    color: panel.copiedRow === infoRow.modelData.label ? panel.segActive : panel.valueInk
                                    renderType: Text.NativeRendering
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    cursorShape: infoRow.modelData.value !== "-" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                    onClicked: (mouse) => {
                                        if (mouse.button === Qt.RightButton) {
                                            rowMenu.rowLabel = infoRow.modelData.label;
                                            rowMenu.rowValue = infoRow.modelData.value;
                                            rowMenu.open();
                                        } else {
                                            panel.copyField(infoRow.modelData.label, infoRow.modelData.value);
                                        }
                                    }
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
                anchors.centerIn: parent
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
                            textFormat: Text.PlainText
                            font.family: Theme.uiFont
                            font.pixelSize: 11
                            font.weight: 500
                            font.variableAxes: ({ "opsz": 11 })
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
            anchors.left: parent.left
            anchors.leftMargin: 10
            anchors.right: parent.right
            anchors.rightMargin: 10
            y: panel.more.length > 0 ? 34 : 8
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
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                y: 0
                                height: 1
                                color: panel.rowRule
                            }
                            Text {
                                id: mLabel
                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                y: (mRow.index > 0 ? 1 : 0) + Math.round((32 - height) / 2)
                                width: parent.width * 0.46
                                elide: Text.ElideRight
                                text: mRow.modelData[0]
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: 400
                                font.letterSpacing: Theme.trackingFor(11, text)
                                font.variableAxes: Theme.axesFor(11, Look.dark)
                                color: panel.labelInk
                                renderType: Text.NativeRendering
                            }
                            Text {
                                anchors.left: mLabel.right
                                anchors.leftMargin: 6
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                y: (mRow.index > 0 ? 1 : 0) + Math.round((32 - height) / 2)
                                horizontalAlignment: Theme.isRtl ? Text.AlignLeft : Text.AlignRight
                                elide: Text.ElideRight
                                text: panel.copiedRow === mRow.modelData[0] ? qsTr("Copied") : mRow.modelData[1]
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.letterSpacing: Theme.trackingFor(11, text)
                                font.variableAxes: Theme.axesFor(11, Look.dark)
                                color: panel.copiedRow === mRow.modelData[0] ? panel.segActive : panel.valueInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                cursorShape: mRow.modelData[1] !== "-" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: (mouse) => {
                                    if (mouse.button === Qt.RightButton) {
                                        rowMenu.rowLabel = String(mRow.modelData[0] ?? "");
                                        rowMenu.rowValue = String(mRow.modelData[1] ?? "");
                                        rowMenu.open();
                                    } else {
                                        panel.copyField(mRow.modelData[0], mRow.modelData[1]);
                                    }
                                }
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

        Flickable {
            anchors.fill: parent
            contentHeight: kwCard.height + 24
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: ScrollThumb {}

            Rectangle {
                id: kwCard
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                height: Math.max(120, kwCol.height + 16)
                radius: 10
                color: panel.cardFill

                Text {
                    visible: panel.keywords.length === 0
                    anchors.centerIn: parent
                    text: qsTr("No Keywords")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: panel.valueInk
                    renderType: Text.NativeRendering
                }
                Column {
                    id: kwCol
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    y: 8
                    Repeater {
                        model: panel.keywords
                        Item {
                            id: kwItem
                            required property string modelData
                            required property int index
                            width: kwCol.width
                            height: 26
                            Rectangle {
                                visible: kwItem.index > 0
                                width: parent.width
                                height: 1
                                color: panel.rowRule
                            }
                            Text {
                                anchors { left: parent.left; right: kwCopiedLbl.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                elide: Text.ElideRight
                                text: kwItem.modelData
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 12
                                color: panel.labelInk
                                renderType: Text.NativeRendering
                            }
                            Text {
                                id: kwCopiedLbl
                                visible: panel.copiedRow === ("kw:" + kwItem.index)
                                anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                text: qsTr("Copied")
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                color: panel.segActive
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: panel.copyField("kw:" + kwItem.index, kwItem.modelData)
                            }
                        }
                    }
                    Item {
                        visible: panel.keywords.length > 1
                        width: kwCol.width
                        height: 30
                        Rectangle {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: copyAllKwLbl.implicitWidth + 14
                            height: 20
                            radius: 5
                            color: panel.segTrack
                            Text {
                                id: copyAllKwLbl
                                anchors.centerIn: parent
                                text: panel.copiedRow === "kw:all" ? qsTr("Copied") : qsTr("Copy All")
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: 500
                                color: panel.copiedRow === "kw:all" ? panel.segActive : panel.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: panel.copyField("kw:all", panel.keywords.join(", "))
                            }
                        }
                    }
                }
            }
        }
    }

    // Annotations tab: lists both PDF Highlights and Image Markup annotations (tab 4).
    Item {
        id: annotationsTab
        visible: panel.tab === "annotations"
        x: 0
        y: 58
        width: parent.width
        height: parent.height - y

        readonly property var items: (panel.window.view && panel.window.view.marks) ? panel.window.view.marks : []
        readonly property var highlights: panel.pdf ? (panel.window.currentHighlights ?? []) : []
        readonly property int totalCount: items.length + highlights.length
        function highlightDotColor(style) {
            if (style === "green") return "#34c759";
            if (style === "blue") return "#007aff";
            if (style === "pink") return "#ff2d55";
            if (style === "purple") return "#af52de";
            if (style === "underline" || style === "strike") return "#ff3b30";
            return "#ffcc00";
        }

        Flickable {
            anchors.fill: parent
            contentHeight: annCard.height + 24
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Controls.ScrollBar.vertical: ScrollThumb {}

            Rectangle {
                id: annCard
                anchors.left: parent.left
                anchors.leftMargin: 10
                anchors.right: parent.right
                anchors.rightMargin: 10
                height: Math.max(120, annCol.height + 16)
                radius: 10
                color: panel.cardFill

                Text {
                    visible: annotationsTab.totalCount === 0
                    anchors.centerIn: parent
                    text: qsTr("No Annotations")
                    font.family: Theme.uiFont
                    font.pixelSize: 12
                    color: panel.valueInk
                    renderType: Text.NativeRendering
                }
                Column {
                    id: annCol
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    y: 8
                    spacing: 2

                    // Persistent PDF Highlights & Notes
                    Repeater {
                        model: annotationsTab.highlights
                        Rectangle {
                            id: hlRow
                            required property var modelData
                            required property int index
                            readonly property bool onPage: (panel.window.view?.currentPage ?? -1) === modelData.page
                            width: annCol.width
                            height: 44
                            radius: 6
                            color: onPage ? Qt.alpha(panel.segActive, Look.dark ? 0.25 : 0.14) : "transparent"

                            Rectangle {
                                anchors.left: parent.left
                                anchors.leftMargin: 6
                                y: 9
                                width: 8
                                height: 8
                                radius: 4
                                color: annotationsTab.highlightDotColor(hlRow.modelData.style)
                            }
                            Text {
                                anchors { left: parent.left; leftMargin: 20; right: hlDelBtn.left; rightMargin: 6; top: parent.top; topMargin: 5 }
                                text: hlRow.modelData.text || qsTr("Highlight")
                                textFormat: Text.PlainText
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: 500
                                color: panel.labelInk
                                elide: Text.ElideRight
                                renderType: Text.NativeRendering
                            }
                            Text {
                                anchors { left: parent.left; leftMargin: 20; right: hlDelBtn.left; rightMargin: 6; bottom: parent.bottom; bottomMargin: 5 }
                                text: qsTr("Page %1").arg(hlRow.modelData.page + 1) + (panel.copiedRow === ("hl:" + hlRow.modelData.id) ? (" · " + qsTr("Copied")) : "")
                                font.family: Theme.uiFont
                                font.pixelSize: 10
                                color: panel.copiedRow === ("hl:" + hlRow.modelData.id) ? panel.segActive : panel.valueInk
                                elide: Text.ElideRight
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors { left: parent.left; top: parent.top; bottom: parent.bottom; right: hlDelBtn.left }
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (panel.window.view && panel.window.view.goToPage)
                                        panel.window.view.goToPage(hlRow.modelData.page);
                                }
                                onDoubleClicked: {
                                    if (hlRow.modelData.text)
                                        panel.copyField("hl:" + hlRow.modelData.id, hlRow.modelData.text);
                                }
                            }
                            Text {
                                id: hlDelBtn
                                anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
                                text: "×"
                                font.family: Theme.uiFont
                                font.pixelSize: 14
                                color: panel.valueInk
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -4
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Prefs.removeHighlight(panel.window.activeFile, hlRow.modelData.id)
                                }
                            }
                        }
                    }

                    // Copy All PDF Highlights summary button
                    Item {
                        visible: annotationsTab.highlights.length > 0
                        width: annCol.width
                        height: 30
                        Rectangle {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            width: copyAllHlLbl.implicitWidth + 14
                            height: 20
                            radius: 5
                            color: panel.segTrack
                            Text {
                                id: copyAllHlLbl
                                anchors.centerIn: parent
                                text: panel.copiedRow === "hl:all" ? qsTr("Copied") : qsTr("Copy All Highlights")
                                font.family: Theme.uiFont
                                font.pixelSize: 11
                                font.weight: 500
                                color: panel.copiedRow === "hl:all" ? panel.segActive : panel.labelInk
                                renderType: Text.NativeRendering
                            }
                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    const text = annotationsTab.highlights
                                        .map(h => qsTr("Page %1").arg(h.page + 1) + ": " + (h.text || qsTr("Highlight")))
                                        .join("\n");
                                    panel.copyField("hl:all", text);
                                }
                            }
                        }
                    }

                    // Image Markup annotations
                    Repeater {
                        model: annotationsTab.items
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
                                text: (annRow.modelData.kind ?? qsTr("Annotation")) + (annRow.modelData.text ? ": " + annRow.modelData.text : " #" + (annRow.index + 1))
                                textFormat: Text.PlainText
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

    // Encryption & Permissions tab (PDF only): driven by real ISO 32000-1 /Encrypt /P bits from Document.permissions
    Flickable {
        id: securityTab
        visible: panel.tab === "security" && panel.pdf
        x: 0
        y: 80
        width: panel.width
        height: panel.height - 80
        contentWidth: width
        contentHeight: encViewer.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        PdfEncryptionViewerPane {
            id: encViewer
            objectName: "pdfEncryptionViewer"
            width: securityTab.width
            dark: Theme.dark
            color: "transparent"
            canEdit: false
            encryptedSummary: panel.pdfPerms.summary !== undefined ? String(panel.pdfPerms.summary) : qsTr("No.")
            permissionsKnown: panel.pdfPerms.known !== undefined ? Boolean(panel.pdfPerms.known) : true
            allowPrinting: panel.pdfPerms.allowPrinting !== undefined ? Boolean(panel.pdfPerms.allowPrinting) : false
            allowCopying: panel.pdfPerms.allowCopying !== undefined ? Boolean(panel.pdfPerms.allowCopying) : false
            allowChangeAttributes: panel.pdfPerms.allowChangeAttributes !== undefined ? Boolean(panel.pdfPerms.allowChangeAttributes) : false
            allowModifyPages: panel.pdfPerms.allowModifyPages !== undefined ? Boolean(panel.pdfPerms.allowModifyPages) : false
            allowAnnotating: panel.pdfPerms.allowAnnotating !== undefined ? Boolean(panel.pdfPerms.allowAnnotating) : false
            allowAccessibility: panel.pdfPerms.allowAccessibility !== undefined ? Boolean(panel.pdfPerms.allowAccessibility) : false
            allowForms: panel.pdfPerms.allowForms !== undefined ? Boolean(panel.pdfPerms.allowForms) : false
        }
    }
}
