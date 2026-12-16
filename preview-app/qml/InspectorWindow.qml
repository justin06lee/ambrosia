import QtQuick
import QtQuick.Controls.Basic as Controls
import QtQuick.Window
import Ambrosia
import Preview

// The inspector (Tools ▸ Show Inspector, ⌘I): a small panel over its
// document's window that says what the picture or PDF in front is. Its
// tabs' rows are placed by a Mac's Preview's own layout (General Info:
// labels 99 wide ending at 119, values from 123, rows 22 apart in the
// small system font with a rule between groups; More Info: a table 16 to
// the row, the values from 163), 320 wide; the bar, the strip of tabs and
// the colors are ours, from memory. General Info for both kinds; More
// Info (what the picture is made of and what its camera wrote) for a
// picture.
Window {
    id: panel

    // The PreviewWindow it is about.
    required property var window
    readonly property bool pdf: window.pdf
    readonly property url file: window.files[pdf ? 0 : window.index] ?? ""
    readonly property int page: window.view?.currentPage ?? 0
    property string tab: "general"
    readonly property var tabs: pdf ? [{ key: "general", glyph: "page", name: "General Info" }]
                                    : [{ key: "general", glyph: "page", name: "General Info" }, { key: "more", glyph: "info", name: "More Info" }]
    onPdfChanged: tab = "general"

    // Read again when the picture changes or is saved (App.revision), or
    // another comes to the front.
    readonly property var general: pdf ? (window.doc.pageCount >= 0 ? window.doc.info(page) : [])
                                       : (App.revision >= 0 ? App.info(file) : [])
    readonly property var more: !pdf && tab === "more" && App.revision >= 0 ? App.moreInfo(file) : []
    property int group: 0
    onMoreChanged: if (group >= more.length) group = 0
    // Each row's place: a rule takes 9, a row 22.
    readonly property var placed: {
        const rows = [];
        let y = 5;
        for (const row of general) {
            if (row.length === 0) {
                rows.push({ rule: true, y: y });
                y += 9;
            } else {
                rows.push({ rule: false, y: y, label: row[0], value: row[1] });
                y += 22;
            }
        }
        return { rows: rows, height: y };
    }

    readonly property int bar: 28
    readonly property int strip: 36
    readonly property int labelEnd: pdf ? 117 : 119
    readonly property int body: tab === "more" ? 315 : placed.height
    readonly property bool looksActive: active || App.active

    // As tall as its tab, and no other size: the limits are moved out of
    // the way first (Qt holds a new height to them) and closed on it
    // after, so nothing else resizes it.
    function fit() {
        const tall = bar + strip + body;
        minimumHeight = Math.min(minimumHeight, tall);
        maximumHeight = Math.max(maximumHeight, tall);
        height = tall;
        minimumHeight = tall;
        maximumHeight = tall;
    }
    onBodyChanged: fit()
    // (KWin gives the size it kept all the same, once, as the panel opens.)
    onHeightChanged: if (height !== bar + strip + body) Qt.callLater(fit)
    Component.onCompleted: fit()
    // KWin keeps its place under this name (../kit/placing.h): it opens
    // where it was last put.
    property string frameName: "inspector"

    width: 320
    height: 276
    minimumWidth: 320
    maximumWidth: 320
    minimumHeight: 276
    maximumHeight: 276
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    title: tabs.find(t => t.key === tab)?.name ?? "Inspector"

    // The document's menus stay in the bar while the panel has the keys.
    MenuBar { preview: panel.window }
    onVisibleChanged: if (visible) App.decorate(panel, 16)

    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: panel.close() }
    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: panel.close() }

    component Words: Text {
        font.family: Theme.uiFont
        font.pixelSize: 11
        color: Theme.color.label.primary
        renderType: Text.NativeRendering
    }

    Rectangle {
        id: frame
        anchors.fill: parent
        radius: 16
        color: Look.toolbarFill
        border.width: 1
        border.color: Theme.dark ? "#43403e" : "#14000000"

        // The bar: the panel moves by it. Close alone is lit; a panel
        // neither minimizes nor zooms.
        Item {
            width: parent.width
            height: panel.bar
            DragHandler {
                target: null
                onActiveChanged: if (active) panel.startSystemMove()
            }
            Row {
                x: 9
                y: (panel.bar - Look.lightSize) / 2
                spacing: Look.lightPitch - Look.lightSize
                HoverHandler { id: overLights }
                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        readonly property bool lit: index === 0 && (panel.looksActive || overLights.hovered)
                        width: Look.lightSize
                        height: width
                        radius: width / 2
                        color: lit ? Theme.windowControls.close : (Look.dark ? "#52504e" : "#d9d9d9")
                        border.width: 0.5
                        border.color: lit ? Theme.windowControls.closeRim : Qt.rgba(0, 0, 0, Theme.dark ? 0.25 : 0.12)
                        TapHandler { enabled: parent.index === 0; onTapped: panel.close() }
                    }
                }
            }
            Label {
                anchors.centerIn: parent
                text: panel.title
                font.weight: 700
                color: panel.looksActive ? Look.title : Look.titleInactive
            }
        }

        // The tabs, in one macOS 26 full-pill capsule with solid blue active pill.
        Rectangle {
            id: segments
            anchors.horizontalCenter: parent.horizontalCenter
            y: panel.bar + 4
            width: panel.width - 24
            height: 28
            radius: 14
            color: Look.dark ? "#3c3937" : "#e3e2e1"
            border.width: 0.5
            border.color: Look.capsuleRim
            Row {
                anchors.fill: parent
                anchors.margins: 2
                Repeater {
                    model: panel.tabs
                    Rectangle {
                        required property var modelData
                        readonly property bool chosen: panel.tab === modelData.key
                        width: (segments.width - 4) / Math.max(1, panel.tabs.length)
                        height: 24
                        radius: 12
                        color: chosen ? Theme.accent.bg : "transparent"
                        Glyph {
                            anchors.centerIn: parent
                            name: parent.modelData.glyph
                            size: 16
                            color: parent.chosen ? "#ffffff" : (panel.looksActive ? Look.glyph : Look.glyphInactive)
                        }
                        TapHandler { onTapped: panel.tab = parent.modelData.key }
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.name
                    }
                }
            }
        }

        // General Info.
        Item {
            visible: panel.tab === "general"
            y: panel.bar + panel.strip
            width: parent.width
            height: panel.placed.height
            Repeater {
                model: panel.placed.rows
                Item {
                    required property var modelData
                    y: modelData.y
                    width: parent.width
                    Rectangle {
                        visible: parent.modelData.rule
                        x: 10
                        width: 300
                        height: 1
                        color: Look.menuRule
                    }
                    Words {
                        visible: !parent.modelData.rule
                        x: panel.labelEnd - 99
                        width: 99
                        horizontalAlignment: Text.AlignRight
                        text: parent.modelData.label ?? ""
                    }
                    Words {
                        visible: !parent.modelData.rule
                        x: panel.labelEnd + 4
                        width: panel.width - x - 5
                        elide: Text.ElideMiddle
                        text: parent.modelData.value ?? ""
                    }
                }
            }
        }

        // More Info: the groups by name, then the one chosen as a table.
        Item {
            visible: panel.tab === "more"
            y: panel.bar + panel.strip
            width: parent.width
            height: 315

            Rectangle {
                id: groups
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: groupRow.width + 4
                height: 22
                radius: 6.5
                color: Look.capsule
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
                            width: Math.max(52, name.implicitWidth + 20)
                            height: 18
                            radius: 5
                            color: panel.group === index ? (Look.dark ? "#6e6d6c" : "#ffffff") : "transparent"
                            Words {
                                id: name
                                anchors.centerIn: parent
                                text: parent.modelData.title
                            }
                            TapHandler { onTapped: panel.group = parent.index }
                        }
                    }
                }
            }
            Flickable {
                id: table
                y: 34
                width: parent.width
                height: parent.height - y - 8
                contentHeight: tableRows.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                Controls.ScrollBar.vertical: ScrollThumb {}
                Column {
                    id: tableRows
                    width: table.width
                    Repeater {
                        model: panel.more[panel.group]?.rows ?? []
                        Item {
                            required property var modelData
                            width: tableRows.width
                            height: 17
                            Words {
                                x: 8
                                width: 146
                                y: 1
                                horizontalAlignment: Text.AlignRight
                                elide: Text.ElideRight
                                color: Theme.color.label.secondary
                                text: parent.modelData[0]
                            }
                            Words {
                                x: 163
                                width: 146
                                y: 1
                                elide: Text.ElideRight
                                text: parent.modelData[1]
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            radius: frame.radius
            color: "transparent"
            border.width: 0.5
            border.color: Look.rim
        }
    }
}
