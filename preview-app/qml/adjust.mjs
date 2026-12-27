// Pure color-adjustment math for Preview's Adjust Color HUD (AdjustColorCard.qml).
// Computes real 1st-99th percentile levels from the image's RGB histogram and
// clamps interactive levels handles cleanly.

export function computeAutoLevels(hist) {
    if (!hist || !Array.isArray(hist.r) || !Array.isArray(hist.g) || !Array.isArray(hist.b))
        return { ok: false, levelLow: 0.0, levelMid: 0.5, levelHigh: 1.0 };
    const n = Math.min(hist.r.length, hist.g.length, hist.b.length);
    if (n < 4)
        return { ok: false, levelLow: 0.0, levelMid: 0.5, levelHigh: 1.0 };

    const combined = new Array(n);
    let total = 0;
    for (let i = 0; i < n; ++i) {
        const v = Math.max(0, Number(hist.r[i]) || 0)
            + Math.max(0, Number(hist.g[i]) || 0)
            + Math.max(0, Number(hist.b[i]) || 0);
        combined[i] = v;
        total += v;
    }
    if (!(total > 0))
        return { ok: false, levelLow: 0.0, levelMid: 0.5, levelHigh: 1.0 };

    let acc = 0;
    let lowBin = 0;
    let highBin = n - 1;
    const lowTarget = total * 0.01;
    const highTarget = total * 0.99;
    for (let i = 0; i < n; ++i) {
        acc += combined[i];
        if (acc >= lowTarget) {
            lowBin = i;
            break;
        }
    }
    acc = 0;
    for (let i = 0; i < n; ++i) {
        acc += combined[i];
        if (acc >= highTarget) {
            highBin = i;
            break;
        }
    }

    const low = Math.max(0, Math.min(0.45, lowBin / (n - 1)));
    const high = Math.max(Math.min(1.0, Math.max(low + 0.1, highBin / (n - 1))), 0.55);
    return {
        ok: true,
        levelLow: Math.round(low * 1000) / 1000,
        levelMid: 0.5,
        levelHigh: Math.round(high * 1000) / 1000,
    };
}

export function clampLevels(which, ratio, curLow, curMid, curHigh) {
    const r = Math.max(0, Math.min(1, Number(ratio) || 0));
    const gap = 0.05;
    if (which === "low")
        return { levelLow: Math.min(r, curMid - gap), levelMid: curMid, levelHigh: curHigh };
    if (which === "high")
        return { levelLow: curLow, levelMid: curMid, levelHigh: Math.max(r, curMid + gap) };
    return { levelLow: curLow, levelMid: Math.max(curLow + gap, Math.min(curHigh - gap, r)), levelHigh: curHigh };
}
