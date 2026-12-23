// App icons: the apps a new install starts with, each on the tile every
// Ambrosia app icon sits on (DESIGN.md › Iconography: the superellipse with
// its margin, one light from above, a soft gradient, nothing photographic).
// tools/gen builds them into the "Ambrosia" icon theme under the names those
// apps ask for, so the Dock, Search and Files show ours instead of Breeze's.
//
// Drawn by hand on a 256 grid; the tile runs from 24 to 232. Like the Dock's
// rules say: the shapes are ours, never traced from another system's icons.

export const grid = 256;
/** The tile's square on the grid: 0.805 of it, as a Mac's icons sit on theirs. */
export const tile = { at: 24, side: 208 };

export type AppIcon = {
  /** The names apps ask for it by; the first is the file, the rest link to it.
   *  The first is the `Icon=` of the app we ship (read from its desktop file
   *  upstream, 2026-11-18); the others are that kind of app's usual names. */
  names: string[];
  /** The tile's gradient, top to bottom. */
  tile: [string, string];
  /** What's drawn on the tile, as SVG. */
  art: string;
};

const white = "#ffffff";
const round = `stroke-linecap="round" stroke-linejoin="round"`;

/** Rows of round keys for the calculator: the last column is the operators'. */
const keys = [122, 158, 194]
  .flatMap((y, row) =>
    [73, 110, 146, 183].map((x, column) => {
      const fill = column === 3 ? "#ff9f0a" : row === 0 ? "#a9a9af" : "#6e6e74";
      return `<circle cx="${x}" cy="${y}" r="13.5" fill="${fill}"/>`;
    }),
  )
  .join("");

/** A zip's teeth, left and right in turn, down the middle. */
const teeth = Array.from({ length: 9 }, (_, i) => {
  const y = 40 + i * 12;
  return (
    `<rect x="111" y="${y}" width="16" height="8" rx="2.5" fill="#f4f4f6"/>` +
    `<rect x="129" y="${y + 6}" width="16" height="8" rx="2.5" fill="#f4f4f6"/>`
  );
}).join("");

/** A chip's legs: three a side. */
const legs = [104, 124, 144]
  .map(
    (at) =>
      `<rect x="${at}" y="66" width="8" height="22" rx="4"/><rect x="${at}" y="168" width="8" height="22" rx="4"/>` +
      `<rect x="66" y="${at}" width="22" height="8" rx="4"/><rect x="168" y="${at}" width="22" height="8" rx="4"/>`,
  )
  .join("");

/** The digits as strokes, each in a box 82 tall and 46 wide (the 1: 19),
 *  for the day's number on the calendar's tile: no font is needed, and the
 *  Dock can show today's (`calendarDay`). */
const digits: [string, number][] = [
  ["M23 0C9 0 0 16 0 41S9 82 23 82S46 66 46 41S37 0 23 0Z", 46],
  ["M0 15L19 0V82", 19],
  ["M2 22C2 9 11 0 23 0C35 0 44 9 44 21C44 30 39 37 32 44L1 82H46", 46],
  ["M3 13C7 5 14 0 23 0C35 0 43 8 43 20C43 31 34 38 21 38C35 38 46 46 46 59C46 73 36 82 23 82C12 82 4 77 0 68", 46],
  ["M34 82V0L0 57H46", 46],
  ["M42 0H9L5 36C10 31 16 29 24 29C37 29 46 40 46 55C46 70 36 82 22 82C12 82 4 77 0 69", 46],
  ["M41 9C37 3 31 0 25 0C9 0 0 18 0 52C0 70 9 82 23 82C36 82 46 72 46 58C46 44 37 34 24 34C12 34 2 43 0 56", 46],
  ["M0 0H46L19 82", 46],
  ["M23 38C12 38 4 30 4 19C4 8 12 0 23 0S42 8 42 19C42 30 34 38 23 38C10 38 0 47 0 60C0 73 10 82 23 82S46 73 46 60C46 47 36 38 23 38Z", 46],
  ["M5 73C9 79 15 82 21 82C37 82 46 64 46 30C46 12 37 0 23 0C10 0 0 10 0 24C0 38 9 48 22 48C34 48 44 39 46 26", 46],
];
/** A day's number, its digits 24 apart, in the tile's middle under the bar. */
const dayNumber = (day: number) => {
  const drawn = String(day).split("").map((digit) => digits[Number(digit)]!);
  let x = grid / 2 - (drawn.reduce((sum, [, width]) => sum + width, 0) + 24 * (drawn.length - 1)) / 2;
  return drawn
    .map(([path, width]) => {
      const at = x;
      x += width + 24;
      return `<path transform="translate(${at} 105)" d="${path}" fill="none" stroke="#2c2c2e" stroke-width="15" ${round}/>`;
    })
    .join("");
};
/** The calendar's tile on one day of a month: the Dock shows today's
 *  (`org.ambrosia.calendar-10`; a theme without it is asked for the name
 *  less its end, which is the calendar's own). */
export const calendarDay = (day: number): AppIcon => ({
  names: [`org.ambrosia.calendar-${day}`],
  tile: ["#ffffff", "#e6e6eb"],
  art: `<rect x="62" y="50" width="132" height="30" rx="15" fill="#ff453a"/>` + dayNumber(day),
});

/** Photos' mark: a camera's iris, six blades round a six-sided opening,
 *  each blade its own color (a blade runs from a corner of the opening
 *  out to the rim, a sixth of a turn on, and back along the opening's
 *  side), the opening dark. Ours: no one's flower or pinwheel. */
const iris = (() => {
  const at = (r: number, degrees: number) => {
    const a = (degrees * Math.PI) / 180;
    return `${(128 + r * Math.cos(a)).toFixed(1)} ${(128 + r * Math.sin(a)).toFixed(1)}`;
  };
  const rim = 86;
  const opening = 34;
  const lean = 54;
  // The opening itself: dark, as a lens seen from the front.
  const hole = `<path d="M${[0, 1, 2, 3, 4, 5].map((i) => at(opening - 4, -90 + i * 60)).join("L")}Z" fill="#2c2c2e"/>`;
  const blades = ["#ff453a", "#ff9f0a", "#ffd60a", "#30d158", "#1d7bf5", "#bf5af2"]
    .map((color, i) => {
      const a = -90 + i * 60;
      return (
        `<path d="M${at(opening, a)}L${at(rim, a + lean)}A${rim} ${rim} 0 0 1 ${at(rim, a + lean + 60)}L${at(opening, a + 60)}Z" ` +
        `fill="${color}" stroke="${white}" stroke-width="5" stroke-linejoin="round"/>`
      );
    })
    .join("");
  return blades + hole;
})();

export const appIcons: Record<string, AppIcon> = {
  // A prompt and the place to type.
  terminal: {
    names: ["utilities-terminal", "org.kde.konsole", "konsole", "terminal", "utilities-x-terminal", "xterm"],
    tile: ["#4b4b50", "#1c1c1e"],
    art:
      `<path d="M70 90L110 128L70 166" fill="none" stroke="${white}" stroke-width="19" ${round}/>` +
      `<path d="M126 170H186" fill="none" stroke="${white}" stroke-width="19" ${round}/>`,
  },
  // A sheet of writing and the pencil it was written with.
  "text-editor": {
    names: ["org.ambrosia.textedit", "kate", "org.kde.kate", "kwrite", "org.kde.kwrite", "accessories-text-editor", "text-editor"],
    tile: ["#ffffff", "#e6e6ea"],
    art:
      [[70, 122], [94, 106], [118, 122], [142, 84], [166, 60]]
        .map(([y, width]) => `<rect x="62" y="${y}" width="${width}" height="11" rx="5.5" fill="#c4c4ca"/>`)
        .join("") +
      `<g transform="translate(96 198) rotate(-45)">` +
      `<path d="M0 0L30 -15V15Z" fill="#f2d7a6"/><path d="M0 0L11 -5.5V5.5Z" fill="#3a3a3c"/>` +
      `<rect x="30" y="-15" width="88" height="30" fill="#ffc533"/><rect x="30" y="5" width="88" height="10" fill="#f0a31a"/>` +
      `<rect x="118" y="-15" width="13" height="30" fill="#c9c9cf"/>` +
      `<path d="M131 -15H141Q149 -15 149 -7V7Q149 15 141 15H131Z" fill="#ff8f85"/></g>`,
  },
  // A picture: sky, sun and two hills in a white frame.
  "image-viewer": {
    names: ["org.ambrosia.preview", "gwenview", "org.kde.gwenview", "image-viewer", "multimedia-photo-viewer", "eog", "org.gnome.eog"],
    tile: ["#6fd0ff", "#2b7bf2"],
    art:
      `<rect x="52" y="64" width="152" height="128" rx="16" fill="${white}"/>` +
      `<rect x="62" y="74" width="132" height="108" rx="7" fill="#a8dcff"/>` +
      `<circle cx="162" cy="104" r="13" fill="#ffd042"/>` +
      `<path d="M66 182L106 124Q110 118 114 124L140 162L152 148Q156 143 160 148L190 182Z" fill="#3f9a63"/>` +
      `<path d="M110 182L148 144Q154 138 160 144L190 176V182Z" fill="#2d7f4f"/>`,
  },
  // A page with its corner turned down.
  "document-viewer": {
    names: ["okular", "org.kde.okular", "graphics-viewer-document", "document-viewer", "evince", "org.gnome.Evince"],
    tile: ["#ff8375", "#de3628"],
    art:
      `<path d="M88 54H148L182 88V190Q182 202 170 202H88Q76 202 76 190V66Q76 54 88 54Z" fill="${white}"/>` +
      `<path d="M148 54V78Q148 88 158 88H182Z" fill="#ffc9c2"/>` +
      [112, 132, 152, 172]
        .map((y, i) => `<rect x="94" y="${y}" width="${i === 3 ? 44 : 70}" height="9" rx="4.5" fill="#f3aaa2"/>`)
        .join(""),
  },
  // A display over rows of keys.
  calculator: {
    names: ["org.ambrosia.calculator", "accessories-calculator", "kcalc", "org.kde.kcalc", "calc", "org.gnome.Calculator"],
    tile: ["#56565b", "#28282a"],
    art: `<rect x="59" y="56" width="138" height="38" rx="12" fill="#dcdce1"/>` + keys,
  },
  // A zip, half done up.
  archiver: {
    names: ["org.ambrosia.archive", "ark", "org.kde.ark", "utilities-file-archiver", "file-roller", "org.gnome.FileRoller"],
    tile: ["#e6cda3", "#bf9658"],
    art:
      `<rect x="106" y="25" width="44" height="206" fill="#a67f45" opacity="0.55"/>` +
      teeth +
      `<rect x="113" y="150" width="30" height="30" rx="8" fill="#f4f4f6"/>` +
      `<rect x="123" y="174" width="10" height="18" fill="#f4f4f6"/>` +
      `<path d="M128 184a14 14 0 1 0 0.01 0ZM128 191a7 7 0 1 1 -0.01 0Z" fill="#f4f4f6" fill-rule="evenodd"/>`,
  },
  // A shopping bag, and the arrow that brings an app down.
  store: {
    names: ["plasmadiscover", "org.kde.discover", "system-software-install", "software-store", "org.gnome.Software"],
    tile: ["#52aeff", "#1766ea"],
    art:
      `<path d="M102 108V92a26 26 0 0 1 52 0V108" fill="none" stroke="${white}" stroke-width="11" ${round}/>` +
      `<path d="M74 100H182L192 194Q193 208 179 208H77Q63 208 64 194Z" fill="${white}"/>` +
      `<path d="M128 126V170M108 152L128 172L148 152" fill="none" stroke="#1d70ee" stroke-width="11" ${round}/>`,
  },
  // A viewfinder's corners round a lens.
  screenshot: {
    names: ["spectacle", "org.kde.spectacle", "applets-screenshooter", "accessories-screenshot", "org.gnome.Screenshot"],
    tile: ["#a9a9af", "#69696e"],
    art:
      `<path d="M70 104V82Q70 70 82 70H104M152 70H174Q186 70 186 82V104M186 152V174Q186 186 174 186H152M104 186H82Q70 186 70 174V152" fill="none" stroke="${white}" stroke-width="12" ${round}/>` +
      `<circle cx="128" cy="128" r="23" fill="none" stroke="${white}" stroke-width="12"/>`,
  },
  // A dark screen and the trace running across it.
  "activity-monitor": {
    names: [
      "org.ambrosia.activitymonitor", "utilities-system-monitor", "org.kde.plasma-systemmonitor", "plasma-systemmonitor",
      "ksysguard", "org.kde.ksysguard", "org.gnome.SystemMonitor", "gnome-system-monitor", "system-monitor",
    ],
    tile: ["#5a5a60", "#2a2a2d"],
    art:
      `<rect x="46" y="62" width="164" height="132" rx="20" fill="#0f0f11"/>` +
      `<path d="M128 70V186M87 70V186M169 70V186M54 128H202M54 98H202M54 158H202" fill="none" stroke="#2a2c2e" stroke-width="3"/>` +
      `<path d="M58 140H86L99 108L116 172L135 84L152 152L163 128H198" fill="none" stroke="#54e37a" stroke-width="10" ${round}/>`,
  },
  // A chip on its legs.
  "system-info": {
    names: ["hwinfo", "kinfocenter", "org.kde.kinfocenter", "computer-info"],
    tile: ["#5fd6c9", "#17988c"],
    art:
      `<g fill="${white}">${legs}<rect x="84" y="84" width="88" height="88" rx="14"/></g>` +
      `<rect x="106" y="106" width="44" height="44" rx="7" fill="#22a99c"/>`,
  },
  // A capital and a small letter, drawn as strokes so no font is needed.
  "font-book": {
    names: [
      "org.ambrosia.fontbook", "kfontview", "org.kde.kfontview", "preferences-desktop-font-installer", "font-manager",
      "org.gnome.font-viewer", "gnome-font-viewer", "font-viewer",
    ],
    tile: ["#fbfbfd", "#d6d6db"],
    art:
      `<path d="M58 176L96 82H108L146 176M72 144H132" fill="none" stroke="#2c2c2e" stroke-width="15" ${round}/>` +
      `<path d="M199 132V176M199 154a21 21 0 1 0-42 0a21 21 0 1 0 42 0" fill="none" stroke="#1d70ee" stroke-width="14" ${round}/>`,
  },
  // A pad of paper on a yellow tile: three holes along its head, lines of
  // writing under them.
  notes: {
    names: ["org.ambrosia.notes", "knotes", "org.kde.knotes", "gnome-notes", "org.gnome.Notes", "notes", "accessories-notes"],
    tile: ["#ffe27a", "#f5b400"],
    art:
      `<rect x="56" y="50" width="144" height="160" rx="18" fill="${white}"/>` +
      `<path d="M56 68Q56 50 74 50H182Q200 50 200 68V92H56Z" fill="#f1efe8"/>` +
      [92, 128, 164].map((cx) => `<circle cx="${cx}" cy="71" r="6.5" fill="#d79a00"/>`).join("") +
      [[116, 100], [141, 100], [166, 62]]
        .map(([y, width]) => `<rect x="78" y="${y}" width="${width}" height="11" rx="5.5" fill="#c4c4ca"/>`)
        .join(""),
  },
  // A white tile, three things to do down it: a ring with its dot (blue,
  // red, orange) and a line of writing beside each.
  reminders: {
    names: ["org.ambrosia.reminders", "gnome-todo", "org.gnome.Todo", "org.gnome.Endeavour", "endeavour", "reminders"],
    tile: ["#ffffff", "#e6e6eb"],
    art: [[82, "#1d7bf5"], [128, "#ff453a"], [174, "#ff9f0a"]]
      .map(
        ([y, color]) =>
          `<circle cx="80" cy="${y}" r="15" fill="none" stroke="${color}" stroke-width="5.5"/><circle cx="80" cy="${y}" r="7.5" fill="${color}"/>` +
          `<rect x="112" y="${Number(y) - 5.5}" width="${y === 128 ? 62 : 88}" height="11" rx="5.5" fill="#c4c4ca"/>`,
      )
      .join(""),
  },
  // A white tile with a camera's iris on it, each blade its own color.
  // (Not the bare name "photos": KDE would give it for photos-amarok.)
  photos: {
    names: ["org.ambrosia.photos", "shotwell", "org.gnome.Shotwell", "org.gnome.Photos", "gnome-photos", "digikam", "org.kde.digikam"],
    tile: ["#ffffff", "#e6e6eb"],
    art: iris,
  },
  // Crimson-pink tile with a crisp white beamed double eighth-note (Music).
  music: {
    names: ["org.ambrosia.music", "rhythmbox", "org.gnome.Music", "elisa", "org.kde.elisa", "lollypop", "clementine", "strawberry"],
    tile: ["#fc5b73", "#fa233b"],
    art:
      `<path d="M103 166 V84 L179 68 V148" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<path d="M103 84 L179 68 V90 L103 106 Z" fill="#ffffff"/>` +
      `<ellipse cx="88" cy="171" rx="22" ry="17" transform="rotate(-14 88 171)" fill="#ffffff"/>` +
      `<ellipse cx="164" cy="154" rx="22" ry="17" transform="rotate(-14 164 154)" fill="#ffffff"/>`,
  },
  // Sky-to-royal blue tile with a crisp white folded envelope (Mail).
  mail: {
    names: ["org.ambrosia.mail", "thunderbird", "org.mozilla.Thunderbird", "kmail", "org.kde.kmail2", "geary", "org.gnome.Geary"],
    tile: ["#2aa7ff", "#0066f5"],
    art:
      `<rect x="54" y="78" width="148" height="100" rx="14" fill="#ffffff"/>` +
      `<path d="M58 84 L128 136 L198 84" fill="none" stroke="#1882fa" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<path d="M60 172 L106 130 M196 172 L150 130" fill="none" stroke="#1882fa" stroke-width="6" stroke-linecap="round" opacity="0.45"/>`,
  },
  // Vibrant green tile with a crisp white iMessage-style speech bubble (Messages).
  messages: {
    names: ["org.ambrosia.messages", "bluebubbles", "org.kde.neochat", "signal-desktop", "telegram-desktop"],
    tile: ["#67f278", "#20c43c"],
    art:
      `<path d="M128 60 C82 60 46 89 46 125 C46 146 58 164 77 176 C75 188 67 198 58 203 C74 203 91 196 102 187 C110 189 119 190 128 190 C174 190 210 161 210 125 C210 89 174 60 128 60 Z" fill="#ffffff"/>`,
  },
  // A white tile: a red bar at its head, as a pad's binding, and a day's
  // number under it, drawn as strokes so no font is needed (the 17th
  // where no one says which day it is: `calendarDay`).
  calendar: {
    ...calendarDay(17),
    names: ["org.ambrosia.calendar", "korganizer", "org.kde.korganizer", "org.kde.merkuro.calendar", "org.gnome.Calendar", "gnome-calendar"],
  },
  // A drive with a stethoscope laid on it.
  "disk-utility": {
    names: [
      "org.ambrosia.diskutility", "gnome-disks", "org.gnome.DiskUtility", "partitionmanager", "org.kde.partitionmanager", "gparted",
      "disk-utility",
    ],
    tile: ["#5a5a60", "#2a2a2d"],
    art:
      `<rect x="44" y="124" width="168" height="84" rx="18" fill="#e6e6eb"/>` +
      `<path d="M44 174H212V190Q212 208 194 208H62Q44 208 44 190Z" fill="#b2b2ba"/>` +
      `<path d="M66 191H112" fill="none" stroke="#8a8a92" stroke-width="6" ${round}/>` +
      `<circle cx="188" cy="191" r="7" fill="#54e37a"/>` +
      `<path d="M86 48V76a26 26 0 0 0 52 0V48M112 102V122a29 29 0 0 0 58 0V112" fill="none" stroke="#4d96ff" stroke-width="11" ${round}/>` +
      `<circle cx="86" cy="46" r="8.5" fill="#4d96ff"/><circle cx="138" cy="46" r="8.5" fill="#4d96ff"/>` +
      `<circle cx="170" cy="97" r="14" fill="${white}" stroke="#4d96ff" stroke-width="9"/>`,
  },
  // Crimson leather-bound dictionary with crisp white page edge & bookmark ribbon.
  dictionary: {
    names: ["accessories-dictionary", "org.gnome.Dictionary", "goldendict"],
    tile: ["#d9413b", "#991f1d"],
    art:
      `<rect x="64" y="48" width="128" height="160" rx="14" fill="#ffffff" fill-opacity="0.16"/>` +
      `<rect x="68" y="48" width="18" height="160" rx="4" fill="#701312"/>` +
      `<rect x="86" y="180" width="102" height="20" rx="5" fill="#f7f4ec"/>` +
      `<path d="M150 48v58l12-10l12 10V48z" fill="#ffd666"/>` +
      `<path d="M104 148L128 84h12l24 64M112 128h44" fill="none" stroke="${white}" stroke-width="11" ${round}/>`,
  },
  // Indigo-violet Character Viewer / Emoji & Symbols tile with crisp looped-square ⌘ emblem.
  "character-map": {
    names: ["accessories-character-map", "kcharselect", "org.kde.kcharselect", "org.gnome.Characters", "gucharmap"],
    tile: ["#7a6bf8", "#4b3fd6"],
    art:
      `<path d="M106 106V80a18 18 0 1 0-18 18h80a18 18 0 1 0-18-18v96a18 18 0 1 0 18-18H88a18 18 0 1 0 18 18z" fill="none" stroke="${white}" stroke-width="14" ${round}/>`,
  },
  // Obsidian dark Clock / Timer tile with white analog dial, dark hands & orange second hand.
  clock: {
    names: ["org.gnome.clocks", "org.kde.kclock", "kclock"],
    tile: ["#323236", "#18181b"],
    art:
      `<circle cx="128" cy="128" r="80" fill="#fbfbfd"/>` +
      Array.from({ length: 12 }, (_, i) => {
        const a = (i * 30 * Math.PI) / 180;
        const r1 = i % 3 === 0 ? 60 : 65;
        const r2 = 72;
        return `<path d="M${(128 + r1 * Math.sin(a)).toFixed(1)} ${(128 - r1 * Math.cos(a)).toFixed(1)}L${(128 + r2 * Math.sin(a)).toFixed(1)} ${(128 - r2 * Math.cos(a)).toFixed(1)}" stroke="#2c2c2e" stroke-width="${i % 3 === 0 ? 5 : 3}" stroke-linecap="round"/>`;
      }).join("") +
      `<path d="M128 128L96 106" stroke="#1c1c1e" stroke-width="9" stroke-linecap="round"/>` +
      `<path d="M128 128L164 90" stroke="#1c1c1e" stroke-width="6.5" stroke-linecap="round"/>` +
      `<path d="M128 144L128 74" stroke="#ff9500" stroke-width="3.5" stroke-linecap="round"/>` +
      `<circle cx="128" cy="128" r="7" fill="#1c1c1e"/><circle cx="128" cy="128" r="3" fill="#ff9500"/>`,
  },
  // Sky-blue Weather tile with luminous golden sun peeking behind a crisp white cloud.
  weather: {
    names: ["org.gnome.Weather", "org.kde.kweather", "kweather"],
    tile: ["#57b6ff", "#1c75e8"],
    art:
      `<circle cx="154" cy="100" r="36" fill="#ffd43b"/>` +
      `<path d="M78 182h96a30 30 0 0 0 4-59.7A42 42 0 0 0 97 112a34 34 0 0 0-19 70z" fill="${white}"/>`,
  },
  // Warm linen Contacts / Address Book tile with person silhouette & color index tabs.
  contacts: {
    names: ["org.gnome.Contacts", "kaddressbook", "org.kde.kaddressbook"],
    tile: ["#d4c5b2", "#a8947d"],
    art:
      `<rect x="194" y="54" width="18" height="34" rx="4" fill="#ff453a"/>` +
      `<rect x="194" y="94" width="18" height="34" rx="4" fill="#30d158"/>` +
      `<rect x="194" y="134" width="18" height="34" rx="4" fill="#0a84ff"/>` +
      `<rect x="194" y="174" width="18" height="28" rx="4" fill="#ff9f0a"/>` +
      `<rect x="50" y="48" width="146" height="160" rx="14" fill="#fbf9f5"/>` +
      `<circle cx="123" cy="106" r="24" fill="#8e8a84"/>` +
      `<path d="M83 176c4-24 20-36 40-36s36 12 40 36z" fill="#8e8a84"/>`,
  },
  // Passwords / Keyring: frosted white tile with three vertical color-coded keys.
  passwords: {
    names: ["org.kde.kwalletmanager", "kwalletmanager", "org.gnome.seahorse.Application", "seahorse", "keepassxc"],
    tile: ["#fafafa", "#e4e6ec"],
    art:
      // Left blue key
      `<circle cx="78" cy="86" r="19" fill="none" stroke="#007aff" stroke-width="11"/>` +
      `<rect x="73" y="105" width="10" height="86" rx="5" fill="#007aff"/>` +
      `<rect x="83" y="152" width="14" height="9" rx="3" fill="#007aff"/>` +
      `<rect x="83" y="170" width="11" height="9" rx="3" fill="#007aff"/>` +
      // Center emerald key
      `<circle cx="128" cy="76" r="20" fill="none" stroke="#30c46c" stroke-width="11"/>` +
      `<rect x="123" y="96" width="10" height="96" rx="5" fill="#30c46c"/>` +
      `<rect x="133" y="146" width="14" height="9" rx="3" fill="#30c46c"/>` +
      `<rect x="133" y="166" width="11" height="9" rx="3" fill="#30c46c"/>` +
      // Right amber key
      `<circle cx="178" cy="92" r="18" fill="none" stroke="#ff9f0a" stroke-width="11"/>` +
      `<rect x="173" y="110" width="10" height="80" rx="5" fill="#ff9f0a"/>` +
      `<rect x="183" y="156" width="13" height="9" rx="3" fill="#ff9f0a"/>` +
      `<rect x="183" y="172" width="10" height="9" rx="3" fill="#ff9f0a"/>`,
  },
  // Voice Memos / Sound Recorder: obsidian slate tile with luminous coral waveform.
  voicememos: {
    names: ["org.kde.krecorder", "krecorder", "org.gnome.SoundRecorder", "audio-recorder"],
    tile: ["#26262a", "#141417"],
    art:
      `<rect x="38" y="126" width="180" height="4" rx="2" fill="#ff3b30" fill-opacity="0.45"/>` +
      [
        [48, 28], [62, 46], [76, 86], [90, 62], [104, 118],
        [118, 92], [132, 134], [146, 78], [160, 108], [174, 54],
        [188, 72], [202, 34],
      ].map(([x, h]) => `<rect x="${x}" y="${128 - h! / 2}" width="7" height="${h}" rx="3.5" fill="#ff453a"/>`).join(""),
  },
  // Maps: crisp pastel cartography tile with park, boulevard, highway & route arrow.
  maps: {
    names: ["org.kde.marble", "marble", "org.gnome.Maps", "gnome-maps"],
    tile: ["#f6f1e4", "#e9e2d0"],
    art:
      `<rect x="36" y="36" width="90" height="92" rx="18" fill="#8ad886"/>` +
      `<rect x="134" y="36" width="86" height="62" rx="14" fill="#d9ecff"/>` +
      `<rect x="36" y="138" width="184" height="22" rx="8" fill="#ffcf5c"/>` +
      `<rect x="116" y="36" width="24" height="184" rx="8" fill="#ffffff"/>` +
      `<circle cx="164" cy="158" r="40" fill="#0a84ff" stroke="#ffffff" stroke-width="6"/>` +
      `<path d="M164 134l20 42-20-9-20 9z" fill="#ffffff"/>`,
  },
  // Books / E-Reader: warm tangerine gradient tile with crisp white open book.
  books: {
    names: ["org.kde.arianna", "calibre-gui", "com.github.johnfactotum.Foliate", "foliate"],
    tile: ["#ffad26", "#f2640c"],
    art:
      `<path d="M124 82c-16-14-40-18-62-14a8 8 0 0 0-6 8v98a8 8 0 0 0 9 8c20-3 42 2 59 14z" fill="#ffffff"/>` +
      `<path d="M132 82c16-14 40-18 62-14a8 8 0 0 1 6 8v98a8 8 0 0 1-9 8c-20-3-42 2-59 14z" fill="#ffffff" fill-opacity="0.92"/>`,
  },
  // Podcasts: rich royal-violet tile with concentric broadcast rings & studio pin.
  podcasts: {
    names: ["org.kde.kasts", "kasts", "org.gnome.Podcasts", "gpodder"],
    tile: ["#b648f8", "#6e1dc8"],
    art:
      `<path d="M84 156a56 56 0 1 1 88 0" fill="none" stroke="#ffffff" stroke-opacity="0.55" stroke-width="10" stroke-linecap="round"/>` +
      `<path d="M100 144a36 36 0 1 1 56 0" fill="none" stroke="#ffffff" stroke-opacity="0.82" stroke-width="10" stroke-linecap="round"/>` +
      `<circle cx="128" cy="118" r="15" fill="#ffffff"/>` +
      `<path d="M115 152c0-10 6-16 13-16s13 6 13 16l-5 44a8 8 0 0 1-16 0z" fill="#ffffff"/>`,
  },
  // Video Player / QuickTime: midnight slate tile with silver-rimmed lens & play prism.
  videoplayer: {
    names: ["vlc", "mpv", "org.kde.haruna", "haruna", "org.kde.dragonplayer", "dragonplayer", "org.gnome.Totem", "totem", "io.github.celluloid_player.Celluloid"],
    tile: ["#334766", "#172030"],
    art:
      `<circle cx="128" cy="128" r="68" fill="#0d1522" stroke="#dce5f2" stroke-width="10"/>` +
      `<circle cx="128" cy="128" r="48" fill="#1e88ff" fill-opacity="0.24"/>` +
      `<path d="M110 96l56 32-56 32z" fill="#ffffff" stroke="#ffffff" stroke-width="8" stroke-linejoin="round"/>`,
  },
  // Screen Sharing / Remote Desktop: bright sky-blue tile with twin overlapping displays.
  screensharing: {
    names: ["org.kde.krdc", "krdc", "org.gnome.Connections", "remmina"],
    tile: ["#4eb6ff", "#0b6ce6"],
    art:
      `<rect x="52" y="64" width="110" height="78" rx="14" fill="#ffffff" fill-opacity="0.55"/>` +
      `<rect x="94" y="102" width="110" height="78" rx="14" fill="#ffffff"/>` +
      `<rect x="106" y="114" width="86" height="54" rx="7" fill="#1b7df5"/>`,
  },
  // Video Editor / iMovie: royal indigo-violet tile with luminous 5-point star & cinema lens.
  videoeditor: {
    names: ["org.kde.kdenlive", "pitivi", "openshot-qt"],
    tile: ["#8646e8", "#4a1c9c"],
    art:
      `<path d="M128 52l20 44 48 6-35 33 9 48-42-23-42 23 9-48-35-33 48-6z" fill="#ffffff" stroke="#ffffff" stroke-width="8" stroke-linejoin="round"/>` +
      `<rect x="102" y="112" width="36" height="28" rx="6" fill="#5e24be"/>` +
      `<path d="M138 122l18-10v28l-18-10z" fill="#5e24be"/>`,
  },
  // Web Browser: crisp frosted-white tile with cobalt compass dial & red/white needle.
  browser: {
    names: ["org.gnome.Epiphany", "epiphany", "org.kde.falkon", "falkon", "web-browser"],
    tile: ["#ffffff", "#eceef3"],
    art:
      `<circle cx="128" cy="128" r="78" fill="#188cff"/>` +
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#ffffff" stroke-opacity="0.55" stroke-width="3" stroke-dasharray="4 10"/>` +
      `<path d="M168 88l-28 52-12-12z" fill="#ff3b30"/>` +
      `<path d="M88 168l28-52 12 12z" fill="#ffffff"/>` +
      `<circle cx="128" cy="128" r="6" fill="#e5e7ec"/>`,
  },
  // Developer IDE: blueprint azure tile with crisp grid & bold code brackets.
  ide: {
    names: ["com.visualstudio.code", "visual-studio-code", "org.gnome.Builder", "org.kde.kdevelop", "zed"],
    tile: ["#2e9bff", "#1258e6"],
    art:
      `<rect x="50" y="54" width="156" height="148" rx="20" fill="none" stroke="#ffffff" stroke-opacity="0.32" stroke-width="3"/>` +
      `<path d="M50 104h156M50 152h156M102 54v148M154 54v148" stroke="#ffffff" stroke-opacity="0.22" stroke-width="2.5"/>` +
      `<path d="M98 96l-30 32 30 32M158 96l30 32-30 32M140 84l-24 88" fill="none" stroke="#ffffff" stroke-width="13" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Spreadsheet: vibrant emerald-green tile with stepped crisp white chart bars.
  spreadsheet: {
    names: ["libreoffice-calc", "calligrasheets"],
    tile: ["#4ad968", "#1ea83d"],
    art:
      `<rect x="56" y="138" width="26" height="54" rx="7" fill="#ffffff" fill-opacity="0.88"/>` +
      `<rect x="94" y="106" width="26" height="86" rx="7" fill="#ffffff"/>` +
      `<rect x="132" y="72" width="26" height="120" rx="7" fill="#ffffff"/>` +
      `<rect x="170" y="118" width="26" height="74" rx="7" fill="#ffffff" fill-opacity="0.92"/>` +
      `<rect x="48" y="188" width="160" height="8" rx="4" fill="#ffffff"/>`,
  },
  // Word Processor: warm sunset-orange tile with angled drafting pen over ruled paper.
  wordprocessor: {
    names: ["libreoffice-writer", "calligrawords", "abiword"],
    tile: ["#ffae2b", "#f06a0c"],
    art:
      `<rect x="64" y="64" width="108" height="132" rx="14" fill="#ffffff" fill-opacity="0.92"/>` +
      `<path d="M84 98h68M84 122h68M84 146h46" stroke="#f06a0c" stroke-opacity="0.45" stroke-width="8" stroke-linecap="round"/>` +
      `<path d="M188 74l14 14-64 64-22 8 8-22z" fill="#ffffff" stroke="#d95704" stroke-width="5" stroke-linejoin="round"/>`,
  },
  // Presentation: royal cobalt-blue tile with clean white slide screen & lectern.
  presentation: {
    names: ["libreoffice-impress", "calligrastage"],
    tile: ["#47a3ff", "#1760e0"],
    art:
      `<rect x="52" y="60" width="152" height="92" rx="14" fill="#ffffff"/>` +
      `<rect x="70" y="106" width="22" height="30" rx="4" fill="#1d74f5"/>` +
      `<rect x="102" y="88" width="22" height="48" rx="4" fill="#34c759"/>` +
      `<rect x="134" y="78" width="22" height="58" rx="4" fill="#ff9500"/>` +
      `<rect x="166" y="96" width="22" height="40" rx="4" fill="#af52de"/>` +
      `<rect x="122" y="152" width="12" height="34" rx="4" fill="#ffffff"/>` +
      `<rect x="92" y="182" width="72" height="11" rx="5.5" fill="#ffffff"/>`,
  },
  // Freeform / Creative Drawing: frosted white tile with colorful organic brush curves.
  drawing: {
    names: ["org.kde.krita", "org.inkscape.Inkscape", "gimp", "com.github.xournalpp.xournalpp"],
    tile: ["#ffffff", "#eef0f5"],
    art:
      `<path d="M58 170c0-54 34-94 74-94 24 0 38 14 38 32 0 22-20 34-44 34" fill="none" stroke="#ff6b2c" stroke-width="24" stroke-linecap="round"/>` +
      `<path d="M96 184c36 0 74-30 96-84" fill="none" stroke="#0a84ff" stroke-width="24" stroke-linecap="round"/>` +
      `<circle cx="176" cy="166" r="20" fill="#30c46c"/>`,
  },
  // Package Manager: emerald-teal tile with crisp isometric software box & arrow.
  packagemanager: {
    names: ["pamac-manager", "org.manjaro.pamac.manager", "octopi", "synaptic", "muon"],
    tile: ["#2ad1b2", "#0f9488"],
    art:
      `<path d="M128 54l68 34v76l-68 34-68-34V88z" fill="#ffffff" fill-opacity="0.22" stroke="#ffffff" stroke-width="8" stroke-linejoin="round"/>` +
      `<path d="M60 88l68 34 68-34M128 122v76" fill="none" stroke="#ffffff" stroke-width="8" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Virtual Machines & Containers: slate-indigo tile with stacked translucent compute cubes.
  virtualization: {
    names: ["virt-manager", "org.gnome.Boxes", "virtualbox", "podman-desktop"],
    tile: ["#5e76f2", "#3446a8"],
    art:
      `<rect x="54" y="54" width="66" height="66" rx="16" fill="#ffffff"/>` +
      `<rect x="136" y="54" width="66" height="66" rx="16" fill="#ffffff" fill-opacity="0.65"/>` +
      `<rect x="54" y="136" width="66" height="66" rx="16" fill="#ffffff" fill-opacity="0.65"/>` +
      `<rect x="136" y="136" width="66" height="66" rx="16" fill="#ffffff"/>`,
  },
  // Gaming / Game Launcher: deep cobalt-navy tile with crisp white wireless controller.
  gaming: {
    names: ["steam", "net.lutris.Lutris", "com.heroicgameslauncher.hgl", "org.libretro.RetroArch"],
    tile: ["#2c3e68", "#131b30"],
    art:
      `<path d="M74 96h108c20 0 34 22 30 48-3 22-14 34-26 34-10 0-16-8-24-18H94c-8 10-14 18-24 18-12 0-23-12-26-34-4-26 10-48 30-48z" fill="#ffffff"/>` +
      `<path d="M84 114v28M70 128h28" stroke="#1e2b4a" stroke-width="9" stroke-linecap="round"/>` +
      `<circle cx="174" cy="120" r="6" fill="#0a84ff"/>` +
      `<circle cx="186" cy="132" r="6" fill="#ff3b30"/>` +
      `<circle cx="162" cy="132" r="6" fill="#30c46c"/>` +
      `<circle cx="174" cy="144" r="6" fill="#ff9f0a"/>`,
  },
  // Audio Editor / Studio DAW: warm vermilion-amber tile with sculpted white waveform.
  audioeditor: {
    names: ["audacity", "ardour", "org.kde.kwave", "lmms"],
    tile: ["#ff6a33", "#d6293d"],
    art:
      `<path d="M58 134v-16a70 70 0 0 1 140 0v16" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round"/>` +
      `<rect x="46" y="128" width="28" height="58" rx="14" fill="#ffffff"/>` +
      `<rect x="182" y="128" width="28" height="58" rx="14" fill="#ffffff"/>` +
      `<path d="M86 154l12-26 12 44 14-54 14 60 12-40 12 22 8-6" fill="none" stroke="#ffe082" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // BitTorrent client: crisp oceanic teal-blue tile with paired upload/download chevrons.
  torrent: {
    names: ["com.transmissionbt.Transmission", "transmission-gtk", "transmission-qt", "org.qbittorrent.qBittorrent", "qbittorrent", "org.kde.ktorrent", "ktorrent", "deluge"],
    tile: ["#24c2d8", "#0a6fd4"],
    art:
      `<circle cx="128" cy="128" r="70" fill="#ffffff" fill-opacity="0.16"/>` +
      `<path d="M98 164V88" stroke="#ffffff" stroke-width="16" stroke-linecap="round"/>` +
      `<path d="M72 114l26-26 26 26" fill="none" stroke="#ffffff" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<path d="M158 92v76" stroke="#d4f6ff" stroke-width="16" stroke-linecap="round"/>` +
      `<path d="M132 142l26 26 26-26" fill="none" stroke="#d4f6ff" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Team & community chat (Discord / Slack / Element): luminous indigo tile with paired glass speech bubbles.
  chat: {
    names: ["discord", "com.discordapp.Discord", "slack", "element-desktop", "im.riot.Riot", "hexchat"],
    tile: ["#6e7dff", "#4246d4"],
    art:
      `<path d="M62 84h98a20 20 0 0 1 20 20v44a20 20 0 0 1-20 20h-54l-26 22v-22H62a20 20 0 0 1-20-20v-44a20 20 0 0 1 20-20z" fill="#ffffff"/>` +
      `<path d="M106 114h88a16 16 0 0 1 16 16v32a16 16 0 0 1-16 16h-10v16l-18-16h-60a16 16 0 0 1-16-16v-32a16 16 0 0 1 16-16z" fill="#c7d0ff" fill-opacity="0.72"/>` +
      `<circle cx="88" cy="126" r="8" fill="#4b52df"/>` +
      `<circle cx="114" cy="126" r="8" fill="#4b52df"/>` +
      `<circle cx="140" cy="126" r="8" fill="#4b52df"/>`,
  },
  // System Backup (macOS Time Machine style): rich emerald-teal tile with rewind dial and clock hands.
  backup: {
    names: ["timeshift", "deja-dup", "org.gnome.DejaDup", "vorta", "pika-backup", "org.kde.kup"],
    tile: ["#2fd18c", "#0f7f67"],
    art:
      `<path d="M128 58a70 70 0 1 1-64 42" fill="none" stroke="#ffffff" stroke-width="15" stroke-linecap="round"/>` +
      `<path d="M52 72l8 34 34-8" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<circle cx="128" cy="128" r="10" fill="#ffffff"/>` +
      `<path d="M128 88v40l28 18" fill="none" stroke="#ffffff" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Document & Flatbed Scanner (macOS Image Capture style): pearl-silver tile with sheet and glowing cyan scan beam.
  scanner: {
    names: ["org.kde.skanpage", "skanpage", "org.kde.skanlite", "simple-scan", "org.gnome.SimpleScan"],
    tile: ["#eef2f7", "#c6d0dc"],
    art:
      `<rect x="66" y="48" width="124" height="160" rx="14" fill="#ffffff" stroke="#b0bccb" stroke-width="4"/>` +
      `<rect x="86" y="72" width="66" height="10" rx="5" fill="#95a4b8"/>` +
      `<rect x="86" y="94" width="84" height="8" rx="4" fill="#c3cdd9"/>` +
      `<rect x="86" y="152" width="76" height="8" rx="4" fill="#c3cdd9"/>` +
      `<rect x="86" y="172" width="54" height="8" rx="4" fill="#c3cdd9"/>` +
      `<rect x="44" y="114" width="168" height="28" rx="14" fill="#00b4ff" fill-opacity="0.22"/>` +
      `<rect x="48" y="123" width="160" height="10" rx="5" fill="#0a84ff"/>`,
  },
  // Broadcast / Live Studio (OBS): obsidian-graphite tile with crimson live lens & studio aperture rings.
  broadcast: {
    names: ["com.obsproject.Studio", "obs"],
    tile: ["#3a3d45", "#1c1e24"],
    art:
      `<circle cx="128" cy="128" r="70" fill="none" stroke="#ffffff" stroke-opacity="0.16" stroke-width="12"/>` +
      `<circle cx="128" cy="128" r="46" fill="none" stroke="#ff453a" stroke-width="12"/>` +
      `<circle cx="128" cy="128" r="22" fill="#ff453a"/>` +
      `<circle cx="119" cy="119" r="6" fill="#ffffff" fill-opacity="0.72"/>`,
  },
  // Database Client (DBeaver / pgAdmin / SQLite Browser): deep cobalt-slate tile with sculpted white data cylinders.
  dbclient: {
    names: ["dbeaver", "org.dbeaver.DBeaver", "pgadmin4", "sqlitebrowser"],
    tile: ["#4e6794", "#283959"],
    art:
      `<ellipse cx="128" cy="78" rx="58" ry="20" fill="#ffffff"/>` +
      `<path d="M70 78v34c0 11 26 20 58 20s58-9 58-20V78" fill="none" stroke="#ffffff" stroke-width="12"/>` +
      `<path d="M70 112v34c0 11 26 20 58 20s58-9 58-20v-34" fill="none" stroke="#d5e2f7" stroke-width="12"/>` +
      `<path d="M70 146v32c0 11 26 20 58 20s58-9 58-20v-32" fill="none" stroke="#a6c1eb" stroke-width="12"/>`,
  },
  // Diff & Git Merge (Meld / KDiff3 / GitKraken): electric sapphire tile with clean merge branches and nodes.
  diffmerge: {
    names: ["org.gnome.Meld", "meld", "kdiff3", "gitkraken", "sublime_merge"],
    tile: ["#2e88ff", "#124bb8"],
    art:
      `<path d="M90 74v108" stroke="#ffffff" stroke-width="14" stroke-linecap="round"/>` +
      `<path d="M166 96c0 34-76 22-76 58" fill="none" stroke="#b9dcff" stroke-width="14" stroke-linecap="round"/>` +
      `<circle cx="90" cy="74" r="18" fill="#ffffff"/>` +
      `<circle cx="166" cy="96" r="18" fill="#b9dcff"/>` +
      `<circle cx="90" cy="182" r="18" fill="#ffffff"/>`,
  },
  // News & RSS Feed Reader: Apple News-inspired coral-crimson tile with crisp broadcast arcs.
  newsfeed: {
    names: ["org.kde.akregator", "akregator", "newsflash", "io.gitlab.news_flash.NewsFlash"],
    tile: ["#ff6b4a", "#e62e4d"],
    art:
      `<circle cx="80" cy="176" r="18" fill="#ffffff"/>` +
      `<path d="M68 122a66 66 0 0 1 66 66" fill="none" stroke="#ffffff" stroke-width="18" stroke-linecap="round"/>` +
      `<path d="M68 74a114 114 0 0 1 114 114" fill="none" stroke="#ffffff" stroke-opacity="0.88" stroke-width="18" stroke-linecap="round"/>`,
  },
  // VPN & Mesh Tunnel (Proton VPN / Mullvad / Tailscale): deep emerald-teal shield with keyhole lock.
  vpn: {
    names: ["protonvpn", "mullvad-vpn", "tailscale"],
    tile: ["#22c997", "#0c7c66"],
    art:
      `<path d="M128 52l64 24v46c0 44-27 72-64 86-37-14-64-42-64-86V76z" fill="#ffffff" fill-opacity="0.95"/>` +
      `<rect x="104" y="122" width="48" height="40" rx="10" fill="#0d856d"/>` +
      `<path d="M114 122v-12a14 14 0 0 1 28 0v12" fill="none" stroke="#0d856d" stroke-width="10" stroke-linecap="round"/>` +
      `<circle cx="128" cy="142" r="5.5" fill="#ffffff"/>`,
  },
  // FTP & SFTP Transfer (FileZilla / PuTTY): rich indigo-cobalt tile with opposing bidirectional transfer arrows.
  ftpClient: {
    names: ["filezilla", "org.filezillaproject.Filezilla", "putty"],
    tile: ["#5375ff", "#2a3fb8"],
    art:
      `<path d="M72 104h104M150 78l28 26-28 26" fill="none" stroke="#ffffff" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<path d="M184 156H80M106 130l-28 26 28 26" fill="none" stroke="#b9d1ff" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Markdown & Knowledge Base (Obsidian / Logseq / Typora / Apostrophe / Zettlr): deep amethyst tile with faceted crystal & M glyph.
  markdown: {
    names: ["obsidian", "logseq", "typora", "org.gnome.Apostrophe", "zettlr"],
    tile: ["#8b5cf6", "#4c1d95"],
    art:
      `<polygon points="128,48 184,96 164,196 92,196 72,96" fill="#ffffff" fill-opacity="0.16"/>` +
      `<path d="M80 166V90l48 48 48-48v76" fill="none" stroke="#ffffff" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // 3D Modeling & CAD (Blender / FreeCAD / OpenSCAD): warm amber-tangerine tile with isometric wireframe cube.
  cad3d: {
    names: ["blender", "org.blender.Blender", "org.freecad.FreeCAD", "freecad", "openscad"],
    tile: ["#ff9f33", "#e85d1a"],
    art:
      `<polygon points="128,54 192,90 128,126 64,90" fill="#ffffff" fill-opacity="0.96"/>` +
      `<polygon points="64,90 128,126 128,198 64,162" fill="#ffe1c4" fill-opacity="0.92"/>` +
      `<polygon points="192,90 128,126 128,198 192,162" fill="#ffbe85" fill-opacity="0.88"/>`,
  },
  // RAW Photo Developer (Darktable / RawTherapee): satin slate-obsidian tile with multi-blade iris diaphragm.
  photoRaw: {
    names: ["darktable", "org.darktable.Darktable", "rawtherapee", "com.rawtherapee.RawTherapee"],
    tile: ["#4a4d57", "#23252c"],
    art:
      `<circle cx="128" cy="128" r="70" fill="#17181d" stroke="#ffffff" stroke-opacity="0.22" stroke-width="6"/>` +
      `<path d="M128 64l34 52-34 12z" fill="#ff6b6b"/>` +
      `<path d="M184 96l-28 56-28-24z" fill="#ffd166"/>` +
      `<path d="M184 160l-62 4 6-36z" fill="#06d6a0"/>` +
      `<path d="M128 192l-34-52 34-12z" fill="#118ab2"/>` +
      `<path d="M72 160l28-56 28 24z" fill="#8338ec"/>` +
      `<path d="M72 96l62-4-6 36z" fill="#ff9f1c"/>` +
      `<circle cx="128" cy="128" r="22" fill="#23252c"/>`,
  },
  // API & Packet Inspector (Postman / Insomnia / Bruno / Wireshark): sunset-coral tile with precision signal scope & request pulse.
  apiClient: {
    names: ["postman", "insomnia", "bruno", "wireshark", "org.wireshark.Wireshark"],
    tile: ["#ff7d3b", "#d93d26"],
    art:
      `<rect x="56" y="68" width="144" height="120" rx="22" fill="#ffffff" fill-opacity="0.18"/>` +
      `<path d="M68 134h26l16-38 22 68 18-46 12 16h26" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Digital Color Meter / Picker (KColorChooser / GColor3 / Eyedropper): crisp aluminum tile with precision pipette & spectrum ring.
  colorMeter: {
    names: ["kcolorchooser", "org.kde.kcolorchooser", "gcolor3", "nl.hjdskes.gcolor3", "eyedropper"],
    tile: ["#f5f6fa", "#d6dae6"],
    art:
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#ff453a" stroke-width="14" stroke-dasharray="70 350" stroke-dashoffset="0"/>` +
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#ffcc00" stroke-width="14" stroke-dasharray="70 350" stroke-dashoffset="-70"/>` +
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#30d158" stroke-width="14" stroke-dasharray="70 350" stroke-dashoffset="-140"/>` +
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#0a84ff" stroke-width="14" stroke-dasharray="70 350" stroke-dashoffset="-210"/>` +
      `<circle cx="128" cy="128" r="66" fill="none" stroke="#bf5af2" stroke-width="14" stroke-dasharray="70 350" stroke-dashoffset="-280"/>` +
      `<circle cx="128" cy="128" r="32" fill="#ffffff" stroke="#8e94a4" stroke-width="5"/>` +
      `<circle cx="128" cy="128" r="14" fill="#0a84ff"/>`,
  },
  // Hex & Binary Editor (Okteta / GHex): dark midnight matrix tile with glowing cyan/mint byte blocks.
  hexEditor: {
    names: ["okteta", "org.kde.okteta", "ghex", "org.gnome.GHex"],
    tile: ["#243044", "#111824"],
    art:
      `<rect x="64" y="68" width="34" height="24" rx="6" fill="#38bdf8"/>` +
      `<rect x="111" y="68" width="34" height="24" rx="6" fill="#64748b"/>` +
      `<rect x="158" y="68" width="34" height="24" rx="6" fill="#34d399"/>` +
      `<rect x="64" y="112" width="34" height="24" rx="6" fill="#64748b"/>` +
      `<rect x="111" y="112" width="34" height="24" rx="6" fill="#38bdf8"/>` +
      `<rect x="158" y="112" width="34" height="24" rx="6" fill="#64748b"/>` +
      `<rect x="64" y="156" width="34" height="24" rx="6" fill="#34d399"/>` +
      `<rect x="111" y="156" width="34" height="24" rx="6" fill="#64748b"/>` +
      `<rect x="158" y="156" width="34" height="24" rx="6" fill="#38bdf8"/>`,
  },
  // Container Engine (Docker Desktop / Rancher / Lens / K9s): ocean-blue squircle with stacked shipping containers.
  containers: {
    names: ["docker-desktop", "rancher-desktop", "lens", "k9s"],
    tile: ["#2aa4ff", "#0064d2"],
    art:
      `<rect x="60" y="144" width="136" height="32" rx="14" fill="#ffffff" fill-opacity="0.96"/>` +
      `<rect x="74" y="106" width="30" height="28" rx="6" fill="#d9eeff"/>` +
      `<rect x="113" y="106" width="30" height="28" rx="6" fill="#ffffff"/>` +
      `<rect x="152" y="106" width="30" height="28" rx="6" fill="#d9eeff"/>` +
      `<rect x="94" y="70" width="30" height="28" rx="6" fill="#ffffff"/>` +
      `<rect x="133" y="70" width="30" height="28" rx="6" fill="#b8dcff"/>`,
  },
  // Local AI & LLM Studio (Ollama / LM Studio / Jan / Alpaca / Msty): deep indigo-violet squircle with luminous four-point star.
  aiStudio: {
    names: ["ollama", "lmstudio", "jan", "alpaca", "msty"],
    tile: ["#6d5efc", "#3b1d8c"],
    art:
      `<path d="M128 52c8 44 24 60 68 68-44 8-60 24-68 68-8-44-24-60-68-68 44-8 60-24 68-68z" fill="#ffffff"/>` +
      `<circle cx="176" cy="78" r="10" fill="#a5f3fc"/>` +
      `<circle cx="80" cy="176" r="7" fill="#f0abfc"/>`,
  },
  // Streaming Audio (Spotify / Cider): vibrant emerald squircle with three balanced acoustic wave arcs.
  musicStream: {
    names: ["spotify", "spotify-client", "spotify-launcher", "cider"],
    tile: ["#2ce06f", "#149c49"],
    art:
      `<path d="M68 100c36-14 84-10 120 8" fill="none" stroke="#ffffff" stroke-width="16" stroke-linecap="round"/>` +
      `<path d="M78 134c30-10 70-8 100 6" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round"/>` +
      `<path d="M90 166c24-8 54-6 78 5" fill="none" stroke="#ffffff" stroke-width="12" stroke-linecap="round"/>`,
  },
  // Music Production & Notation (MuseScore / Bitwig / REAPER): warm studio amber-coral tile with clean keyboard keys.
  musicStudio: {
    names: ["musescore", "mscore", "org.musescore.MuseScore", "bitwig-studio", "reaper"],
    tile: ["#ffb340", "#e65c2e"],
    art:
      `<rect x="60" y="68" width="136" height="120" rx="18" fill="#ffffff" fill-opacity="0.96"/>` +
      `<rect x="88" y="68" width="18" height="70" rx="5" fill="#2b2d34"/>` +
      `<rect x="119" y="68" width="18" height="70" rx="5" fill="#2b2d34"/>` +
      `<rect x="150" y="68" width="18" height="70" rx="5" fill="#2b2d34"/>` +
      `<line x1="97" y1="138" x2="97" y2="188" stroke="#d4d6de" stroke-width="3"/>` +
      `<line x1="128" y1="138" x2="128" y2="188" stroke="#d4d6de" stroke-width="3"/>` +
      `<line x1="159" y1="138" x2="159" y2="188" stroke="#d4d6de" stroke-width="3"/>`,
  },
  // LaTeX & Academic Typesetting (TeXstudio / LyX / Kile): crisp slate-teal squircle with geometric Sigma glyph.
  latexEditor: {
    names: ["texstudio", "lyx", "kile", "org.kde.kile"],
    tile: ["#2e5f70", "#17323d"],
    art:
      `<path d="M174 72H82l54 56-54 56h92" fill="none" stroke="#ffffff" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>`,
  },
  // Download Manager (KGet / Motrix / uGet): bright sky-azure squircle with bold downward arrow & tray.
  downloadManager: {
    names: ["kget", "org.kde.kget", "motrix", "uget-gtk"],
    tile: ["#3cc4ff", "#007aff"],
    art:
      `<path d="M128 62v84M92 114l36 36 36-36" fill="none" stroke="#ffffff" stroke-width="18" stroke-linecap="round" stroke-linejoin="round"/>` +
      `<path d="M68 168v12a12 12 0 0 0 12 12h96a12 12 0 0 0 12-12v-12" fill="none" stroke="#ffffff" stroke-width="14" stroke-linecap="round"/>`,
  },
};

/** Icons drawn before this file (assets/icons/), and the other names they
 *  answer to in the theme: KDE's own settings and file manager wear ours.
 *  Not "preferences-system" or "preferences-desktop": with either, every
 *  settings module's own icon (preferences-desktop-display, …) would be this
 *  one, since a name the theme lacks is cut down to one it has. */
export const adopted: Record<string, string[]> = {
  "org.ambrosia.files": ["system-file-manager", "org.kde.dolphin", "file-manager"],
  "org.ambrosia.settings": ["systemsettings", "org.kde.systemsettings"],
};

// ---------------------------------------------------------------------------
// Folders and documents: what a file dialog, another file manager and the
// Dock's Downloads stack show. The folder, the page, the song's tile and the
// Trash are the art Files and the Dock already draw (files/art/, shell/); what
// is here is what goes on them, and the names apps ask for them by.

const circle = (cx: number, cy: number, r: number) => `M${cx - r} ${cy}a${r} ${r} 0 1 0 ${2 * r} 0a${r} ${r} 0 1 0 ${-2 * r} 0z`;
const box = (x: number, y: number, w: number, h: number, r: number) =>
  `M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}` +
  `h${2 * r - w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - h}a${r} ${r} 0 0 1 ${r} ${-r}z`;

/** A folder's outline on the 24 grid. */
const folderLine = "M3 7.5a2 2 0 0 1 2-2h4l2 2h8a2 2 0 0 1 2 2V17a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z";

/** Line glyphs on a 24 grid, drawn 1.5 wide with round ends: the ones Files'
 *  sidebar draws (files/qml/glyphs.js) and a few more in the same hand. A
 *  special folder wears its glyph pressed into its front; at a sidebar's size
 *  the glyph alone is its icon, as in a Mac's sidebar. */
export const glyphs = {
  folder: folderLine,
  home: "M3.5 11.2L12 4l8.5 7.2M6 9.2V19a1 1 0 0 0 1 1h3.4v-5.2h3.2V20H17a1 1 0 0 0 1-1V9.2",
  desktop: box(3, 4.5, 18, 15, 2.5) + "M3 15h18",
  documents: "M6.5 3.5h7l4.5 4.5v11a1.5 1.5 0 0 1-1.5 1.5h-10A1.5 1.5 0 0 1 5 19V5a1.5 1.5 0 0 1 1.5-1.5zM13.5 3.5V8H18",
  downloads: circle(12, 12, 8.75) + "M12 7.2v9.2M8.4 12.9l3.6 3.6 3.6-3.6",
  pictures: box(3, 5, 18, 14, 2.5) + circle(8.3, 9.8, 1.5) + "M3.6 16.4l4.6-4.2 3.5 3.1 2.9-2.6 5.8 5.2",
  music: "M9 17.6V6.4l10-2.1v11.2" + circle(6.75, 17.6, 2.25) + circle(16.75, 15.5, 2.25),
  videos: box(3, 5, 18, 14, 2.5) + "M7.5 5v14M16.5 5v14M3 9.7h4.5M3 14.3h4.5M16.5 9.7H21M16.5 14.3H21",
  public: circle(12, 8.3, 3.3) + "M5.2 19.6c.7-3.5 3.3-5.5 6.8-5.5s6.1 2 6.8 5.5",
  network: circle(12, 12, 8.5) + "M3.5 12h17M12 3.5c2.4 2.5 3.5 5.5 3.5 8.5s-1.1 6-3.5 8.5c-2.4-2.5-3.5-5.5-3.5-8.5s1.1-6 3.5-8.5z",
  trash: "M4.5 6.5h15M9.5 6.5V4.8a1 1 0 0 1 1-1h3a1 1 0 0 1 1 1v1.7M6.3 6.5l.9 12.6a1.6 1.6 0 0 0 1.6 1.4h6.4a1.6 1.6 0 0 0 1.6-1.4l.9-12.6M10 10v7M14 10v7",
  recent: circle(12, 12, 8.75) + "M12 7v5.2l3.4 2.1",
  cloud: "M7.2 17.8h10a3.6 3.6 0 0 0 .5-7.1 5.2 5.2 0 0 0-10-1.4A4.2 4.2 0 0 0 7.2 17.8z",
  developer: "M8.8 8.2L4.5 12l4.3 3.8M15.2 8.2L19.5 12l-4.3 3.8M13.2 6.8l-2.4 10.4",
  applications: box(4.5, 4.5, 6.2, 6.2, 1.4) + box(13.3, 4.5, 6.2, 6.2, 1.4) + box(4.5, 13.3, 6.2, 6.2, 1.4) + box(13.3, 13.3, 6.2, 6.2, 1.4),
  templates: box(4.5, 4.5, 15, 15, 2) + "M4.5 9.5h15M10 9.5v10",
  favorites: "M12 4.4l2.3 4.7 5.2.8-3.8 3.6.9 5.2L12 16.2l-4.6 2.5.9-5.2-3.8-3.6 5.2-.8z",
  locked: box(6, 10.6, 12, 8.8, 2) + "M8.5 10.6V8.2a3.5 3.5 0 0 1 7 0v2.4",
  library: "M12 6.5c-2-1.4-4.8-1.6-7.5-.7v11.7c2.7-.9 5.5-.7 7.5.7m0-11.7c2-1.4 4.8-1.6 7.5-.7v11.7c-2.7-.9-5.5-.7-7.5.7m0-11.7v11.7",
  folderNew: folderLine + "M12 10.4v5.6M9.2 13.2h5.6",
  folderSync: folderLine + "M9.3 12.5a2.8 2.8 0 0 1 5-1.1M14.7 13.9a2.8 2.8 0 0 1-5 1.1M14.6 9.6v1.9h-1.9M9.4 16.8v-1.9h1.9",
  folderStash: folderLine + "M12 10.2v5.4M9.8 13.4l2.2 2.2 2.2-2.2",
  appTerminal: box(3.2, 4.5, 17.6, 15, 2.5) + "M7.2 9.5l3 2.5-3 2.5M12.2 14.5h4.2",
  appEditor: "M6 3.5h8.2l3.8 3.8v11.7a1.5 1.5 0 0 1-1.5 1.5H6A1.5 1.5 0 0 1 4.5 19V5A1.5 1.5 0 0 1 6 3.5zM14 3.5V7.5H18M8 11.5h8M8 15h5.5",
  appFiles: box(3.2, 4.5, 17.6, 15, 2.5) + "M9.2 4.5v15M5.5 8.5h1.6M5.5 11.8h1.6",
  appMail: box(3.2, 5.2, 17.6, 13.6, 2.2) + "M4.2 6.8L12 12.6l7.8-5.8",
  appNotes: box(4.5, 3.5, 15, 17, 2.2) + "M4.5 8h15M8 12h8M8 15.5h5.5",
  appVideo: box(3.2, 5, 17.6, 14, 2.5) + "M10.2 9.2l5.2 2.8-5.2 2.8z",
  appFeed: circle(6.6, 17.4, 1.4) + "M5.2 11.2a7.6 7.6 0 0 1 7.6 7.6M5.2 6a12.8 12.8 0 0 1 12.8 12.8",
  appTransfer: "M8.5 5v14M5.2 15.6L8.5 19l3.3-3.4M15.5 19V5M12.2 8.4L15.5 5l3.3 3.4",
  appVm: box(3.2, 4.5, 13.6, 10.5, 2) + "M16.8 9.2h2a2 2 0 0 1 2 2v6.3a2 2 0 0 1-2 2H9.2a2 2 0 0 1-2-2v-2.5",
  devDrive: box(3.5, 6.2, 17, 11.6, 2.2) + "M3.5 14h17M16.8 15.9h1",
  devDriveLock: box(3.5, 6.2, 17, 11.6, 2.2) + "M3.5 14h17M10 10.6v-1.2a2 2 0 0 1 4 0v1.2M9.5 10.6h5v2.2h-5z",
  devUsb: box(7.2, 8.2, 9.6, 11.8, 2) + "M9 8.2V4.2h6v4M11 6h.2M13 6h.2",
  devOptical: circle(12, 12, 8.5) + circle(12, 12, 2.4),
  devSdCard: "M6.5 4h7.5l3.5 3.5V19a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 5.5 19V5.5A1.5 1.5 0 0 1 6.5 4zM9 7v3M11.8 7v3M14.5 8.5V10",
  devHeadphones: "M4.5 14.5V12a7.5 7.5 0 0 1 15 0v2.5M4.5 14a2 2 0 0 1 2-2h1v6h-1a2 2 0 0 1-2-2zM19.5 14a2 2 0 0 0-2-2h-1v6h1a2 2 0 0 0 2-2z",
  devSpeaker: "M4.5 9.5h3.8l4.7-4v13l-4.7-4H4.5zM16.2 8.8a4.5 4.5 0 0 1 0 6.4M18.6 6.4a7.8 7.8 0 0 1 0 11.2",
  devMic: box(9, 3.8, 6, 10.2, 3) + "M6.2 11.5a5.8 5.8 0 0 0 11.6 0M12 17.3V20.5M9 20.5h6",
  devAudioCard: box(3.5, 5.8, 17, 12.4, 2) + circle(8.5, 12, 2.4) + "M14 9.5h3.5M14 12h3.5M14 14.5h2",
  devCamera: box(3.2, 6.8, 17.6, 12.2, 2.2) + "M8.2 6.8l1.2-2.2h5.2l1.2 2.2" + circle(12, 12.9, 3.2),
  devWebcam: circle(12, 10.5, 6.2) + circle(12, 10.5, 2.2) + "M7.5 19.5h9M10 16.5l-1 3M14 16.5l1 3",
  devLaptop: box(4.5, 5.2, 15, 10.6, 1.8) + "M2.5 18.2h19",
  devDisplay: box(3.2, 4.5, 17.6, 12, 2) + "M9.5 16.5v3M14.5 16.5v3M7.5 19.5h9",
  devBrightness: circle(12, 12, 4.2) + "M12 3.5v2.2M12 18.3v2.2M3.5 12h2.2M18.3 12h2.2M6 6l1.6 1.6M16.4 16.4L18 18M18 6l-1.6 1.6M7.6 16.4L6 18",
  devPrinter: "M7 8.5V4.5h10v4M5.5 8.5h13a2 2 0 0 1 2 2v4.5a1.5 1.5 0 0 1-1.5 1.5H17v-3H7v3H5a1.5 1.5 0 0 1-1.5-1.5v-4.5a2 2 0 0 1 2-2zM7 14h10v5.5H7z",
  devPhone: box(7, 3.2, 10, 17.6, 2.2) + "M10.5 17.6h3",
  devTablet: box(4.8, 3.2, 14.4, 17.6, 2.2) + "M10.8 17.6h2.4",
  devDrawTablet: box(3.2, 5.5, 17.6, 13, 2) + "M7 5.5v13M13 13.5l4.8-4.8",
  devServer: box(4.2, 4, 15.6, 6.8, 1.6) + box(4.2, 13.2, 15.6, 6.8, 1.6) + "M7.2 7.4h.5M7.2 16.6h.5",
  devModem: box(3.5, 13, 17, 6.2, 1.8) + "M8.5 13V8.5M15.5 13V8.5M6.5 6.8a3.2 3.2 0 0 1 4 0M13.5 6.8a3.2 3.2 0 0 1 4 0M7.2 16.1h.5M10.2 16.1h.5",
} as const;
export type Glyph = keyof typeof glyphs;

/** The same folder as one filled shape, for the name ending -symbolic: GTK
 *  fills every path of a symbolic icon, so a stroked line would come out a
 *  blob there. */
export const folderSymbol =
  "M2.25 7.5a2.75 2.75 0 0 1 2.75-2.75h4a.75.75 0 0 1 .53.22l1.78 1.78H19a2.75 2.75 0 0 1 2.75 2.75V17a2.75 2.75 0 0 1-2.75 2.75H5A2.75 2.75 0 0 1 2.25 17z" +
  "M3.75 7.5V17A1.25 1.25 0 0 0 5 18.25h14A1.25 1.25 0 0 0 20.25 17V9.5A1.25 1.25 0 0 0 19 8.25h-8a.75.75 0 0 1-.53-.22L8.69 6.25H5A1.25 1.25 0 0 0 3.75 7.5z";

/** Folders. The first name is the file; `glyph` is pressed into the folder's
 *  front, and is the whole icon under 32 px. Names as KIO's places and
 *  Breeze's folders have them (read 2026-11-18); any other folder-… name ends
 *  at the plain folder (see `kdeFinds` in tools/gen/lookup.ts). */
export const places: { names: string[]; glyph?: Glyph }[] = [
  { names: ["folder", "inode-directory"] },
  { names: ["user-home", "folder-home"], glyph: "home" },
  { names: ["user-desktop", "folder-desktop"], glyph: "desktop" },
  { names: ["folder-documents", "folder-text", "folder-txt"], glyph: "documents" },
  { names: ["folder-downloads", "folder-download"], glyph: "downloads" },
  { names: ["folder-pictures", "folder-picture", "folder-images", "folder-image"], glyph: "pictures" },
  { names: ["folder-music", "folder-sound"], glyph: "music" },
  { names: ["folder-videos", "folder-video"], glyph: "videos" },
  { names: ["folder-public", "folder-publicshare"], glyph: "public" },
  { names: ["folder-network", "folder-remote", "network-workgroup"], glyph: "network" },
  { names: ["folder-cloud"], glyph: "cloud" },
  { names: ["folder-development", "folder-git"], glyph: "developer" },
  { names: ["folder-applications"], glyph: "applications" },
  { names: ["folder-templates"], glyph: "templates" },
  { names: ["folder-favorites", "folder-bookmark", "folder-important"], glyph: "favorites" },
  { names: ["folder-locked", "folder-private"], glyph: "locked" },
  { names: ["folder-books", "folder-library"], glyph: "library" },
  { names: ["folder-recent"], glyph: "recent" },
];

/** A folder given a color (Dolphin's shortcut menu offers a row of them), as
 *  "folder-<name>": the folder with its blues moved to that hue. Files' tag
 *  colors where it has the color (files/src/main.cpp), a Mac's for the rest
 *  (read off its screen and taken to sRGB). */
export const folderTints: Record<string, string> = {
  red: "#ef5651",
  orange: "#f39e41",
  yellow: "#f5ca1b",
  green: "#68d166",
  cyan: "#43ccdd",
  blue: "#3a94fa",
  violet: "#cb45e7",
  magenta: "#f15da8",
  brown: "#b4946d",
  grey: "#a2a2a7",
  black: "#606065",
};

/** The Trash as the Dock draws it (shell/trash-*.svg), under the names a
 *  file manager asks for; under 32 px, the line bin. */
export const trash = { "user-trash": "trash-empty", "user-trash-full": "trash-full" } as const;

/** Breeze's one-color icons whose names begin "folder-": a theme that has
 *  "folder" answers for every folder-… name it lacks before Breeze is asked,
 *  so these would all turn into the plain folder (a New Folder button with no
 *  plus). They're drawn here instead, as lines at every size. */
export const folderActions: { names: string[]; glyph: Glyph }[] = [
  { names: ["folder-new", "folder-add"], glyph: "folderNew" },
  { names: ["folder-open-recent"], glyph: "recent" },
  { names: ["folder-sync"], glyph: "folderSync" },
  { names: ["folder-stash"], glyph: "folderStash" },
  { names: ["folder-edit-sign-encrypt", "folder-edit-sign-decrypted"], glyph: "folder" },
];

/** Monochrome -symbolic app icons in Breeze whose base names are colored app
 *  tiles here: without explicit -symbolic glyphs, KIconLoader falls back to
 *  our colored app tile before checking Breeze's symbolic icon. */
export const symbolicApps: { names: string[]; glyph: Glyph }[] = [
  { names: ["utilities-terminal-symbolic"], glyph: "appTerminal" },
  { names: ["kate-symbolic"], glyph: "appEditor" },
  { names: ["system-file-manager-symbolic"], glyph: "appFiles" },
  { names: ["kmail-symbolic"], glyph: "appMail" },
  { names: ["knotes-symbolic"], glyph: "appNotes" },
  { names: ["elisa-symbolic"], glyph: "music" },
  { names: ["vlc-symbolic"], glyph: "appVideo" },
  { names: ["graphics-viewer-document-symbolic"], glyph: "pictures" },
  { names: ["accessories-dictionary-symbolic"], glyph: "library" },
  { names: ["akregator-symbolic"], glyph: "appFeed" },
  { names: ["kget-symbolic"], glyph: "downloads" },
  { names: ["ktorrent-symbolic"], glyph: "appTransfer" },
  { names: ["virt-manager-symbolic"], glyph: "appVm" },
];

/** Monochrome -symbolic device icons in Breeze whose base names are colored
 *  aluminum icons in devices/scalable & devices/small: emit explicit
 *  ColorScheme-Text glyphs so toolbars, OSDs and sidebars stay monochrome. */
export const symbolicDevices: { names: string[]; glyph: Glyph }[] = [
  { names: ["drive-harddisk-symbolic", "drive-harddisk-root-symbolic", "drive-harddisk-system-symbolic", "drive-harddisk-ieee1394-symbolic", "drive-multidisk-symbolic", "drive-partition-symbolic"], glyph: "devDrive" },
  { names: ["drive-harddisk-encrypted-symbolic"], glyph: "devDriveLock" },
  { names: ["drive-harddisk-usb-symbolic", "drive-removable-media-symbolic", "drive-removable-media-usb-symbolic", "drive-removable-media-usb-pendrive-symbolic"], glyph: "devUsb" },
  { names: ["drive-optical-symbolic", "media-optical-symbolic", "media-optical-audio-symbolic", "media-optical-bd-symbolic", "media-optical-cd-audio-symbolic", "media-optical-data-symbolic", "media-optical-dvd-symbolic", "media-optical-mixed-cd-symbolic", "media-optical-recordable-symbolic", "media-optical-video-symbolic"], glyph: "devOptical" },
  { names: ["media-flash-symbolic", "media-flash-memory-stick-symbolic", "media-flash-sd-mmc-symbolic"], glyph: "devSdCard" },
  { names: ["audio-headphones-symbolic", "audio-headset-symbolic"], glyph: "devHeadphones" },
  { names: ["audio-speakers-symbolic"], glyph: "devSpeaker" },
  { names: ["audio-input-microphone-symbolic"], glyph: "devMic" },
  { names: ["audio-card-symbolic"], glyph: "devAudioCard" },
  { names: ["camera-photo-symbolic"], glyph: "devCamera" },
  { names: ["camera-web-symbolic"], glyph: "devWebcam" },
  { names: ["computer-laptop-symbolic"], glyph: "devLaptop" },
  { names: ["video-display-symbolic"], glyph: "devDisplay" },
  { names: ["video-display-brightness-symbolic"], glyph: "devBrightness" },
  { names: ["cupsprinter-symbolic", "printer-network-symbolic"], glyph: "devPrinter" },
  { names: ["phone-symbolic", "phone-apple-iphone-symbolic", "phone-battery-symbolic", "smartphone-symbolic", "multimedia-player-symbolic", "multimedia-player-apple-ipod-touch-symbolic", "multimedia-player-ipod-mini-blue-symbolic"], glyph: "devPhone" },
  { names: ["tablet-symbolic"], glyph: "devTablet" },
  { names: ["input-tablet-symbolic"], glyph: "devDrawTablet" },
  { names: ["network-server-symbolic", "network-server-database-symbolic"], glyph: "devServer" },
  { names: ["network-workgroup-symbolic"], glyph: "network" },
  { names: ["network-modem-symbolic"], glyph: "devModem" },
];

const line = (d: string, color: string, width: number) => `<path d="${d}" fill="none" stroke="${color}" stroke-width="${width}" ${round}/>`;
const P = "#c8c8cc"; // what's written on a page
const pdfRed = "#ff453a";
const sheetGreen = "#30b158";
const slideOrange = "#ff9f0a";

export type FileKind = {
  /** What it's drawn on: Files' page (files/art/document.svg), or the song's
   *  tile (audio.svg) with or without its notes. */
  on: "page" | "tile" | "song";
  /** The mark, on the page's or the tile's 128 grid, and on the 16 grid of
   *  what is used under 32 px: the small page (document-small.svg), or for a
   *  tile `smallTile`, with an edge that holds on white. */
  art: string;
  small?: string;
  /** Every name is spelled out. Never a bare "text-x-generic", "image-x-generic"
   *  and so on: KDE ends every text-… name a theme lacks at that one before it
   *  asks the next theme, so Breeze's text-field or audio-volume-high would
   *  become a page (a test holds this). */
  names: string[];
};

/** A tile under 32 px, on a 16 grid. */
export const smallTile = `<rect x="1.8" y="1.8" width="12.4" height="12.4" rx="2.4" fill="#f2f2f2" stroke="#b4b4b4" stroke-width="0.6"/>`;
const smallMark = "#a4a4aa";

/** Kinds of file, as a page with a mark on it. A picture is its own icon
 *  wherever there are previews; these show where there are none. */
export const fileKinds: Record<string, FileKind> = {
  // Nothing known about it: the bare page.
  blank: {
    on: "page",
    art: "",
    small: "",
    names: ["unknown", "application-octet-stream", "application-x-zerosize"],
  },
  // A font: its capital and small letter.
  font: {
    on: "page",
    art: line("M37 98L51.5 60h4L70 98M42.5 84h22", "#8e8e93", 5.5) + line("M91 79v19M91 88.5a8.5 8.5 0 1 0-17 0a8.5 8.5 0 1 0 17 0", "#8e8e93", 5),
    small: line("M4.9 12.2L7 6.6l2.1 5.6M5.6 10.4h2.8M11.6 9.6v2.6M11.6 10.9a1.3 1.3 0 1 0-2.6 0a1.3 1.3 0 1 0 2.6 0", smallMark, 0.8),
    names: [
      "font-x-generic", "font-ttf", "font-otf", "font-collection", "font-woff", "font-woff2", "application-x-font-ttf", "application-x-font-otf",
      "application-x-font-type1", "application-x-font-afm", "application-x-font-ttx", "application-vnd.ms-opentype", "fonts-package",
    ],
  },
  // Writing.
  text: {
    on: "page",
    art: [52, 63, 74, 85, 96].map((y, i) => line(`M36 ${y}h${i === 4 ? 34 : 56}`, P, 4)).join(""),
    small: line("M5 6.6h6M5 8.4h6M5 10.2h6M5 12h4", "#c6c6c6", 0.6),
    names: [
      "text-plain", "text-x-plain", "text-markdown", "text-x-markdown", "text-x-readme", "text-x-log", "text-x-authors",
      "text-x-copying", "text-x-changelog", "text-x-credits", "text-x-install", "text-x-nfo", "text-rtf", "text-richtext",
      "text-enriched", "application-rtf", "x-office-document", "application-msword", "application-vnd.ms-word",
      "application-vnd.openxmlformats-officedocument.wordprocessingml.document", "application-vnd.oasis.opendocument.text",
      "application-x-abiword",
    ],
  },
  // Something written for a machine: </>.
  code: {
    on: "page",
    art: line("M53 60L38 75l15 15M75 60l15 15-15 15M69 54L59 96", "#a4a4aa", 5),
    small: line("M6.9 7.7L5.2 9.4l1.7 1.7M9.1 7.7l1.7 1.7-1.7 1.7", "#9a9aa0", 0.8),
    names: [
      "text-x-script", "text-x-python", "text-x-python2", "text-x-python3", "text-x-csrc", "text-x-chdr", "text-x-c++src",
      "text-x-c++hdr", "text-x-objcsrc", "text-x-java", "text-x-java-source", "text-javascript", "text-x-javascript",
      "application-javascript", "application-x-javascript", "application-json", "application-xml", "text-xml", "text-html",
      "application-xhtml+xml", "text-css", "text-x-scss", "text-x-sass", "text-rust", "text-x-rust", "text-x-go", "text-x-lua",
      "text-x-qml", "text-x-cmake", "text-x-makefile", "text-x-shellscript", "application-x-shellscript", "application-x-perl",
      "application-x-php", "application-x-ruby", "text-x-kotlin", "text-csharp", "text-x-csharp", "text-x-sql", "application-sql",
      "application-toml", "application-x-yaml", "text-x-patch", "text-x-tex", "text-x-haskell", "text-x-scala",
      // As file(1) names them, which is what the Dock's stack asks by.
      "text-x-script.python", "text-x-c", "text-x-c++", "text-x-perl", "text-x-ruby", "text-x-php", "text-x-diff",
    ],
  },
  // A red label with its three letters, drawn as strokes so no font is needed.
  pdf: {
    on: "page",
    art:
      [50, 61, 72].map((y) => line(`M36 ${y}h56`, P, 4)).join("") +
      `<rect x="33" y="82" width="62" height="25" rx="6" fill="${pdfRed}"/>` +
      line("M45 101V88h4.4a3.9 3.9 0 0 1 0 7.8H45M59.5 88v13h2.6a6.5 6.5 0 0 0 0-13zM76 101V88h8M76 94.6h6", white, 3),
    small: line("M5 6.2h6M5 7.8h6", "#c6c6c6", 0.6) + `<rect x="4.6" y="9.1" width="6.8" height="3.7" rx="0.9" fill="${pdfRed}"/>`,
    names: ["application-pdf", "application-x-pdf", "gnome-mime-application-pdf"],
  },
  // A picture: sky, sun and hills, as on the picture viewer's icon.
  image: {
    on: "page",
    art:
      `<rect x="34" y="52" width="60" height="46" rx="5" fill="#a8dcff"/>` +
      `<circle cx="80" cy="65" r="5.5" fill="#ffd042"/>` +
      `<path d="M34 93V86l13-15q3-3.4 6 0l12 14 6-6.5q3-3 6 0l11 14.5a5 5 0 0 1-5 5H39a5 5 0 0 1-5-5z" fill="#3f9a63"/>`,
    small:
      `<rect x="4.8" y="6.9" width="6.4" height="5.2" rx="0.7" fill="#a8dcff"/>` +
      `<path d="M4.8 11.4v-0.8l2-2.2 1.7 1.9 1-1 1.7 1.9v0.2a0.7 0.7 0 0 1-0.7 0.7H5.5a0.7 0.7 0 0 1-0.7-0.7z" fill="#3f9a63"/>`,
    names: [
      "image-png", "image-jpeg", "image-gif", "image-bmp", "image-tiff", "image-webp", "image-svg+xml",
      "image-svg+xml-compressed", "image-x-icon", "image-vnd.microsoft.icon", "image-heif", "image-heic", "image-avif",
      "image-jxl", "image-jpeg2000", "image-x-xcf", "image-x-psd", "image-vnd.adobe.photoshop", "image-x-tga",
      "image-x-portable-pixmap", "image-x-portable-bitmap", "image-x-portable-graymap", "image-x-adobe-dng",
      "image-x-canon-cr2", "image-x-nikon-nef", "image-x-sony-arw",
    ],
  },
  // A song without a cover: Files' tile, as it is.
  audio: {
    on: "song",
    art: "",
    small:
      line("M6.5 10.5V5.4l4.1-0.9v5.2", smallMark, 0.8) +
      `<circle cx="5.5" cy="10.5" r="1.1" fill="${smallMark}"/><circle cx="9.6" cy="9.7" r="1.1" fill="${smallMark}"/>`,
    names: [
      "audio-mpeg", "audio-mp3", "audio-mp2", "audio-mp4", "audio-x-m4a", "audio-aac", "audio-flac", "audio-x-flac",
      "audio-ogg", "audio-x-vorbis+ogg", "audio-x-opus+ogg", "audio-x-flac+ogg", "audio-x-wav", "audio-vnd.wave",
      "audio-x-aiff", "audio-midi", "audio-x-ms-wma", "audio-webm", "audio-ac3", "audio-x-mpeg",
    ],
  },
  // A film without a frame to show: the same tile with a play mark.
  video: {
    on: "tile",
    art: `<path d="M53 46L88 64 53 82z" fill="#cdcdcd" stroke="#cdcdcd" stroke-width="8" stroke-linejoin="round"/>`,
    small: `<path d="M6.6 5.7L10.6 8 6.6 10.3z" fill="${smallMark}" stroke="${smallMark}" stroke-width="0.8" stroke-linejoin="round"/>`,
    names: [
      "video-mp4", "video-x-matroska", "video-webm", "video-quicktime", "video-x-msvideo", "video-mpeg", "video-x-flv",
      "video-x-ms-wmv", "video-x-wmv", "video-ogg", "video-x-theora+ogg", "video-x-ogm+ogg", "video-mp2t", "video-3gpp",
      "video-x-m4v",
    ],
  },
  // Things packed into one: a zip down the page.
  archive: {
    on: "page",
    art:
      Array.from({ length: 6 }, (_, i) => {
        const y = 12 + i * 10;
        return `<rect x="56" y="${y}" width="9" height="5" rx="1.5" fill="${P}"/><rect x="64" y="${y + 5}" width="9" height="5" rx="1.5" fill="${P}"/>`;
      }).join("") +
      `<rect x="54.5" y="74" width="20" height="24" rx="5" fill="none" stroke="#b4b4ba" stroke-width="4"/>` +
      `<rect x="60.5" y="84" width="8" height="8" rx="2" fill="#b4b4ba"/>`,
    small: `<path d="M8 1.9v6.2" fill="none" stroke="#b4b4ba" stroke-width="1.5" stroke-dasharray="0.9 0.9"/><rect x="6.9" y="8.9" width="2.2" height="3" rx="0.6" fill="none" stroke="#a9a9af" stroke-width="0.7"/>`,
    names: [
      "package-x-generic", "application-zip", "application-x-zip", "application-x-tar", "application-x-compressed-tar",
      "application-gzip", "application-x-gzip", "application-x-bzip", "application-x-bzip2",
      "application-x-bzip-compressed-tar", "application-x-bzip2-compressed-tar", "application-x-xz",
      "application-x-xz-compressed-tar", "application-zstd", "application-x-zstd-compressed-tar",
      "application-x-lzma-compressed-tar", "application-x-7z-compressed", "application-x-rar", "application-vnd.rar",
      "application-x-archive", "application-x-cpio", "application-x-tarz", "application-x-compress", "application-x-lha",
      "application-x-ar",
    ],
  },
  // Rows and columns.
  spreadsheet: {
    on: "page",
    art:
      `<path d="M38 52h52a4 4 0 0 1 4 4v9H34v-9a4 4 0 0 1 4-4z" fill="${sheetGreen}"/>` +
      line(box(34, 52, 60, 48, 4) + "M34 65h60M34 76h60M34 88h60M54 65v35M74 65v35", sheetGreen, 3),
    small:
      `<path d="M5.3 6.7h5.4a0.5 0.5 0 0 1 0.5 0.5v1.1H4.8V7.2a0.5 0.5 0 0 1 0.5-0.5z" fill="${sheetGreen}"/>` +
      line("M4.8 8.3h6.4M4.8 10.3h6.4M8 8.3v4.1" + box(4.8, 6.7, 6.4, 5.7, 0.5), sheetGreen, 0.6),
    names: [
      "x-office-spreadsheet", "application-vnd.ms-excel", "application-vnd.openxmlformats-officedocument.spreadsheetml.sheet",
      "application-vnd.oasis.opendocument.spreadsheet", "text-csv", "text-tab-separated-values", "application-x-gnumeric",
    ],
  },
  // A slide on its stand.
  presentation: {
    on: "page",
    art:
      `<rect x="34" y="52" width="60" height="38" rx="5" fill="${slideOrange}"/>` +
      line("M46 80V70M56 80V62M66 80V72", white, 5) +
      line("M64 90v12M52 104h24", slideOrange, 4),
    small: `<rect x="4.8" y="6.9" width="6.4" height="4.2" rx="0.7" fill="${slideOrange}"/>` + line("M8 11.1v1.4M6.6 12.6h2.8", slideOrange, 0.6),
    names: [
      "x-office-presentation", "application-vnd.ms-powerpoint",
      "application-vnd.openxmlformats-officedocument.presentationml.presentation",
      "application-vnd.oasis.opendocument.presentation",
    ],
  },
  // Disk images (.dmg, .iso, .img): macOS silver drive emblem on a page.
  diskImage: {
    on: "page",
    art:
      `<rect x="34" y="48" width="60" height="52" rx="8" fill="#d8d8de" stroke="#a6a6ae" stroke-width="2.5"/>` +
      `<rect x="40" y="54" width="48" height="30" rx="4" fill="#f5f5f7"/>` +
      `<circle cx="64" cy="69" r="9.5" fill="none" stroke="#8e8e94" stroke-width="3.2"/>` +
      `<circle cx="64" cy="69" r="3" fill="#8e8e94"/>` +
      `<rect x="44" y="90" width="24" height="4" rx="2" fill="#9a9aa2"/>` +
      `<circle cx="80" cy="92" r="2.2" fill="#30b158"/>`,
    small:
      `<rect x="4.5" y="6.6" width="7" height="5.6" rx="1" fill="#d4d4da" stroke="#96969e" stroke-width="0.6"/>` +
      `<circle cx="8" cy="9.2" r="1.4" fill="none" stroke="#84848c" stroke-width="0.6"/>`,
    names: [
      "application-x-cd-image", "application-x-raw-disk-image", "application-x-apple-diskimage",
      "application-vnd.efi.img", "application-vnd.efi.iso", "application-x-iso9660-image",
      "application-x-qemu-disk", "application-x-vmdk-disk", "application-x-vhd-disk",
    ],
  },
  // Unix executables & AppImages: macOS dark charcoal console tile with green >_ glyph.
  executable: {
    on: "tile",
    art:
      `<rect x="8" y="8" width="112" height="112" rx="12" fill="#232428"/>` +
      `<rect x="8.5" y="8.5" width="111" height="111" rx="11.5" fill="none" stroke="#54565e" stroke-width="1.2"/>` +
      line("M35 50L55 64L35 78M62 78H88", "#45d16d", 7.5),
    small:
      `<rect x="1.8" y="1.8" width="12.4" height="12.4" rx="2.4" fill="#232428" stroke="#54565e" stroke-width="0.6"/>` +
      line("M4.6 6.0L7.1 8.0L4.6 10.0M8.2 10.0H11.2", "#45d16d", 1.05),
    names: [
      "application-x-executable", "application-x-sharedlib", "application-x-object",
      "application-x-elf", "application-x-pie-executable", "application-x-ms-dos-executable",
      "application-vnd.appimage",
    ],
  },
  // iCalendar events & reminders (.ics): red header calendar card on a page.
  calendar: {
    on: "page",
    art:
      `<rect x="34" y="50" width="60" height="50" rx="6" fill="#ffffff" stroke="#d1d1d6" stroke-width="2.5"/>` +
      `<path d="M40 50h48a6 6 0 0 1 6 6v9H34v-9a6 6 0 0 1 6-6z" fill="${pdfRed}"/>` +
      [75, 89].flatMap((y) => [47, 64, 81].map((x) => `<circle cx="${x}" cy="${y}" r="3.5" fill="#8e8e93"/>`)).join(""),
    small:
      `<rect x="4.8" y="6.8" width="6.4" height="5.5" rx="0.8" fill="#ffffff" stroke="#c0c0c6" stroke-width="0.5"/>` +
      `<path d="M5.4 6.8h5.2a0.6 0.6 0 0 1 0.6 0.6v1.1H4.8V7.4a0.6 0.6 0 0 1 0.6-0.6z" fill="${pdfRed}"/>` +
      `<circle cx="6.5" cy="10.2" r="0.6" fill="#8e8e93"/><circle cx="9.5" cy="10.2" r="0.6" fill="#8e8e93"/>`,
    names: ["text-calendar", "application-ics", "x-office-calendar"],
  },
  // Mail messages (.eml, .mbox): blue folded envelope emblem on a page.
  email: {
    on: "page",
    art:
      `<rect x="33" y="56" width="62" height="42" rx="6" fill="#1d7bf5"/>` +
      line("M37 60L64 81L91 60", white, 3.8) +
      line("M38 94L55 78M90 94L73 78", "#9bcaff", 2.8),
    small:
      `<rect x="4.6" y="7.4" width="6.8" height="4.6" rx="0.7" fill="#1d7bf5"/>` +
      line("M5.1 7.9L8 10.1L10.9 7.9", white, 0.7),
    names: ["message-rfc822", "application-mbox"],
  },
  // Contacts / vCard (.vcf): person silhouette beside address lines on a page.
  contact: {
    on: "page",
    art:
      `<circle cx="52" cy="67" r="9" fill="#5e9eff"/>` +
      `<path d="M36 96c2-11 9-16 16-16s14 5 16 16z" fill="#5e9eff"/>` +
      line("M73 67h19M73 78h16M73 89h12", P, 4),
    small:
      `<circle cx="6.7" cy="8.5" r="1.2" fill="#5e9eff"/>` +
      `<path d="M4.8 11.8c0.3-1.4 1.1-2 1.9-2s1.6 0.6 1.9 2z" fill="#5e9eff"/>` +
      line("M9.3 8.8h1.9M9.3 10.6h1.6", "#b8b8be", 0.6),
    names: ["text-vcard", "text-x-vcard", "text-directory", "x-office-contact"],
  },
  // Security certificates (.pem, .crt, .cer, .p12): amber wax seal & ribbon on a page.
  certificate: {
    on: "page",
    art:
      line("M38 52h52M38 63h38", P, 4) +
      `<path d="M55 86l-5 19 10-5 4 5V86zM73 86l5 19-10-5-4 5V86z" fill="#e59400"/>` +
      `<circle cx="64" cy="82" r="13" fill="#ff9f0a" stroke="#fff4d6" stroke-width="2.5"/>` +
      `<circle cx="64" cy="82" r="6" fill="#fff4d6"/>`,
    small:
      line("M5 6.4h6", "#c6c6c6", 0.6) +
      `<path d="M6.8 10.4l-0.6 2.3 1.4-0.7 0.4 0.7v-2.3zM9.2 10.4l0.6 2.3-1.4-0.7-0.4 0.7v-2.3z" fill="#e59400"/>` +
      `<circle cx="8" cy="9.6" r="1.8" fill="#ff9f0a"/>`,
    names: [
      "application-x-x509-ca-cert", "application-pkix-cert", "application-x-pem-file",
      "application-x-pkcs12", "application-x-pkcs7-certificates",
    ],
  },
  // Audio playlists (.m3u, .m3u8, .pls): crimson note beside track lines on a page.
  playlist: {
    on: "page",
    art:
      line("M36 58h24M36 72h24M36 86h18", P, 4.5) +
      `<path d="M74 88V58l18-4v28" fill="none" stroke="#fa233b" stroke-width="4.2" ${round}/>` +
      `<circle cx="69" cy="89" r="5.5" fill="#fa233b"/><circle cx="87" cy="84" r="5.5" fill="#fa233b"/>`,
    small:
      line("M4.8 7.5h2.6M4.8 9.4h2.6M4.8 11.2h2", "#c0c0c6", 0.65) +
      line("M9.1 11.1V7.4l2.1-0.5v3.4", "#fa233b", 0.8) +
      `<circle cx="8.5" cy="11.1" r="0.8" fill="#fa233b"/><circle cx="10.6" cy="10.4" r="0.8" fill="#fa233b"/>`,
    names: ["audio-x-mpegurl", "application-vnd.apple.mpegurl", "audio-x-scpls", "application-xspf+xml"],
  },
  // SQLite / local databases (.sqlite, .db): stacked cylinder emblem on a page.
  database: {
    on: "page",
    art:
      `<ellipse cx="64" cy="56" rx="22" ry="7.5" fill="#aeaeb2" stroke="#7c7c82" stroke-width="2.5"/>` +
      `<path d="M42 56v34c0 4.2 9.8 7.5 22 7.5s22-3.3 22-7.5V56" fill="#d8d8de" stroke="#7c7c82" stroke-width="2.5"/>` +
      `<path d="M42 68c0 4.2 9.8 7.5 22 7.5s22-3.3 22-7.5M42 80c0 4.2 9.8 7.5 22 7.5s22-3.3 22-7.5" fill="none" stroke="#7c7c82" stroke-width="2.5"/>`,
    small:
      `<ellipse cx="8" cy="7.5" rx="2.8" ry="1" fill="#aeaeb2" stroke="#7c7c82" stroke-width="0.55"/>` +
      `<path d="M5.2 7.5v3.8c0 0.6 1.25 1 2.8 1s2.8-0.4 2.8-1V7.5" fill="#d8d8de" stroke="#7c7c82" stroke-width="0.55"/>` +
      `<path d="M5.2 9.4c0 0.6 1.25 1 2.8 1s2.8-0.4 2.8-1" fill="none" stroke="#7c7c82" stroke-width="0.55"/>`,
    names: ["application-vnd.sqlite3", "application-x-sqlite3", "application-x-sqlite2"],
  },
  // E-books (.epub, .mobi, .fb2): warm orange open book emblem on a page.
  ebook: {
    on: "page",
    art:
      `<path d="M34 55c10-4 20-3 30 3v40c-10-6-20-7-30-3z" fill="#ff9f0a" stroke="#d47b00" stroke-width="2.2" stroke-linejoin="round"/>` +
      `<path d="M94 55c-10-4-20-3-30 3v40c10-6 20-7 30-3z" fill="#ffb84d" stroke="#d47b00" stroke-width="2.2" stroke-linejoin="round"/>` +
      line("M42 66c5-1 10 0 15 2M42 76c5-1 10 0 15 2M71 68c5-2 10-3 15-2M71 78c5-2 10-3 15-2", white, 2.8),
    small:
      `<path d="M4.6 7.3c1.1-0.4 2.3-0.3 3.4 0.4v4.4c-1.1-0.6-2.3-0.7-3.4-0.3z" fill="#ff9f0a"/>` +
      `<path d="M11.4 7.3c-1.1-0.4-2.3-0.3-3.4 0.4v4.4c1.1-0.6 2.3-0.7 3.4-0.3z" fill="#ffb84d"/>`,
    names: ["application-epub+zip", "application-x-mobipocket-ebook", "application-x-fictionbook+xml"],
  },
  // Vector artwork (.ai, .eps, .ps): smooth violet cubic curve with anchor handles on a page.
  vector: {
    on: "page",
    art:
      `<path d="M36 92C44 54 84 96 92 56" fill="none" stroke="#8e5cf6" stroke-width="4.5" ${round}/>` +
      line("M36 56L54 56M74 92L92 92", "#b8a0f8", 2.2) +
      `<circle cx="36" cy="56" r="3.5" fill="#8e5cf6"/><circle cx="92" cy="92" r="3.5" fill="#8e5cf6"/>` +
      `<rect x="31" y="87" width="10" height="10" rx="2" fill="#ffffff" stroke="#8e5cf6" stroke-width="2.8"/>` +
      `<rect x="87" y="51" width="10" height="10" rx="2" fill="#ffffff" stroke="#8e5cf6" stroke-width="2.8"/>`,
    small:
      `<path d="M4.8 11.4C5.8 7 10.2 11.6 11.2 7" fill="none" stroke="#8e5cf6" stroke-width="1" ${round}/>` +
      `<circle cx="4.8" cy="11.4" r="0.9" fill="#8e5cf6"/><circle cx="11.2" cy="7" r="0.9" fill="#8e5cf6"/>`,
    names: ["application-illustrator", "application-postscript", "application-eps"],
  },
  // Software packages (.deb, .rpm, .flatpak): warm kraft installer cube on a page.
  installerPkg: {
    on: "page",
    art:
      `<path d="M64 46L92 60v28L64 102L36 88V60z" fill="#d9a46c" stroke="#9e6d3b" stroke-width="2.4" stroke-linejoin="round"/>` +
      `<path d="M64 46L92 60L64 74L36 60z" fill="#ebc08d" stroke="#9e6d3b" stroke-width="2.2" stroke-linejoin="round"/>` +
      `<path d="M64 74v28" fill="none" stroke="#9e6d3b" stroke-width="2.2"/>` +
      `<path d="M50 53L78 67" fill="none" stroke="#ffffff" stroke-opacity="0.7" stroke-width="4.5" stroke-linecap="round"/>`,
    small:
      `<path d="M8 6.4L11.4 8.2v3.6L8 13.4L4.6 11.8V8.2z" fill="#d9a46c" stroke="#9e6d3b" stroke-width="0.6" stroke-linejoin="round"/>` +
      `<path d="M4.6 8.2L8 10L11.4 8.2M8 10v3.4" fill="none" stroke="#9e6d3b" stroke-width="0.6"/>`,
    names: [
      "application-x-deb", "application-x-rpm", "application-vnd.debian.binary-package",
      "application-vnd.flatpak", "application-vnd.flatpak.ref",
    ],
  },
  // BitTorrent metadata (.torrent): teal transfer ring & downward arrow on a page.
  torrent: {
    on: "page",
    art:
      `<circle cx="64" cy="75" r="24" fill="#18a89d"/>` +
      line("M64 60v28M53 77l11 11 11-11", white, 5.2),
    small:
      `<circle cx="8" cy="9.5" r="3.1" fill="#18a89d"/>` +
      line("M8 7.8v3.3M6.7 9.9L8 11.2l1.3-1.3", white, 0.8),
    names: ["application-x-bittorrent"],
  },
  // PGP keys & signatures (.gpg, .asc): brushed-gold key emblem on a page.
  pgpKey: {
    on: "page",
    art:
      `<circle cx="50" cy="75" r="12" fill="none" stroke="#d99414" stroke-width="5.5"/>` +
      `<path d="M62 75h30M80 75v10M89 75v8" fill="none" stroke="#d99414" stroke-width="5.5" ${round}/>`,
    small:
      `<circle cx="6.2" cy="9.5" r="1.6" fill="none" stroke="#d99414" stroke-width="0.9"/>` +
      line("M7.8 9.5h3.5M10 9.5v1.3", "#d99414", 0.9),
    names: ["application-pgp-keys", "application-pgp-encrypted", "application-pgp-signature"],
  },
  // Subtitles & captions (.srt, .vtt): dark-slate caption badge with text lines on a page.
  subtitle: {
    on: "page",
    art:
      `<rect x="33" y="56" width="62" height="40" rx="7" fill="#464852"/>` +
      line("M44 70h40M44 82h28", white, 4.5),
    small:
      `<rect x="4.6" y="7.5" width="6.8" height="4.6" rx="0.9" fill="#464852"/>` +
      line("M5.8 9.2h4.4M5.8 10.7h3", white, 0.7),
    names: ["application-x-subrip", "text-vtt"],
  },
  // 3D models (.obj, .stl, .gltf, .glb, .blend): isometric wireframe cube on a page.
  model3d: {
    on: "page",
    art:
      `<path d="M64 50l25 13v27l-25 13-25-13V63z" fill="#e8e2ff" stroke="#7c4dff" stroke-width="3.2" stroke-linejoin="round"/>` +
      line("M39 63l25 13 25-13M64 76v27", "#7c4dff", 3.2),
    small:
      `<path d="M8 6.4l3.2 1.7v3.4L8 13.2 4.8 11.5V8.1z" fill="#e8e2ff" stroke="#7c4dff" stroke-width="0.7" stroke-linejoin="round"/>` +
      line("M4.8 8.1L8 9.8l3.2-1.7M8 9.8v3.4", "#7c4dff", 0.65),
    names: ["model-obj", "model-stl", "model-gltf-binary", "model-gltf+json", "application-x-blender"],
  },
  // System config & launcher files (.desktop, .service, .pem key): steel gear emblem on a page.
  config: {
    on: "page",
    art:
      `<circle cx="64" cy="76" r="15" fill="none" stroke="#7c7e86" stroke-width="7"/>` +
      line("M64 52v8M64 92v8M40 76h8M80 76h8M47 59l6 6M75 87l6 6M81 59l-6 6M53 87l-6 6", "#7c7e86", 5.2),
    small:
      `<circle cx="8" cy="9.6" r="2.1" fill="none" stroke="#7c7e86" stroke-width="1"/>` +
      line("M8 6.4v1.1M8 11.7v1.1M4.8 9.6h1.1M10.1 9.6h1.1", "#7c7e86", 0.8),
    names: ["application-x-desktop", "text-x-systemd-unit", "application-x-pem-key"],
  },
  // WebAssembly & JVM bytecode (.wasm, .jar): royal-indigo module badge on a page.
  bytecode: {
    on: "page",
    art:
      `<rect x="38" y="54" width="52" height="44" rx="9" fill="#5e5ce6"/>` +
      line("M50 68l6 16 8-12 8 12 6-16", white, 4.2),
    small:
      `<rect x="5" y="7.2" width="6" height="5" rx="1" fill="#5e5ce6"/>` +
      line("M6.3 8.8l0.8 1.9 0.9-1.4 0.9 1.4 0.8-1.9", white, 0.7),
    names: ["application-wasm", "application-java-archive", "application-x-java-archive"],
  },
  // Geographic & GPS route data (.geojson, .gpx, .kml, .kmz): emerald map pin on a page.
  geodata: {
    on: "page",
    art:
      `<path d="M64 51a17 17 0 0 1 17 17c0 13-17 31-17 31S47 81 47 68a17 17 0 0 1 17-17z" fill="#30c46c"/>` +
      `<circle cx="64" cy="68" r="6.5" fill="${white}"/>`,
    small:
      `<path d="M8 6.5a2.3 2.3 0 0 1 2.3 2.3c0 1.8-2.3 4.1-2.3 4.1S5.7 10.6 5.7 8.8A2.3 2.3 0 0 1 8 6.5z" fill="#30c46c"/>` +
      `<circle cx="8" cy="8.8" r="0.9" fill="${white}"/>`,
    names: ["application-geo+json", "application-gpx+xml", "application-vnd.google-earth.kml+xml", "application-vnd.google-earth.kmz"],
  },
  // Interactive scientific notebook (.ipynb): warm-orange orbit & cell bars on a page.
  notebook: {
    on: "page",
    art:
      `<ellipse cx="64" cy="74" rx="22" ry="12" fill="none" stroke="#f37726" stroke-width="4.5"/>` +
      `<circle cx="46" cy="60" r="4.5" fill="#7c7e86"/>` +
      `<circle cx="82" cy="88" r="5" fill="#7c7e86"/>` +
      line("M52 74h24", "#f37726", 4.5),
    small:
      `<ellipse cx="8" cy="9.4" rx="3" ry="1.8" fill="none" stroke="#f37726" stroke-width="0.9"/>` +
      `<circle cx="5.6" cy="7.3" r="0.7" fill="#7c7e86"/><circle cx="10.4" cy="11.4" r="0.7" fill="#7c7e86"/>`,
    names: ["application-x-ipynb+json"],
  },
  // Network packet capture (.pcap, .pcapng): oceanic-blue wave & node badge on a page.
  packetCapture: {
    on: "page",
    art:
      `<rect x="38" y="54" width="52" height="44" rx="9" fill="#0a84ff"/>` +
      line("M46 82c6-18 14-18 18 0s12-18 18 0", white, 4.2),
    small:
      `<rect x="5" y="7.2" width="6" height="5" rx="1" fill="#0a84ff"/>` +
      line("M5.8 10.6l1.4-2.2 1.4 2.2 1.4-2.2", white, 0.75),
    names: ["application-vnd.tcpdump.pcap", "application-x-pcapng"],
  },
  // PCB & Electronic schematic (.kicad_pro, .kicad_pcb, .kicad_sch): deep-emerald circuit traces on a page.
  circuitBoard: {
    on: "page",
    art:
      `<rect x="38" y="54" width="52" height="44" rx="8" fill="#1b8a5a"/>` +
      line("M48 66h12l6 8h14M48 84h14l6-6h12", "#c8f7dc", 3.6) +
      `<circle cx="48" cy="66" r="4" fill="#ffd60a"/><circle cx="80" cy="74" r="4" fill="#ffd60a"/>` +
      `<circle cx="48" cy="84" r="4" fill="#ffd60a"/><circle cx="80" cy="78" r="4" fill="#ffd60a"/>`,
    small:
      `<rect x="5" y="7.2" width="6" height="5" rx="1" fill="#1b8a5a"/>` +
      line("M6 8.8h4M6 10.6h4", "#ffd60a", 0.8),
    names: ["application-x-kicad-project", "application-x-kicad-pcb", "application-x-kicad-schematic"],
  },
};

export type DeviceIcon = {
  /** Large 128×128 SVG body (no outer <svg>; Qt-safe shapes & linearGradients only). */
  art: string;
  /** Optional <defs> gradients for the 128×128 drawing. */
  defs?: string;
  /** Crisp 16×16 SVG body for sidebars and list rows. */
  small: string;
  /** Freedesktop icon names: first is the canonical file, rest are symlinks. */
  names: string[];
};

const aluDefs = `<linearGradient id="alu" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ececf0"/><stop offset="0.55" stop-color="#d2d2d8"/><stop offset="1" stop-color="#b4b4bc"/></linearGradient><linearGradient id="aluSide" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#bcbcc4"/><stop offset="1" stop-color="#8e8e96"/></linearGradient>`;
const extDefs = `<linearGradient id="ext" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f5c678"/><stop offset="0.6" stop-color="#e39d34"/><stop offset="1" stop-color="#c67d1a"/></linearGradient><linearGradient id="extSide" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#be7716"/><stop offset="1" stop-color="#965b0e"/></linearGradient>`;
const screenDefs = `<linearGradient id="scr" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4ba8ff"/><stop offset="0.5" stop-color="#2b6be6"/><stop offset="1" stop-color="#6b46d9"/></linearGradient>`;
const discDefs = `<linearGradient id="disc" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#e8ecf8"/><stop offset="0.32" stop-color="#d8f0f6"/><stop offset="0.55" stop-color="#f2e0f6"/><stop offset="0.78" stop-color="#dce8fb"/><stop offset="1" stop-color="#c8ccd6"/></linearGradient>`;

/** Original Apple-style hardware device icons on a 128×128 grid (+ crisp 16×16 small forms).
 *  Names are verified against tools/gen/breeze-names.txt so none shadow Breeze status/action icons. */
export const deviceIcons: Record<string, DeviceIcon> = {
  // Brushed-aluminum internal desktop SSD/HDD drive.
  harddisk: {
    defs: aluDefs,
    art:
      `<rect x="18" y="20" width="92" height="88" rx="14" fill="url(#aluSide)" stroke="#7a7a82" stroke-width="2"/>` +
      `<rect x="18" y="16" width="92" height="74" rx="13" fill="url(#alu)" stroke="#8e8e96" stroke-width="1.8"/>` +
      `<circle cx="64" cy="52" r="21" fill="none" stroke="#a2a2aa" stroke-width="2.2"/>` +
      `<circle cx="64" cy="52" r="6" fill="#9a9aa2"/>` +
      `<rect x="30" y="96" width="46" height="5" rx="2.5" fill="#5e5e66"/>` +
      `<circle cx="94" cy="98.5" r="3.5" fill="#30d158"/>`,
    small:
      `<rect x="2" y="2.2" width="12" height="11.6" rx="2" fill="#d4d4da" stroke="#787880" stroke-width="0.9"/>` +
      `<rect x="2" y="10.2" width="12" height="3.6" rx="1.2" fill="#aeaeb6" stroke="#787880" stroke-width="0.8"/>` +
      `<rect x="4" y="11.5" width="5" height="1" rx="0.5" fill="#54545c"/>` +
      `<circle cx="11.6" cy="12" r="0.8" fill="#30d158"/>`,
    names: [
      "drive-harddisk", "drive-harddisk-root", "drive-harddisk-system",
      "drive-harddisk-solidstate", "drive-partition",
    ],
  },
  // Encrypted internal drive with graphite lock emblem.
  encryptedDisk: {
    defs: aluDefs,
    art:
      `<rect x="18" y="20" width="92" height="88" rx="14" fill="url(#aluSide)" stroke="#7a7a82" stroke-width="2"/>` +
      `<rect x="18" y="16" width="92" height="74" rx="13" fill="url(#alu)" stroke="#8e8e96" stroke-width="1.8"/>` +
      `<path d="M53 50v-6a11 11 0 0 1 22 0v6" fill="none" stroke="#5c5c64" stroke-width="5" ${round}/>` +
      `<rect x="47" y="49" width="34" height="25" rx="5" fill="#5c5c64"/>` +
      `<circle cx="64" cy="60" r="3.2" fill="#ececf0"/>` +
      `<rect x="62.5" y="61" width="3" height="6" rx="1.5" fill="#ececf0"/>` +
      `<rect x="30" y="96" width="46" height="5" rx="2.5" fill="#5e5e66"/>` +
      `<circle cx="94" cy="98.5" r="3.5" fill="#ff9f0a"/>`,
    small:
      `<rect x="2" y="2.2" width="12" height="11.6" rx="2" fill="#d4d4da" stroke="#787880" stroke-width="0.9"/>` +
      `<path d="M6.2 7V5.8a1.8 1.8 0 0 1 3.6 0V7" fill="none" stroke="#52525a" stroke-width="1"/>` +
      `<rect x="5.3" y="6.8" width="5.4" height="4.2" rx="1" fill="#52525a"/>`,
    names: ["drive-harddisk-encrypted"],
  },
  // Warm amber anodized external USB drive (classic macOS external volume color cue).
  removableDisk: {
    defs: extDefs,
    art:
      `<rect x="18" y="20" width="92" height="88" rx="14" fill="url(#extSide)" stroke="#8c540c" stroke-width="2"/>` +
      `<rect x="18" y="16" width="92" height="74" rx="13" fill="url(#ext)" stroke="#b87318" stroke-width="1.8"/>` +
      `<path d="M64 73V34M64 34l-6 8h12zM64 60l-12-8v-6M64 56l12-8v-5" fill="none" stroke="#fff7e6" stroke-width="4" ${round}/>` +
      `<circle cx="64" cy="75" r="4.5" fill="#fff7e6"/><circle cx="52" cy="44" r="3.5" fill="#fff7e6"/><rect x="73" y="39" width="6.5" height="6.5" rx="1.2" fill="#fff7e6"/>` +
      `<rect x="30" y="96" width="46" height="5" rx="2.5" fill="#6e4109"/>` +
      `<circle cx="94" cy="98.5" r="3.5" fill="#fff3d1"/>`,
    small:
      `<rect x="2" y="2.2" width="12" height="11.6" rx="2" fill="#e69e32" stroke="#9e6212" stroke-width="0.9"/>` +
      `<path d="M8 10.6V4.6M8 4.6l-1.3 1.6h2.6z" fill="none" stroke="#ffffff" stroke-width="1" ${round}/>` +
      `<circle cx="8" cy="11.2" r="1" fill="#ffffff"/>`,
    names: [
      "drive-removable-media", "drive-removable-media-usb",
      "drive-removable-media-usb-pendrive", "drive-harddisk-usb",
    ],
  },
  // Luminous optical disc.
  optical: {
    defs: discDefs,
    art:
      `<circle cx="64" cy="64" r="50" fill="url(#disc)" stroke="#9a9ea8" stroke-width="2"/>` +
      `<circle cx="64" cy="64" r="34" fill="none" stroke="#ffffff" stroke-opacity="0.55" stroke-width="6"/>` +
      `<circle cx="64" cy="64" r="17" fill="#d6d8e0" stroke="#a0a4ae" stroke-width="1.8"/>` +
      `<circle cx="64" cy="64" r="10" fill="#ffffff" stroke="#969aa4" stroke-width="1.6"/>`,
    small:
      `<circle cx="8" cy="8" r="6.2" fill="#dde4f4" stroke="#848894" stroke-width="0.9"/>` +
      `<circle cx="8" cy="8" r="2.1" fill="#ffffff" stroke="#848894" stroke-width="0.8"/>`,
    names: [
      "drive-optical", "media-optical", "media-optical-data",
      "media-optical-audio", "media-optical-dvd", "media-optical-blu-ray",
    ],
  },
  // Notched graphite SD memory card with gold pins.
  sdCard: {
    art:
      `<path d="M40 16h54a8 8 0 0 1 8 8v80a8 8 0 0 1-8 8H34a8 8 0 0 1-8-8V34z" fill="#3a3b40" stroke="#222327" stroke-width="2.2" stroke-linejoin="round"/>` +
      [44, 56, 68, 80].map((x) => `<rect x="${x}" y="22" width="8" height="22" rx="1.8" fill="#eab543"/>`).join("") +
      `<rect x="34" y="54" width="60" height="48" rx="5" fill="#1d7bf5"/>` +
      `<rect x="42" y="64" width="44" height="6" rx="3" fill="#ffffff" fill-opacity="0.85"/>` +
      `<rect x="42" y="76" width="28" height="5" rx="2.5" fill="#ffffff" fill-opacity="0.55"/>`,
    small:
      `<path d="M5.4 1.8h6.4a1.2 1.2 0 0 1 1.2 1.2v10a1.2 1.2 0 0 1-1.2 1.2H4.2A1.2 1.2 0 0 1 3 13V4.4z" fill="#3e3f45" stroke="#24252a" stroke-width="0.8"/>` +
      `<rect x="5.4" y="3" width="1.2" height="2.8" fill="#eab543"/><rect x="7.4" y="3" width="1.2" height="2.8" fill="#eab543"/><rect x="9.4" y="3" width="1.2" height="2.8" fill="#eab543"/>` +
      `<rect x="4.4" y="7.2" width="7.2" height="5.4" rx="0.8" fill="#1d7bf5"/>`,
    names: ["media-flash-sd-mmc", "media-flash", "media-flash-memory-stick"],
  },
  // Anodized silver notebook computer.
  laptop: {
    defs: aluDefs + screenDefs,
    art:
      `<rect x="20" y="24" width="88" height="60" rx="6" fill="#232428" stroke="#8c8c94" stroke-width="2.5"/>` +
      `<rect x="26" y="30" width="76" height="48" rx="2.5" fill="url(#scr)"/>` +
      `<path d="M10 86h108l-5 12a6 6 0 0 1-5.5 4H20.5a6 6 0 0 1-5.5-4z" fill="url(#alu)" stroke="#84848c" stroke-width="2"/>` +
      `<rect x="52" y="86" width="24" height="4" rx="2" fill="#9a9aa2"/>`,
    small:
      `<rect x="2.5" y="3" width="11" height="7.5" rx="1" fill="#2b2d32" stroke="#7c7c84" stroke-width="0.8"/>` +
      `<rect x="3.5" y="4" width="9" height="5.5" fill="#3a86f2"/>` +
      `<path d="M1.2 11h13.6l-0.8 1.8H2z" fill="#c8c8d0" stroke="#7c7c84" stroke-width="0.7"/>`,
    names: ["computer-laptop"],
  },
  // Studio bezel-less aluminum display.
  display: {
    defs: aluDefs + screenDefs,
    art:
      `<path d="M52 88h24l4 18H48z" fill="url(#aluSide)" stroke="#7c7c84" stroke-width="1.8"/>` +
      `<rect x="40" y="104" width="48" height="6" rx="3" fill="url(#alu)" stroke="#84848c" stroke-width="1.6"/>` +
      `<rect x="14" y="18" width="100" height="72" rx="7" fill="#1e1f22" stroke="#8e8e96" stroke-width="2.5"/>` +
      `<rect x="20" y="24" width="88" height="60" rx="2.5" fill="url(#scr)"/>`,
    small:
      `<rect x="1.8" y="2.2" width="12.4" height="8.6" rx="1.1" fill="#232428" stroke="#7c7c84" stroke-width="0.8"/>` +
      `<rect x="2.8" y="3.2" width="10.4" height="6.6" fill="#3a86f2"/>` +
      `<path d="M6.4 11h3.2l0.5 2.4H5.9zM4.6 13.4h6.8" fill="#b4b4bc" stroke="#787880" stroke-width="0.8"/>`,
    names: ["video-display"],
  },
  // Minimalist desktop printer with output sheet.
  printer: {
    defs: aluDefs,
    art:
      `<rect x="36" y="18" width="56" height="28" rx="4" fill="#ffffff" stroke="#a6a6ae" stroke-width="2"/>` +
      `<rect x="16" y="42" width="96" height="46" rx="10" fill="url(#alu)" stroke="#86868e" stroke-width="2"/>` +
      `<rect x="26" y="54" width="76" height="6" rx="3" fill="#4c4c52"/>` +
      `<circle cx="96" cy="51" r="3.2" fill="#30d158"/>` +
      `<rect x="34" y="70" width="60" height="40" rx="3" fill="#ffffff" stroke="#a6a6ae" stroke-width="2"/>` +
      line("M44 82h40M44 91h34M44 100h26", "#9a9aa2", 3.5),
    small:
      `<rect x="4.5" y="2" width="7" height="3.5" rx="0.6" fill="#ffffff" stroke="#84848c" stroke-width="0.8"/>` +
      `<rect x="2" y="5.2" width="12" height="5.8" rx="1.4" fill="#d4d4da" stroke="#787880" stroke-width="0.8"/>` +
      `<rect x="4.5" y="8.8" width="7" height="5.2" rx="0.6" fill="#ffffff" stroke="#84848c" stroke-width="0.8"/>`,
    names: ["cupsprinter", "printer-network"],
  },
  // Studio over-ear headphones.
  headphones: {
    defs: aluDefs,
    art:
      `<path d="M26 68V58a38 38 0 0 1 76 0v10" fill="none" stroke="url(#aluSide)" stroke-width="10" ${round}/>` +
      `<path d="M26 68V58a38 38 0 0 1 76 0v10" fill="none" stroke="#ececf0" stroke-width="4" ${round}/>` +
      `<rect x="18" y="64" width="22" height="42" rx="11" fill="#38393e" stroke="#222328" stroke-width="2"/>` +
      `<rect x="88" y="64" width="22" height="42" rx="11" fill="#38393e" stroke="#222328" stroke-width="2"/>` +
      `<rect x="22" y="70" width="6" height="30" rx="3" fill="#70727a"/><rect x="100" y="70" width="6" height="30" rx="3" fill="#70727a"/>`,
    small:
      `<path d="M3.2 9V7.8a4.8 4.8 0 0 1 9.6 0V9" fill="none" stroke="#7a7a84" stroke-width="1.3" ${round}/>` +
      `<rect x="2.2" y="8.4" width="2.8" height="5.2" rx="1.3" fill="#3a3b40"/>` +
      `<rect x="11" y="8.4" width="2.8" height="5.2" rx="1.3" fill="#3a3b40"/>`,
    names: ["audio-headphones", "audio-headset"],
  },
  // Anodized studio speaker with dual cones.
  speakers: {
    defs: aluDefs,
    art:
      `<rect x="28" y="14" width="72" height="100" rx="14" fill="url(#alu)" stroke="#82828a" stroke-width="2.2"/>` +
      `<circle cx="64" cy="42" r="14" fill="#3a3b40" stroke="#787880" stroke-width="2.2"/>` +
      `<circle cx="64" cy="42" r="5.5" fill="#7c7e86"/>` +
      `<circle cx="64" cy="84" r="22" fill="#2c2d32" stroke="#6c6d74" stroke-width="2.5"/>` +
      `<circle cx="64" cy="84" r="9" fill="#64666e"/>`,
    small:
      `<rect x="3.5" y="1.8" width="9" height="12.4" rx="1.8" fill="#d4d4da" stroke="#787880" stroke-width="0.9"/>` +
      `<circle cx="8" cy="5.2" r="1.6" fill="#42434a"/>` +
      `<circle cx="8" cy="10.2" r="2.5" fill="#34353c"/>`,
    names: ["audio-speakers"],
  },
  // Dark-glass & aluminum network server tower.
  server: {
    defs: aluDefs,
    art:
      `<rect x="22" y="16" width="84" height="96" rx="12" fill="url(#alu)" stroke="#808088" stroke-width="2.2"/>` +
      [30, 56, 82].map((y) =>
        `<rect x="30" y="${y}" width="68" height="18" rx="4" fill="#2c2d32"/>` +
        `<rect x="37" y="${y + 7}" width="32" height="4" rx="2" fill="#5e6068"/>` +
        `<circle cx="88" cy="${y + 9}" r="3" fill="${y === 30 ? "#30d158" : "#409cff"}"/>`
      ).join(""),
    small:
      `<rect x="2.5" y="2" width="11" height="12" rx="1.6" fill="#d0d0d8" stroke="#787880" stroke-width="0.9"/>` +
      `<rect x="4" y="3.8" width="8" height="2.2" rx="0.5" fill="#34353c"/><rect x="4" y="7" width="8" height="2.2" rx="0.5" fill="#34353c"/><rect x="4" y="10.2" width="8" height="2.2" rx="0.5" fill="#34353c"/>`,
    names: ["network-server", "network-workgroup"],
  },
  // Minimalist anodized silver & dark-glass camera with multi-ring lens.
  camera: {
    defs: aluDefs,
    art:
      `<path d="M44 30h40l6 12H38z" fill="url(#aluSide)" stroke="#7c7c84" stroke-width="1.8" stroke-linejoin="round"/>` +
      `<rect x="16" y="38" width="96" height="66" rx="12" fill="url(#alu)" stroke="#82828a" stroke-width="2.2"/>` +
      `<rect x="16" y="54" width="96" height="36" fill="#2e2f34"/>` +
      `<circle cx="64" cy="72" r="24" fill="#d8d8de" stroke="#7c7c84" stroke-width="2.2"/>` +
      `<circle cx="64" cy="72" r="18" fill="#1e222e"/>` +
      `<circle cx="64" cy="72" r="10.5" fill="#2c4e8a"/>` +
      `<circle cx="59" cy="67" r="3.5" fill="#8cc4ff" fill-opacity="0.7"/>` +
      `<circle cx="98" cy="48" r="3.2" fill="#ff453a"/>`,
    small:
      `<rect x="1.8" y="4.2" width="12.4" height="9" rx="1.6" fill="#d2d2da" stroke="#74747c" stroke-width="0.8"/>` +
      `<rect x="5.2" y="2.6" width="5.6" height="2" rx="0.6" fill="#a8a8b2"/>` +
      `<circle cx="8" cy="8.7" r="2.8" fill="#262b38" stroke="#8a8a94" stroke-width="0.7"/>` +
      `<circle cx="8" cy="8.7" r="1.2" fill="#3b78d6"/>`,
    names: ["camera-photo"],
  },
  // Sleek dark-glass smartphone.
  phone: {
    defs: screenDefs,
    art:
      `<rect x="34" y="10" width="60" height="108" rx="13" fill="#232428" stroke="#8a8a92" stroke-width="2.4"/>` +
      `<rect x="39" y="16" width="50" height="96" rx="9" fill="url(#scr)"/>` +
      `<rect x="55" y="20" width="18" height="5" rx="2.5" fill="#18191c"/>` +
      `<rect x="53" y="105" width="22" height="3" rx="1.5" fill="#ffffff" fill-opacity="0.82"/>`,
    small:
      `<rect x="4.5" y="1.4" width="7" height="13.2" rx="1.6" fill="#26272c" stroke="#7c7c84" stroke-width="0.8"/>` +
      `<rect x="5.4" y="2.5" width="5.2" height="11" rx="0.8" fill="#3a86f2"/>`,
    names: ["phone", "smartphone"],
  },
  // Sleek aluminum/glass tablet.
  tablet: {
    defs: screenDefs,
    art:
      `<rect x="18" y="12" width="92" height="104" rx="11" fill="#232428" stroke="#8a8a92" stroke-width="2.4"/>` +
      `<rect x="25" y="19" width="78" height="90" rx="5" fill="url(#scr)"/>` +
      `<rect x="50" y="102" width="28" height="3" rx="1.5" fill="#ffffff" fill-opacity="0.82"/>`,
    small:
      `<rect x="2.6" y="1.6" width="10.8" height="12.8" rx="1.4" fill="#26272c" stroke="#7c7c84" stroke-width="0.8"/>` +
      `<rect x="3.6" y="2.6" width="8.8" height="10.8" rx="0.6" fill="#3a86f2"/>`,
    names: ["tablet"],
  },
  // Minimalist flatbed document scanner with cyan scan bar.
  scanner: {
    defs: aluDefs,
    art:
      `<rect x="20" y="16" width="88" height="96" rx="10" fill="url(#alu)" stroke="#808088" stroke-width="2.2"/>` +
      `<rect x="28" y="24" width="72" height="72" rx="5" fill="#262932" stroke="#585a64" stroke-width="1.8"/>` +
      `<rect x="34" y="32" width="60" height="56" rx="2.5" fill="#f7f7f9"/>` +
      line("M42 44h44M42 54h38M42 64h42", "#b4b4bc", 3.5) +
      `<rect x="28" y="57" width="72" height="5" rx="2" fill="#32d2ff" fill-opacity="0.88"/>` +
      `<circle cx="94" cy="104" r="3" fill="#30d158"/>`,
    small:
      `<rect x="2.6" y="1.8" width="10.8" height="12.4" rx="1.4" fill="#d2d2da" stroke="#787880" stroke-width="0.8"/>` +
      `<rect x="3.8" y="3" width="8.4" height="8.8" rx="0.7" fill="#f5f5f7" stroke="#5c5e66" stroke-width="0.6"/>` +
      `<rect x="3.6" y="7" width="8.8" height="1.4" fill="#32d2ff"/>`,
    names: ["scanner"],
  },
  // Studio anodized aluminum condenser microphone.
  microphone: {
    defs: aluDefs,
    art:
      `<rect x="46" y="16" width="36" height="58" rx="18" fill="url(#alu)" stroke="#7a7a82" stroke-width="2.2"/>` +
      [28, 37, 46, 55].map((y) => line(`M52 ${y}h24`, "#6c6d74", 2.8)).join("") +
      `<path d="M34 58v6a30 30 0 0 0 60 0v-6" fill="none" stroke="#5c5d64" stroke-width="5.5" ${round}/>` +
      `<path d="M64 94v16M44 110h40" fill="none" stroke="#5c5d64" stroke-width="6" ${round}/>`,
    small:
      `<rect x="5.8" y="2" width="4.4" height="7" rx="2.2" fill="#d2d2da" stroke="#707078" stroke-width="0.8"/>` +
      `<path d="M4.2 7.2v0.6a3.8 3.8 0 0 0 7.6 0v-0.6M8 11.6v2.2M5.6 13.8h4.8" fill="none" stroke="#5c5d64" stroke-width="1" ${round}/>`,
    names: ["audio-input-microphone"],
  },
  // Wireless game controller.
  gamepad: {
    defs: aluDefs,
    art:
      `<path d="M32 38h64c14 0 22 14 20 34-2 16-10 24-18 24-7 0-12-6-18-14H48c-6 8-11 14-18 14-8 0-16-8-18-24-2-20 6-34 20-34z" fill="url(#alu)" stroke="#7a7a82" stroke-width="2.2"/>` +
      line("M40 52v18M31 61h18", "#46474e", 4.5) +
      `<circle cx="88" cy="56" r="3.6" fill="#0a84ff"/><circle cx="96" cy="64" r="3.6" fill="#ff3b30"/>` +
      `<circle cx="80" cy="64" r="3.6" fill="#30c46c"/><circle cx="88" cy="72" r="3.6" fill="#ff9f0a"/>`,
    small:
      `<rect x="1.8" y="4.2" width="12.4" height="7.6" rx="3.4" fill="#d2d2da" stroke="#707078" stroke-width="0.8"/>` +
      line("M4.8 6.8v2.4M3.6 8h2.4", "#46474e", 0.9) +
      `<circle cx="10.4" cy="7.3" r="0.7" fill="#0a84ff"/><circle cx="11.6" cy="8.7" r="0.7" fill="#ff3b30"/>`,
    names: ["input-gaming"],
  },
  // Aluminum glass webcam.
  webcam: {
    defs: aluDefs,
    art:
      `<rect x="40" y="96" width="48" height="12" rx="6" fill="url(#aluSide)" stroke="#7a7a82" stroke-width="2"/>` +
      `<circle cx="64" cy="58" r="40" fill="url(#alu)" stroke="#7c7c84" stroke-width="2.2"/>` +
      `<circle cx="64" cy="58" r="24" fill="#1e222a" stroke="#5a5c66" stroke-width="2"/>` +
      `<circle cx="64" cy="58" r="12" fill="#2b5ec4"/>` +
      `<circle cx="59" cy="53" r="4" fill="#9bcaff"/>` +
      `<circle cx="64" cy="26" r="2.8" fill="#30d158"/>`,
    small:
      `<circle cx="8" cy="7.2" r="5" fill="#d2d2da" stroke="#707078" stroke-width="0.8"/>` +
      `<circle cx="8" cy="7.2" r="2.6" fill="#233252"/>` +
      `<rect x="5" y="12.4" width="6" height="1.8" rx="0.9" fill="#9a9aa2"/>`,
    names: ["camera-web"],
  },
  // Studio DAC / Audio interface.
  audioCard: {
    defs: aluDefs,
    art:
      `<rect x="14" y="34" width="100" height="60" rx="11" fill="url(#alu)" stroke="#7a7a82" stroke-width="2.2"/>` +
      `<circle cx="42" cy="64" r="16" fill="#2b2c32" stroke="#6c6d74" stroke-width="2.2"/>` +
      `<line x1="42" y1="64" x2="51" y2="55" stroke="#ffffff" stroke-width="3" stroke-linecap="round"/>` +
      `<circle cx="78" cy="54" r="7" fill="#3c3d44" stroke="#6c6d74" stroke-width="1.8"/>` +
      `<circle cx="98" cy="54" r="7" fill="#3c3d44" stroke="#6c6d74" stroke-width="1.8"/>` +
      `<rect x="70" y="72" width="34" height="6" rx="3" fill="#30d158"/>`,
    small:
      `<rect x="1.8" y="4.2" width="12.4" height="7.6" rx="1.4" fill="#d2d2da" stroke="#707078" stroke-width="0.8"/>` +
      `<circle cx="5.2" cy="8" r="2" fill="#383940"/>` +
      `<rect x="8.6" y="7" width="4" height="2" rx="0.8" fill="#30d158"/>`,
    names: ["audio-card"],
  },
  // Multi-drive RAID array enclosure.
  raidDisk: {
    defs: aluDefs,
    art:
      `<rect x="18" y="16" width="92" height="96" rx="12" fill="url(#aluSide)" stroke="#74747c" stroke-width="2.2"/>` +
      [26, 48, 70, 92].map((y) =>
        `<rect x="26" y="${y}" width="76" height="14" rx="4" fill="url(#alu)" stroke="#888890" stroke-width="1.4"/>` +
        `<rect x="33" y="${y + 5}" width="40" height="4" rx="2" fill="#5e5e66"/>` +
        `<circle cx="93" cy="${y + 7}" r="2.8" fill="#30d158"/>`
      ).join(""),
    small:
      `<rect x="2.2" y="1.8" width="11.6" height="12.4" rx="1.6" fill="#c8c8d0" stroke="#707078" stroke-width="0.8"/>` +
      line("M4 4.8h8M4 8h8M4 11.2h8", "#585860", 1.1),
    names: ["drive-multidisk"],
  },
  // AirPort-style pearl-white mesh router / modem.
  router: {
    defs: aluDefs,
    art:
      `<rect x="26" y="18" width="76" height="92" rx="18" fill="url(#alu)" stroke="#9a9aa2" stroke-width="2.2"/>` +
      `<rect x="34" y="26" width="60" height="76" rx="13" fill="#f7f7fa"/>` +
      `<circle cx="64" cy="92" r="4" fill="#30d158"/>` +
      `<path d="M52 56a18 18 0 0 1 24 0" fill="none" stroke="#8e94a0" stroke-width="4" stroke-linecap="round"/>` +
      `<path d="M44 46a29 29 0 0 1 40 0" fill="none" stroke="#b0b5c0" stroke-width="4" stroke-linecap="round"/>` +
      `<circle cx="64" cy="64" r="4" fill="#68707d"/>`,
    small:
      `<rect x="3.4" y="2" width="9.2" height="12" rx="2" fill="#e8e8ee" stroke="#787880" stroke-width="0.8"/>` +
      `<circle cx="8" cy="11.4" r="1" fill="#30d158"/>`,
    names: ["modem", "network-modem"],
  },
  // Creative drawing pen tablet & stylus.
  drawingTablet: {
    defs: aluDefs,
    art:
      `<rect x="14" y="28" width="100" height="72" rx="10" fill="#2c2d33" stroke="#62646c" stroke-width="2.2"/>` +
      `<rect x="24" y="38" width="72" height="52" rx="4" fill="#1b1c20" stroke="#45474f" stroke-width="1.5"/>` +
      `<circle cx="105" cy="48" r="3" fill="#6c6e76"/><circle cx="105" cy="60" r="3" fill="#6c6e76"/>` +
      `<circle cx="105" cy="72" r="3" fill="#6c6e76"/>` +
      `<path d="M56 76L94 38l8 8-38 38-11 3z" fill="url(#alu)" stroke="#52545c" stroke-width="1.8"/>`,
    small:
      `<rect x="1.8" y="3.5" width="12.4" height="9" rx="1.4" fill="#34353c" stroke="#707078" stroke-width="0.8"/>` +
      line("M6 10.5L11.5 5", "#e4e4ec", 1.2),
    names: ["input-tablet"],
  },
  // Uninterruptible Power Supply (UPS) tower.
  ups: {
    defs: aluDefs,
    art:
      `<rect x="32" y="16" width="64" height="96" rx="10" fill="#2e3036" stroke="#6a6c74" stroke-width="2.2"/>` +
      `<rect x="42" y="28" width="44" height="32" rx="5" fill="#181a1e" stroke="#4d4f57" stroke-width="1.5"/>` +
      `<path d="M67 33l-10 12h8l-4 10 12-13h-8z" fill="#30d158"/>` +
      `<rect x="44" y="72" width="40" height="6" rx="3" fill="#30d158"/>` +
      `<rect x="44" y="86" width="40" height="6" rx="3" fill="#52545c"/>`,
    small:
      `<rect x="4" y="1.8" width="8" height="12.4" rx="1.4" fill="#34363d" stroke="#707078" stroke-width="0.8"/>` +
      `<rect x="5.6" y="4" width="4.8" height="3.2" rx="0.6" fill="#30d158"/>`,
    names: ["uninterruptible-power-supply"],
  },
  // Classic anodized portable media player with click wheel.
  mediaPlayer: {
    defs: aluDefs + screenDefs,
    art:
      `<rect x="34" y="14" width="60" height="100" rx="11" fill="url(#alu)" stroke="#7c7c84" stroke-width="2.2"/>` +
      `<rect x="41" y="22" width="46" height="34" rx="4" fill="url(#scr)" stroke="#5c606c" stroke-width="1.5"/>` +
      `<circle cx="64" cy="84" r="20" fill="#f7f7fa" stroke="#a0a0a8" stroke-width="1.8"/>` +
      `<circle cx="64" cy="84" r="7.5" fill="url(#alu)" stroke="#a0a0a8" stroke-width="1.2"/>`,
    small:
      `<rect x="4.2" y="1.6" width="7.6" height="12.8" rx="1.4" fill="#d8d8e0" stroke="#707078" stroke-width="0.8"/>` +
      `<rect x="5.4" y="3" width="5.2" height="4" rx="0.5" fill="#3a82f7"/>` +
      `<circle cx="8" cy="10.8" r="2.2" fill="#f7f7fa" stroke="#8a8a92" stroke-width="0.6"/>`,
    names: ["multimedia-player", "pda"],
  },
  // LTO magnetic tape backup cartridge.
  tapeDrive: {
    defs: aluDefs,
    art:
      `<rect x="14" y="28" width="100" height="72" rx="10" fill="#3a3c44" stroke="#70727a" stroke-width="2.2"/>` +
      `<rect x="24" y="38" width="80" height="36" rx="5" fill="#ececf0"/>` +
      `<circle cx="46" cy="56" r="11" fill="#3a3c44"/><circle cx="46" cy="56" r="4.5" fill="#ececf0"/>` +
      `<circle cx="82" cy="56" r="11" fill="#3a3c44"/><circle cx="82" cy="56" r="4.5" fill="#ececf0"/>` +
      `<rect x="34" y="82" width="60" height="8" rx="4" fill="#0a84ff"/>`,
    small:
      `<rect x="1.8" y="3.5" width="12.4" height="9" rx="1.4" fill="#464850" stroke="#74767e" stroke-width="0.8"/>` +
      `<circle cx="5.6" cy="7.6" r="1.6" fill="#ececf0"/><circle cx="10.4" cy="7.6" r="1.6" fill="#ececf0"/>`,
    names: ["media-tape"],
  },
  // External Thunderbolt / FireWire studio drive.
  thunderboltDrive: {
    defs: aluDefs,
    art:
      `<rect x="18" y="24" width="92" height="80" rx="12" fill="url(#alu)" stroke="#7c7c84" stroke-width="2.2"/>` +
      `<rect x="18" y="84" width="92" height="20" rx="6" fill="url(#aluSide)"/>` +
      `<path d="M68 38L52 60h11l-5 16 18-22H65z" fill="#0a84ff"/>` +
      `<circle cx="94" cy="94" r="3" fill="#ffffff"/>`,
    small:
      `<rect x="2.2" y="3" width="11.6" height="10" rx="1.6" fill="#d4d4dc" stroke="#707078" stroke-width="0.8"/>` +
      line("M8.6 4.8L6.8 8h2.4L7.4 11.2", "#0a84ff", 1.1),
    names: ["drive-harddisk-ieee1394", "drive-thunderbolt", "drive-harddisk-thunderbolt"],
  },
};
