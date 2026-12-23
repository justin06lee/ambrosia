// The Programmer view's arithmetic, apart from its window so it can be
// tested (calculator/prog.test.ts): whole numbers of 64 bits without a
// sign, as a Mac's Programmer calculator keeps them (−1 is
// FFFFFFFFFFFFFFFF, and 18,446,744,073,709,551,615 in base 10), shown in
// base 8, 10 or 16. A state is what has been typed since AC, as calc.mjs's
// is: a row of numbers, operators, brackets and what stands before a
// value (NOT, NEG), the result once = has been pressed, and the base.
// press(state, key) gives the next state and never changes the one given.
//
// A number is { n, typed }: its value as two halves of 32 bits ([high,
// low]: the window's JavaScript has no BigInt), and whether it is being
// typed (digits join it) or was put in whole (a result carried on, a
// paste: the next digit begins a new one). Numbers have no base of their
// own: all are shown in the state's. An operator is { op }, what stands
// before a value { pre }, an opening bracket { open } with the function
// it belongs to ("" for none), a closing one { close }.
//
// Keys: "0" to "9", "A" to "F", "FF", "00", "+", "−", "×", "÷", "mod",
// "AND", "OR", "XOR", "NOR", "X<<Y", "X>>Y", and "<<", ">>", "RoL", "RoR"
// (by one: the 1 is typed for you and may be typed over), "NOT", "NEG",
// "flip8", "flip16", "(", ")", "=", "ac", "back".
//
// What binds tighter, as a Mac's was found to (2026-12-03, by sums typed
// into it): × ÷ mod, then AND, then + −, then the shifts and rotations,
// then XOR, then OR and NOR; each from the left.

const W = 4294967296;
export const zero = [0, 0];
const one = [0, 1];
const most = [4294967295, 4294967295];

function u(high, low) {
    return [high >>> 0, low >>> 0];
}
export function fromNumber(x) {
    return u(Math.floor(x / W), x % W);
}
function isZero(a) {
    return a[0] === 0 && a[1] === 0;
}
function compare(a, b) {
    return a[0] !== b[0] ? (a[0] < b[0] ? -1 : 1) : a[1] !== b[1] ? (a[1] < b[1] ? -1 : 1) : 0;
}
function add(a, b) {
    const low = a[1] + b[1];
    return u(a[0] + b[0] + (low >= W ? 1 : 0), low);
}
function not(a) {
    return u(~a[0], ~a[1]);
}
function negated(a) {
    return add(not(a), one);
}
function subtract(a, b) {
    return add(a, negated(b));
}
// In limbs of 16 bits, so no product leaves a double's whole numbers.
function limbs(a) {
    return [a[1] & 0xffff, a[1] >>> 16, a[0] & 0xffff, a[0] >>> 16];
}
function fromLimbs(l) {
    return u((l[3] & 0xffff) * 65536 + (l[2] & 0xffff), (l[1] & 0xffff) * 65536 + (l[0] & 0xffff));
}
function multiply(a, b) {
    const x = limbs(a), y = limbs(b), out = [0, 0, 0, 0];
    for (let i = 0; i < 4; ++i) {
        let carry = 0;
        for (let j = 0; i + j < 4; ++j) {
            const t = out[i + j] + x[i] * y[j] + carry;
            out[i + j] = t % 65536;
            carry = Math.floor(t / 65536);
        }
    }
    return fromLimbs(out);
}
function shiftLeft(a, by) {
    if (by <= 0)
        return a;
    if (by >= 64)
        return zero;
    if (by >= 32)
        return u(a[1] << (by - 32), 0);
    return u((a[0] << by) | (a[1] >>> (32 - by)), a[1] << by);
}
function shiftRight(a, by) {
    if (by <= 0)
        return a;
    if (by >= 64)
        return zero;
    if (by >= 32)
        return u(0, a[0] >>> (by - 32));
    return u(a[0] >>> by, (a[1] >>> by) | (a[0] << (32 - by)));
}
function or(a, b) {
    return u(a[0] | b[0], a[1] | b[1]);
}
function rotateLeft(a, by) {
    by = ((by % 64) + 64) % 64;
    return by === 0 ? a : or(shiftLeft(a, by), shiftRight(a, 64 - by));
}
// [a ÷ b, a mod b]; by nothing, 0 and a, as a Mac's says.
function divide(a, b) {
    if (isZero(b))
        return [zero, a];
    let quotient = zero, rest = zero;
    for (let bit = 63; bit >= 0; --bit) {
        rest = shiftLeft(rest, 1);
        if (!isZero(shiftRight(a, bit)) && (shiftRight(a, bit)[1] & 1))
            rest = or(rest, one);
        if (compare(rest, b) >= 0) {
            rest = subtract(rest, b);
            quotient = or(quotient, shiftLeft(one, bit));
        }
    }
    return [quotient, rest];
}
// How far a shift or a rotation goes: 64 for anything that large.
function count(a) {
    return a[0] !== 0 || a[1] > 64 ? 64 : a[1];
}
// The bytes (or the words of 16 bits) a value takes, turned end for end:
// 1234 is 3412, 123 is 2301, 12345678 by words 56781234.
function flipped(a, bits) {
    let parts = [];
    for (let rest = a; !isZero(rest); rest = shiftRight(rest, bits))
        parts.push(rest[1] & (bits === 8 ? 0xff : 0xffff));
    let out = zero;
    for (const part of parts)
        out = or(shiftLeft(out, bits), [0, part]);
    return out;
}

const figures = "0123456789ABCDEF";
// A value's digits in a base.
export function digits(a, base) {
    if (!a || !Number.isInteger(base) || base < 2 || base > 16 || isZero(a))
        return "0";
    let out = "";
    const by = [0, base];
    for (let rest = a; !isZero(rest);) {
        const parted = divide(rest, by);
        out = figures[parted[1][1]] + out;
        rest = parted[0];
    }
    return out;
}
// Digits in a base as a value, or null when they are none, or too many.
export function parsed(text, base) {
    if (typeof text !== "string" || text === "" || !Number.isInteger(base) || base < 2 || base > 16)
        return null;
    let out = zero;
    const by = [0, base];
    for (const letter of text.toUpperCase()) {
        const digit = figures.indexOf(letter);
        if (digit < 0 || digit >= base)
            return null;
        // out × base + digit must stay under 2 to the 64.
        if (compare(out, divide(subtract(most, [0, digit]), by)[0]) > 0)
            return null;
        out = add(multiply(out, by), [0, digit]);
    }
    return out;
}

const tight = ["+", "−", "×", "÷"];
const worded = ["mod", "AND", "OR", "XOR", "NOR", "<<", ">>", "RoL", "RoR"];
// From the loosest to the tightest.
const levels = [["OR", "NOR"], ["XOR"], ["<<", ">>", "RoL", "RoR"], ["+", "−"], ["AND"], ["×", "÷", "mod"]];
const prefixes = Object.assign(Object.create(null), { NOT: "NOT ", NEG: "NEG " });
const functions = Object.assign(Object.create(null), { "": "(", flip8: "flip₈(", flip16: "flip₁₆(" });
// A key that puts in an operator and the 1 it goes by.
const byOne = Object.assign(Object.create(null), { "<<": "<<", ">>": ">>", RoL: "RoL", RoR: "RoR" });
const keyOps = Object.assign(Object.create(null), { "X<<Y": "<<", "X>>Y": ">>" });

export function start(base = 16) {
    return { tokens: [], result: null, asked: "", base: base, cleared: false };
}

function isNumber(token) {
    return token !== undefined && token.n !== undefined;
}
function endsValue(token) {
    return token !== undefined && (token.n !== undefined || token.close === true);
}

function applied(op, a, b) {
    switch (op) {
    case "+": return add(a, b);
    case "−": return subtract(a, b);
    case "×": return multiply(a, b);
    case "÷": return divide(a, b)[0];
    case "mod": return divide(a, b)[1];
    case "AND": return u(a[0] & b[0], a[1] & b[1]);
    case "OR": return or(a, b);
    case "XOR": return u(a[0] ^ b[0], a[1] ^ b[1]);
    case "NOR": return not(or(a, b));
    case "<<": return shiftLeft(a, count(b));
    case ">>": return shiftRight(a, count(b));
    case "RoL": return rotateLeft(a, count(b) % 64);
    case "RoR": return rotateLeft(a, 64 - count(b) % 64);
    }
    return zero;
}

// The row as = would take it: nothing left hanging at its end, and every
// bracket closed.
function completed(tokens) {
    const list = tokens.slice();
    while (list.length > 0 && !endsValue(list[list.length - 1]))
        list.pop();
    let depth = 0;
    for (const token of list)
        depth += token.open !== undefined ? 1 : token.close ? -1 : 0;
    for (; depth > 0; --depth)
        list.push({ close: true });
    return list;
}

export function evaluate(tokens) {
    const list = completed(tokens);
    if (list.length === 0)
        return zero;
    let at = 0;
    let recDepth = 0;
    const MAX_DEPTH = 64;
    function value() {
        const token = list[at++];
        if (token === undefined)
            return zero;
        if (token.pre !== undefined) {
            if (++recDepth > MAX_DEPTH) {
                --recDepth;
                return zero;
            }
            try {
                const v = value();
                return token.pre === "NOT" ? not(v) : negated(v);
            } finally {
                --recDepth;
            }
        }
        if (token.open !== undefined) {
            if (++recDepth > MAX_DEPTH) {
                --recDepth;
                return zero;
            }
            try {
                const v = level(0);
                if (list[at] !== undefined && list[at].close)
                    ++at;
                return token.open === "flip8" ? flipped(v, 8) : token.open === "flip16" ? flipped(v, 16) : v;
            } finally {
                --recDepth;
            }
        }
        return token.n !== undefined ? token.n : zero;
    }
    function level(depth) {
        if (depth >= levels.length)
            return value();
        let v = level(depth + 1);
        while (list[at] !== undefined && levels[depth].includes(list[at].op)) {
            const op = list[at++].op;
            v = applied(op, v, level(depth + 1));
        }
        return v;
    }
    return level(0);
}

function grouped(whole) {
    return whole.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

// A value as the display shows it: base 10 with its thousands apart, the
// others with their base written small after them.
export function format(a, base) {
    const text = digits(a, base);
    return base === 10 ? grouped(text) : text + (base === 16 ? "₁₆" : base === 8 ? "₈" : "₂");
}

function shown(token, base) {
    if (token.op !== undefined)
        return tight.includes(token.op) ? token.op : " " + token.op + " ";
    if (token.pre !== undefined)
        return prefixes[token.pre];
    if (token.open !== undefined)
        return functions[token.open] ?? "(";
    if (token.close)
        return ")";
    return format(token.n, base);
}

export function expression(tokens, base) {
    return tokens.map(token => shown(token, base)).join("");
}

// What the display says: the sum as typed; once = is pressed the result,
// under the sum that gave it.
export function display(state) {
    const base = state.base ?? 16;
    if (state.result !== null)
        return { main: format(state.result, base), top: expression(state.tokens, base) };
    return { main: state.tokens.length === 0 ? format(zero, base) : expression(state.tokens, base), top: "" };
}

// The value the bits are of: the result, or the number being typed (none
// right after an operator: nothing, as a Mac's shows).
export function current(state) {
    if (!state || typeof state !== "object")
        return zero;
    if (state.result !== null && state.result !== undefined)
        return state.result;
    const tokens = Array.isArray(state.tokens) ? state.tokens : [];
    const last = tokens[tokens.length - 1];
    return isNumber(last) ? last.n : zero;
}
// Its 64 bits, the highest first.
export function bits(state) {
    const v = current(state), out = [];
    for (let bit = 63; bit >= 0; --bit)
        out.push(bit >= 32 ? (v[0] >>> (bit - 32)) & 1 : (v[1] >>> bit) & 1);
    return out;
}
// A bit clicked: the number being typed (or the result, a new sum's
// first number) with that bit the other way. Nothing right after an
// operator.
export function toggled(state, bit) {
    const mask = shiftLeft(one, bit);
    const flip = (v) => u(v[0] ^ mask[0], v[1] ^ mask[1]);
    const tokens = state.result !== null ? [{ n: state.result, typed: true }] : state.tokens.slice();
    if (tokens.length === 0)
        tokens.push({ n: zero, typed: true });
    const last = tokens[tokens.length - 1];
    if (!isNumber(last))
        return state;
    tokens[tokens.length - 1] = { n: flip(last.n), typed: true };
    return { tokens: tokens, result: null, asked: "", base: state.base ?? 16, cleared: false };
}
// The character the value is: "ascii" by its low seven bits, "unicode" by
// the whole of it. "" for none, or one that can't be seen.
export function character(state, mode) {
    const v = current(state);
    if (mode === "ascii") {
        const code = v[1] & 0x7f;
        return v[0] === 0 && v[1] < 128 && code > 32 && code < 127 ? String.fromCharCode(code) : "";
    }
    if (mode !== "unicode" || v[0] !== 0)
        return "";
    const code = v[1];
    if (code <= 32 || (code >= 127 && code < 161) || (code >= 0xd800 && code <= 0xdfff) || code > 0x10ffff)
        return "";
    return String.fromCodePoint(code);
}

// Whether a key can be pressed in a base: the digits it has.
export function allowed(base, key) {
    if (key === "FF")
        return base === 16;
    if (key.length === 1 && figures.includes(key))
        return figures.indexOf(key) < base;
    return true;
}

// What the clear key says: C while there is something typed that it would
// take away, AC otherwise.
export function clearLabel(state) {
    return state.result === null && state.tokens.length > 0 && !state.cleared ? "C" : "AC";
}

export function withBase(state, base) {
    return Object.assign({}, state, { base: base });
}

// What Copy takes: the result, or the number being typed, in the base.
export function copied(state) {
    return digits(current(state), state.base ?? 16);
}

function parsePastedForBase(text, base) {
    let cleaned = String(text ?? "").trim().replace(/[,\s\u00a0\u202f_]/g, "").replace(/[−–]/g, "-");
    let neg = false;
    if (base === 10) {
        if (cleaned.startsWith("-")) {
            neg = true;
            cleaned = cleaned.slice(1);
        } else if (cleaned.startsWith("+")) {
            cleaned = cleaned.slice(1);
        }
    } else if (base === 16) {
        cleaned = cleaned.replace(/^0x/i, "").replace(/₁₆$/, "");
    } else if (base === 8) {
        cleaned = cleaned.replace(/^0o/i, "").replace(/₈$/, "");
    } else if (base === 2) {
        cleaned = cleaned.replace(/^0b/i, "").replace(/₂$/, "");
    }
    const v = parsed(cleaned, base);
    if (v === null)
        return null;
    return neg ? negated(v) : v;
}

// The text of a paste as a state to go on from, or null when it is no
// number in the base (0x / ₁₆ in base 16, 0o / ₈ in base 8, signed in base 10).
export function pasted(state, text) {
    const base = state.base ?? 16;
    const v = parsePastedForBase(text, base);
    if (v === null)
        return null;
    const tokens = state.result !== null ? [] : state.tokens.slice();
    if (isNumber(tokens[tokens.length - 1]))
        tokens.pop();
    else if (endsValue(tokens[tokens.length - 1]))
        tokens.push({ op: "×" });
    tokens.push({ n: v, typed: false });
    return { tokens: tokens, result: null, asked: "", base: base, cleared: false };
}

// Where the value that ends the row begins: a number, or a bracket's
// opening, with what stands before either (NOT, NEG).
function valueStart(tokens) {
    let at = tokens.length - 1;
    if (tokens[at].close) {
        let depth = 0;
        for (; at >= 0; --at) {
            depth += tokens[at].close ? 1 : tokens[at].open !== undefined ? -1 : 0;
            if (depth === 0)
                break;
        }
        at = Math.max(0, at);
    }
    while (at > 0 && tokens[at - 1].pre !== undefined)
        --at;
    return at;
}

export function press(state, key) {
    const base = state.base ?? 16;
    const done = state.result !== null;
    let tokens = state.tokens.slice();
    const next = (list) => ({ tokens: list, result: null, asked: "", base: base, cleared: false });
    const carried = () => [{ n: state.result, typed: false }];
    const last = tokens[tokens.length - 1];

    if (key === "ac") {
        if (clearLabel(state) === "AC")
            return start(base);
        // C: the number being typed goes; the key is AC from then on.
        if (isNumber(last))
            tokens.pop();
        return tokens.length === 0 ? start(base) : Object.assign(next(tokens), { cleared: true });
    }
    if (key === "FF" || key === "00") {
        const once = press(state, key[0]);
        return once === state ? state : press(once, key[0]);
    }
    if (key.length === 1 && figures.includes(key)) {
        const digit = figures.indexOf(key);
        if (digit >= base)
            return state;
        if (done)
            tokens = [];
        let at = tokens[tokens.length - 1];
        // After a bracket a new number begins, multiplied by it.
        if (at !== undefined && at.close) {
            tokens.push({ op: "×" });
            at = undefined;
        }
        if (isNumber(at) && at.typed) {
            const more = parsed(digits(at.n, base) + key, base);
            if (more === null)
                return state;
            tokens[tokens.length - 1] = { n: more, typed: true };
        } else {
            // A number pasted or carried on gives way to the one typed.
            if (isNumber(at))
                tokens.pop();
            tokens.push({ n: [0, digit], typed: true });
        }
        return next(tokens);
    }
    const op = keyOps[key] ?? byOne[key] ?? (tight.includes(key) || worded.includes(key) ? key : undefined);
    if (op !== undefined) {
        if (done)
            tokens = carried();
        if (tokens.length === 0)
            tokens.push({ n: zero, typed: true });
        const at = tokens[tokens.length - 1];
        if (endsValue(at))
            tokens.push({ op: op });
        else if (at.op !== undefined)
            tokens[tokens.length - 1] = { op: op };
        else
            return state; // right after an opening bracket, or NOT
        if (byOne[key] !== undefined)
            tokens.push({ n: one, typed: true });
        return next(tokens);
    }
    if (key === "=") {
        if (done || tokens.length === 0)
            return state;
        tokens = completed(tokens);
        if (tokens.length === 0)
            return state;
        return { tokens: tokens, result: evaluate(tokens), asked: expression(tokens, base), base: base, cleared: false };
    }
    if (key === "back") {
        if (done || tokens.length === 0)
            return state;
        if (isNumber(last) && last.typed && compare(last.n, [0, base]) >= 0)
            tokens[tokens.length - 1] = { n: divide(last.n, [0, base])[0], typed: true };
        else
            tokens.pop();
        return next(tokens);
    }
    if (prefixes[key] !== undefined) {
        if (done)
            tokens = carried();
        // Before the value that stands (NOT 5, NOT (1+2)); with none
        // there, before a 0 to be typed over.
        if (tokens.length > 0 && endsValue(tokens[tokens.length - 1]))
            tokens.splice(valueStart(tokens), 0, { pre: key });
        else
            tokens.push({ pre: key }, { n: zero, typed: true });
        return next(tokens);
    }
    if (key === "flip8" || key === "flip16") {
        if (done)
            tokens = carried();
        // Around the value that stands; with none, a bracket opened.
        if (tokens.length > 0 && endsValue(tokens[tokens.length - 1])) {
            tokens.splice(valueStart(tokens), 0, { open: key });
            tokens.push({ close: true });
        } else {
            tokens.push({ open: key });
        }
        return next(tokens);
    }
    if (key === "(") {
        if (done)
            tokens = [];
        if (endsValue(tokens[tokens.length - 1]))
            tokens.push({ op: "×" });
        tokens.push({ open: "" });
        return next(tokens);
    }
    if (key === ")") {
        let depth = 0;
        for (const token of tokens)
            depth += token.open !== undefined ? 1 : token.close ? -1 : 0;
        if (done || depth <= 0 || !endsValue(last))
            return state;
        tokens.push({ close: true });
        return next(tokens);
    }
    return state;
}

// ---------------------------------------------------------------------------
// 64-bit unsigned integer RPN Mode for the Programmer view.

export function rpnStart(base = 16) {
    return { rows: [], fresh: false, cleared: false, base: base, tokens: [], result: null, asked: "" };
}

export function rpnCurrent(state) {
    const list = state?.rows ?? [];
    return list.length > 0 ? list[list.length - 1].n : zero;
}

export function rpnRows(state) {
    const base = state?.base ?? 16;
    const list = state?.rows ?? [];
    return list.length === 0 ? ["0"] : list.map(r => digits(r.n, base));
}

export function rpnClearLabel(state) {
    return (state?.rows ?? []).length > 0 && !state.cleared ? "C" : "AC";
}

export function rpnBits(state) {
    const v = rpnCurrent(state), out = [];
    for (let bit = 63; bit >= 0; --bit)
        out.push(bit >= 32 ? (v[0] >>> (bit - 32)) & 1 : (v[1] >>> bit) & 1);
    return out;
}

export function rpnToggled(state, bit) {
    const mask = shiftLeft(one, bit);
    const flip = (v) => u(v[0] ^ mask[0], v[1] ^ mask[1]);
    const list = (state.rows ?? []).slice();
    if (list.length === 0)
        list.push({ n: zero, typed: true });
    const last = list[list.length - 1];
    list[list.length - 1] = { n: flip(last.n), typed: true };
    return Object.assign({}, state, { rows: list, fresh: false, cleared: false });
}

export function rpnCharacter(state, mode) {
    const v = rpnCurrent(state);
    if (mode === "ascii") {
        const code = v[1] & 0x7f;
        return v[0] === 0 && v[1] < 128 && code > 32 && code < 127 ? String.fromCharCode(code) : "";
    }
    if (mode !== "unicode" || v[0] !== 0)
        return "";
    const code = v[1];
    if (code <= 32 || (code >= 127 && code < 161) || (code >= 0xd800 && code <= 0xdfff) || code > 0x10ffff)
        return "";
    return String.fromCodePoint(code);
}

export function rpnWithBase(state, base) {
    return Object.assign({}, state, { base: base });
}

export function rpnCopied(state) {
    return digits(rpnCurrent(state), state?.base ?? 16);
}

export function rpnPasted(state, text) {
    const base = state?.base ?? 16;
    const v = parsePastedForBase(text, base);
    if (v === null)
        return null;
    const list = (state.rows ?? []).map(r => ({ n: r.n, typed: false }));
    if (state.fresh || state.cleared)
        list.pop();
    list.push({ n: v, typed: false });
    return Object.assign({}, state, { rows: list, fresh: false, cleared: false });
}

export function rpnPress(state, key) {
    const base = state?.base ?? 16;
    const rows = state?.rows ?? [];
    const next = (list, more) => Object.assign({ rows: list, fresh: false, cleared: false, base: base, tokens: [], result: null, asked: "" }, more);
    const settled = () => rows.map(r => ({ n: r.n, typed: false }));
    const last = rows[rows.length - 1];

    if (key === "ac") {
        if (rpnClearLabel(state) === "AC")
            return rpnStart(base);
        return next(rows.slice(0, -1).concat([{ n: zero, typed: true }]), { cleared: true });
    }
    if (key === "enter" || key === "=") {
        if (rows.length === 0)
            return next([{ n: zero, typed: false }, { n: zero, typed: false }], { fresh: true });
        const list = settled();
        list.push({ n: list[list.length - 1].n, typed: false });
        return next(list, { fresh: true });
    }
    if (key === "FF" || key === "00") {
        if (key === "FF" && base !== 16)
            return state;
        const list = rows.slice();
        if (last && last.typed && !state.fresh && !state.cleared) {
            const more = parsed(digits(last.n, base) + key, base);
            if (more === null)
                return state;
            list[list.length - 1] = { n: more, typed: true };
        } else {
            if (state.fresh || state.cleared)
                list.pop();
            list.push({ n: [0, key === "FF" ? 255 : 0], typed: true });
        }
        return next(list);
    }
    if (key.length === 1 && figures.includes(key)) {
        const digit = figures.indexOf(key);
        if (digit >= base)
            return state;
        const list = rows.slice();
        if (last && last.typed && !state.fresh && !state.cleared) {
            const more = parsed(digits(last.n, base) + key, base);
            if (more === null)
                return state;
            list[list.length - 1] = { n: more, typed: true };
        } else {
            if (state.fresh || state.cleared)
                list.pop();
            list.push({ n: [0, digit], typed: true });
        }
        return next(list);
    }
    if (key === "back") {
        if (rows.length === 0 || state.cleared)
            return state;
        const list = rows.slice();
        if (last.typed && compare(last.n, [0, base]) >= 0) {
            list[list.length - 1] = { n: divide(last.n, [0, base])[0], typed: true };
            return next(list);
        }
        list[list.length - 1] = { n: zero, typed: true };
        return next(list, { cleared: true });
    }
    if (key === "swap" || key === "down" || key === "up" || key === "drop") {
        if (rows.length === 0)
            return state;
        const list = settled();
        if (key === "drop")
            list.pop();
        else if (list.length < 2)
            return next(list);
        else if (key === "swap")
            list.push(list.pop(), list.pop());
        else if (key === "down")
            list.unshift(list.pop());
        else
            list.push(list.shift());
        return next(list);
    }
    // Single-operand unary ops & shift/rotate-by-1 ops work on top of stack
    if (key === "NOT" || key === "NEG" || key === "flip8" || key === "flip16" || byOne[key] !== undefined) {
        const list = settled();
        const x = list.length > 0 ? list.pop().n : zero;
        let out = zero;
        if (key === "NOT") out = not(x);
        else if (key === "NEG") out = negated(x);
        else if (key === "flip8") out = flipped(x, 8);
        else if (key === "flip16") out = flipped(x, 16);
        else out = applied(byOne[key], x, one);
        list.push({ n: out, typed: false });
        return next(list);
    }
    // Two-operand binary ops
    const op = keyOps[key] ?? (tight.includes(key) || worded.includes(key) ? key : undefined);
    if (op !== undefined) {
        if (rows.length < 2)
            return state;
        const list = settled();
        const x = list.pop().n;
        const y = list.pop().n;
        list.push({ n: applied(op, y, x), typed: false });
        return next(list);
    }
    return state;
}
