import QtCore
import QtQuick
import QtQuick.Effects
import QtQuick.Window
import Qt.labs.platform as Platform
import Ambrosia
import ActivityMonitor
import "monitor.mjs" as Monitor

// Activity Monitor's window, measured from macOS 27's (Look.qml): the
// toolbar 52 tall with the five tabs, the processes in a table under their
// headings, and the panel about the whole computer along the bottom.
// Frameless: it draws its own corners and lights (KWin draws the shadow;
// App.decorate asks for it) and is moved by its toolbar and resized by its
// edges. The Sampler reads the kernel; what is listed, in what order and in
// what words is monitor.mjs's.
Window {
    id: win

    // The tab in view, which processes it lists, and how each tab is
    // sorted ({ key, descending } by tab; a tab not yet touched goes by its
    // first column, the most on top).
    property string tabKey: "cpu"
    property string category: "mine"
    property var sorts: ({})
    readonly property var tab: Monitor.tab(tabKey)
    readonly property var sort: sorts[tabKey] ?? { key: tab.first, descending: true }
    // The columns View > Columns has taken out, as "tab/column", kept; and
    // the tab's that show.
    property var hiddenColumns: []
    readonly property var columns: tab.columns.filter(column => !hiddenColumns.includes(tabKey + "/" + column.key))
    function toggleColumn(key) {
        const name = tabKey + "/" + key;
        hiddenColumns = hiddenColumns.includes(name) ? hiddenColumns.filter(each => each !== name) : hiddenColumns.concat([name]);
        if (remembers)
            kept.hidden = hiddenColumns.join(",");
    }
    // The processes picked when Selected Processes was asked for.
    property var picked: []
    // Collapsed parent PIDs when viewing All Processes, Hierarchically.
    property var collapsed: []
    // The chosen process's id, or -1; plus multi-row selection (`selectedPids`).
    property int selected: -1
    property var selectedPids: []
    property int anchorPid: -1
    readonly property var selectedProcess: selected < 0 ? null : (all.find(p => p.pid === selected) ?? null)
    readonly property var selectedProcesses: {
        const ids = selectedPids.length > 0 ? selectedPids : (selected >= 0 ? [selected] : []);
        return all.filter(p => ids.includes(p.pid));
    }
    // The kernel's own can't be quit.
    readonly property bool canQuit: selectedProcesses.some(p => p.pid > 1)
    // Every process as last read, and those the table lists, in order.
    property var all: []
    property var rows: []
    // Which of the disks' and the network's two graphs is drawn.
    property string diskGraph: "io"
    property string networkGraph: "packets"
    // macOS View ▸ Dock Icon mode: "icon" | "cpu-usage" | "cpu-history" | "network" | "disk".
    property string dockIconMode: "icon"
    function setDockIconMode(mode) {
        const valid = ["icon", "cpu-usage", "cpu-history", "network", "disk"];
        const next = valid.includes(mode) ? mode : "icon";
        if (dockIconMode === next)
            return;
        dockIconMode = next;
        if (remembers && ready)
            kept.dockIcon = next;
        publishDockIcon();
    }
    function publishDockIcon() {
        if (dockIconMode === "icon") {
            App.clearDockIcon();
            return;
        }
        const payload = { mode: dockIconMode };
        if (dockIconMode === "cpu-usage") {
            const raw = stats.coreUsage.length > 0
                ? stats.coreUsage
                : [{ user: stats.cpu.user, system: stats.cpu.system }];
            const maxCols = 8;
            const cols = [];
            if (raw.length <= maxCols) {
                for (let i = 0; i < raw.length; ++i)
                    cols.push([Math.min(1, (raw[i].user || 0) / 100), Math.min(1, (raw[i].system || 0) / 100)]);
            } else {
                for (let b = 0; b < maxCols; ++b) {
                    const start = Math.floor(b * raw.length / maxCols);
                    const end = Math.max(start + 1, Math.floor((b + 1) * raw.length / maxCols));
                    let u = 0, s = 0;
                    for (let i = start; i < end; ++i) {
                        u += raw[i].user || 0;
                        s += raw[i].system || 0;
                    }
                    const n = end - start;
                    cols.push([Math.min(1, u / (100 * n)), Math.min(1, s / (100 * n))]);
                }
            }
            payload.cores = cols;
        } else if (dockIconMode === "cpu-history") {
            payload.history = stats.cpuHistory.slice(-24).map(e => [
                Math.min(1, (e.up || 0) / 100),
                Math.min(1, (e.down || 0) / 100),
            ]);
        } else if (dockIconMode === "network" || dockIconMode === "disk") {
            const src = dockIconMode === "network"
                ? (networkGraph === "data" ? stats.networkDataHistory : stats.packetsHistory)
                : (diskGraph === "data" ? stats.diskDataHistory : stats.ioHistory);
            const slice = src.slice(-24);
            let peak = 1;
            for (let i = 0; i < slice.length; ++i)
                peak = Math.max(peak, slice[i].up || 0, slice[i].down || 0);
            payload.series = slice.map(e => [
                Math.min(1, (e.up || 0) / peak),
                Math.min(1, (e.down || 0) / peak),
            ]);
        }
        App.updateDockIcon(JSON.stringify(payload));
    }

    signal inspectRequested(int pid)
    signal sampleRequested(int pid)
    signal spindumpRequested()
    signal diagnosticsRequested()
    signal cpuUsageRequested()
    signal cpuHistoryRequested()
    signal gpuHistoryRequested()

    // A window keeps its active look while one of its menus is open, as on
    // a Mac; --active draws it active for grabs.
    property int menusOpen: 0
    property bool menuOpenedWhileActive: false
    onMenusOpenChanged: { if (menusOpen <= 0) menuOpenedWhileActive = false; else if (active) menuOpenedWhileActive = true; }
    // Something of Ambrosia's own is open over the screen (the app menu,
    // the control center): its menu bar says so through the menu named for
    // the app (MenuBar.qml). Yes or no, not a count: a missed word from
    // the bar must not leave the window lit for good.
    property bool shellOpen: false
    readonly property bool looksActive: active || (menusOpen > 0 && menuOpenedWhileActive) || shellOpen || App.active
    readonly property bool maximized: visibility === Window.Maximized || visibility === Window.FullScreen
    readonly property int corner: maximized ? 0 : Look.windowRadius
    onActiveChanged: if (active) menusOpen = 0

    // The whole computer's numbers for the panel, made of each reading and
    // the one before it.
    readonly property QtObject stats: QtObject {
        property var now: ({})
        property var before: null
        property var cpu: ({ user: 0, system: 0, idle: 100 })
        property var memory: Monitor.memory({}, 0, 0)
        property int threads: 0
        property int count: 0
        property var rates: ({ reads: 0, writes: 0, readBytes: 0, writtenBytes: 0, packetsIn: 0, packetsOut: 0, bytesIn: 0, bytesOut: 0 })
        property var cpuHistory: []
        property var coreUsage: []
        property var coreHistory: []
        property var gpuHistory: []
        property var gpuNames: []
        property var memoryHistory: []
        property var energyHistory: []
        property var battery: ({ present: false, percent: 0, status: "AC Power", watts: 0, acOnline: true, minutesRemaining: -1 })
        property var batteryHistory: []
        property var ioHistory: []
        property var diskDataHistory: []
        property var packetsHistory: []
        property var networkDataHistory: []

        function absorb(system, processes) {
            const seconds = system.seconds;
            threads = system.threads;
            count = system.count;
            memory = Monitor.memory(system.meminfo, system.some, system.full);
            if (before !== null && seconds > 0) {
                cpu = Monitor.cpuShares(before.cpu, system.cpu);
                coreUsage = Monitor.coreShares(before.cores, system.cores);
                const per = (name) => Monitor.rate(before[name], system[name], seconds);
                rates = { reads: per("reads"), writes: per("writes"), readBytes: per("readBytes"), writtenBytes: per("writtenBytes"),
                          packetsIn: per("packetsIn"), packetsOut: per("packetsOut"), bytesIn: per("bytesIn"), bytesOut: per("bytesOut") };
                let energy = 0, gpuSum = 0;
                for (const process of processes) {
                    if (process.energy > 0)
                        energy += process.energy;
                    if (process.gpu > 0)
                        gpuSum += process.gpu;
                }
                const limit = Look.history;
                cpuHistory = Monitor.pushed(cpuHistory, { up: cpu.user, down: cpu.system }, limit);
                coreHistory = Monitor.pushCoreHistory(coreHistory, coreUsage, limit);
                gpuNames = (system.gpus && system.gpus.length > 0) ? system.gpus.map(g => g.name) : ["GPU 1"];
                gpuHistory = Monitor.pushGpuHistory(gpuHistory, system.gpus, gpuSum, limit);
                energyHistory = Monitor.pushed(energyHistory, energy, limit);
                ioHistory = Monitor.pushed(ioHistory, { up: rates.reads, down: rates.writes }, limit);
                diskDataHistory = Monitor.pushed(diskDataHistory, { up: rates.readBytes, down: rates.writtenBytes }, limit);
                packetsHistory = Monitor.pushed(packetsHistory, { up: rates.packetsIn, down: rates.packetsOut }, limit);
                networkDataHistory = Monitor.pushed(networkDataHistory, { up: rates.bytesIn, down: rates.bytesOut }, limit);
            } else {
                if (system.cores && system.cores.length > 0 && coreUsage.length === 0) {
                    coreUsage = Monitor.coreShares(null, system.cores);
                    coreHistory = Monitor.pushCoreHistory(coreHistory, coreUsage, Look.history);
                }
                if (system.gpus && system.gpus.length > 0 && gpuNames.length === 0) {
                    gpuNames = system.gpus.map(g => g.name);
                    gpuHistory = Monitor.pushGpuHistory(gpuHistory, system.gpus, 0, Look.history);
                }
            }
            memoryHistory = Monitor.pushed(memoryHistory, memory.pressure, Look.history);
            if (system.battery) {
                battery = system.battery;
                batteryHistory = Monitor.pushed(batteryHistory, system.battery.present ? system.battery.percent : 100, Look.history);
            }
            before = system;
            now = system;
        }
    }

    // A new reading: every process with its energy impact, the panel's
    // numbers, and the table's rows again.
    function absorb() {
        // Into an array of our own: what the Sampler hands over is its list
        // seen through a window, and nothing written to that stays.
        const read = Sampler.processes;
        const processes = [];
        for (let i = 0; i < read.length; ++i) {
            const process = read[i];
            process.energy = Monitor.energy(process.cpu, process.wakeups);
            processes.push(process);
        }
        stats.absorb(Sampler.system, processes);
        all = processes;
        relist();
        if (ready)
            publishDockIcon();
    }
    function relist() {
        const source = (tabKey === "energy" && category !== "hierarchy" && category !== "selected")
            ? Monitor.foldAppEnergy(all)
            : all;
        rows = Monitor.listed(source, { category: category, me: Sampler.me, chosen: picked, search: toolbar.search.text, sortKey: sort.key, descending: sort.descending, collapsed: collapsed });
        // Processes that have ended, or that the view no longer lists, aren't chosen any more.
        const alive = new Set(rows.map(p => p.pid));
        const keptSel = selectedPids.filter(id => alive.has(id));
        if (keptSel.length !== selectedPids.length)
            selectedPids = keptSel;
        if (selected >= 0 && !alive.has(selected))
            selected = keptSel.length > 0 ? keptSel[keptSel.length - 1] : -1;
    }
    function selectRow(pid, modifiers) {
        const cmd = (modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        const shift = (modifiers & Qt.ShiftModifier) !== 0;
        const res = Monitor.selectRows(rows, selectedPids, anchorPid, pid, cmd, shift);
        selectedPids = res.selected;
        selected = res.primary;
        anchorPid = res.anchor;
    }
    function selectAll() {
        selectedPids = rows.map(p => p.pid);
        selected = selectedPids.length > 0 ? selectedPids[0] : -1;
        anchorPid = selected;
    }
    function toggleCollapsed(pid) {
        collapsed = collapsed.includes(pid) ? collapsed.filter(id => id !== pid) : collapsed.concat([pid]);
        relist();
    }
    onCategoryChanged: {
        if (remembers && ready && category !== "selected")
            kept.view = category;
        relist();
    }
    onSortChanged: relist()

    function view(which) {
        // Selected Processes keeps ALL chosen PIDs as it is asked for.
        if (which === "selected") {
            const ids = selectedPids.length > 0 ? selectedPids : (selected >= 0 ? [selected] : []);
            picked = ids.length > 0 ? ids.slice() : picked;
        }
        category = which;
        relist();
    }
    function sortBy(key) {
        const sorts = Object.assign({}, win.sorts);
        // Again on the same heading turns the order; a new one starts with
        // the most on top, names from A.
        sorts[tabKey] = sort.key === key ? { key: key, descending: !sort.descending } : { key: key, descending: key !== "name" && key !== "user" };
        win.sorts = sorts;
        if (remembers && ready)
            kept.sorts = JSON.stringify(sorts);
    }
    function refreshNow() {
        Sampler.sample();
    }
    function move(by) {
        if (rows.length === 0)
            return;
        const at = rows.findIndex(p => p.pid === selected);
        const to = Math.max(0, Math.min(rows.length - 1, at < 0 ? (by > 0 ? 0 : rows.length - 1) : at + by));
        selected = rows[to].pid;
        selectedPids = [selected];
        anchorPid = selected;
        table.reveal(to);
    }
    function inspectSelected() {
        if (selected >= 0)
            inspectRequested(selected);
    }
    function sampleSelected() {
        if (selected > 0)
            sampleRequested(selected);
    }
    function runSpindump() {
        spindumpRequested();
    }
    function runDiagnostics() {
        diagnosticsRequested();
    }
    function quitSelected() {
        const list = selectedProcesses.filter(p => p.pid > 1);
        if (list.length > 0)
            alert.quitMany(list);
    }
    function sendSignalToSelected(sigNum, sigName) {
        const list = selectedProcesses.filter(p => p.pid > 1);
        if (list.length > 0)
            alert.confirmSignalMany(list, sigNum, sigName);
    }
    function localizeCellText(raw, column) {
        if (!raw)
            return "";
        if (column && column.kind === "yesNo")
            return raw === "Yes" ? qsTr("Yes") : raw === "No" ? qsTr("No") : raw;
        if (column && column.kind === "bytes") {
            if (raw === "1 byte")
                return qsTr("1 byte");
            const m = /^(\d+) bytes$/.exec(raw);
            if (m)
                return qsTr("%1 bytes").arg(m[1]);
        }
        return raw;
    }
    function tableFormatOpts(tabObj) {
        return {
            nameHeader: qsTr((tabObj && tabObj.name) ? tabObj.name : "Process Name"),
            localizeHeader: (title) => qsTr(title),
            localizeCell: (raw, col) => win.localizeCellText(raw, col),
        };
    }
    // The chosen row(s) as tab-separated lines.
    function copy() {
        if (toolbar.search.editing || selectedProcesses.length === 0)
            return;
        const lines = selectedProcesses.map(proc => [proc.name].concat(columns.map(column => win.localizeCellText(Monitor.cell(proc, column), column))).join("\t"));
        App.copy(lines.join("\n"));
    }
    function copyAllRows() {
        if (rows.length === 0)
            return;
        App.copy(Monitor.formatProcessTable(rows, columns, "tsv", win.tableFormatOpts(tab)));
    }
    property var pendingExportRows: []
    property var pendingExportColumns: []
    property var pendingExportTab: null
    function exportProcessList() {
        if (rows.length === 0)
            return;
        pendingExportRows = rows.slice();
        pendingExportColumns = columns.slice();
        pendingExportTab = tab;
        const tabLabel = tab ? qsTr(tab.title) : tabKey.toUpperCase();
        exportDialog.currentFile = StandardPaths.writableLocation(StandardPaths.DocumentsLocation) + "/" + qsTr("Activity Monitor %1").arg(tabLabel) + ".csv";
        exportDialog.open();
    }
    function printProcessList() {
        if (rows.length === 0)
            return;
        const snapRows = rows.slice();
        const snapCols = columns.slice();
        const tabLabel = tab ? qsTr(tab.title) : tabKey.toUpperCase();
        const headers = [qsTr((tab && tab.name) ? tab.name : "Process Name")].concat(snapCols.map(c => qsTr(c.title)));
        const body = snapRows.map(proc => [proc.name || ""].concat(snapCols.map(c => String(win.localizeCellText(Monitor.cell(proc, c), c) ?? ""))));
        const countText = snapRows.length === 1 ? qsTr("1 process") : qsTr("%1 processes").arg(snapRows.length);
        const filterText = toolbar.search.text.trim();
        const subtitle = filterText !== ""
            ? qsTr("%1 · %2 · Filter: %3").arg(tabLabel).arg(countText).arg(filterText)
            : qsTr("%1 · %2").arg(tabLabel).arg(countText);
        const title = qsTr("Activity Monitor — %1").arg(tabLabel);
        Printing.show({
            title: title,
            make: (file, size) => App.makePrintPdf(title, subtitle, headers, body, file, size)
        }, win);
    }
    function filter() {
        toolbar.search.focusField();
    }

    // A key that is also a menu item's shortcut is handed to one of the two
    // in turn, the window's own marked ambiguous: either way it runs, once.
    property var lastAct: ({ name: "", at: 0 })
    function act(name, run) {
        const now = Date.now();
        if (lastAct.name === name && now - lastAct.at < 150)
            return;
        lastAct = { name: name, at: now };
        run();
    }
    function takeKeys() {
        keys.forceActiveFocus();
    }
    function toggleZoom() {
        maximized ? showNormal() : showMaximized();
    }
    function keyPressed(event) {
        const cmd = (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier)) !== 0;
        if (cmd && !(event.modifiers & Qt.AltModifier) && event.key === Qt.Key_Period) {
            if (toolbar.search.text !== "")
                toolbar.search.text = "";
            else {
                selected = -1;
                selectedPids = [];
                anchorPid = -1;
            }
            event.accepted = true;
            return;
        }
        if (event.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))
            return;
        switch (event.key) {
        case Qt.Key_Up: move(-1); break;
        case Qt.Key_Down: move(1); break;
        case Qt.Key_Left:
            if (category === "hierarchy" && selected >= 0) {
                const cur = rows.find(p => p.pid === selected);
                if (cur && cur.hasChildren && !cur.collapsed) {
                    toggleCollapsed(cur.pid);
                } else if (cur && cur.ppid > 0 && rows.some(p => p.pid === cur.ppid)) {
                    selected = cur.ppid;
                    selectedPids = [cur.ppid];
                    anchorPid = cur.ppid;
                    const parentIdx = rows.findIndex(p => p.pid === selected);
                    if (parentIdx >= 0)
                        table.reveal(parentIdx);
                } else {
                    return;
                }
            } else {
                return;
            }
            break;
        case Qt.Key_Right:
            if (category === "hierarchy" && selected >= 0) {
                const cur = rows.find(p => p.pid === selected);
                if (cur && cur.hasChildren && cur.collapsed)
                    toggleCollapsed(cur.pid);
                else
                    return;
            } else {
                return;
            }
            break;
        case Qt.Key_PageUp: move(-table.pageRows); break;
        case Qt.Key_PageDown: move(table.pageRows); break;
        case Qt.Key_Home: move(-rows.length); break;
        case Qt.Key_End: move(rows.length); break;
        case Qt.Key_Return:
        case Qt.Key_Enter: inspectSelected(); break;
        case Qt.Key_Escape:
            if (toolbar.search.text !== "")
                toolbar.search.text = "";
            else {
                selected = -1;
                selectedPids = [];
                anchorPid = -1;
            }
            break;
        default: return;
        }
        event.accepted = true;
    }

    width: Look.width
    height: Math.min(Look.height, Screen.height - 150)
    minimumWidth: Look.minWidth
    minimumHeight: Look.minHeight
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    // It opens where it was last, as large (../kit/placing.h).
    property string frameName: "main"
    title: qsTr("Activity Monitor")

    readonly property Appearance appearance: Appearance {}
    MenuBar { monitor: win }
    Platform.FileDialog {
        id: exportDialog
        title: qsTr("Export Process List")
        fileMode: Platform.FileDialog.SaveFile
        nameFilters: [qsTr("CSV Files (*.csv)"), qsTr("Tab-Separated Text (*.txt)"), qsTr("All Files (*)")]
        onAccepted: {
            const path = String(file);
            const fmt = path.toLowerCase().endsWith(".txt") || path.toLowerCase().endsWith(".tsv") ? "tsv" : "csv";
            App.saveTextFile(file, Monitor.formatProcessTable(win.pendingExportRows, win.pendingExportColumns, fmt, win.tableFormatOpts(win.pendingExportTab || win.tab)));
        }
    }

    // What is kept from one launch to the next (not for grabs, which ask
    // for a tab).
    Settings {
        id: kept
        category: "window"
        property string tab: "cpu"
        property string view: "mine"
        property int interval: 5000
        property string diskGraph: "io"
        property string networkGraph: "packets"
        property string dockIcon: "icon"
        property string hidden: ""
        property string sorts: ""
    }
    readonly property bool remembers: App.tab === ""
    onTabKeyChanged: if (remembers && ready) kept.tab = tabKey
    onDiskGraphChanged: if (remembers && ready) kept.diskGraph = diskGraph
    onNetworkGraphChanged: if (remembers && ready) kept.networkGraph = networkGraph
    property bool ready: false

    // The Sampler reads only what the tab in view shows.
    Binding { target: Sampler; property: "wakeups"; value: win.tabKey === "cpu" || win.tabKey === "energy" }
    Binding { target: Sampler; property: "ports"; value: win.tabKey === "memory" }
    Binding { target: Sampler; property: "disk"; value: win.tabKey === "disk" || win.dockIconMode === "disk" }
    Binding { target: Sampler; property: "network"; value: win.tabKey === "network" || win.dockIconMode === "network" }
    Binding { target: Sampler; property: "sleep"; value: win.tabKey === "energy" }
    Binding { target: Sampler; property: "gpu"; value: win.tabKey === "cpu" || win.category === "gpu" }
    Connections {
        target: App
        function onDockIconRequested(mode) {
            win.setDockIconMode(mode);
        }
    }
    Connections {
        target: Sampler
        function onSampled() {
            win.absorb();
        }
        function onIntervalChanged() {
            if (win.remembers && win.ready)
                kept.interval = Sampler.interval;
        }
    }
    Connections {
        target: toolbar.search
        function onTextChanged() {
            win.relist();
        }
    }

    Component.onCompleted: {
        if (remembers) {
            tabKey = Monitor.tab(kept.tab).key;
            hiddenColumns = kept.hidden.split(",").filter(name => name !== "");
            if (kept.view !== "selected" && Monitor.categoryTitle(kept.view) !== "")
                category = kept.view;
            Sampler.interval = kept.interval;
            diskGraph = kept.diskGraph === "data" ? "data" : "io";
            networkGraph = kept.networkGraph === "data" ? "data" : "packets";
            if (["icon", "cpu-usage", "cpu-history", "network", "disk"].includes(kept.dockIcon))
                dockIconMode = kept.dockIcon;
            if (kept.sorts) {
                try {
                    const parsed = JSON.parse(kept.sorts);
                    if (parsed && typeof parsed === "object" && !Array.isArray(parsed))
                        sorts = parsed;
                } catch (_) {}
            }
        } else {
            tabKey = Monitor.tab(App.tab).key;
        }
        ready = true;
        absorb();
        visible = true;
        takeKeys();
    }
    onVisibleChanged: {
        if (visible) {
            App.decorate(win, Look.windowRadius);
            Qt.callLater(App.shown, win, false);
        }
    }
    // The view is kept too, but not Selected Processes (those are gone by
    // the next launch).
    onClosing: {
        if (remembers && category !== "selected")
            kept.view = category;
        App.clearDockIcon();
    }

    Shortcut { sequences: ["Ctrl+W", "Meta+W"]; onActivated: win.act("close", win.close); onActivatedAmbiguously: win.act("close", win.close) }
    Shortcut { sequences: ["Ctrl+S", "Meta+S"]; enabled: win.rows.length > 0; onActivated: win.act("exportList", win.exportProcessList); onActivatedAmbiguously: win.act("exportList", win.exportProcessList) }
    Shortcut { sequences: ["Ctrl+P", "Meta+P"]; enabled: win.rows.length > 0; onActivated: win.act("print", win.printProcessList); onActivatedAmbiguously: win.act("print", win.printProcessList) }
    Shortcut { sequences: ["Ctrl+M", "Meta+M"]; onActivated: win.act("minimize", win.showMinimized); onActivatedAmbiguously: win.act("minimize", win.showMinimized) }
    Shortcut { sequences: ["Ctrl+Q", "Meta+Q"]; onActivated: win.act("quit", win.close); onActivatedAmbiguously: win.act("quit", win.close) }
    function activeTextField() {
        const f = win.activeFocusItem;
        return (f && typeof f.copy === "function" && typeof f.selectAll === "function") ? f : null;
    }
    function isSecretField(f) {
        return !!(f && (f.echoMode === TextInput.Password || f.echoMode === TextInput.PasswordEchoOnEdit));
    }

    Shortcut { sequences: ["Ctrl+C", "Meta+C"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && !toolbar.search.editing; onActivated: win.act("copy", win.copy); onActivatedAmbiguously: win.act("copy", win.copy) }
    Shortcut { sequences: ["Ctrl+A", "Meta+A"]; enabled: (win.activeFocusItem, win.activeTextField() === null) && !toolbar.search.editing; onActivated: win.act("selectAll", win.selectAll); onActivatedAmbiguously: win.act("selectAll", win.selectAll) }
    Shortcut { sequences: ["Ctrl+Alt+F", "Meta+Alt+F", "Ctrl+F", "Meta+F"]; onActivated: win.act("filter", win.filter); onActivatedAmbiguously: win.act("filter", win.filter) }
    Shortcut { sequences: ["Ctrl+I", "Meta+I"]; onActivated: win.act("inspect", win.inspectSelected); onActivatedAmbiguously: win.act("inspect", win.inspectSelected) }
    Shortcut { sequences: ["Ctrl+R", "Meta+R"]; onActivated: win.act("refresh", win.refreshNow); onActivatedAmbiguously: win.act("refresh", win.refreshNow) }
    Shortcut { sequences: ["Ctrl+Alt+Q", "Meta+Alt+Q"]; onActivated: win.act("quitProcess", win.quitSelected); onActivatedAmbiguously: win.act("quitProcess", win.quitSelected) }
    Shortcut { sequences: ["Ctrl+Alt+Shift+S", "Meta+Alt+Shift+S"]; onActivated: win.act("spindump", win.runSpindump); onActivatedAmbiguously: win.act("spindump", win.runSpindump) }
    Shortcut { sequences: ["Ctrl+2", "Meta+2"]; onActivated: win.act("cpuUsage", () => win.cpuUsageRequested()); onActivatedAmbiguously: win.act("cpuUsage", () => win.cpuUsageRequested()) }
    Shortcut { sequences: ["Ctrl+3", "Meta+3"]; onActivated: win.act("cpuHistory", () => win.cpuHistoryRequested()); onActivatedAmbiguously: win.act("cpuHistory", () => win.cpuHistoryRequested()) }
    function stepTab(delta) {
        const order = ["cpu", "memory", "energy", "disk", "network"];
        const idx = Math.max(0, order.indexOf(tabKey));
        tabKey = order[(idx + delta + order.length) % order.length];
    }

    Shortcut { sequences: ["Ctrl+Tab"]; onActivated: win.stepTab(1); onActivatedAmbiguously: win.stepTab(1) }
    Shortcut { sequences: ["Ctrl+Backtab", "Ctrl+Shift+Tab"]; onActivated: win.stepTab(-1); onActivatedAmbiguously: win.stepTab(-1) }
    Shortcut { sequences: ["Ctrl+4", "Meta+4"]; onActivated: win.act("gpuHistory", () => win.gpuHistoryRequested()); onActivatedAmbiguously: win.act("gpuHistory", () => win.gpuHistoryRequested()) }

    Item {
        id: frame
        LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft || Qt.locale().textDirection === Qt.RightToLeft
        LayoutMirroring.childrenInherit: true
        anchors.fill: parent
        Rectangle {
            z: 999
            visible: Theme.increaseContrast || Theme.showBorders
            anchors.fill: parent
            radius: win.corner
            color: "transparent"
            border.width: 1
            border.color: Look.dark ? "#9a9a9a" : "#444444"
        }
        TapHandler { acceptedButtons: Qt.BackButton; onTapped: win.stepTab(-1) }
        TapHandler { acceptedButtons: Qt.ForwardButton; onTapped: win.stepTab(1) }

        Item {
            id: keys
            focus: true
            Keys.onPressed: (event) => win.keyPressed(event)
        }

        // Under the toolbar: the table and the panel, cut to the window's
        // bottom corners (not when drawn off-screen, where a mask draws
        // nothing: a grab's corners are square).
        Item {
            id: body
            y: Look.toolbar
            width: parent.width
            height: parent.height - Look.toolbar
            layer.enabled: !win.maximized && !App.offscreen
            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: bodyShape
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }

            Rectangle { anchors.fill: parent; color: Look.ground }
            // The headings stand on the toolbar's color, a rule under them.
            Rectangle {
                width: parent.width
                height: Look.header
                color: Look.toolbarFill
            }
            Table {
                id: table
                width: parent.width
                height: parent.height - panel.height
                window: win
            }
            Rectangle {
                y: Look.header - 1
                width: parent.width
                height: 1
                color: Look.headerRule
            }
            Panel {
                id: panel
                y: parent.height - height
                width: parent.width
                window: win
            }
        }
        Item {
            id: bodyShape
            width: body.width
            height: body.height
            visible: false
            layer.enabled: true
            Rectangle {
                anchors.fill: parent
                bottomLeftRadius: Look.windowRadius
                bottomRightRadius: Look.windowRadius
                color: "black"
            }
        }

        Rectangle {
            width: parent.width
            height: Look.toolbar
            topLeftRadius: win.corner
            topRightRadius: win.corner
            color: Look.toolbarFill

            // The window moves by its toolbar; two clicks zoom it.
            DragHandler {
                target: null
                onActiveChanged: if (active) win.startSystemMove()
            }
            TapHandler {
                onTapped: win.takeKeys()
                onDoubleTapped: App.titleBarDoubleClick(win)
            }
        }
        Toolbar {
            id: toolbar
            width: parent.width
            window: win
        }

        Alert {
            id: alert
            anchors.fill: parent
            window: win
        }

        // Resizing by the edges and corners.
        Repeater {
            model: win.maximized ? [] : [
                { edges: Qt.LeftEdge, x: 0, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.RightEdge, x: -5, y: 8, w: 5, h: -16, shape: Qt.SizeHorCursor },
                { edges: Qt.TopEdge, x: 8, y: 0, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.BottomEdge, x: 8, y: -5, w: -16, h: 5, shape: Qt.SizeVerCursor },
                { edges: Qt.TopEdge | Qt.LeftEdge, x: 0, y: 0, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
                { edges: Qt.TopEdge | Qt.RightEdge, x: -10, y: 0, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.LeftEdge, x: 0, y: -10, w: 10, h: 10, shape: Qt.SizeBDiagCursor },
                { edges: Qt.BottomEdge | Qt.RightEdge, x: -10, y: -10, w: 10, h: 10, shape: Qt.SizeFDiagCursor },
            ]
            Item {
                required property var modelData
                x: modelData.x < 0 ? frame.width + modelData.x : modelData.x
                y: modelData.y < 0 ? frame.height + modelData.y : modelData.y
                width: modelData.w < 0 ? frame.width + modelData.w : modelData.w
                height: modelData.h < 0 ? frame.height + modelData.h : modelData.h
                HoverHandler { cursorShape: parent.modelData.shape }
                DragHandler {
                    target: null
                    onActiveChanged: if (active) win.startSystemResize(parent.modelData.edges)
                }
            }
        }
    }
}
