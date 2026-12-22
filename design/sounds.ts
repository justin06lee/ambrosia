// Ambrosia's sounds: the few a Mac makes by itself, written as recipes and
// synthesized by tools/gen (targets/sounds.ts) into a freedesktop sound
// theme, "ambrosia". Short, soft and pitched, as a Mac's are; each is our
// own, built from tones and filtered noise, not a recording of anyone's.
//
// A sound is layers mixed together. Times are seconds, frequencies hertz,
// levels 0 to 1 against the other layers of the same sound; the whole is
// then brought to `peak` (dBFS).
//
// Nobody has listened to these yet: they are checked by their numbers
// (tools/gen/sounds.test.ts). Tune them here by ear.

/** A pitched note: a sine and its partials, struck and left to ring. */
export type Tone = {
  kind: "tone";
  at: number;
  freq: number;
  /** Where the pitch has slid to by the time the note has died away. */
  to?: number;
  /** Seconds to full strength. */
  attack: number;
  /** Seconds for the note to fall to about a third (its time constant). */
  decay: number;
  level: number;
  /** Partials above the note itself: [times its pitch, level, decay as a share of the note's]. */
  partials?: [multiple: number, level: number, decay: number][];
};

/** A burst of noise kept to a band: a click, a puff, a thump's breath. */
export type Noise = {
  kind: "noise";
  at: number;
  attack: number;
  decay: number;
  band: [low: number, high: number];
  level: number;
};

/** Many small bursts thinning out: paper crumpling. */
export type Grains = {
  kind: "grains";
  at: number;
  /** Seconds the bursts are spread over, most of them early. */
  span: number;
  count: number;
  decay: [shortest: number, longest: number];
  band: [low: number, high: number];
  /** How steeply later bursts are quieter: 1 falls evenly, more falls sooner. */
  fall: number;
  level: number;
};

export type Layer = Tone | Noise | Grains;

export type Sound = {
  /** What it is for, in a line. */
  says: string;
  length: number;
  /** The loudest sample, dBFS. */
  peak: number;
  layers: Layer[];
  /** Other names of the sound-naming spec this sound answers to. */
  also?: string[];
};

/** A struck bar's upper partials: the octave, and the one a marimba is tuned to. */
const BAR: Tone["partials"] = [
  [2, 0.16, 0.6],
  [4, 0.1, 0.3],
];

/** Sound-theme names (the freedesktop sound naming spec, and two of our own). */
export const sounds: Record<string, Sound> = {
  // The alert: one soft wooden note. KWin plays it as the bell; apps'
  // warnings and errors are the same sound, as on a Mac.
  bell: {
    says: "the alert",
    length: 0.42,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 659.26, attack: 0.004, decay: 0.085, level: 1, partials: BAR },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.005, band: [1500, 5000], level: 0.12 },
    ],
    also: ["bell-window-system", "dialog-warning", "dialog-error", "dialog-information", "dialog-question"],
  },
  // A volume key: a small pop, falling a little as it goes.
  "audio-volume-change": {
    says: "a step of the volume",
    length: 0.14,
    peak: -9,
    layers: [{ kind: "tone", at: 0, freq: 720, to: 540, attack: 0.002, decay: 0.022, level: 1, partials: [[2, 0.1, 0.5]] }],
  },
  // A picture of the screen: a shutter, its two clicks.
  "screen-capture": {
    says: "a picture of the screen taken",
    length: 0.3,
    peak: -6,
    layers: [
      { kind: "noise", at: 0, attack: 0.0005, decay: 0.01, band: [1200, 7000], level: 0.7 },
      { kind: "tone", at: 0, freq: 1900, attack: 0.0005, decay: 0.007, level: 0.2 },
      { kind: "noise", at: 0.072, attack: 0.0005, decay: 0.018, band: [700, 5500], level: 1 },
      { kind: "tone", at: 0.072, freq: 1320, attack: 0.0005, decay: 0.011, level: 0.25 },
      { kind: "tone", at: 0.072, freq: 190, to: 140, attack: 0.002, decay: 0.03, level: 0.4 },
    ],
    also: ["camera-shutter"],
  },
  // Something dropped into the Trash: a soft thump and what settles after.
  "trash-fill": {
    says: "something moved to the Trash",
    length: 0.36,
    peak: -8,
    layers: [
      { kind: "tone", at: 0, freq: 150, to: 85, attack: 0.003, decay: 0.055, level: 0.9 },
      { kind: "noise", at: 0, attack: 0.003, decay: 0.045, band: [300, 2600], level: 0.6 },
      { kind: "noise", at: 0.095, attack: 0.004, decay: 0.04, band: [500, 3200], level: 0.22 },
    ],
  },
  // The Trash emptied: paper crumpled and gone.
  "trash-empty": {
    says: "the Trash emptied",
    length: 0.9,
    peak: -8,
    layers: [
      { kind: "grains", at: 0, span: 0.62, count: 34, decay: [0.006, 0.028], band: [900, 7500], fall: 1.4, level: 1 },
      { kind: "noise", at: 0, attack: 0.05, decay: 0.22, band: [400, 3000], level: 0.2 },
    ],
  },
  // A notification that asks for a sound: two notes, a fourth apart, rising.
  "message-new-instant": {
    says: "a notification",
    length: 0.8,
    peak: -8,
    layers: [
      { kind: "tone", at: 0, freq: 783.99, attack: 0.005, decay: 0.15, level: 0.8, partials: [[2, 0.12, 0.5], [3, 0.04, 0.4]] },
      { kind: "tone", at: 0.11, freq: 1046.5, attack: 0.005, decay: 0.2, level: 1, partials: [[2, 0.12, 0.5], [3, 0.04, 0.4]] },
    ],
    also: ["message", "message-new-email"],
  },
  // Power connected: one long note with its fifth inside it.
  "power-plug": {
    says: "the power adapter connected",
    length: 1.1,
    peak: -9,
    layers: [
      { kind: "tone", at: 0, freq: 659.26, attack: 0.008, decay: 0.3, level: 1, partials: [[2, 0.14, 0.6]] },
      { kind: "tone", at: 0, freq: 987.77, attack: 0.008, decay: 0.24, level: 0.45 },
    ],
  },
  // Finished file copy/transfer: bright two-note major-third crystalline chime.
  complete: {
    says: "a file copy or transfer finished",
    length: 0.72,
    peak: -8,
    layers: [
      { kind: "tone", at: 0, freq: 880.0, attack: 0.004, decay: 0.13, level: 0.85, partials: [[2, 0.14, 0.55]] },
      { kind: "tone", at: 0.09, freq: 1108.73, attack: 0.004, decay: 0.14, level: 1, partials: [[2, 0.12, 0.5]] },
    ],
    also: ["complete-copy", "complete-download"],
  },
  // Sent mail: soft airy upward swoosh with a subtle harmonic lift.
  "message-sent-email": {
    says: "a mail message sent",
    length: 0.48,
    peak: -8,
    layers: [
      { kind: "noise", at: 0, attack: 0.025, decay: 0.075, band: [1200, 4600], level: 0.65 },
      { kind: "tone", at: 0.015, freq: 440, to: 1320, attack: 0.015, decay: 0.075, level: 0.75, partials: [[2, 0.1, 0.45]] },
    ],
  },
  // Startup / login chime: warm resonant F-major ninth chord.
  "service-login": {
    says: "desktop startup chime",
    length: 1.18,
    peak: -8,
    layers: [
      { kind: "tone", at: 0, freq: 174.61, attack: 0.018, decay: 0.24, level: 0.75, partials: [[2, 0.18, 0.6]] },
      { kind: "tone", at: 0.005, freq: 261.63, attack: 0.018, decay: 0.23, level: 0.65 },
      { kind: "tone", at: 0.01, freq: 349.23, attack: 0.018, decay: 0.22, level: 0.8 },
      { kind: "tone", at: 0.014, freq: 440.0, attack: 0.018, decay: 0.21, level: 0.6 },
      { kind: "tone", at: 0.018, freq: 523.25, attack: 0.018, decay: 0.2, level: 0.5 },
      { kind: "tone", at: 0.022, freq: 783.99, attack: 0.02, decay: 0.18, level: 0.35 },
    ],
    also: ["desktop-login"],
  },
};

/**
 * Additional macOS-style alert sounds selectable in System Settings ▸ Sound.
 * Each is exported as a lightweight freedesktop sound theme inheriting from
 * "ambrosia" (keeping Ambrosia's Trash, screenshot, volume and notification
 * sounds while swapping the alert bell).
 */
export type AlertSound = Sound & { title: string };

export const alertSounds: Record<string, AlertSound> = {
  boop: {
    title: "Boop",
    says: "warm descending marimba boop",
    length: 0.38,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 523.25, to: 392.0, attack: 0.004, decay: 0.065, level: 1, partials: [[2, 0.14, 0.5]] },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.005, band: [1200, 3800], level: 0.1 },
    ],
  },
  breeze: {
    title: "Breeze",
    says: "soft airy fifth shimmer",
    length: 0.65,
    peak: -7,
    layers: [
      { kind: "tone", at: 0, freq: 587.33, attack: 0.015, decay: 0.13, level: 0.85, partials: [[2, 0.1, 0.55]] },
      { kind: "tone", at: 0.045, freq: 880.0, attack: 0.015, decay: 0.13, level: 0.7, partials: [[2, 0.08, 0.5]] },
      { kind: "noise", at: 0, attack: 0.012, decay: 0.07, band: [1800, 4800], level: 0.16 },
    ],
  },
  bubble: {
    title: "Bubble",
    says: "rising water-drop pop",
    length: 0.3,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 380, to: 920, attack: 0.003, decay: 0.042, level: 1, partials: [[2, 0.08, 0.4]] },
    ],
  },
  crystal: {
    title: "Crystal",
    says: "bright glass harmonic chime",
    length: 0.72,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 1318.5, attack: 0.003, decay: 0.14, level: 1, partials: [[2, 0.22, 0.6], [3, 0.09, 0.35]] },
      { kind: "tone", at: 0.03, freq: 1760.0, attack: 0.003, decay: 0.13, level: 0.55 },
    ],
  },
  funky: {
    title: "Funky",
    says: "percussive woody slap",
    length: 0.34,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 330, to: 210, attack: 0.002, decay: 0.05, level: 1, partials: [[2, 0.25, 0.4], [3, 0.15, 0.25]] },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.014, band: [900, 4200], level: 0.35 },
    ],
  },
  heroine: {
    title: "Heroine",
    says: "warm two-note major triad chime",
    length: 0.78,
    peak: -7,
    layers: [
      { kind: "tone", at: 0, freq: 523.25, attack: 0.006, decay: 0.14, level: 0.85, partials: BAR },
      { kind: "tone", at: 0.07, freq: 659.26, attack: 0.006, decay: 0.15, level: 0.9, partials: BAR },
      { kind: "tone", at: 0.14, freq: 783.99, attack: 0.006, decay: 0.16, level: 1, partials: [[2, 0.12, 0.5]] },
    ],
  },
  jump: {
    title: "Jump",
    says: "playful upward interval pluck",
    length: 0.42,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 440, to: 659.26, attack: 0.003, decay: 0.07, level: 1, partials: [[2, 0.16, 0.5]] },
    ],
  },
  mezzo: {
    title: "Mezzo",
    says: "gentle mid-register mallet note",
    length: 0.52,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 493.88, attack: 0.005, decay: 0.105, level: 1, partials: BAR },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.006, band: [1000, 3200], level: 0.1 },
    ],
  },
  pebble: {
    title: "Pebble",
    says: "crisp stone tap",
    length: 0.28,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 980, to: 740, attack: 0.002, decay: 0.032, level: 0.95, partials: [[2.76, 0.18, 0.35]] },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.007, band: [1800, 6200], level: 0.25 },
    ],
  },
  pluck: {
    title: "Pluck",
    says: "short pizzicato string",
    length: 0.44,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 587.33, attack: 0.002, decay: 0.085, level: 1, partials: [[2, 0.28, 0.55], [3, 0.14, 0.35], [4, 0.06, 0.2]] },
    ],
  },
  pong: {
    title: "Pong",
    says: "hollow resonant woodblock",
    length: 0.34,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 784, to: 720, attack: 0.002, decay: 0.052, level: 1, partials: [[2.4, 0.12, 0.3]] },
      { kind: "noise", at: 0, attack: 0.001, decay: 0.004, band: [1400, 4500], level: 0.18 },
    ],
  },
  sonar: {
    title: "Sonar",
    says: "pure resonant ping",
    length: 0.72,
    peak: -7,
    layers: [
      { kind: "tone", at: 0, freq: 1174.66, attack: 0.004, decay: 0.14, level: 1, partials: [[2, 0.1, 0.45]] },
    ],
  },
  sonumi: {
    title: "Sonumi",
    says: "classic bright xylophone triad",
    length: 0.48,
    peak: -6,
    layers: [
      { kind: "tone", at: 0, freq: 783.99, attack: 0.002, decay: 0.075, level: 1, partials: BAR },
      { kind: "tone", at: 0.045, freq: 1046.5, attack: 0.002, decay: 0.085, level: 0.8, partials: BAR },
    ],
  },
  submerge: {
    title: "Submerge",
    says: "deep submarine pulse",
    length: 0.68,
    peak: -7,
    layers: [
      { kind: "tone", at: 0, freq: 246.94, to: 196.0, attack: 0.01, decay: 0.14, level: 1, partials: [[2, 0.2, 0.55], [3, 0.07, 0.35]] },
    ],
  },
};
