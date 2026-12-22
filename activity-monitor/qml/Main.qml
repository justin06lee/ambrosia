import QtQuick
import ActivityMonitor

// Activity Monitor itself: its one window, and an inspector for each
// process asked about (the one already open for a process comes forward
// instead). Closing the window ends it, inspectors and all.
QtObject {
    id: main

    property MonitorWindow window: MonitorWindow {
        onInspectRequested: (pid) => main.inspect(pid)
        onSampleRequested: (pid) => main.sample(pid)
        onSpindumpRequested: main.openDiagnostic("spindump")
        onDiagnosticsRequested: main.openDiagnostic("sysdiagnose")
        onCpuUsageRequested: main.showCpuUsage()
        onCpuHistoryRequested: main.showCpuHistory()
        onGpuHistoryRequested: main.showGpuHistory()
        onClosing: Qt.quit()
    }
    property var inspectors: []
    property var samplers: []
    property var cpuUsageWin: null
    property var cpuHistoryWin: null
    property var gpuHistoryWin: null
    property Component maker: Component { InspectorWindow {} }
    property Component sampleMaker: Component { SampleWindow {} }
    property Component cpuUsageMaker: Component { CpuUsageWindow {} }
    property Component cpuHistoryMaker: Component { CpuHistoryWindow {} }
    property Component gpuHistoryMaker: Component { GpuHistoryWindow {} }

    function inspect(pid) {
        if (pid < 0)
            return;
        const have = inspectors.find(w => w.pid === pid);
        if (have) {
            App.activate(have);
            return;
        }
        const made = maker.createObject(null, { pid: pid, monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no inspector for", pid, maker.errorString());
            return;
        }
        inspectors = inspectors.concat([made]);
        made.closing.connect(() => main.closed(made));
        made.inspectRequested.connect((other) => main.inspect(other));
        made.sampleRequested.connect((other) => main.sample(other));
    }
    function sample(pid) {
        if (pid <= 0)
            return;
        const have = samplers.find(w => w.mode === "sample" && w.pid === pid);
        if (have) {
            App.activate(have);
            return;
        }
        const made = sampleMaker.createObject(null, { pid: pid, mode: "sample", monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no sample window for", pid, sampleMaker.errorString());
            return;
        }
        samplers = samplers.concat([made]);
        made.closing.connect(() => {
            main.samplers = main.samplers.filter(w => w !== made);
            made.destroy(200);
        });
    }
    function openDiagnostic(mode) {
        const have = samplers.find(w => w.mode === mode);
        if (have) {
            App.activate(have);
            have.takeSample();
            return;
        }
        const made = sampleMaker.createObject(null, { pid: 0, mode: mode, monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no diagnostic window for", mode, sampleMaker.errorString());
            return;
        }
        samplers = samplers.concat([made]);
        made.closing.connect(() => {
            main.samplers = main.samplers.filter(w => w !== made);
            made.destroy(200);
        });
    }
    function closed(which) {
        inspectors = inspectors.filter(w => w !== which);
        which.destroy(200);
    }
    function showCpuUsage() {
        if (cpuUsageWin) {
            App.activate(cpuUsageWin);
            return;
        }
        const made = cpuUsageMaker.createObject(null, { monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no CPU Usage window:", cpuUsageMaker.errorString());
            return;
        }
        cpuUsageWin = made;
        made.closing.connect(() => {
            if (main.cpuUsageWin === made)
                main.cpuUsageWin = null;
            made.destroy(200);
        });
    }
    function showCpuHistory() {
        if (cpuHistoryWin) {
            App.activate(cpuHistoryWin);
            return;
        }
        const made = cpuHistoryMaker.createObject(null, { monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no CPU History window:", cpuHistoryMaker.errorString());
            return;
        }
        cpuHistoryWin = made;
        made.closing.connect(() => {
            if (main.cpuHistoryWin === made)
                main.cpuHistoryWin = null;
            made.destroy(200);
        });
    }
    function showGpuHistory() {
        if (gpuHistoryWin) {
            App.activate(gpuHistoryWin);
            return;
        }
        const made = gpuHistoryMaker.createObject(null, { monitor: main.window });
        if (!made) {
            console.warn("Activity Monitor: no GPU History window:", gpuHistoryMaker.errorString());
            return;
        }
        gpuHistoryWin = made;
        made.closing.connect(() => {
            if (main.gpuHistoryWin === made)
                main.gpuHistoryWin = null;
            made.destroy(200);
        });
    }

    property Connections app: Connections {
        target: App
        function onShowRequested() {
            App.activate(main.window);
        }
    }

    Component.onCompleted: if (App.inspect >= 0) inspect(App.inspect)
}
