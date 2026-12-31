import { expect, test } from "bun:test";
import { chmodSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { spawnSync } from "node:child_process";
import { alertSounds, sounds } from "../../design/sounds";
import { RATE, SOUND_THEME, soundTheme, synthesize, wav } from "./targets/sounds";

// Nobody can listen to a build: the sounds are held to what can be
// measured. That a note is where its recipe says, that nothing clips,
// clicks or sits off the middle, and that the same recipe gives the same
// file every time.

const theme = soundTheme();
const dir = `sounds/${SOUND_THEME}`;
const db = (level: number) => 20 * Math.log10(level);
const peak = (samples: Float64Array) => samples.reduce((most, sample) => Math.max(most, Math.abs(sample)), 0);

/** How strongly `samples` holds `freq` (one bin of a Fourier transform). */
function strength(samples: Float64Array, freq: number): number {
  let re = 0;
  let im = 0;
  for (let n = 0; n < samples.length; n++) {
    re += samples[n]! * Math.cos((2 * Math.PI * freq * n) / RATE);
    im += samples[n]! * Math.sin((2 * Math.PI * freq * n) / RATE);
  }
  return Math.hypot(re, im);
}

/** The strongest pitch between 60 Hz and 4 kHz, to the nearest 5 Hz. */
export function loudestPitch(samples: Float64Array): number {
  let best = 0;
  let most = 0;
  for (let freq = 60; freq <= 4000; freq += 5) {
    const s = strength(samples, freq);
    if (s > most) [most, best] = [s, freq];
  }
  return best;
}

test("the theme is one freedesktop sound themes can be read as", () => {
  const index = theme.files[`${dir}/index.theme`] as string;
  expect(index).toContain("[Sound Theme]");
  expect(index).toContain("Directories=stereo");
  expect(index).toContain("[stereo]\nOutputProfile=stereo");
  // The core desktop sounds, by the names KDE and GTK look up.
  for (const name of ["bell", "trash-empty", "screen-capture", "audio-volume-change", "complete", "message-sent-email", "service-login"]) {
    expect(theme.files[`${dir}/stereo/${name}.wav`], name).toBeDefined();
  }
  expect(theme.links[`${dir}/stereo/desktop-login.wav`]).toBe("service-login.wav");
  expect(theme.links[`${dir}/stereo/complete-copy.wav`]).toBe("complete.wav");
});

test("every other name is a link to a sound that is there, and none shadows one", () => {
  for (const [link, target] of Object.entries(theme.links)) {
    const resolved = link.replace(/[^/]+$/, target);
    expect(theme.files[resolved], link).toBeDefined();
    expect(theme.files[link], link).toBeUndefined();
  }
  expect(theme.links[`${dir}/stereo/dialog-warning.wav`]).toBe("bell.wav");
});

test("each macOS-style alert sound exports as an inherited sound theme with clean acoustics", () => {
  for (const [slug, alert] of Object.entries(alertSounds)) {
    const adir = `sounds/${SOUND_THEME}-${slug}`;
    const idx = theme.files[`${adir}/index.theme`] as string;
    expect(idx, slug).toContain(`Name=${alert.title}`);
    expect(idx, slug).toContain(`Inherits=${SOUND_THEME}`);
    expect(theme.files[`${adir}/stereo/bell.wav`], slug).toBeDefined();
    expect(theme.links[`${adir}/stereo/dialog-warning.wav`], slug).toBe("bell.wav");
    const samples = synthesize(`alert-${slug}`, alert);
    const top = peak(samples);
    expect(db(top), slug).toBeCloseTo(alert.peak, 1);
    expect(Math.abs(samples[0]!) / top, `${slug} start`).toBeLessThan(0.001);
    expect(Math.abs(samples[samples.length - 1]!) / top, `${slug} end`).toBeLessThan(0.001);
    expect(db(peak(samples.subarray(samples.length - RATE * 0.02)) / top), `${slug} tail`).toBeLessThan(-30);
    const mean = samples.reduce((sum, sample) => sum + sample, 0) / samples.length;
    expect(Math.abs(mean) / top, `${slug} dc`).toBeLessThan(0.01);
  }
});

test("each file is a 48 kHz, 16-bit, two-channel WAV as long as its recipe says", () => {
  for (const [name, sound] of Object.entries(sounds)) {
    const file = theme.files[`${dir}/stereo/${name}.wav`] as Uint8Array;
    const view = new DataView(file.buffer, file.byteOffset, file.byteLength);
    expect(new TextDecoder().decode(file.subarray(0, 4)) + new TextDecoder().decode(file.subarray(8, 12))).toBe("RIFFWAVE");
    expect([view.getUint16(20, true), view.getUint16(22, true), view.getUint32(24, true), view.getUint16(34, true)]).toEqual([1, 2, RATE, 16]);
    expect(view.getUint32(40, true)).toBe(file.length - 44);
    expect((file.length - 44) / 4 / RATE).toBeCloseTo(sound.length, 3);
    expect(view.getUint32(4, true)).toBe(file.length - 8);
  }
});

test("each sound peaks where its recipe says, and is short", () => {
  for (const [name, sound] of Object.entries(sounds)) {
    const samples = synthesize(name, sound);
    expect(db(peak(samples)), name).toBeCloseTo(sound.peak, 1);
    expect(sound.peak, name).toBeLessThanOrEqual(-6);
    expect(sound.length, name).toBeLessThanOrEqual(1.2);
  }
});

test("no sound starts or ends with a click, or sits off the middle", () => {
  for (const [name, sound] of Object.entries(sounds)) {
    const samples = synthesize(name, sound);
    const top = peak(samples);
    // The first sample and the last are silence (60 dB under the peak).
    expect(Math.abs(samples[0]!) / top, `${name} starts`).toBeLessThan(0.001);
    expect(Math.abs(samples[samples.length - 1]!) / top, `${name} ends`).toBeLessThan(0.001);
    // What is left by the end has died away: the last 20 ms are 30 dB down.
    expect(db(peak(samples.subarray(samples.length - RATE * 0.02)) / top), `${name} tail`).toBeLessThan(-30);
    const mean = samples.reduce((sum, sample) => sum + sample, 0) / samples.length;
    expect(Math.abs(mean) / top, `${name} offset`).toBeLessThan(0.01);
  }
});

test("a note is at the pitch its recipe names", () => {
  // The alert is its one note; the notification's stronger note is its second.
  expect(Math.abs(loudestPitch(synthesize("bell", sounds.bell!)) - 659.26)).toBeLessThan(6);
  expect(Math.abs(loudestPitch(synthesize("message-new-instant", sounds["message-new-instant"]!)) - 1046.5)).toBeLessThan(6);
  expect(Math.abs(loudestPitch(synthesize("power-plug", sounds["power-plug"]!)) - 659.26)).toBeLessThan(6);
  // The volume's pop slides from 720 to 540.
  const pop = loudestPitch(synthesize("audio-volume-change", sounds["audio-volume-change"]!));
  expect(pop).toBeGreaterThan(540);
  expect(pop).toBeLessThan(720);
});

test("the shutter is two clicks, the second the louder", () => {
  const samples = synthesize("screen-capture", sounds["screen-capture"]!);
  const first = peak(samples.subarray(0, RATE * 0.06));
  const between = peak(samples.subarray(RATE * 0.055, RATE * 0.07));
  const second = peak(samples.subarray(RATE * 0.07, RATE * 0.14));
  expect(second).toBeGreaterThan(first);
  expect(between).toBeLessThan(first * 0.2);
});

test("the crumple is noise, not a note, and thins out", () => {
  const samples = synthesize("trash-empty", sounds["trash-empty"]!);
  const energy = (from: number, to: number) => samples.subarray(RATE * from, RATE * to).reduce((sum, sample) => sum + sample * sample, 0);
  expect(energy(0, 0.3)).toBeGreaterThan(energy(0.3, 0.6) * 2);
  // No one pitch holds more than a fifth of what the whole does.
  const whole = Math.sqrt(samples.reduce((sum, sample) => sum + sample * sample, 0) * samples.length);
  expect(strength(samples, loudestPitch(samples)) / whole).toBeLessThan(0.2);
});

test("the same recipe gives the same bytes", () => {
  const again = soundTheme();
  for (const [path, content] of Object.entries(theme.files)) {
    if (typeof content !== "string") expect(Buffer.compare(Buffer.from(content), Buffer.from(again.files[path] as Uint8Array)), path).toBe(0);
  }
  expect(wav(new Float64Array([0, 1, -1])).length).toBe(44 + 12);
});

test("Round AFN: session/sound, Session.qml, and Sound backend enforce uiSoundEffects, startupSound, AudioFeedback, and refused event names", () => {
  const root = resolve(import.meta.dir, "../..");
  const script = join(root, "session/sound");
  const tmp = mkdtempSync(join(tmpdir(), "ambrosia-afn-sound-"));
  try {
    const spyDir = join(tmp, "bin");
    const logPath = join(tmp, "calls.log");
    const dataDir = join(tmp, "share");
    const stereoDir = join(dataDir, "sounds/ambrosia/stereo");
    const sysCfg = join(tmp, "etc-xdg");
    const userCfg = join(tmp, "user-cfg");
    mkdirSync(spyDir, { recursive: true });
    mkdirSync(stereoDir, { recursive: true });
    mkdirSync(sysCfg, { recursive: true });
    mkdirSync(join(userCfg, "ambrosia"), { recursive: true });

    // Spy paplay logs every invocation instead of playing audio
    const spy = join(spyDir, "paplay");
    writeFileSync(spy, `#!/bin/sh\nprintf '%s\\n' "$*" >> "${logPath}"\n`);
    chmodSync(spy, 0o755);

    writeFileSync(join(dataDir, "sounds/ambrosia/index.theme"), "[Sound Theme]\nName=Ambrosia\nDirectories=stereo\n");
    for (const ev of ["bell", "message-new-instant", "trash-fill", "trash-empty", "screen-capture", "complete", "complete-copy", "power-plug", "message-sent-email", "service-login", "desktop-login", "audio-volume-change"]) {
      writeFileSync(join(stereoDir, `${ev}.wav`), "RIFF0000WAVE");
    }
    writeFileSync(join(sysCfg, "kdeglobals"), "[Sounds]\nTheme=ambrosia\n");
    writeFileSync(join(sysCfg, "plasmaparc"), "[General]\nAudioFeedback=false\n");

    const runSound = (ev: string) => {
      writeFileSync(logPath, "");
      const r = spawnSync("/bin/sh", [script, ev], {
        encoding: "utf8",
        env: {
          PATH: `${spyDir}:/usr/bin:/bin`,
          HOME: tmp,
          XDG_CONFIG_HOME: userCfg,
          XDG_CONFIG_DIRS: sysCfg,
          XDG_DATA_HOME: join(tmp, "empty-data"),
          XDG_DATA_DIRS: dataDir,
        },
      });
      expect(r.status).toBe(0);
      return readFileSync(logPath, "utf8").trim();
    };

    // 1. Fresh defaults: UI + startup + bell play; volume feedback is OFF (macOS default)
    expect(runSound("trash-fill")).toContain("trash-fill.wav");
    expect(runSound("service-login")).toContain("service-login.wav");
    expect(runSound("bell")).toContain("bell.wav");
    expect(runSound("audio-volume-change")).toBe("");

    // 2. uiSoundEffects=false silences all UI effects (including message-sent-email & complete-copy) while leaving bell/alerts/startup active
    writeFileSync(join(userCfg, "ambrosia/settings.json"), JSON.stringify({ uiSoundEffects: false, startupSound: true }));
    for (const ev of ["trash-fill", "trash-empty", "screen-capture", "complete", "complete-copy", "power-plug", "message-sent-email"]) {
      expect(runSound(ev), `uiSoundEffects=false should silence ${ev}`).toBe("");
    }
    expect(runSound("bell")).toContain("bell.wav");
    expect(runSound("message-new-instant")).toContain("message-new-instant.wav");
    expect(runSound("service-login")).toContain("service-login.wav");

    // 3. startupSound=false silences service-login & desktop-login while UI/bell still play
    writeFileSync(join(userCfg, "ambrosia/settings.json"), JSON.stringify({ uiSoundEffects: true, startupSound: false }));
    expect(runSound("service-login")).toBe("");
    expect(runSound("desktop-login")).toBe("");
    expect(runSound("trash-fill")).toContain("trash-fill.wav");
    expect(runSound("bell")).toContain("bell.wav");

    // 4. User plasmaparc AudioFeedback=true enables audio-volume-change
    writeFileSync(join(userCfg, "plasmaparc"), "[General]\nAudioFeedback=true\n");
    expect(runSound("audio-volume-change")).toContain("audio-volume-change.wav");

    // 5. Refused cases: path traversal, leading dash, corrupt settings.json, and [Sounds] Enable=false
    for (const bad of ["../bell", "foo/bar", "-x", ".."]) {
      expect(runSound(bad), `refused event ${bad}`).toBe("");
    }
    writeFileSync(join(userCfg, "ambrosia/settings.json"), "{corrupt json");
    expect(runSound("trash-fill")).toContain("trash-fill.wav");
    writeFileSync(join(userCfg, "kdeglobals"), "[Sounds]\nEnable=false\n");
    expect(runSound("bell")).toBe("");
    expect(runSound("trash-fill")).toBe("");

    // 6. Session.qml & settings/src/sound.cpp align with macOS defaults
    const sessionQml = readFileSync(join(root, "shell/Session.qml"), "utf8");
    expect(sessionQml).toContain("property bool volumeFeedback: false");
    expect(sessionQml).toContain('"message-sent-email": true');
    const soundCpp = readFileSync(join(root, "settings/src/sound.cpp"), "utf8");
    expect(soundCpp).toContain('readEntry("Theme", QStringLiteral("ambrosia"))');
    expect(soundCpp).toContain('readEntry("AudioFeedback", false)');
  } finally {
    rmSync(tmp, { recursive: true, force: true });
  }
});
