// System-wide font defaults: which families answer to sans-serif / monospace /
// system-ui, and how glyphs are rasterized (see DESIGN.md › Typography).

import * as t from "../../../design/tokens";
import { HEADER } from "./shared";

const prefer = (alias: string, families: readonly string[]) =>
  `  <alias binding="same">
    <family>${alias}</family>
    <prefer>
${families.map((f) => `      <family>${f}</family>`).join("\n")}
    </prefer>
  </alias>`;

const assign = (name: string, value: string) =>
  `    <edit name="${name}" mode="assign">${value}</edit>`;

const uiStack = [...t.font.uiPreferred, ...t.font.ui, ...t.font.uiScripts];
const monoStack = [...t.font.monoPreferred, ...t.font.mono];

export const fontconfig = () => `<?xml version="1.0"?>
<!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
<!-- ${HEADER} -->
<fontconfig>
  <match target="font">
${assign("antialias", "<bool>true</bool>")}
${assign("hinting", "<bool>true</bool>")}
${assign("hintstyle", "<const>hintslight</const>")}
${assign("rgba", "<const>none</const>")}
${assign("lcdfilter", "<const>lcdnone</const>")}
${assign("embeddedbitmap", "<bool>false</bool>")}
  </match>

${prefer(t.font.uiAlias, uiStack)}
${prefer("sans-serif", uiStack)}
${prefer("system-ui", uiStack)}
${prefer("ui-sans-serif", uiStack)}
${prefer("-apple-system", uiStack)}
${prefer("BlinkMacSystemFont", uiStack)}
${prefer("monospace", monoStack)}
${prefer("ui-monospace", monoStack)}
${prefer("SFMono-Regular", monoStack)}
${prefer("Menlo", monoStack)}
</fontconfig>
`;

/**
 * Slight hinting runs FreeType's autofitter, whose stem darkening is opt-in.
 * Qt fakes bold on top of Inter Variable's own Bold, because the variable
 * file says Regular in its OS/2 table; QT_NO_SYNTHESIZED_BOLD stops that.
 */
export const fontEnvironment = () =>
  `# ${HEADER}\nFREETYPE_PROPERTIES="autofitter:no-stem-darkening=0 cff:no-stem-darkening=0"\nQT_NO_SYNTHESIZED_BOLD=1\n`;
