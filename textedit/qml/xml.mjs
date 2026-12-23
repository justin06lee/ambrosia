// XML, read: the tree docx.mjs and odt.mjs take their documents' parts
// as. (Kept to the JavaScript QML's engine runs, as rtf.mjs is.)

const entities = Object.assign(Object.create(null), { amp: "&", lt: "<", gt: ">", quot: "\"", apos: "'" });

function unescaped(text) {
    if (text.indexOf("&") < 0)
        return text;
    return text.replace(/&(#[xX][0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);/g, (whole, name) => {
        if (name[0] === "#") {
            const code = name[1] === "x" || name[1] === "X" ? parseInt(name.slice(2), 16) : parseInt(name.slice(1), 10);
            return Number.isFinite(code) && code > 0 && code <= 0x10ffff && (code < 0xd800 || code > 0xdfff) ? String.fromCodePoint(code) : "";
        }
        return entities[name] ?? whole;
    });
}

/** An XML text as a tree: each element { n: its name ("w:p"), a: its
 *  attributes, c: the elements in it, t: the text in it }. Names are as
 *  written, but for those of the namespaces given ({ address: prefix }),
 *  which come under the prefixes there whatever the text calls them. The
 *  tree's root is an element without a name around the document's own.
 *  Comments, instructions and the document type are passed over.
 *  `mixed`: text is kept where it stands among the elements instead, as
 *  an element of its own named "#" (its `t` the text), for a format whose
 *  paragraphs are words and elements in turn. */
export function xml(source, namespaces, mixed) {
    namespaces = namespaces ?? {};
    const root = { n: "", a: Object.create(null), c: [], t: "" };
    if (typeof source !== "string" || source.length === 0)
        return root;
    const open = [root];
    // What each prefix in use stands for where the reading is ("" for
    // names without one), for those that aren't ours already.
    const scopes = [Object.create(null)];
    const named = (name, scope, attribute) => {
        const colon = name.indexOf(":");
        if (colon < 0 && attribute)
            return name;
        const to = scope[colon < 0 ? "" : name.slice(0, colon)];
        if (to === undefined)
            return name;
        const local = name.slice(colon + 1);
        return to === "" ? local : to + ":" + local;
    };
    const attribute = /([^\s=]+)\s*=\s*(?:"([^"]*)"|'([^']*)')/g;
    const length = source.length;
    let at = 0;
    while (at < length) {
        const lt = source.indexOf("<", at);
        const top = open[open.length - 1];
        if (lt < 0)
            break;
        if (lt > at) {
            if (mixed)
                top.c.push({ n: "#", a: {}, c: [], t: unescaped(source.slice(at, lt)) });
            else
                top.t += unescaped(source.slice(at, lt));
        }
        const next = source.charCodeAt(lt + 1);
        if (next === 33) { // !
            if (source.startsWith("<!--", lt)) {
                const end = source.indexOf("-->", lt + 4);
                at = end < 0 ? length : end + 3;
            } else if (source.startsWith("<![CDATA[", lt)) {
                const end = source.indexOf("]]>", lt + 9);
                if (mixed)
                    top.c.push({ n: "#", a: {}, c: [], t: source.slice(lt + 9, end < 0 ? length : end) });
                else
                    top.t += source.slice(lt + 9, end < 0 ? length : end);
                at = end < 0 ? length : end + 3;
            } else {
                const end = source.indexOf(">", lt);
                at = end < 0 ? length : end + 1;
            }
            continue;
        }
        if (next === 63) { // ?
            const end = source.indexOf("?>", lt);
            at = end < 0 ? length : end + 2;
            continue;
        }
        // (A ">" inside either single- or double-quoted attributes is not the tag's end.)
        let gt = -1;
        let quote = 0;
        for (let k = lt + 1; k < length; ++k) {
            const c = source.charCodeAt(k);
            if (quote !== 0) {
                if (c === quote)
                    quote = 0;
            } else if (c === 34 || c === 39) {
                quote = c;
            } else if (c === 62) {
                gt = k;
                break;
            }
        }
        if (gt < 0)
            break;
        at = gt + 1;
        if (next === 47) { // /
            if (open.length > 1) {
                open.pop();
                scopes.pop();
            }
            continue;
        }
        const closed = source.charCodeAt(gt - 1) === 47;
        const inner = source.slice(lt + 1, closed ? gt - 1 : gt);
        const space = inner.search(/\s/);
        const node = { n: space < 0 ? inner : inner.slice(0, space), a: Object.create(null), c: [], t: "" };
        let scope = scopes[scopes.length - 1];
        if (space >= 0) {
            attribute.lastIndex = 0;
            for (let found = attribute.exec(inner); found; found = attribute.exec(inner)) {
                if (found[1] === "__proto__")
                    continue;
                node.a[found[1]] = unescaped(found[2] ?? found[3]);
            }
            // A namespace named here, for this element and those in it.
            if (inner.indexOf("xmlns") >= 0) {
                let fresh = null;
                for (const key in node.a) {
                    if (key !== "xmlns" && !key.startsWith("xmlns:"))
                        continue;
                    const prefix = key.slice(6);
                    const uri = node.a[key];
                    const to = Object.prototype.hasOwnProperty.call(namespaces, uri) ? namespaces[uri] : undefined;
                    if ((to === undefined || to === prefix) && scope[prefix] === undefined)
                        continue;
                    fresh = fresh ?? Object.assign(Object.create(null), scope);
                    if (to === undefined || to === prefix)
                        delete fresh[prefix];
                    else
                        fresh[prefix] = to;
                }
                scope = fresh ?? scope;
            }
        }
        // (Nothing to rename in nearly every document: its names are ours.)
        let any = false;
        for (const key in scope) {
            any = true;
            break;
        }
        if (any) {
            node.n = named(node.n, scope, false);
            const renamed = Object.create(null);
            for (const key in node.a) {
                const target = key.startsWith("xmlns") ? key : named(key, scope, true);
                if (target === "__proto__")
                    continue;
                renamed[target] = node.a[key];
            }
            node.a = renamed;
        }
        top.c.push(node);
        if (!closed && open.length < 256) {
            open.push(node);
            scopes.push(scope);
        }
    }
    return root;
}

/** The first element of a name in an element, and all of them. */
export const child = (node, name) => node ? node.c.find(c => c.n === name) : undefined;
export const children = (node, name) => node ? node.c.filter(c => c.n === name) : [];

/** The first element of a name anywhere inside an element. */
export function find(node, name, depth) {
    const level = depth ?? 0;
    if (!node || !node.c || level > 256)
        return undefined;
    for (const c of node.c) {
        if (c.n === name)
            return c;
        const deeper = find(c, name, level + 1);
        if (deeper)
            return deeper;
    }
    return undefined;
}

/** Paragraphs of one style, one after another, whose style says to
 *  leave out the space between them (Word's list paragraphs do): the
 *  space after the one and before the other goes. A reader puts `style`
 *  (the style's name) and `tight` (whether it says so) on its paragraphs
 *  for this; they are taken off again here. */
export function closeUp(paragraphs) {
    const place = (paragraph) => paragraph.cell ? paragraph.cell.table + "/" + paragraph.cell.row + "/" + paragraph.cell.column : "";
    for (let i = 0; i + 1 < paragraphs.length; ++i) {
        const one = paragraphs[i], next = paragraphs[i + 1];
        if (one.style === undefined || one.style !== next.style || place(one) !== place(next))
            continue;
        if (one.tight)
            one.after = 0;
        if (next.tight)
            next.before = 0;
    }
    for (const paragraph of paragraphs) {
        delete paragraph.style;
        delete paragraph.tight;
    }
    return paragraphs;
}

/** A cell's four sides (its top, left, bottom and right, each
 *  { w: points, color } or nothing for no line) put on a model's cell:
 *  `border` (the widest) and `borderColor`, and `edges`, the four, where
 *  they aren't alike. */
export function sided(cell, sides) {
    const four = sides.map(side => side && side.w > 0 ? { w: side.w, color: side.color || "#000000" } : { w: 0, color: "#000000" });
    const drawn = four.find(side => side.w > 0);
    cell.border = Math.max.apply(null, four.map(side => side.w));
    cell.borderColor = drawn ? drawn.color : "#000000";
    if (four.some(side => side.w !== four[0].w || side.color !== four[0].color))
        cell.edges = four;
    else
        delete cell.edges;
    return cell;
}

/** A model's cell's side (0 top, 1 left, 2 bottom, 3 right): { w, color }. */
export function sideOf(cell, i) {
    return cell.edges ? cell.edges[i] : { w: cell.border || 0, color: cell.borderColor || "#000000" };
}

/** Text as an XML file holds it (what XML has no way to say is left out). */
export function escaped(text) {
    if (!text)
        return "";
    let out = "";
    for (const ch of text) {
        const code = ch.codePointAt(0);
        if ((code < 0x20 && code !== 9 && code !== 10 && code !== 13) || code === 0xfffe || code === 0xffff)
            continue;
        out += ch === "&" ? "&amp;" : ch === "<" ? "&lt;" : ch === ">" ? "&gt;" : ch === "\"" ? "&quot;" : ch;
    }
    return out;
}
