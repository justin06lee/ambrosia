import { expect, test } from "bun:test";
// @ts-ignore: a plain module, shared with the QML
import * as Monitor from "./qml/monitor.mjs";

test("numbers as a Mac's Activity Monitor writes them", () => {
    expect(Monitor.count(21993925)).toBe("21,993,925");
    expect(Monitor.count(815)).toBe("815");
    expect(Monitor.count(1000)).toBe("1,000");
    expect(Monitor.count(-1)).toBe("");

    expect(Monitor.bytes(0)).toBe("0 bytes");
    expect(Monitor.bytes(1)).toBe("1 byte");
    expect(Monitor.bytes(1023)).toBe("1023 bytes");
    expect(Monitor.bytes(512 * 1024)).toBe("512 KB");
    expect(Monitor.bytes(252.3 * 1024 * 1024)).toBe("252.3 MB");
    expect(Monitor.bytes(16 * 1024 ** 3)).toBe("16.00 GB");
    expect(Monitor.bytes(490.01 * 1024 ** 3)).toBe("490.01 GB");
    // Never 1024.0 MB.
    expect(Monitor.bytes(1024 ** 3 - 1)).toBe("1.00 GB");
    expect(Monitor.bytes(-1)).toBe("");

    expect(Monitor.bitRate(303940 / 8)).toBe("303.94 kb/s");
    expect(Monitor.bitRate(9e6 / 8)).toBe("9.00 Mb/s");
    expect(Monitor.bitRate(0)).toBe("0.00 kb/s");

    expect(Monitor.cpuTime(41.47)).toBe("41.47");
    expect(Monitor.cpuTime(65.03)).toBe("1:05.03");
    expect(Monitor.cpuTime(3 * 3600 + 18 * 60 + 23.44)).toBe("3:18:23.44");
    expect(Monitor.cpuTime(0)).toBe("0.00");

    expect(Monitor.percent(41.4699)).toBe("41.5");
    expect(Monitor.percent(21.8, 2)).toBe("21.80");
    expect(Monitor.percent(-1)).toBe("");
});

test("each tab's columns, and a cell's words", () => {
    expect(Monitor.tabs.map((tab: any) => tab.title)).toEqual(["CPU", "Memory", "Energy", "Disk", "Network"]);
    for (const tab of Monitor.tabs) {
        // A tab opens sorted by a column it has.
        expect(tab.columns.some((column: any) => column.key === tab.first)).toBe(true);
        expect(tab.columns[tab.columns.length - 1].key).toBe("user");
    }
    expect(Monitor.tab("energy").name).toBe("App Name");
    expect(Monitor.tab("nothing").key).toBe("cpu");

    const process = { pid: 722, name: "Files", user: "mina", cpu: 3.14159, cpuTime: 75.5, threads: 1234, kind: "x86_64", gpu: 0, gpuTime: 0, memory: 93.2 * 1024 * 1024, ports: 42, sleep: true, read: -1 };
    const cpu = Monitor.tab("cpu").columns;
    expect(cpu.map((column: any) => Monitor.cell(process, column))).toEqual(["3.1", "1:15.50", "1,234", "", "x86_64", "0.0", "0.00", "722", "mina"]);
    expect(Monitor.cell(process, Monitor.tab("memory").columns[0])).toBe("93.2 MB");
    expect(Monitor.cell(process, Monitor.tab("memory").columns[2])).toBe("42");
    expect(Monitor.cell(process, Monitor.tab("energy").columns[1])).toBe("Yes");
    // What a process doesn't say stays empty.
    expect(Monitor.cell(process, Monitor.tab("disk").columns[1])).toBe("");
    expect(Monitor.alignment(cpu[0])).toBe("right");
    expect(Monitor.alignment(cpu[4])).toBe("right");
    expect(Monitor.alignment(cpu[cpu.length - 1])).toBe("left");
    expect(Monitor.alignment(Monitor.tab("energy").columns[1])).toBe("center");
});

const some = [
    { pid: 1, uid: 0, name: "systemd", user: "root", cpu: 0, active: false, memory: 5 },
    { pid: 40, uid: 1000, name: "Files", user: "mina", cpu: 2, active: true, memory: 300 },
    { pid: 41, uid: 1000, name: "ambrosia-shell", user: "mina", cpu: 9, active: true, memory: 200 },
    { pid: 50, uid: 970, name: "sddm-helper", user: "sddm", cpu: 0, active: false, memory: -1 },
    { pid: 60, uid: 1000, name: "bash", user: "mina", cpu: 0, active: false, memory: 200 },
];
const pids = (list: any[]) => list.map(p => p.pid);

test("what each view keeps", () => {
    expect(pids(Monitor.kept(some, "all", 1000, []))).toEqual([1, 40, 41, 50, 60]);
    expect(pids(Monitor.kept(some, "mine", 1000, []))).toEqual([40, 41, 60]);
    expect(pids(Monitor.kept(some, "system", 1000, []))).toEqual([1]);
    expect(pids(Monitor.kept(some, "others", 1000, []))).toEqual([50]);
    expect(pids(Monitor.kept(some, "active", 1000, []))).toEqual([40, 41]);
    expect(pids(Monitor.kept(some, "inactive", 1000, []))).toEqual([1, 50, 60]);
    expect(pids(Monitor.kept(some, "selected", 1000, [60, 1]))).toEqual([1, 60]);
    expect(pids(Monitor.found(some, "  FiL "))).toEqual([40]);
    expect(pids(Monitor.found(some, "41"))).toEqual([41]);
    expect(pids(Monitor.found(some, "pid:50"))).toEqual([50]);
    expect(pids(Monitor.found(some, "user:root"))).toEqual([1]);
    expect(pids(Monitor.found(some, "user:mina ambrosia"))).toEqual([41]);
    expect(pids(Monitor.found(some, ""))).toEqual([1, 40, 41, 50, 60]);
    expect(Monitor.categoryTitle("mine")).toBe("My Processes");
});

test("the order of the rows", () => {
    expect(pids(Monitor.sorted(some, "cpu", true))).toEqual([41, 40, 1, 50, 60]);
    expect(pids(Monitor.sorted(some, "cpu", false))).toEqual([1, 50, 60, 40, 41]);
    // Names by the alphabet, capitals among the rest.
    expect(pids(Monitor.sorted(some, "name", false))).toEqual([41, 60, 40, 50, 1]);
    // What isn't known goes last either way; two alike keep to their ids.
    expect(pids(Monitor.sorted(some, "memory", true))).toEqual([40, 41, 60, 1, 50]);
    expect(pids(Monitor.sorted(some, "memory", false))).toEqual([1, 41, 60, 40, 50]);
    expect(pids(Monitor.listed(some, { category: "mine", me: 1000, chosen: [], search: "a", sortKey: "cpu", descending: true }))).toEqual([41, 60]);
    // The list given isn't touched.
    expect(pids(some)).toEqual([1, 40, 41, 50, 60]);
});

test("the processor's shares", () => {
    const before = [1000, 10, 500, 8000, 100, 5, 5, 0];
    const now = [1300, 10, 600, 8580, 120, 0, 5, 0].map((v, i) => (i === 5 ? 5 : v));
    const shares = Monitor.cpuShares(before, now);
    expect(shares.user).toBeCloseTo(30, 5);
    expect(shares.system).toBeCloseTo(10, 5);
    expect(shares.idle).toBeCloseTo(60, 5);
    expect(Monitor.cpuShares(null, now)).toEqual({ user: 0, system: 0, idle: 100 });
    expect(Monitor.cpuShares(now, now)).toEqual({ user: 0, system: 0, idle: 100 });
});

test("memory, from the kernel's numbers", () => {
    const GB = 1024 * 1024; // kB
    const m = Monitor.memory({
        MemTotal: 16 * GB, MemAvailable: 6 * GB, Cached: 4 * GB, Buffers: 0.5 * GB, SReclaimable: 0.5 * GB, Shmem: 1 * GB,
        SwapTotal: 8 * GB, SwapFree: 7 * GB, SUnreclaim: 0.5 * GB, KernelStack: 0.1 * GB, PageTables: 0.2 * GB, Percpu: 0.1 * GB, Mlocked: 0.1 * GB,
        Zswap: 0.5 * GB, ZramUsed: 0.5 * GB,
    }, 0, 0);
    expect(Monitor.bytes(m.physical)).toBe("16.00 GB");
    expect(Monitor.bytes(m.used)).toBe("10.00 GB");
    expect(Monitor.bytes(m.cached)).toBe("4.00 GB");
    expect(Monitor.bytes(m.swapUsed)).toBe("1.00 GB");
    expect(Monitor.bytes(m.wired)).toBe("1.00 GB");
    expect(Monitor.bytes(m.compressed)).toBe("1.00 GB");
    expect(Monitor.bytes(m.app)).toBe("8.00 GB");
    // The three are what is used, as on a Mac.
    expect(m.app + m.wired + m.compressed).toBe(m.used);
    expect(m.pressure).toBeCloseTo(10 / 16, 6);
    expect(m.level).toBe("normal");
    expect(Monitor.memory({ MemTotal: 100, MemAvailable: 10 }, 0, 0).level).toBe("warning");
    expect(Monitor.memory({ MemTotal: 100, MemAvailable: 2 }, 0, 0).level).toBe("critical");
    expect(Monitor.memory({ MemTotal: 100, MemAvailable: 60 }, 25, 0).level).toBe("warning");
    expect(Monitor.memory({ MemTotal: 100, MemAvailable: 60 }, 40, 12).level).toBe("critical");
    expect(Monitor.memory({}, 0, 0).physical).toBe(0);
});

test("rates, histories and a graph's top", () => {
    expect(Monitor.rate(1000, 1500, 5)).toBe(100);
    expect(Monitor.rate(1500, 1000, 5)).toBe(0);
    expect(Monitor.rate(undefined, 1000, 5)).toBe(0);
    expect(Monitor.pushed([1, 2, 3], 4, 3)).toEqual([2, 3, 4]);
    expect(Monitor.pushed([], 4, 3)).toEqual([4]);
    expect(Monitor.ceiling([1, 9, 3], 5)).toBe(9);
    expect(Monitor.ceiling([1, 2], 5)).toBe(5);
    expect(Monitor.ceiling([{ up: 2, down: 30 }], 5)).toBe(30);
    expect(Monitor.energy(10, 100)).toBe(12);
    expect(Monitor.energy(-1, 100)).toBe(-1);
});

test("hierarchical process tree nests children under parents and respects collapsed PIDs", () => {
    const procs = [
        { pid: 1, ppid: 0, name: "systemd", cpu: 1.0, uid: 0, active: true },
        { pid: 100, ppid: 1, name: "firefox", cpu: 25.0, uid: 1000, active: true },
        { pid: 101, ppid: 100, name: "Web Content", cpu: 12.0, uid: 1000, active: true },
        { pid: 102, ppid: 100, name: "RDD Process", cpu: 2.0, uid: 1000, active: true },
        { pid: 200, ppid: 1, name: "kwin", cpu: 8.0, uid: 1000, active: true },
    ];
    const expanded = Monitor.listed(procs, { category: "hierarchy", sortKey: "cpu", descending: true, collapsed: [] });
    expect(expanded.map((p: any) => [p.pid, p.depth, p.hasChildren])).toEqual([
        [1, 0, true],
        [100, 1, true],
        [101, 2, false],
        [102, 2, false],
        [200, 1, false],
    ]);
    const folded = Monitor.listed(procs, { category: "hierarchy", sortKey: "cpu", descending: true, collapsed: [100] });
    expect(folded.map((p: any) => [p.pid, p.depth, p.collapsed])).toEqual([
        [1, 0, false],
        [100, 1, true],
        [200, 1, false],
    ]);
});

test("per-core CPU shares and rolling per-core history track user and system ratios", () => {
    const before = [
        [100, 0, 50, 850, 0, 0, 0, 0],
        [200, 0, 100, 700, 0, 0, 0, 0],
    ];
    const now = [
        [160, 0, 70, 870, 0, 0, 0, 0], // delta: user=60, sys=20, idle=20 -> 0.6, 0.2, total 0.8
        [210, 0, 140, 750, 0, 0, 0, 0], // delta: user=10, sys=40, idle=50 -> 0.1, 0.4, total 0.5
    ];
    const shares = Monitor.coreShares(before, now);
    expect(shares.length).toBe(2);
    expect(shares[0].user).toBeCloseTo(0.6, 5);
    expect(shares[0].system).toBeCloseTo(0.2, 5);
    expect(shares[0].total).toBeCloseTo(0.8, 5);
    expect(shares[1].user).toBeCloseTo(0.1, 5);
    expect(shares[1].system).toBeCloseTo(0.4, 5);
    let hist = Monitor.pushCoreHistory([], shares, 2);
    hist = Monitor.pushCoreHistory(hist, shares, 2);
    hist = Monitor.pushCoreHistory(hist, [{ user: 0.25, system: 0.1, total: 0.35 }, { user: 0.5, system: 0.2, total: 0.7 }], 2);
    expect(hist[0].length).toBe(2);
    expect(hist[0][1]).toEqual({ user: 0.25, sys: 0.1 });
    expect(hist[1][1]).toEqual({ user: 0.5, sys: 0.2 });
});

test("multi-row Cmd/Shift selection and Windowed Processes category filter", () => {
    const procs = [
        { pid: 10, name: "Firefox", icon: "firefox", windowed: true, cpu: 12 },
        { pid: 20, name: "systemd", icon: "", windowed: false, cpu: 1 },
        { pid: 30, name: "Notes", icon: "ambrosia-notes", windowed: true, cpu: 5 },
        { pid: 40, name: "kworker", icon: "", windowed: false, cpu: 0 },
    ];
    expect(Monitor.kept(procs, "windowed", 1000, []).map((p: any) => p.pid)).toEqual([10, 30]);
    const s1 = Monitor.selectRows(procs, [], -1, 10, false, false);
    expect(s1).toEqual({ selected: [10], primary: 10, anchor: 10 });
    const s2 = Monitor.selectRows(procs, s1.selected, s1.anchor, 30, false, true);
    expect(s2.selected).toEqual([10, 20, 30]);
    const s3 = Monitor.selectRows(procs, s2.selected, s2.anchor, 20, true, false);
    expect(s3.selected).toEqual([10, 30]);
    const s4 = Monitor.selectRows(procs, s3.selected, s3.anchor, 40, true, false);
    expect(s4.selected).toEqual([10, 30, 40]);
});

test("GPU Processes filter and rolling per-GPU history", () => {
    const procs = [
        { pid: 10, name: "Firefox", usesGpu: true, gpu: 18.5, gpuTime: 12.3 },
        { pid: 20, name: "bash", usesGpu: false, gpu: 0, gpuTime: 0 },
        { pid: 30, name: "kwin_wayland", usesGpu: true, gpu: 9.0, gpuTime: 45.1 },
    ];
    expect(Monitor.kept(procs, "gpu", 1000, []).map((p: any) => p.pid)).toEqual([10, 30]);
    const h1 = Monitor.pushGpuHistory([], [{ name: "GPU 1 (amdgpu)", busy: 42 }], 27.5, 5);
    expect(h1[0][0].user).toBeCloseTo(0.42, 5);
    const h2 = Monitor.pushGpuHistory(h1, [{ name: "GPU 1 (virtio)", busy: -1 }], 27.5, 5);
    expect(h2[0][1].user).toBeCloseTo(0.275, 5);
});

test("filterSampleFrames hides idle wait kernel frames and preserves active stacks", () => {
    const sample = [
        "Analysis of sampling ambrosia-shell (pid 1234)",
        "  Thread 1234 (main)  wchan: ep_poll",
        "    [<0>] ep_poll+0x120/0x300",
        "    [<0>] do_epoll_wait+0x90/0x100",
        "    [<0>] futex_wait_queue+0x60/0x90",
        "    [<0>] render_glass_pass+0x40/0x80",
    ].join("\n");
    const full = Monitor.filterSampleFrames(sample, false);
    expect(full.hidden).toBe(0);
    expect(full.lines).toBe(6);

    const trimmed = Monitor.filterSampleFrames(sample, true);
    expect(trimmed.hidden).toBe(2);
    expect(trimmed.lines).toBe(4);
    expect(trimmed.text).toContain("render_glass_pass");
    expect(trimmed.text).not.toContain("ep_poll+0x120");
    expect(trimmed.text).not.toContain("futex_wait_queue");
});

test("battery formatting and app helper folding for the Energy tab", () => {
    expect(Monitor.formatBatteryTime(255, "Discharging", true, false)).toBe("4:15");
    expect(Monitor.formatBatteryTime(42, "Charging", true, true)).toBe("0:42 until full");
    expect(Monitor.formatBatteryTime(-1, "Full", true, true)).toBe("Fully Charged");
    expect(Monitor.formatBatteryTime(-1, "AC Power", false, true)).toBe("—");
    expect(Monitor.formatWatts(11.42)).toBe("11.4 W");
    expect(Monitor.formatWatts(0)).toBe("—");

    const procs = [
        { pid: 100, ppid: 1, name: "Firefox", icon: "firefox", energy: 8.0, cpu: 6.0, wakeups: 120, gpu: 2.0, sleep: false },
        { pid: 101, ppid: 100, name: "Web Content", icon: "", energy: 14.5, cpu: 12.0, wakeups: 300, gpu: 4.0, sleep: true },
        { pid: 102, ppid: 101, name: "RDD Process", icon: "", energy: 2.5, cpu: 2.0, wakeups: 50, gpu: 0, sleep: false },
        { pid: 200, ppid: 1, name: "systemd", icon: "", energy: 0.4, cpu: 0.2, wakeups: 10, gpu: 0, sleep: false },
    ];
    const folded = Monitor.foldAppEnergy(procs);
    expect(folded.map((p: any) => p.pid)).toEqual([100, 200]);
    expect(folded[0].energy).toBeCloseTo(25.0, 5);
    expect(folded[0].cpu).toBeCloseTo(20.0, 5);
    expect(folded[0].wakeups).toBe(470);
    expect(folded[0].sleep).toBe(true);
    expect(folded[0].helperCount).toBe(2);
});

test("formatProcessTable exports CSV and TSV tables with headers and proper escaping", () => {
    const cols = [
        { key: "cpu", title: "% CPU", kind: "percent" },
        { key: "pid", title: "PID", kind: "int" },
        { key: "user", title: "User", kind: "text" },
    ];
    const procs = [
        { pid: 42, name: 'Worker, "Main"', cpu: 12.5, user: "justin" },
        { pid: 99, name: "ambrosia-shell", cpu: 3.1, user: "justin" },
    ];
    const csv = Monitor.formatProcessTable(procs, cols, "csv");
    expect(csv).toBe(
        'Process Name,% CPU,PID,User\n"Worker, ""Main""",12.5,42,justin\nambrosia-shell,3.1,99,justin\n'
    );
    const tsv = Monitor.formatProcessTable(procs, cols, "tsv");
    expect(tsv).toBe(
        'Process Name\t% CPU\tPID\tUser\nWorker, "Main"\t12.5\t42\tjustin\nambrosia-shell\t3.1\t99\tjustin\n'
    );
});

test("found supports quoted phrases, ppid/kind tokens, and negated filters", () => {
    const procs = [
        { pid: 1, ppid: 0, name: "systemd", user: "root", kind: "64-bit" },
        { pid: 100, ppid: 1, name: "Web Content", user: "justin", kind: "64-bit" },
        { pid: 101, ppid: 100, name: "RDD Helper", user: "justin", kind: "32-bit" },
    ];
    expect(Monitor.found(procs, '"web content"').map((p: any) => p.pid)).toEqual([100]);
    expect(Monitor.found(procs, "-user:root").map((p: any) => p.pid)).toEqual([100, 101]);
    expect(Monitor.found(procs, "ppid:100").map((p: any) => p.pid)).toEqual([101]);
    expect(Monitor.found(procs, "kind:32").map((p: any) => p.pid)).toEqual([101]);
    expect(Monitor.found(procs, "-user:root -kind:32").map((p: any) => p.pid)).toEqual([100]);
});
