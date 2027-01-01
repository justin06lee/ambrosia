import QtQuick
import QtQuick.Controls.Basic as Controls
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// The processes: a heading 28 tall over rows 24 tall, every other one a
// shade lighter all the way down the view. The name column takes what the
// tab's others leave; a click on a heading sorts by it (again, the other
// way), a drag on the rule after one makes its column wider or narrower.
// The rows aren't a list view: a screenful of them is drawn and each shows
// whichever process has come to stand at its place, so a new reading
// changes what is written without anything moving or the view jumping.
Item {
    id: table

    function localizeSignal(name) {
        switch (String(name ?? "")) {
        case "Hangup (SIGHUP)": return qsTr("Hangup (SIGHUP)");
        case "Interrupt (SIGINT)": return qsTr("Interrupt (SIGINT)");
        case "Quit (SIGQUIT)": return qsTr("Quit (SIGQUIT)");
        case "Kill (SIGKILL)": return qsTr("Kill (SIGKILL)");
        case "Terminate (SIGTERM)": return qsTr("Terminate (SIGTERM)");
        case "Stop (SIGSTOP)": return qsTr("Stop (SIGSTOP)");
        case "Continue (SIGCONT)": return qsTr("Continue (SIGCONT)");
        case "User Defined 1 (SIGUSR1)": return qsTr("User Defined 1 (SIGUSR1)");
        case "User Defined 2 (SIGUSR2)": return qsTr("User Defined 2 (SIGUSR2)");
        default: return String(name ?? "");
        }
    }
    function localizeCell(process, column) {
        const raw = Monitor.cell(process, column);
        if (column.kind === "yesNo")
            return raw === "Yes" ? qsTr("Yes") : raw === "No" ? qsTr("No") : raw;
        if (column.kind === "bytes") {
            if (raw === "1 byte") return qsTr("1 byte");
            const m = /^(\d+) bytes$/.exec(raw);
            if (m) return qsTr("%1 bytes").arg(m[1]);
        }
        return raw;
    }

    required property var window
    readonly property var tab: window.tab
    readonly property var rows: window.rows
    readonly property var columns: window.columns
    // The width the user dragged a column to: "tab/column" to points.
    property var widths: ({})

    function columnWidth(i) {
        // As the tab changes, a cell of the tab before may still ask.
        const column = columns[i];
        return column ? widths[tab.key + "/" + column.key] ?? column.width : 0;
    }
    readonly property real fixed: {
        let sum = tab.trailing ?? Look.trailing;
        for (let i = 0; i < columns.length; ++i)
            sum += columnWidth(i);
        return sum;
    }
    // Where the window is too narrow for the name and the columns, the
    // table is wider than its view and moves sideways under it.
    readonly property real wide: Math.max(width, Look.minName + fixed)
    readonly property real nameWidth: wide - fixed
    function columnX(i) {
        let x = nameWidth;
        for (let k = 0; k < i; ++k)
            x += columnWidth(k);
        return x;
    }
    // Bring row `index` into view.
    function reveal(index) {
        const top = Look.rowsTop + index * Look.row;
        if (top < flick.contentY)
            flick.contentY = Math.max(0, top - Look.rowsTop);
        else if (top + Look.row > flick.contentY + flick.height)
            flick.contentY = top + Look.row - flick.height;
    }
    readonly property int pageRows: Math.max(1, Math.floor(flick.height / Look.row) - 1)

    // A heading: its words, bold with an arrow when the rows go by it.
    component Heading: Item {
        id: heading
        property string key
        property string title
        property string side: "right"
        // Where words set from the left begin.
        property real lead: Look.headPad
        readonly property bool sorting: table.window.sort.key === key
        height: Look.header
        activeFocusOnTab: true
        Accessible.role: Accessible.ColumnHeader
        Accessible.name: heading.sorting ? (table.window.sort.descending ? qsTr("%1, sorted descending").arg(heading.title) : qsTr("%1, sorted ascending").arg(heading.title)) : heading.title
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Space || event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                table.window.sortBy(heading.key);
                event.accepted = true;
            }
        }
        Rectangle {
            visible: heading.activeFocus && heading.focusReason === Qt.TabFocusReason
            anchors.fill: parent
            anchors.margins: 2
            radius: 4
            color: "transparent"
            border.width: 2
            border.color: Theme.accent.bg
        }

        Text {
            id: words
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 1.5
            anchors.left: heading.side === "left" ? parent.left : undefined
            anchors.leftMargin: heading.lead
            anchors.horizontalCenter: heading.side === "center" ? parent.horizontalCenter : undefined
            anchors.right: heading.side === "right" ? parent.right : undefined
            anchors.rightMargin: heading.sorting ? 26 : Look.headPad
            width: Math.min(implicitWidth, heading.width - (heading.side === "left" ? heading.lead + (heading.sorting ? 26 : 6) : 13 + (heading.sorting ? 26 : Look.headPad)))
            horizontalAlignment: heading.side === "left" ? Text.AlignLeft
                : heading.side === "center" ? Text.AlignHCenter
                : Text.AlignRight
            elide: Text.ElideRight
            text: qsTr(heading.title)
            font.family: Theme.uiFont
            font.pixelSize: Look.textSize
            font.weight: heading.sorting ? 700 : 500
            font.letterSpacing: Theme.hasArabicScript(text) ? 0 : -0.10
            font.variableAxes: Theme.axesFor(Look.textSize, undefined, heading.sorting ? 700 : 500)
            color: Look.headText
            renderType: Text.NativeRendering
        }
        Glyph {
            visible: heading.sorting
            anchors.right: parent.right
            anchors.rightMargin: 7
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: 2.5
            name: "chevronDown"
            size: 9
            weight: 3.0
            color: Look.sortArrow
            rotation: table.window.sort.descending ? 0 : 180
        }
        MouseArea {
            anchors.fill: parent
            onClicked: table.window.sortBy(heading.key)
        }
    }

    // A right-click on the headings: the tab's columns, each checked
    // while it shows (View ▸ Columns, where a Mac has it at hand).
    PopupMenu {
        id: columnsMenu
        items: table.tab.columns.map(column => ({ text: qsTr(column.title), value: column.key,
                                                   checked: !table.window.hiddenColumns.includes(table.window.tabKey + "/" + column.key) }))
        onChosen: (value) => table.window.toggleColumn(value)
        onClosed: table.window.takeKeys()
    }
    MouseArea {
        z: 1
        width: parent.width
        height: Look.header
        acceptedButtons: Qt.RightButton
        onClicked: (mouse) => columnsMenu.openAt(table, Math.max(6, Math.min(mouse.x, table.width - columnsMenu.width - 6)), mouse.y + 4)
    }

    Item {
        width: parent.width
        height: Look.header
        clip: true

        Item {
            id: head
            x: -flick.contentX
            width: table.wide
            height: Look.header

            Heading {
                anchors.left: parent.left
                width: table.nameWidth
                key: "name"
                title: table.tab.name
                side: "left"
                // The name's heading begins where the icons do.
                lead: Look.iconX
            }
            Repeater {
                model: table.columns
                Heading {
                    required property var modelData
                    required property int index
                    anchors.left: parent.left
                    anchors.leftMargin: table.columnX(index)
                    width: table.columnWidth(index)
                    key: modelData.key
                    title: modelData.title
                    side: Monitor.alignment(modelData)
                }
            }
            // The rule after each column, and the hand that drags it.
            Repeater {
                model: table.columns.length + 1
                Item {
                    id: rule
                    required property int index
                    // After the name column, then after each of the others.
                    readonly property int column: index - 1
                    anchors.left: parent.left
                    anchors.leftMargin: (column < 0 ? table.nameWidth : table.columnX(column) + table.columnWidth(column))
                    width: 1
                    height: Look.header
                    Rectangle {
                        y: 8
                        width: 1
                        height: 16
                        color: Look.columnRule
                    }
                    MouseArea {
                        x: -4
                        width: 9
                        height: parent.height
                        enabled: rule.column >= 0
                        cursorShape: rule.column >= 0 ? Qt.SplitHCursor : Qt.ArrowCursor
                        preventStealing: true
                        property real from: 0
                        property real was: 0
                        onPressed: (mouse) => {
                            from = mapToItem(table, mouse.x, 0).x;
                            was = table.columnWidth(rule.column);
                        }
                        onPositionChanged: (mouse) => {
                            if (!pressed)
                                return;
                            const widths = Object.assign({}, table.widths);
                            const dx = mapToItem(table, mouse.x, 0).x - from;
                            const delta = table.LayoutMirroring.enabled ? -dx : dx;
                            widths[table.tab.key + "/" + table.columns[rule.column].key] = Math.max(44, Math.min(400, was + delta));
                            table.widths = widths;
                        }
                        onDoubleClicked: {
                            const key = table.tab.key + "/" + table.columns[rule.column].key;
                            if (Object.prototype.hasOwnProperty.call(table.widths, key)) {
                                const widths = Object.assign({}, table.widths);
                                delete widths[key];
                                table.widths = widths;
                            }
                        }
                    }
                }
            }
        }
    }

    Flickable {
        id: flick
        y: Look.header
        width: parent.width
        height: parent.height - Look.header
        contentWidth: table.wide
        contentHeight: Math.max(height, Look.rowsTop + table.rows.length * Look.row + 4)
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        acceptedButtons: Qt.NoButton // the mouse chooses rows; the wheel moves the table
        property bool userScrolledX: false
        onContentWidthChanged: {
            if (table.LayoutMirroring.enabled && !userScrolledX)
                contentX = Math.max(0, contentWidth - width);
        }
        onWidthChanged: {
            if (table.LayoutMirroring.enabled && !userScrolledX)
                contentX = Math.max(0, contentWidth - width);
        }
        onDraggingHorizontallyChanged: if (draggingHorizontally) userScrolledX = true
        Accessible.role: Accessible.Table
        Accessible.name: qsTr("%1 table").arg(table.tab.name)
        Controls.ScrollBar.vertical: ScrollThumb {}
        Controls.ScrollBar.horizontal: ScrollThumb {}

        // Clicks on the rows; the wheel is the flickable's.
        MouseArea {
            width: flick.contentWidth
            height: flick.contentHeight
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            function rowAt(y) {
                return Math.floor((y - Look.rowsTop) / Look.row);
            }
            onPressed: (mouse) => {
                table.window.takeKeys();
                const row = table.rows[rowAt(mouse.y)];
                if (mouse.button === Qt.RightButton) {
                    if (!row)
                        return;
                    if (!table.window.selectedPids.includes(row.pid))
                        table.window.selectRow(row.pid, Qt.NoModifier);
                    const info = Sampler.inspect(row.pid);
                    rowContextMenu.exePath = (info && typeof info.exe === "string") ? info.exe : "";
                    rowContextMenu.open();
                    return;
                }
                table.window.selectRow(row ? row.pid : -1, mouse.modifiers);
            }
            onDoubleClicked: (mouse) => {
                if (mouse.button !== Qt.LeftButton)
                    return;
                const row = table.rows[rowAt(mouse.y)];
                if (row)
                    table.window.inspectRequested(row.pid);
            }
        }

        Platform.Menu {
            id: rowContextMenu
            property string exePath: ""
            onAboutToShow: table.window.menusOpen += 1
            onAboutToHide: table.window.menusOpen = Math.max(0, table.window.menusOpen - 1)
            Platform.MenuItem {
                text: qsTr("Inspect Process")
                enabled: table.window.selected >= 0
                onTriggered: table.window.inspectSelected()
            }
            Platform.MenuItem {
                text: qsTr("Sample Process")
                enabled: table.window.selected > 0
                onTriggered: table.window.sampleSelected()
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Quit Process…")
                enabled: table.window.canQuit
                onTriggered: table.window.quitSelected()
            }
            Platform.MenuItem {
                text: qsTr("Force Quit…")
                enabled: table.window.canQuit
                onTriggered: table.window.sendSignalToSelected(9, "SIGKILL")
            }
            Platform.Menu {
                id: ctxSignalMenu
                title: qsTr("Send Signal")
                enabled: table.window.canQuit
                Instantiator {
                    model: Monitor.signals
                    delegate: Platform.MenuItem {
                        required property var modelData
                        text: table.localizeSignal(modelData.name).replace(/&/g, "&&")
                        enabled: table.window.canQuit
                        onTriggered: table.window.sendSignalToSelected(modelData.num, modelData.name)
                    }
                    onObjectAdded: (index, object) => ctxSignalMenu.insertItem(index, object)
                    onObjectRemoved: (index, object) => ctxSignalMenu.removeItem(object)
                }
            }
            Platform.MenuSeparator {}
            Platform.MenuItem {
                text: qsTr("Copy")
                enabled: table.window.selected >= 0
                onTriggered: table.window.copy()
            }
            Platform.MenuItem {
                text: qsTr("Show in Files")
                enabled: rowContextMenu.exePath !== ""
                onTriggered: App.reveal(rowContextMenu.exePath)
            }
        }

        Repeater {
            model: Math.max(0, Math.ceil(flick.height / Look.row) + 2)
            Item {
                id: slot
                required property int index
                // Which row stands here just now.
                readonly property int at: Math.max(0, Math.floor((flick.contentY - Look.rowsTop) / Look.row)) + index
                readonly property var process: table.rows[at] ?? null
                readonly property bool chosen: process !== null && (table.window.selectedPids.includes(process.pid) || process.pid === table.window.selected)
                readonly property color ink: chosen && table.window.looksActive ? Theme.accent.fg : Look.text
                readonly property bool hierarchical: table.window.category === "hierarchy"
                readonly property real treeIndent: hierarchical ? Math.min(8, process?.depth ?? 0) * 14 : 0
                y: Look.rowsTop + at * Look.row
                width: flick.contentWidth
                height: Look.row

                // macOS 26 Activity Monitor inset rounded row pill (10 pt margin, 6 pt radius).
                Rectangle {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    width: parent.width - 20
                    height: parent.height
                    radius: 6
                    visible: slot.chosen || slot.at % 2 === 1
                    color: slot.chosen ? Look.chosen(table.window.looksActive) : Look.band
                }
                // Disclosure chevron for parent processes in Hierarchical view
                Item {
                    visible: slot.hierarchical && slot.process !== null && !!slot.process.hasChildren
                    anchors.left: parent.left
                    anchors.leftMargin: 12 + slot.treeIndent
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: parent.height
                    Glyph {
                        anchors.centerIn: parent
                        name: slot.process?.collapsed ? "chevronRight" : "chevronDown"
                        size: 9
                        color: slot.ink
                    }
                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (slot.process)
                                table.window.toggleCollapsed(slot.process.pid);
                        }
                    }
                }
                Image {
                    visible: slot.process !== null && slot.process.icon !== ""
                    anchors.left: parent.left
                    anchors.leftMargin: Look.iconX + slot.treeIndent + (slot.hierarchical ? 12 : 0)
                    anchors.verticalCenter: parent.verticalCenter
                    width: Look.icon
                    height: Look.icon
                    sourceSize: Qt.size(2 * Look.icon, 2 * Look.icon)
                    source: slot.process !== null && slot.process.icon !== "" ? "image://icon/" + slot.process.icon : ""
                    asynchronous: false
                }
                Text {
                    readonly property real nameStart: Look.nameX + slot.treeIndent + (slot.hierarchical ? 12 : 0)
                    anchors.left: parent.left
                    anchors.leftMargin: nameStart
                    width: Math.max(24, table.nameWidth - nameStart - 8)
                    anchors.verticalCenter: parent.verticalCenter
                    horizontalAlignment: Text.AlignLeft
                    elide: Text.ElideRight
                    text: slot.process?.name ?? ""
                    textFormat: Text.PlainText
                    font.family: Theme.uiFont
                    font.pixelSize: Look.textSize
                    color: slot.ink
                    renderType: Text.NativeRendering
                }
                Repeater {
                    model: table.columns
                    Text {
                        required property var modelData
                        required property int index
                        readonly property string side: Monitor.alignment(modelData)
                        anchors.left: parent.left
                        anchors.leftMargin: table.columnX(index) + (side === "left" ? Look.cellPad - 1 : 4)
                        width: table.columnWidth(index) - (side === "left" ? Look.cellPad + 3 : 4 + Look.cellPad)
                        anchors.verticalCenter: parent.verticalCenter
                        horizontalAlignment: side === "left" ? Text.AlignLeft : side === "center" ? Text.AlignHCenter : Text.AlignRight
                        elide: Text.ElideRight
                        text: slot.process !== null ? table.localizeCell(slot.process, modelData) : ""
                        textFormat: Text.PlainText
                        font.family: Theme.uiFont
                        font.pixelSize: Look.textSize
                        font.features: { "tnum": 1 }
                        color: slot.ink
                        renderType: Text.NativeRendering
                    }
                }
            }
        }
    }
}
