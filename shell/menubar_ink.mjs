// Adaptive menu bar ink selection matching macOS 27.3 Golden Gate:
// - Dark mode always uses light (white) ink.
// - Light mode with Show Menu Bar Background or Reduce Transparency uses dark ink
//   over the light frosted/solid bar.
// - Light mode with transparent bar adapts to the top-strip luminance behind the
//   menu bar: white ink up to ~0.84 (e.g. Nectar Day top strip avg 0.768, matching
//   mac27-light-srgb.png), flipping to dark ink over very bright/white wallpapers.

export const LIGHT_INK_MAX_LUMINANCE = 0.84;
export const NECTAR_DAY_TOP_LUMINANCE = 0.768;

export function hexLuminance(hex) {
    const s = String(hex ?? "").trim();
    if (!/^#[0-9a-fA-F]{6}$/.test(s)) return -1;
    const r = parseInt(s.slice(1, 3), 16);
    const g = parseInt(s.slice(3, 5), 16);
    const b = parseInt(s.slice(5, 7), 16);
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
}

export function rgbaStripLuminance(data) {
    if (!data || !data.length || data.length < 4) return -1;
    let sum = 0;
    let count = 0;
    for (let i = 0; i + 3 < data.length; i += 4) {
        const a = data[i + 3];
        if (a < 16) continue;
        const r = data[i];
        const g = data[i + 1];
        const b = data[i + 2];
        sum += (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255;
        count++;
    }
    return count > 0 ? sum / count : -1;
}

export function useLightInk(opts) {
    if (!opts) return false;
    if (opts.dark) return true;
    if (opts.menuBarBackground || opts.reduceTransparency) return false;
    const wp = String(opts.wallpaper ?? "").trim();
    if (/^#[0-9a-fA-F]{6}$/.test(wp)) {
        const lum = hexLuminance(wp);
        return lum >= 0 && lum <= LIGHT_INK_MAX_LUMINANCE;
    }
    if (wp.startsWith("/")) {
        const sampled = Number(opts.sampledLuminance);
        if (Number.isFinite(sampled) && sampled >= 0)
            return sampled <= LIGHT_INK_MAX_LUMINANCE;
        return true;
    }
    return NECTAR_DAY_TOP_LUMINANCE <= LIGHT_INK_MAX_LUMINANCE;
}
