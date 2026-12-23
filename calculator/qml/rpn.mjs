// The calculator's arithmetic in RPN Mode (View ▸ RPN Mode), apart from
// its window so it can be tested (calculator/rpn.test.ts): numbers go on
// a stack, enter puts the one being typed on it, and an operator works on
// the two at its end and leaves what they come to. Every rule here was
// asked of a Mac's Calculator (macOS 27, 2026-12-03, its keys pressed in
// the background and its rows read back).
//
// A state is { rows, fresh, cleared, memory, radians }. `rows` is the
// stack, the end last: each a number put there ({ value }, with `name`
// for π and e) or the one being typed ({ digits, neg, exp }, only ever
// the last). `fresh`: the last row is enter's copy, or an error, and the
// next digit takes its place instead of going after it. `cleared`: the
// last row is the 0 that C or delete left (the clear key says AC).
//
// Keys: calc.mjs's, with "enter" for "=", and "swap", "down", "up" (the
// stack turned by one) and "drop".

import { applied, factorial, format, rootOf, tidy, expression } from "./calc.mjs";

const most = 15;
const unary = ["sq", "cube", "inv", "fact", "sqrt", "cbrt", "ln", "log10", "log2", "exp", "pow10", "pow2",
               "sin", "cos", "tan", "sinh", "cosh", "tanh", "asin", "acos", "atan", "asinh", "acosh", "atanh"];
const binary = ["+", "−", "×", "÷", "^", "ypow", "root", "logy"];

// (With calc.mjs's empty sum in it too: while the window changes from
// one arithmetic to the other, either may be asked to show the new sum.)
export function start() {
    return { rows: [], fresh: false, cleared: false, memory: 0, radians: false, tokens: [], result: null, asked: "" };
}

function typing(row) {
    return row !== undefined && row.digits !== undefined;
}

function valueOf(row) {
    if (row === undefined)
        return 0;
    if (!typing(row))
        return row.value;
    const digits = row.digits === "" || row.digits === "." ? "0" : row.digits;
    const power = row.exp === undefined || row.exp === "" || row.exp === "-" ? "0" : row.exp;
    const v = Number(digits + "e" + power);
    return row.neg ? -v : v;
}

// The rows as numbers put there: the one being typed is done.
function settled(rows) {
    const last = rows[rows.length - 1];
    return typing(last) ? rows.slice(0, -1).concat({ value: valueOf(last) }) : rows.slice();
}

function worked(op, y, x, radians) {
    switch (op) {
    case "+": return y + x;
    case "−": return y - x;
    case "×": return y * x;
    case "÷": return x === 0 ? NaN : y / x;
    case "^": return Math.pow(y, x);
    case "ypow": return Math.pow(x, y);
    case "root": return rootOf(y, x);
    case "logy": return Math.log(y) / Math.log(x);
    case "sq": return x * x;
    case "cube": return x * x * x;
    case "inv": return x === 0 ? NaN : 1 / x;
    case "fact": return factorial(x);
    case "exp": return Math.exp(x);
    case "pow10": return Math.pow(10, x);
    case "pow2": return Math.pow(2, x);
    }
    return applied(op, x, radians);
}

// What the display says: the stack's rows from the first to the last
// (one row, 0, for an empty stack), written as `look` says ({ places,
// grouped }, as calc.mjs's display).
export function rows(state, look) {
    const places = look?.places ?? 8;
    const list = state.rows ?? [];
    const said = list.length === 0 ? ["0"] : list.map((row) => {
        if (typing(row))
            return expression([{ digits: row.digits, neg: row.neg, pct: false, exp: row.exp }], places);
        if (!Number.isFinite(row.value))
            return "Undefined";
        return row.name ?? format(row.value, places);
    });
    return look?.grouped === false ? said.map((text) => text.replace(/,/g, "")) : said;
}

// C while the last row is something it would take away, AC otherwise.
export function clearLabel(state) {
    return (state.rows ?? []).length > 0 && !state.cleared ? "C" : "AC";
}

// Numeric value at the top of the stack (0 when empty), for View ▸ Convert in RPN Mode.
export function topValue(state) {
    const list = state?.rows ?? [];
    if (list.length === 0)
        return 0;
    return valueOf(list[list.length - 1]);
}

// What Copy takes: the last row.
export function copied(state) {
    const list = state?.rows ?? [];
    const x = valueOf(list[list.length - 1]);
    return Number.isFinite(x) ? format(x, most).replace(/,/g, "").replace(/−/g, "-") : "0";
}

// A pasted number goes on the stack as a typed one would.
export function pasted(state, text) {
    let cleaned = String(text ?? "").trim().replace(/[−–]/g, "-");
    cleaned = cleaned.replace(/^([+-]?)\s*[$€£¥₩]\s*([+-]?)/, (_, a, b) => (a && b ? a + b : a || b));
    cleaned = cleaned.replace(/[,_\s\u00a0\u202f]+/g, "");
    if (!/^[+-]?(\d+\.?\d*|\.\d+)(e[-+]?\d+)?$/i.test(cleaned))
        return null;
    const v = Number(cleaned);
    return Number.isFinite(v) ? put(state, { value: tidy(v) }) : null;
}

// A whole number put on the stack (π, the memory, a paste): in the place
// of enter's copy or of the 0 C left; after anything else.
function put(state, row) {
    const list = settled(state?.rows ?? []);
    if (state?.fresh || state?.cleared)
        list.pop();
    list.push(row);
    return Object.assign({}, state, { rows: list, fresh: false, cleared: false });
}

export function press(state, key) {
    const kept = { memory: state.memory ?? 0, radians: state.radians ?? false };
    const next = (list, more) => Object.assign({ rows: list, fresh: false, cleared: false }, kept, more);
    const last = state.rows[state.rows.length - 1];
    // The 0 that C and delete leave: typed over by the next digit.
    const nought = { digits: "0", neg: false };

    if (key === "ac") {
        if (clearLabel(state) === "AC")
            return Object.assign(start(), kept);
        return next(state.rows.slice(0, -1).concat(nought), { cleared: true });
    }
    if (/^[0-9]$/.test(key) || key === ".") {
        const list = state.rows.slice();
        // After enter (or an error) the digit takes the copy's place; a
        // number put there otherwise stays, and a new one begins after it.
        if (!typing(last)) {
            if (state.fresh)
                list.pop();
            list.push({ digits: key === "." ? "0." : key, neg: false });
            return next(list);
        }
        if (last.exp !== undefined) {
            if (key === "." || last.exp.replace("-", "").length >= 3)
                return state;
            list[list.length - 1] = Object.assign({}, last, { exp: last.exp + key });
            return next(list);
        }
        let digits = last.digits;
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
        list[list.length - 1] = { digits: digits, neg: last.neg };
        return next(list);
    }
    if (key === "enter" || key === "=") {
        if (state.rows.length === 0)
            return next([{ value: 0 }, { value: 0 }], { fresh: true });
        const list = settled(state.rows);
        list.push(Object.assign({}, list[list.length - 1]));
        return next(list, { fresh: true });
    }
    if (key === "back") {
        if (state.rows.length === 0 || state.cleared)
            return state;
        const list = state.rows.slice();
        // A number put there goes whole; one being typed, a figure at a time.
        if (!typing(last)) {
            list[list.length - 1] = nought;
            return next(list, { cleared: true });
        }
        if (last.exp !== undefined) {
            const shorter = Object.assign({}, last);
            if (last.exp === "")
                delete shorter.exp;
            else
                shorter.exp = last.exp.slice(0, -1);
            list[list.length - 1] = shorter;
            return next(list);
        }
        const digits = last.digits.slice(0, -1);
        if (digits === "" || digits === "0") {
            list[list.length - 1] = nought;
            return next(list, { cleared: true });
        }
        list[list.length - 1] = { digits: digits, neg: last.neg };
        return next(list);
    }
    if (key === "neg") {
        if (state.rows.length === 0)
            return state;
        const list = state.rows.slice();
        if (typing(last))
            list[list.length - 1] = last.exp !== undefined
                ? Object.assign({}, last, { exp: last.exp.startsWith("-") ? last.exp.slice(1) : "-" + last.exp })
                : Object.assign({}, last, { neg: !last.neg });
        else
            list[list.length - 1] = { value: -last.value };
        return Object.assign({}, state, { rows: list });
    }
    if (key === "ee") {
        if (!typing(last) || last.exp !== undefined)
            return state;
        return next(state.rows.slice(0, -1).concat(Object.assign({}, last, { exp: "" })));
    }
    if (binary.includes(key)) {
        // Two numbers, or nothing happens.
        if (state.rows.length < 2)
            return state;
        const list = settled(state.rows);
        const x = list.pop().value, y = list.pop().value;
        const value = tidy(worked(key, y, x, kept.radians));
        list.push({ value: value });
        return next(list, { fresh: !Number.isFinite(value) });
    }
    if (key === "pct") {
        // A share of the number before it, which stays; alone, a hundredth.
        if (state.rows.length === 0)
            return state;
        const list = settled(state.rows);
        const x = list.pop().value;
        list.push({ value: tidy(list.length > 0 ? list[list.length - 1].value * x / 100 : x / 100) });
        return next(list);
    }
    if (unary.includes(key)) {
        const list = settled(state.rows);
        const x = list.length > 0 ? list.pop().value : 0;
        const value = tidy(worked(key, x, x, kept.radians));
        list.push({ value: value });
        return next(list, { fresh: !Number.isFinite(value) });
    }
    if (key === "swap" || key === "down" || key === "up" || key === "drop") {
        if (state.rows.length === 0)
            return state;
        const list = settled(state.rows);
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
    if (key === "e" || key === "pi" || key === "rand" || key === "mr")
        return put(state, key === "e" ? { value: Math.E, name: "e" } : key === "pi" ? { value: Math.PI, name: "π" }
                          : { value: key === "rand" ? tidy(Math.random()) : kept.memory });
    if (key === "mc")
        return Object.assign({}, state, kept, { memory: 0 });
    if (key === "m+" || key === "m-") {
        const x = valueOf(last);
        if (!Number.isFinite(x))
            return state;
        return Object.assign({}, state, kept, { rows: settled(state.rows), memory: tidy(kept.memory + (key === "m+" ? x : -x)) });
    }
    if (key === "rad")
        return Object.assign({}, state, kept, { radians: !kept.radians });
    // Brackets have no place here.
    return state;
}
