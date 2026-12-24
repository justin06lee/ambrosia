// Pure Math Notes line-by-line equation & variable evaluator for Ambrosia Calculator.
// Shared between QML (MathNotesPanel.qml) and Bun tests (calculator/mathnotes.test.ts).

const FUNCS = Object.assign(Object.create(null), {
    sqrt: (a) => Math.sqrt(a),
    cbrt: (a) => Math.cbrt(a),
    abs: (a) => Math.abs(a),
    sin: (a) => Math.sin(a),
    cos: (a) => Math.cos(a),
    tan: (a) => Math.tan(a),
    asin: (a) => Math.asin(a),
    acos: (a) => Math.acos(a),
    atan: (a) => Math.atan(a),
    atan2: (y, x) => Math.atan2(y, x),
    sinh: (a) => Math.sinh(a),
    cosh: (a) => Math.cosh(a),
    tanh: (a) => Math.tanh(a),
    hypot: (...xs) => {
        let m = 0;
        for (const v of xs) {
            const a = Math.abs(v);
            if (!Number.isFinite(a)) return a;
            if (a > m) m = a;
        }
        if (m === 0) return 0;
        let sum = 0;
        for (const v of xs) {
            const r = v / m;
            sum += r * r;
        }
        return m * Math.sqrt(sum);
    },
    deg: (a) => a * 180 / Math.PI,
    rad: (a) => a * Math.PI / 180,
    ln: (a) => Math.log(a),
    log: (a) => Math.log10(a),
    log10: (a) => Math.log10(a),
    log2: (a) => Math.log2(a),
    exp: (a) => Math.exp(a),
    round: (a) => Math.round(a),
    floor: (a) => Math.floor(a),
    ceil: (a) => Math.ceil(a),
    trunc: (a) => Math.trunc(a),
    sign: (a) => Math.sign(a),
    min: (...xs) => (xs.length ? xs.reduce((a, b) => (Number.isNaN(a) || Number.isNaN(b) ? NaN : (b < a ? b : a)), xs[0]) : NaN),
    max: (...xs) => (xs.length ? xs.reduce((a, b) => (Number.isNaN(a) || Number.isNaN(b) ? NaN : (b > a ? b : a)), xs[0]) : NaN),
    sum: (...xs) => xs.reduce((acc, v) => acc + v, 0),
    avg: (...xs) => (xs.length ? xs.reduce((acc, v) => acc + v, 0) / xs.length : NaN),
    mean: (...xs) => (xs.length ? xs.reduce((acc, v) => acc + v, 0) / xs.length : NaN),
    median: (...xs) => {
        if (!xs.length || xs.some(v => !Number.isFinite(v))) return NaN;
        const sorted = xs.slice().sort((a, b) => a - b);
        const mid = Math.floor(sorted.length / 2);
        return sorted.length % 2 === 1 ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
    },
    mod: (a, b) => (b === 0 ? NaN : ((a % b) + b) % b),
    gcd: (a, b) => {
        let x = Math.abs(Math.trunc(a)), y = Math.abs(Math.trunc(b));
        if (!Number.isSafeInteger(x) || !Number.isSafeInteger(y)) return NaN;
        while (y !== 0) { const t = x % y; x = y; y = t; }
        return x;
    },
    lcm: (a, b) => {
        const x = Math.abs(Math.trunc(a)), y = Math.abs(Math.trunc(b));
        if (!Number.isSafeInteger(x) || !Number.isSafeInteger(y)) return NaN;
        if (x === 0 || y === 0) return 0;
        let p = x, q = y;
        while (q !== 0) { const t = p % q; p = q; q = t; }
        return (x / p) * y;
    },
    clamp: (x, lo, hi) => Math.min(Math.max(x, lo), hi),
    pow: (a, b) => Math.pow(a, b),
});

function factorial(n) {
    if (!Number.isInteger(n) || n < 0 || n > 170)
        return NaN;
    let out = 1;
    for (let i = 2; i <= n; ++i)
        out *= i;
    return out;
}

function tokenize(expr) {
    const s = String(expr ?? "")
        .replace(/[×·]/g, "*")
        .replace(/[÷]/g, "/")
        .replace(/[−–]/g, "-")
        .replace(/π/g, "pi");
    const tokens = [];
    let i = 0;
    while (i < s.length) {
        const ch = s[i];
        if (/\s/.test(ch)) {
            i++;
            continue;
        }
        // Allow leading currency symbols on numbers in budget Math Notes ($1,200, €50, £25, ¥5000, ₩10,000)
        if ("$€£¥₩".includes(ch) && /[0-9.]/.test(s[i + 1] ?? "")) {
            i++;
            continue;
        }
        // Hex (0x...), binary (0b...), and octal (0o...) integer literals
        if (ch === "0" && i + 2 < s.length && (s[i + 1] === "x" || s[i + 1] === "X" || s[i + 1] === "b" || s[i + 1] === "B" || s[i + 1] === "o" || s[i + 1] === "O")) {
            const prefix = s[i + 1].toLowerCase();
            const radix = prefix === "x" ? 16 : prefix === "b" ? 2 : 8;
            const re = prefix === "x" ? /[0-9a-fA-F]/ : prefix === "b" ? /[01]/ : /[0-7]/;
            let j = i + 2;
            while (j < s.length && re.test(s[j])) j++;
            if (j > i + 2) {
                const val = parseInt(s.slice(i + 2, j), radix);
                if (!Number.isSafeInteger(val)) return null;
                tokens.push({ type: "num", value: val });
                i = j;
                continue;
            }
        }
        if (/[0-9.]/.test(ch)) {
            let start = i;
            let dot = ch === ".";
            i++;
            while (i < s.length) {
                if (/[0-9]/.test(s[i])) {
                    i++;
                } else if (!dot && s[i] === ".") {
                    dot = true;
                    i++;
                } else if (!dot && s[i] === "," && /^\d{3}(?!\d)/.test(s.slice(i + 1))) {
                    i++;
                } else {
                    break;
                }
            }
            if (i < s.length && (s[i] === "e" || s[i] === "E") && /[0-9+-]/.test(s[i + 1] ?? "")) {
                i++;
                if (s[i] === "+" || s[i] === "-") i++;
                while (i < s.length && /[0-9]/.test(s[i])) i++;
            }
            const raw = s.slice(start, i).replace(/,/g, "");
            const val = Number(raw);
            if (!Number.isFinite(val)) return null;
            tokens.push({ type: "num", value: val });
            continue;
        }
        if (/[a-zA-Z_]/.test(ch)) {
            let start = i;
            i++;
            while (i < s.length && /[a-zA-Z0-9_]/.test(s[i])) i++;
            tokens.push({ type: "id", value: s.slice(start, i) });
            continue;
        }
        if ("+-*/^()%!,".includes(ch)) {
            tokens.push({ type: "op", value: ch });
            i++;
            continue;
        }
        return null;
    }
    // Insert implicit multiplication: 2pi, 2(3+4), (2)(3), 3x, x(2) (only when id is NOT a function)
    const out = [];
    for (let k = 0; k < tokens.length; ++k) {
        const cur = tokens[k];
        if (out.length > 0) {
            const prev = out[out.length - 1];
            const prevVal = prev.type === "num" || (prev.type === "op" && (prev.value === ")" || prev.value === "%" || prev.value === "!"))
                || (prev.type === "id" && !Object.prototype.hasOwnProperty.call(FUNCS, prev.value.toLowerCase()));
            const curStarts = cur.type === "num" || cur.type === "id" || (cur.type === "op" && cur.value === "(");
            if (prevVal && curStarts) {
                if (!(prev.type === "id" && cur.type === "op" && cur.value === "("))
                    out.push({ type: "op", value: "*" });
            }
        }
        out.push(cur);
    }
    return out;
}

export function evaluateExpr(expr, vars = {}) {
    const tokens = tokenize(expr);
    if (!tokens || tokens.length === 0)
        return NaN;
    let pos = 0;
    let depth = 0;
    const MAX_DEPTH = 64;
    const peek = () => tokens[pos] ?? null;
    const take = () => tokens[pos++];

    function parseAdd() {
        if (++depth > MAX_DEPTH) return NaN;
        let left = parseMul();
        while (peek() && peek().type === "op" && (peek().value === "+" || peek().value === "-")) {
            const op = take().value;
            const rhsStart = pos;
            const right = parseMul();
            const isPctTerm = pos > rhsStart && tokens[pos - 1].type === "op" && tokens[pos - 1].value === "%"
                && !tokens.slice(rhsStart, pos - 1).some(t => t.type === "op" && (t.value === "*" || t.value === "/" || t.value === "^"));
            if (isPctTerm)
                left = op === "+" ? left * (1 + right) : left * (1 - right);
            else
                left = op === "+" ? left + right : left - right;
        }
        --depth;
        return left;
    }

    function parseMul() {
        let left = parsePow();
        while (peek() && peek().type === "op" && (peek().value === "*" || peek().value === "/")) {
            const op = take().value;
            const right = parsePow();
            left = op === "*" ? left * right : left / right;
        }
        return left;
    }

    function parsePow() {
        if (++depth > MAX_DEPTH) return NaN;
        let base = parseUnary();
        if (peek() && peek().type === "op" && peek().value === "^") {
            take();
            const exp = parsePow();
            --depth;
            return Math.pow(base, exp);
        }
        --depth;
        return base;
    }

    function parseUnary() {
        if (++depth > MAX_DEPTH) return NaN;
        if (peek() && peek().type === "op" && (peek().value === "+" || peek().value === "-")) {
            const op = take().value;
            const val = parseUnary();
            --depth;
            return op === "-" ? -val : val;
        }
        const val = parsePostfix();
        --depth;
        return val;
    }

    function parsePostfix() {
        let val = parsePrimary();
        while (peek() && peek().type === "op" && (peek().value === "%" || peek().value === "!")) {
            const op = take().value;
            val = op === "%" ? val / 100 : factorial(val);
        }
        return val;
    }

    function parsePrimary() {
        const tok = peek();
        if (!tok) return NaN;
        if (tok.type === "num") {
            take();
            return tok.value;
        }
        if (tok.type === "id") {
            take();
            const low = tok.value.toLowerCase();
            if (peek() && peek().type === "op" && peek().value === "(" && Object.prototype.hasOwnProperty.call(FUNCS, low)) {
                take(); // '('
                const args = [];
                if (!(peek() && peek().type === "op" && peek().value === ")")) {
                    args.push(parseAdd());
                    while (peek() && peek().type === "op" && peek().value === ",") {
                        take();
                        args.push(parseAdd());
                    }
                }
                if (!peek() || peek().type !== "op" || peek().value !== ")")
                    return NaN;
                take();
                return FUNCS[low](...args);
            }
            if (Object.prototype.hasOwnProperty.call(vars, tok.value))
                return vars[tok.value];
            if (Object.prototype.hasOwnProperty.call(vars, low))
                return vars[low];
            return NaN;
        }
        if (tok.type === "op" && tok.value === "(") {
            take();
            const val = parseAdd();
            if (!peek() || peek().type !== "op" || peek().value !== ")")
                return NaN;
            take();
            return val;
        }
        return NaN;
    }

    const res = parseAdd();
    if (pos !== tokens.length || !Number.isFinite(res))
        return NaN;
    return res;
}

export function formatNumber(value, options = {}) {
    if (!Number.isFinite(value))
        return "";
    const places = Number.isInteger(options.places) ? Math.max(0, Math.min(12, options.places)) : 8;
    const grouped = options.grouped !== false;
    const cleaned = Math.abs(value) < 1e-12 ? 0 : value;
    const abs = Math.abs(cleaned);
    if (abs >= 1e12 || (abs > 0 && abs < 1e-6))
        return cleaned.toPrecision(Math.min(8, places + 1)).replace(/\.?0+e/, "e");
    const fixed = Number(cleaned.toFixed(places));
    if (!grouped)
        return String(fixed);
    const parts = String(fixed).split(".");
    parts[0] = parts[0].replace(/\B(?=(\d{3})+(?!\d))/g, ",");
    return parts.join(".");
}

export function evaluateMathNotes(text, options = {}) {
    const rawLines = String(text ?? "").split("\n");
    const vars = Object.assign(Object.create(null), {
        pi: Math.PI,
        e: Math.E,
        tau: Math.PI * 2,
        phi: (1 + Math.sqrt(5)) / 2,
        ans: 0,
    });
    const lines = [];

    for (let idx = 0; idx < rawLines.length; ++idx) {
        const line = rawLines[idx];
        const trimmed = line.trim();
        if (trimmed === "" || trimmed.startsWith("#") || trimmed.startsWith("//")) {
            lines.push({ lineIndex: idx, kind: "text", value: NaN, formatted: "", showInline: false });
            continue;
        }

        // Case 1: trailing '=' evaluation ("rent + utilities =" or "sqrt(9) =")
        if (/=\s*$/.test(trimmed)) {
            const lhs = trimmed.replace(/=\s*$/, "").trim();
            const val = evaluateExpr(lhs, vars);
            if (Number.isFinite(val)) {
                vars.ans = val;
                lines.push({
                    lineIndex: idx,
                    kind: "eval",
                    value: val,
                    formatted: formatNumber(val, options),
                    showInline: true,
                });
            } else {
                lines.push({ lineIndex: idx, kind: "text", value: NaN, formatted: "", showInline: false });
            }
            continue;
        }

        // Case 2: variable assignment ("name = expr")
        const assignM = trimmed.match(/^([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*(.+)$/);
        if (assignM) {
            const name = assignM[1];
            const rhs = assignM[2].trim();
            const val = evaluateExpr(rhs, vars);
            if (Number.isFinite(val)) {
                vars[name] = val;
                vars[name.toLowerCase()] = val;
                vars.ans = val;
                const isPlainLiteral = /^[-+]?[$€£¥₩]?\d[\d,]*(?:\.\d+)?%?$/.test(rhs);
                lines.push({
                    lineIndex: idx,
                    kind: "assign",
                    name: name,
                    value: val,
                    formatted: formatNumber(val, options),
                    showInline: !isPlainLiteral,
                });
            } else {
                lines.push({ lineIndex: idx, kind: "text", value: NaN, formatted: "", showInline: false });
            }
            continue;
        }

        lines.push({ lineIndex: idx, kind: "text", value: NaN, formatted: "", showInline: false });
    }

    return { lines, vars };
}

export function formatNotesExport(text, options = {}) {
    const rawLines = String(text ?? "").split("\n");
    const solved = evaluateMathNotes(text, options);
    return rawLines.map((line, i) => {
        const entry = solved.lines[i];
        if (!entry || !entry.showInline || !entry.formatted)
            return line;
        if (entry.kind === "eval")
            return line.replace(/\s*$/, "") + " " + entry.formatted;
        return line + "  // = " + entry.formatted;
    }).join("\n");
}
