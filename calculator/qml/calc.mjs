// The calculator's arithmetic, apart from its window so it can be tested
// (calculator/calc.test.ts). A state is what has been typed since AC: a
// row of numbers, operators, brackets and functions, the result once = has
// been pressed, what the memory holds and whether angles are in radians.
// press(state, key) gives the next state and never changes the one given.
//
// A number as typed is { digits, neg, pct, exp }: its digits kept as a
// string, so "1.50" and "0." show as typed, and the power of ten typed
// after EE (a string too; no `exp` until EE is pressed). A value put in
// whole (a result carried on, a paste, π, e, a random number, the memory)
// is { fixed, pct, name }, shown as results are or by its name. An
// operator is { op }, an opening bracket { open } with the function it
// belongs to ("" for none), a closing one { close }, and what follows a
// value (², ³, !, ⁻¹) { post }.
//
// Keys: "0" to "9", ".", "+", "−", "×", "÷", "=", "ac", "back", "neg",
// "pct"; and the scientific ones: "(", ")", "sq", "cube", "inv", "fact",
// "^" (x to the y), "root" (the yth root of x), "ypow" (y to the x),
// "logy" (the log of x to base y), "exp" (e to the…), "pow10", "pow2",
// "sqrt", "cbrt", "ln", "log10", "log2", "sin", "cos", "tan", "sinh",
// "cosh", "tanh" and each with an "a" before it for its inverse, "e",
// "pi", "rand", "ee", "mc", "m+", "m-", "mr", "rad".

export const operators = ["+", "−", "×", "÷"];
// Every key that stands between two values, and what the display says for it.
const infix = Object.assign(Object.create(null), { "+": "+", "−": "−", "×": "×", "÷": "÷", "^": "^", "root": "ʸ√", "ypow": "yˣ", "logy": "logᵧ" });
const functions = Object.assign(Object.create(null), {
    "": "(", sqrt: "√(", cbrt: "∛(", ln: "ln(", log10: "log₁₀(", log2: "log₂(",
    sin: "sin(", cos: "cos(", tan: "tan(", sinh: "sinh(", cosh: "cosh(", tanh: "tanh(",
    asin: "sin⁻¹(", acos: "cos⁻¹(", atan: "tan⁻¹(", asinh: "sinh⁻¹(", acosh: "cosh⁻¹(", atanh: "tanh⁻¹(",
});
const posts = Object.assign(Object.create(null), { sq: "²", cube: "³", fact: "!", inv: "⁻¹" });
const most = 15; // digits a number can be typed to: what a result keeps

export function start() {
    return { tokens: [], result: null, asked: "", memory: 0, radians: false };
}

function isNumber(token) {
    return token !== undefined && (token.digits !== undefined || token.fixed !== undefined);
}

// A value is whole before this place: a number, a closed bracket, or
// what follows one.
function endsValue(token) {
    return isNumber(token) || (token !== undefined && (token.close === true || token.post !== undefined));
}

function valueOf(token) {
    if (token.fixed !== undefined)
        return token.fixed;
    const digits = token.digits === "" || token.digits === "." ? "0" : token.digits;
    const power = token.exp === undefined || token.exp === "" || token.exp === "-" ? "0" : token.exp;
    const v = Number(digits + "e" + power);
    return token.neg ? -v : v;
}

// Doubles, held to fifteen figures: 0.1 + 0.2 is 0.3.
export function tidy(x) {
    return Number.isFinite(x) ? Number(x.toPrecision(most)) : x;
}

// x! for whole numbers, the gamma function between them.
export function factorial(x) {
    if (!Number.isFinite(x))
        return x === Infinity ? Infinity : NaN;
    if (x < 0 && Number.isInteger(x))
        return NaN;
    if (Number.isInteger(x)) {
        let product = 1;
        for (let i = 2; i <= x && Number.isFinite(product); ++i)
            product *= i;
        return product;
    }
    const gamma = (z) => {
        if (z < 0.5)
            return Math.PI / (Math.sin(Math.PI * z) * gamma(1 - z));
        z -= 1;
        const g = 7, c = [0.99999999999980993, 676.5203681218851, -1259.1392167224028, 771.32342877765313, -176.61502916214059,
                          12.507343278686905, -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7];
        let sum = c[0];
        for (let i = 1; i < g + 2; ++i)
            sum += c[i] / (z + i);
        const t = z + g + 0.5;
        return Math.sqrt(2 * Math.PI) * Math.pow(t, z + 0.5) * Math.exp(-t) * sum;
    };
    return gamma(x + 1);
}

// The yth root of x: a negative number has its odd roots.
export function rootOf(x, y) {
    if (x < 0 && Number.isInteger(y) && Math.abs(y) % 2 === 1)
        return -Math.pow(-x, 1 / y);
    return Math.pow(x, 1 / y);
}

export function applied(name, x, radians) {
    const inward = (angle) => radians ? angle : angle * Math.PI / 180;
    const outward = (angle) => radians ? angle : angle * 180 / Math.PI;
    // In degrees the quarter turns come out exact.
    const quarters = radians ? NaN : x / 90;
    switch (name) {
    case "": return x;
    case "sqrt": return Math.sqrt(x);
    case "cbrt": return Math.cbrt(x);
    case "ln": return Math.log(x);
    case "log10": return Math.log10(x);
    case "log2": return Math.log2(x);
    case "sin":
        if (Number.isInteger(quarters))
            return [0, 1, 0, -1][((quarters % 4) + 4) % 4];
        return Math.sin(inward(x));
    case "cos":
        if (Number.isInteger(quarters))
            return [1, 0, -1, 0][((quarters % 4) + 4) % 4];
        return Math.cos(inward(x));
    case "tan":
        if (Number.isInteger(quarters))
            return quarters % 2 === 0 ? 0 : NaN;
        return Math.tan(inward(x));
    case "asin": return outward(Math.asin(x));
    case "acos": return outward(Math.acos(x));
    case "atan": return outward(Math.atan(x));
    case "sinh": return Math.sinh(x);
    case "cosh": return Math.cosh(x);
    case "tanh": return Math.tanh(x);
    case "asinh": return Math.asinh(x);
    case "acosh": return Math.acosh(x);
    case "atanh": return Math.atanh(x);
    }
    return NaN;
}

// The row as = would take it: nothing left hanging at its end (an
// operator, a bracket just opened), and every bracket closed.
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

// Brackets and functions first, then what follows a value (², !), powers
// and roots (from the right), × and ÷, + and −. A percentage alone, or in
// a product, is a hundredth; added or taken away it is a share of what
// stands before it (200 + 10% is 220), as a Mac's does.
export function evaluate(tokens, radians = false) {
    const list = completed(tokens);
    if (list.length === 0)
        return 0;
    let at = 0;
    let recDepth = 0;
    const MAX_DEPTH = 64;
    const next = (...ops) => list[at] !== undefined && ops.includes(list[at].op);

    // { value, share }: `share` is the bare figure of a percentage standing alone.
    function value() {
        const token = list[at++];
        let v = NaN, share;
        if (token === undefined)
            return { value: NaN };
        if (token.open !== undefined) {
            if (++recDepth > MAX_DEPTH) {
                --recDepth;
                return { value: NaN };
            }
            try {
                v = sum();
                if (list[at] !== undefined && list[at].close)
                    ++at;
                v = tidy(applied(token.open, v, radians));
            } finally {
                --recDepth;
            }
        } else if (isNumber(token)) {
            v = valueOf(token);
            if (token.pct) {
                share = v;
                v /= 100;
            }
        }
        while (list[at] !== undefined && list[at].post !== undefined) {
            const post = list[at++].post;
            v = post === "sq" ? v * v : post === "cube" ? v * v * v : post === "inv" ? 1 / v : factorial(v);
            share = undefined;
        }
        return { value: v, share: share };
    }
    function power() {
        const base = value();
        if (!next("^", "root", "ypow", "logy"))
            return base;
        if (++recDepth > MAX_DEPTH) {
            --recDepth;
            return { value: NaN };
        }
        try {
            const op = list[at++].op, by = power().value;
            return { value: op === "^" ? Math.pow(base.value, by) : op === "root" ? rootOf(base.value, by)
                          : op === "ypow" ? Math.pow(by, base.value) : Math.log(base.value) / Math.log(by) };
        } finally {
            --recDepth;
        }
    }
    function product() {
        const first = power();
        if (!next("×", "÷"))
            return first;
        let v = first.value;
        while (next("×", "÷")) {
            const op = list[at++].op, by = power().value;
            v = op === "×" ? v * by : v / by;
        }
        return { value: v };
    }
    function sum() {
        let total = tidy(product().value);
        while (next("+", "−")) {
            const op = list[at++].op, term = product();
            const v = term.share !== undefined ? total * term.share / 100 : term.value;
            total = tidy(op === "+" ? total + v : total - v);
        }
        return total;
    }
    return sum();
}

function grouped(whole) {
    return whole.replace(/\B(?=(\d{3})+(?!\d))/g, ",");
}

// A result as the display shows it: thousands apart, no more than `places`
// figures after the point (View ▸ Decimal Places; a Mac's has eight unless
// told otherwise) and fifteen in all, what follows rounded and the noughts
// at the end left off; powers of ten for what is too large to write out, or
// so small that it would be rounded away (1 ÷ 3,000 to two places is
// 3.33e−4), as a Mac's was seen to.
export function format(x, places = 8) {
    if (!Number.isFinite(x))
        return "Not a number";
    const p = Math.max(0, Math.min(most, Number.isFinite(Number(places)) ? Math.trunc(Number(places)) : 8));
    x = tidy(x);
    if (x === 0)
        return "0";
    // (The least bit more than it is: a half is rounded up, as in tens,
    // though the double nearest 0.125 may lie under it.)
    const a = Math.abs(x) * (1 + Number.EPSILON), minus = x < 0 ? "−" : "";
    const powered = () => {
        const parts = a.toExponential(Math.min(p, most - 1)).split("e");
        const figures = parts[0].includes(".") ? parts[0].replace(/\.?0+$/, "") : parts[0];
        return minus + figures + "e" + parts[1].replace("+", "").replace("-", "−");
    };
    if (a >= 1e16)
        return powered();
    // No figure past the fifteenth: a double has nothing true there.
    const whole = a >= 1 ? Math.floor(Math.log10(a)) + 1 : 0;
    let s = a.toFixed(Math.max(0, Math.min(p, most - whole)));
    if (s.includes("."))
        s = s.replace(/\.?0+$/, "");
    if (!/[1-9]/.test(s))
        return powered();
    const dot = s.indexOf(".");
    return minus + (dot < 0 ? grouped(s) : grouped(s.slice(0, dot)) + s.slice(dot));
}

// An amount of money: two figures after the point, always (a Mac's
// Convert writes 0.00 for none).
export function money(x) {
    if (!Number.isFinite(x))
        return "Not a number";
    const a = Math.abs(tidy(x)) * (1 + Number.EPSILON);
    if (a >= 1e16)
        return format(x);
    const s = a.toFixed(2), dot = s.indexOf(".");
    return (x < 0 && /[1-9]/.test(s) ? "−" : "") + grouped(s.slice(0, dot)) + s.slice(dot);
}

// What the sum comes to as it stands, for Convert's other line: the
// result, or what = would give now.
export function valueNow(state) {
    return state.result !== null ? state.result : evaluate(state.tokens, state.radians ?? false);
}

// The same for the clipboard: every figure, and nothing a spreadsheet
// wouldn't read.
export function plain(x) {
    return format(x, most).replace(/,/g, "").replace(/−/g, "-");
}

// A line of the display with the thousands run together (View ▸ Hide
// Thousands Separator).
export function ungrouped(text) {
    return text.replace(/,/g, "");
}

function shown(token, places) {
    if (token.op !== undefined)
        return infix[token.op] ?? token.op;
    if (token.open !== undefined)
        return functions[token.open] ?? "(";
    if (token.close)
        return ")";
    if (token.post !== undefined)
        return posts[token.post] ?? "";
    if (token.fixed !== undefined)
        return (token.name ?? format(token.fixed, places)) + (token.pct ? "%" : "");
    const dot = token.digits.indexOf(".");
    const whole = dot < 0 ? token.digits : token.digits.slice(0, dot);
    return (token.neg ? "−" : "") + grouped(whole === "" ? "0" : whole) + (dot < 0 ? "" : token.digits.slice(dot))
        + (token.exp !== undefined ? "E" + token.exp.replace("-", "−") : "") + (token.pct ? "%" : "");
}

export function expression(tokens, places = 8) {
    return tokens.map((token) => shown(token, places)).join("");
}

// What the display says: the sum as typed; once = is pressed the result,
// under the sum that gave it. `look` is how numbers are to be written:
// { places, grouped } (View ▸ Decimal Places and Hide Thousands
// Separator); eight places and the thousands apart unless told.
export function display(state, look) {
    const places = look?.places ?? 8;
    const said = state.result !== null
        ? { main: format(state.result, places), top: state.tokens.length > 0 ? expression(state.tokens, places) : state.asked }
        : { main: state.tokens.length === 0 ? "0" : expression(state.tokens, places), top: "" };
    return look?.grouped === false ? { main: ungrouped(said.main), top: ungrouped(said.top) } : said;
}

// What Copy takes: the result, or the number being typed.
export function copied(state) {
    if (state.result !== null)
        return plain(state.result);
    const last = state.tokens[state.tokens.length - 1];
    return isNumber(last) ? plain(valueOf(last) / (last.pct ? 100 : 1)) : "0";
}

// The text of a paste as a state to go on from, or null when it is no number.
export function pasted(state, text) {
    const raw = String(text ?? "").trim();
    if (raw.length === 0 || raw.length > 256)
        return null;
    let cleaned = raw.replace(/[−–]/g, "-");
    cleaned = cleaned.replace(/^([+-]?)\s*[$€£¥₩]\s*([+-]?)/, (_, a, b) => (a && b ? a + b : a || b));
    cleaned = cleaned.replace(/[,_\s\u00a0\u202f]+/g, "");
    if (!/^[+-]?(\d+\.?\d*|\.\d+)(e[-+]?\d+)?$/i.test(cleaned))
        return null;
    const v = Number(cleaned);
    if (!Number.isFinite(v))
        return null;
    const tokens = state.result !== null ? [] : state.tokens.slice();
    if (isNumber(tokens[tokens.length - 1]))
        tokens.pop();
    else if (endsValue(tokens[tokens.length - 1]))
        tokens.push({ op: "×" });
    tokens.push({ fixed: tidy(v), pct: false });
    return Object.assign({}, state, { tokens: tokens, result: null, asked: "" });
}

// What the clear key says, as a Mac's: C while there is something typed
// that it would take away (the number being typed; with none, nothing,
// and it says AC from then on), AC otherwise.
export function clearLabel(state) {
    return state.result === null && state.tokens.length > 0 && !state.cleared ? "C" : "AC";
}

export function press(state, key) {
    const kept = { memory: state.memory ?? 0, radians: state.radians ?? false };
    if (key === "ac") {
        if (clearLabel(state) === "AC")
            return Object.assign(start(), kept);
        // C: the number being typed goes; the key is AC from then on.
        const left = state.tokens.slice();
        if (isNumber(left[left.length - 1]))
            left.pop();
        return left.length === 0 ? Object.assign(start(), kept) : Object.assign({ tokens: left, result: null, asked: "", cleared: true }, kept);
    }
    let tokens = state.tokens.slice();
    const done = state.result !== null;
    const carried = () => [{ fixed: Number.isFinite(state.result) ? state.result : 0, pct: false }];
    const next = (list) => Object.assign({ tokens: list, result: null, asked: "" }, kept);
    const last = tokens[tokens.length - 1];
    // A value begun right after another is multiplied by it: 2π, 3(4+5).
    const begin = () => {
        if (done)
            tokens = [];
        if (endsValue(tokens[tokens.length - 1]))
            tokens.push({ op: "×" });
    };

    if (/^[0-9]$/.test(key) || key === ".") {
        if (done)
            tokens = [];
        let at = tokens[tokens.length - 1];
        // After a bracket, ² or a named number (π) a new number begins.
        if (endsValue(at) && (!isNumber(at) || at.name !== undefined)) {
            tokens.push({ op: "×" });
            at = undefined;
        }
        if (isNumber(at)) {
            // A percentage takes no more digits; a number pasted or carried
            // on gives way to the one now typed.
            if (at.pct)
                return state;
            // After EE the digits are the power of ten's, three at most.
            if (at.exp !== undefined) {
                if (key === "." || at.exp.replace("-", "").length >= 3)
                    return state;
                tokens[tokens.length - 1] = Object.assign({}, at, { exp: at.exp + key });
                return next(tokens);
            }
            let digits = at.fixed !== undefined ? "" : at.digits;
            const neg = at.fixed !== undefined ? false : at.neg;
            if (key === ".") {
                if (digits.includes("."))
                    return state;
                digits = (digits === "" ? "0" : digits) + ".";
            } else if (digits === "0" || digits === "") {
                digits = key;
            } else if (digits.replace(".", "").length >= most) {
                return state;
            } else {
                digits += key;
            }
            tokens[tokens.length - 1] = { digits: digits, neg: neg, pct: false };
        } else {
            tokens.push({ digits: key === "." ? "0." : key, neg: false, pct: false });
        }
        return next(tokens);
    }
    if (infix[key] !== undefined) {
        if (done)
            tokens = carried();
        if (tokens.length === 0)
            tokens.push({ digits: "0", neg: false, pct: false });
        const at = tokens[tokens.length - 1];
        if (endsValue(at))
            tokens.push({ op: key });
        else if (at.op !== undefined)
            tokens[tokens.length - 1] = { op: key };
        else
            return state; // right after an opening bracket
        return next(tokens);
    }
    if (key === "=") {
        if (done || tokens.length === 0)
            return state;
        tokens = completed(tokens);
        return Object.assign({ tokens: tokens, result: evaluate(tokens, kept.radians), asked: expression(tokens) }, kept);
    }
    if (key === "back") {
        if (done || tokens.length === 0)
            return state;
        if (!isNumber(last) || last.fixed !== undefined) {
            tokens.pop();
        } else if (last.pct) {
            tokens[tokens.length - 1] = Object.assign({}, last, { pct: false });
        } else if (last.exp !== undefined) {
            const shorter = Object.assign({}, last);
            if (last.exp === "")
                delete shorter.exp;
            else
                shorter.exp = last.exp.slice(0, -1);
            tokens[tokens.length - 1] = shorter;
        } else {
            const digits = last.digits.slice(0, -1);
            if (digits === "")
                tokens.pop();
            else
                tokens[tokens.length - 1] = { digits: digits, neg: last.neg, pct: false };
        }
        return next(tokens);
    }
    if (key === "neg" || key === "pct") {
        if (done)
            tokens = carried();
        const at = tokens[tokens.length - 1];
        if (!isNumber(at))
            return state;
        if (key === "pct") {
            if (at.pct)
                return state;
            tokens[tokens.length - 1] = Object.assign({}, at, { pct: true });
        } else if (at.exp !== undefined) {
            // The power of ten's sign while it is being typed.
            tokens[tokens.length - 1] = Object.assign({}, at, { exp: at.exp.startsWith("-") ? at.exp.slice(1) : "-" + at.exp });
        } else if (at.fixed !== undefined) {
            tokens[tokens.length - 1] = { fixed: -at.fixed, pct: at.pct };
        } else {
            tokens[tokens.length - 1] = { digits: at.digits, neg: !at.neg, pct: at.pct };
        }
        return next(tokens);
    }

    // The scientific keys.
    if (key === "(" || (key !== "" && functions[key] !== undefined)) {
        begin();
        tokens.push({ open: key === "(" ? "" : key });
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
    if (posts[key] !== undefined) {
        if (done)
            tokens = carried();
        if (!endsValue(tokens[tokens.length - 1]))
            return state;
        tokens.push({ post: key });
        return next(tokens);
    }
    if (key === "exp" || key === "pow10" || key === "pow2") {
        begin();
        tokens.push(key === "exp" ? { fixed: Math.E, pct: false, name: "e" } : { digits: key === "pow10" ? "10" : "2", neg: false, pct: false },
                    { op: "^" }, { open: "" });
        return next(tokens);
    }
    if (key === "e" || key === "pi" || key === "rand" || key === "mr") {
        begin();
        tokens.push(key === "e" ? { fixed: Math.E, pct: false, name: "e" } : key === "pi" ? { fixed: Math.PI, pct: false, name: "π" }
                    : { fixed: key === "rand" ? tidy(Math.random()) : kept.memory, pct: false });
        return next(tokens);
    }
    if (key === "ee") {
        if (done || !isNumber(last) || last.fixed !== undefined || last.pct || last.exp !== undefined)
            return state;
        tokens[tokens.length - 1] = Object.assign({}, last, { exp: "" });
        return next(tokens);
    }
    if (key === "mc")
        return Object.assign({}, state, kept, { memory: 0 });
    if (key === "m+" || key === "m-") {
        // What stands is worked out as = would, and the result goes to
        // the memory: the next digit begins a new number.
        const worked = done ? state : press(state, "=");
        const now = worked.result ?? 0;
        if (!Number.isFinite(now))
            return worked;
        return Object.assign({}, worked, kept, { memory: tidy(kept.memory + (key === "m+" ? now : -now)) });
    }
    if (key === "rad")
        return Object.assign({}, state, kept, { radians: !kept.radians });
    return state;
}
