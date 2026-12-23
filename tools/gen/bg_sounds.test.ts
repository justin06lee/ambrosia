import { describe, expect, test } from "bun:test";

describe("Accessibility Background Sounds procedural synthesizer", () => {
    const kinds = ["Rain", "Ocean", "Stream", "Balanced Noise", "Bright Noise", "Dark Noise"];

    test("generates non-silent, non-clipping 16-bit stereo PCM for all 6 macOS sound profiles", () => {
        for (const kind of kinds) {
            const proc = Bun.spawnSync([
                "python3", "shell/bg_sounds.py",
                "--kind", kind,
                "--volume", "0.6",
                "--frames", "1200",
                "--seed", "42",
            ]);
            expect(proc.exitCode).toBe(0);
            const buf = proc.stdout;
            expect(buf.byteLength).toBe(1200 * 2 * 2);
            const view = new DataView(buf.buffer, buf.byteOffset, buf.byteLength);
            let peak = 0;
            let sumSq = 0;
            const total = 1200 * 2;
            for (let i = 0; i < total; i++) {
                const s = view.getInt16(i * 2, true);
                const a = Math.abs(s);
                if (a > peak) peak = a;
                sumSq += s * s;
            }
            const rms = Math.sqrt(sumSq / total);
            expect(rms).toBeGreaterThan(20);
            expect(peak).toBeLessThan(32700);
        }
    });
});
