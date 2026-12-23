import { describe, expect, test } from "bun:test";
// @ts-ignore pure ES module shared with QML shell
import { parseUpowerDump, parseSignificantEnergy } from "../../shell/nc_batteries.mjs";

const SAMPLE = `
Device: /org/freedesktop/UPower/devices/line_power_AC
  native-path:          AC
  line-power
    online:             yes

Device: /org/freedesktop/UPower/devices/battery_BAT0
  native-path:          BAT0
  model:                Framework 13
  battery
    state:              discharging
    percentage:         78%

Device: /org/freedesktop/UPower/devices/headset_dev_AA_BB
  native-path:          /org/bluez/hci0/dev_AA_BB
  model:                AirPods Pro
  headphones
    rechargeable:       yes
    state:              charging
    percentage:         92%

Device: /org/freedesktop/UPower/devices/mouse_hidpp
  native-path:          hidpp_battery_0
  model:                MX Master 3S
  mouse
    rechargeable:       yes
    state:              discharging
    percentage:         15%

Device: /org/freedesktop/UPower/devices/DisplayDevice
  battery
    percentage:         78%
`;

describe("Notification Center Batteries widget parser", () => {
    test("extracts laptop battery and Bluetooth peripherals while ignoring AC & DisplayDevice", () => {
        expect(parseUpowerDump(SAMPLE)).toEqual([
            { name: "Framework 13", kind: "laptop", percent: 78, charging: false, low: false },
            { name: "AirPods Pro", kind: "headphones", percent: 92, charging: true, low: false },
            { name: "MX Master 3S", kind: "mouse", percent: 15, charging: false, low: true },
        ]);
    });

    test("aggregates high-CPU apps into Battery popover Using Significant Energy list", () => {
        const ps = [
            "firefox 14.2",
            "Isolated Web Co 18.6",
            "kwin_wayland 22.0",
            "blender 45.3",
            "ambrosia-notes 3.1",
            "ffmpeg 15.0",
            "python3 13.4",
        ].join("\n");
        expect(parseSignificantEnergy(ps, 12, 3)).toEqual([
            { name: "Blender", cpu: 45 },
            { name: "Firefox", cpu: 33 },
            { name: "FFmpeg", cpu: 15 },
        ]);
        expect(parseSignificantEnergy("ambrosia-notes 1.2\nsh 0.0\n", 12, 3)).toEqual([]);
        expect(parseSignificantEnergy("ghostty 18.4\nobs 25.2\nambrosia-disk-utility 14.0\n", 12, 3)).toEqual([
            { name: "OBS Studio", cpu: 25 },
            { name: "Ghostty", cpu: 18 },
            { name: "Disk Utility", cpu: 14 },
        ]);
    });
});
