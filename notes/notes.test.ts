import { describe, expect, test } from "bun:test";
import { readFileSync, readdirSync } from "node:fs";
import { join } from "node:path";
import * as Notes from "./qml/notes.mjs";

const run = (text: string, more: object = {}) => ({ text, bold: false, italic: false, underline: false, strike: false, ...more });
const para = (kind: string, runs: object[] | string, more: object = {}) =>
    ({ kind, level: 0, checked: false, quote: false, runs: typeof runs === "string" ? (runs === "" ? [] : [run(runs)]) : runs, ...more });
const note = (paragraphs: object[], more: object = {}) =>
    ({ created: Date.UTC(2026, 10, 20, 9, 0, 0), modified: Date.UTC(2026, 10, 28, 3, 40, 0), pinned: false, deleted: 0, from: "", extra: [], paragraphs, ...more });
const body = (text: string) => text.split("\n").slice(text.split("\n").indexOf("---", 1) + 1).join("\n");
const there = (n: object) => Notes.parse(Notes.serialize(n), 0);

describe("the file", () => {
    test("a note is written as Markdown under its dates", () => {
        const text = Notes.serialize(note([
            para("title", "Shopping"),
            para("body", [run("Buy "), run("two", { bold: true }), run(" of "), run("each", { italic: true })]),
            para("body", ""),
            para("heading", "Greens"),
            para("check", "Leeks", { checked: true }),
            para("check", "Kale"),
            para("subheading", "Later"),
            para("bullet", "one"),
            para("dash", "two", { level: 1 }),
            para("number", "first"),
            para("number", "second"),
        ], { pinned: true }));
        expect(text).toBe([
            "---", "created: 2026-11-20T09:00:00.000Z", "modified: 2026-11-28T03:40:00.000Z", "pinned: true", "---",
            "# Shopping", "Buy **two** of *each*", "", "## Greens", "- [x] Leeks", "- [ ] Kale", "### Later", "* one", "\t- two", "1. first", "2. second", "",
        ].join("\n"));
    });

    test("what is written reads back the same", () => {
        const written = note([
            para("title", [run("A "), run("big", { underline: true }), run(" day")]),
            para("body", [run("plain "), run("bold", { bold: true }), run("both", { bold: true, italic: true }), run("italic", { italic: true }), run(" end")]),
            para("body", [run("struck", { strike: true }), run(" and "), run("all", { bold: true, italic: true, underline: true, strike: true })]),
            para("body", ""),
            para("body", "\tindented by hand"),
            para("mono", "let a = b * c;"),
            para("mono", ""),
            para("mono", "  ``` not the end"),
            para("check", "done", { checked: true, level: 2 }),
            para("number", "one", { quote: true }),
            para("body", "quoted", { quote: true }),
            para("mono", "quoted code", { quote: true }),
            para("body", ""),
        ], { pinned: true });
        expect(there(written)).toEqual(written);
    });

    test("monostyled text keeps its marks", () => {
        const written = note([
            para("title", "T"),
            para("mono", "plain = 1"),
            para("mono", [run("  let "), run("bold", { bold: true }), run(" = "), run("both", { bold: true, italic: true }), run(";")]),
            para("mono", "plain = 2"),
            para("mono", [run("quoted", { strike: true })], { quote: true }),
            para("body", "<code>only text</code>"),
            para("body", ""),
        ]);
        expect(body(Notes.serialize(written))).toBe([
            "# T", "```", "plain = 1", "```", "<code>  let **bold** = ***both***;</code>", "```", "plain = 2", "```", "> <code>~~quoted~~</code>",
            "\\<code>only text</code>", "", "",
        ].join("\n"));
        expect(there(written)).toEqual(written);
    });

    test("text that looks like a mark stays text", () => {
        for (const text of ["- not a list", "* nor this", "+ nor this", "# not a heading", "> not a quote", "1. not numbered", "12) nor this", "```", "-", ">",
                            "2 * 3 * 4", "a ** b", "snake_case and _private and __init__", "a ~~ b ~~~ c", "<u>not underlined</u>", "back\\slash \\* star",
                            "[ ] not a box", "---", "   three spaces", "ends in a space ", "**", "*", "_", "~~"]) {
            const written = note([para("title", "T"), para("body", text)]);
            expect(there(written).paragraphs[1]).toEqual(para("body", text));
        }
        const dash = note([para("dash", "[ ] not a box"), para("bullet", "[x] nor this")]);
        expect(there(dash).paragraphs).toEqual(dash.paragraphs);
    });

    test("a mark never opens before a space nor closes after one", () => {
        const written = note([para("body", [run("a"), run(" bold ", { bold: true }), run("b "), run("x", { italic: true }), run(" ", { italic: true }), run("y", { italic: true })])]);
        const text = body(Notes.serialize(written));
        expect(text).toBe("a **bold** b *x y*\n");
        expect(there(written).paragraphs[0].runs.map((r: { text: string }) => r.text).join("")).toBe("a bold b x y");
    });

    test("marks that change one inside another", () => {
        const written = note([para("body", [run("i", { italic: true }), run("ib", { italic: true, bold: true }), run("b", { bold: true }), run("n")])]);
        expect(there(written)).toEqual(written);
        const more = note([para("body", [run("bu", { bold: true, underline: true }), run("u", { underline: true }), run("us", { underline: true, strike: true }), run("s", { strike: true })])]);
        expect(there(more)).toEqual(more);
    });

    test("another app's Markdown is read sensibly", () => {
        const read = Notes.parse("# Title\r\n\r\nSome _emphasis_ and __init__.\n  - nested\n    * deeper\n3) third\n#### Small\n- [X] Done\n```js\ncode *here*\n```\nlast", 1000);
        expect(read.created).toBe(1000);
        expect(read.modified).toBe(1000);
        expect(read.paragraphs.map((p: { kind: string }) => p.kind)).toEqual(["title", "body", "body", "dash", "bullet", "number", "subheading", "check", "mono", "body"]);
        expect(read.paragraphs[2].runs).toEqual([run("Some "), run("emphasis", { italic: true }), run(" and __init__.")]);
        expect(read.paragraphs[3].level).toBe(1);
        expect(read.paragraphs[4].level).toBe(1);
        expect(read.paragraphs[7].checked).toBe(true);
        expect(Notes.textOf(read.paragraphs[8])).toBe("code *here*");
    });

    test("an empty file is a note of one empty paragraph; lines it doesn't know are kept", () => {
        expect(Notes.parse("", 5).paragraphs).toEqual([para("body", "")]);
        const read = Notes.parse("---\ncreated: 2026-01-02T03:04:05.000Z\ntags: a, b\npinned: true\n---\nHello\n", 9);
        expect(read.created).toBe(Date.UTC(2026, 0, 2, 3, 4, 5));
        expect(read.modified).toBe(9);
        expect(read.extra).toEqual(["tags: a, b"]);
        expect(Notes.serialize(read)).toContain("\ntags: a, b\n---\nHello\n");
    });

    test("a deleted note remembers when and from where", () => {
        const gone = note([para("title", "Old")], { deleted: Date.UTC(2026, 10, 27), from: "Work" });
        const back = there(gone);
        expect(back.deleted).toBe(Date.UTC(2026, 10, 27));
        expect(back.from).toBe("Work");
    });
});

describe("links and pictures", () => {
    const line = (runs: object[], kind = "body") => body(Notes.serialize(note([para(kind, runs)]))).trimEnd();
    const back = (runs: object[]) => (there(note([para("body", runs)])) as any).paragraphs[0].runs;

    test("a link is its words and where it goes", () => {
        const runs = [run("See "), run("the site", { link: "https://example.com/a" }), run(" today")];
        expect(line(runs)).toBe("See [the site](https://example.com/a) today");
        expect(back(runs)).toEqual(runs);
    });
    test("an address that is its own words is written bare", () => {
        const runs = [run("At "), run("https://example.com/a?b=1", { link: "https://example.com/a?b=1" }), run(" now.")];
        expect(line(runs)).toBe("At https://example.com/a?b=1 now.");
        expect(back(runs)).toEqual(runs);
        // Hard against a full stop it could not be told from its end.
        const tight = [run("https://example.com", { link: "https://example.com" }), run(". Next")];
        expect(line(tight)).toBe("<https://example.com>. Next");
        expect(back(tight)).toEqual(tight);
    });
    test("an address in a file is a link; one that isn't a link stays text", () => {
        const read = (Notes.parse("Go to https://example.com/x, then (http://a.b/c).", 0) as any).paragraphs[0].runs;
        expect(read).toEqual([run("Go to "), run("https://example.com/x", { link: "https://example.com/x" }), run(", then ("),
            run("http://a.b/c", { link: "http://a.b/c" }), run(").")]);
        const plain = [run("Not https://example.com here")];
        expect(line(plain)).toBe("Not https\\://example.com here");
        expect(back(plain)).toEqual(plain);
    });
    test("marks in and around a link", () => {
        const runs = [run("a", { bold: true }), run(" "), run("b", { bold: true, link: "https://x.io" }), run("c", { italic: true, link: "https://x.io" }), run(" d")];
        expect(line(runs)).toBe("**a** [**b***c*](https://x.io) d");
        expect(back(runs)).toEqual(runs);
        const whole = [run("https://x.io", { bold: true, link: "https://x.io" })];
        expect(line(whole)).toBe("**https://x.io**");
        expect(back(whole)).toEqual(whole);
    });
    test("brackets, and where a link goes with spaces in it", () => {
        const runs = [run("a [b] c", { link: "file:///tmp/my file (1).txt" }), run(" and [not](a link) nor <https://x.io>")];
        expect(line(runs)).toBe("[a \\[b\\] c](<file:///tmp/my file (1).txt>) and \\[not](a link) nor \\<https\\://x.io>");
        expect(back(runs)).toEqual(runs);
    });
    test("a picture is a file among the attachments", () => {
        const runs = [run("Before "), run(Notes.pictureChar, { picture: "0a1b2c.png" }), run(" after")];
        expect(line(runs)).toBe("Before ![](../.attachments/0a1b2c.png) after");
        expect(back(runs)).toEqual(runs);
        const two = [run(Notes.pictureChar, { picture: "a.png" }), run(Notes.pictureChar, { picture: "b.jpg" })];
        expect(line(two)).toBe("![](../.attachments/a.png)![](../.attachments/b.jpg)");
        expect(back(two)).toEqual(two);
        // Another program's picture stays as it was written.
        const other = (Notes.parse("![cat](https://example.com/cat.png)", 0) as any).paragraphs[0].runs;
        expect(Notes.serialize(note([para("body", other)]))).toContain("![cat](https://example.com/cat.png)");
    });
    test("a picture says nothing in the list, and keeps a note", () => {
        const only = note([para("body", [run(Notes.pictureChar, { picture: "a.png" })]), para("body", "Words")]);
        expect(Notes.titleOf(only)).toBe("Words");
        expect(Notes.isEmpty(note([para("body", [run(Notes.pictureChar, { picture: "a.png" })])]))).toBe(false);
        expect(Notes.picturesOf(only)).toEqual(["a.png"]);
        expect(Notes.entry("Notes", "x", only).plain).toBe("\nwords");
    });
    test("monostyled text with a link keeps it", () => {
        const runs = [run("see "), run("docs", { link: "https://x.io/d" })];
        expect(line(runs, "mono")).toBe("<code>see [docs](https://x.io/d)</code>");
    });
    test("what is typed for an address", () => {
        expect(Notes.addressOf("www.example.com")).toBe("https://www.example.com");
        expect(Notes.addressOf("example.com/a")).toBe("https://example.com/a");
        expect(Notes.addressOf(" https://x.io ")).toBe("https://x.io");
        expect(Notes.addressOf("mailto:a@b.c")).toBe("mailto:a@b.c");
        expect(Notes.addressOf("two words")).toBe("");
        expect(Notes.addressOf("word")).toBe("");
        expect(Notes.addressAt("https://x.io/a).", 0)).toBe("https://x.io/a");
        expect(Notes.addressAt("https://x.io/a_(b)", 0)).toBe("https://x.io/a_(b)");
        expect(Notes.addressAt("https://", 0)).toBe("");
    });
});

describe("a note's name", () => {
    test("the first line that says something, and the next", () => {
        const n = note([para("body", "  "), para("title", [run("Trip "), run("plan", { bold: true })]), para("body", ""), para("check", "pack\tbags"), para("body", "more")]);
        expect(Notes.titleOf(n)).toBe("Trip plan");
        expect(Notes.snippetOf(n)).toBe("pack bags");
        expect(Notes.isEmpty(n)).toBe(false);
    });
    test("nothing written", () => {
        const n = note([para("title", ""), para("body", "  ")]);
        expect(Notes.titleOf(n)).toBe("New Note");
        expect(Notes.snippetOf(n)).toBe("No additional text");
        expect(Notes.isEmpty(n)).toBe(true);
        expect(Notes.snippetOf(note([para("title", "Only")]))).toBe("No additional text");
    });
});

// Saturday, November 28, 2026, 3:40 in the afternoon, here.
const now = new Date(2026, 10, 28, 15, 40).getTime();
const at = (y: number, m: number, d: number, h = 12, min = 0) => new Date(y, m - 1, d, h, min).getTime();
const row = (id: string, modified: number, more: object = {}) =>
    ({ folder: "Notes", id, created: modified, modified, pinned: false, deleted: 0, from: "", title: id, snippet: "", plain: id.toLowerCase(), ...more });

describe("dates", () => {
    test("a row's date", () => {
        expect(Notes.rowDate(at(2026, 11, 28, 3, 5), now, false)).toBe("3:05\u202FAM");
        expect(Notes.rowDate(at(2026, 11, 28, 0, 0), now, false)).toBe("12:00\u202FAM");
        expect(Notes.rowDate(at(2026, 11, 28, 13, 7), now, false)).toBe("1:07\u202FPM");
        expect(Notes.rowDate(at(2026, 11, 28, 13, 7), now, true)).toBe("13:07");
        expect(Notes.rowDate(at(2026, 11, 27, 23, 59), now, false)).toBe("Yesterday");
        expect(Notes.rowDate(at(2026, 11, 25), now, false)).toBe("Wednesday");
        expect(Notes.rowDate(at(2026, 11, 22), now, false)).toBe("Sunday");
        expect(Notes.rowDate(at(2026, 11, 21), now, false)).toBe("11/21/26");
        expect(Notes.rowDate(at(2025, 3, 4), now, false)).toBe("3/4/25");
    });
    test("over a note", () => {
        expect(Notes.longDate(at(2026, 11, 28, 3, 40), false)).toBe("November 28, 2026 at 3:40\u202FAM");
        expect(Notes.longDate(at(2026, 1, 5, 15, 4), true)).toBe("January 5, 2026 at 15:04");
    });
});

describe("the list", () => {
    const rows = [
        row("today-early", at(2026, 11, 28, 1)), row("today-late", at(2026, 11, 28, 14)), row("yesterday", at(2026, 11, 27)),
        row("week", at(2026, 11, 22)), row("week-edge", at(2026, 11, 21)), row("month", at(2026, 11, 1)), row("month-edge", at(2026, 10, 29)),
        row("october", at(2026, 10, 28)), row("march", at(2026, 3, 3)), row("last-year", at(2025, 12, 31)), row("old", at(2019, 6, 1)),
        row("pinned-old", at(2020, 1, 1), { pinned: true }), row("pinned-new", at(2026, 11, 28, 9), { pinned: true }),
    ];
    test("sections by date, pinned first", () => {
        const made = Notes.sections(rows, now, "edited", true);
        expect(made.map((s: { title: string, rows: { id: string }[] }) => [s.title, s.rows.map(r => r.id)])).toEqual([
            ["Pinned", ["pinned-new", "pinned-old"]],
            ["Today", ["today-late", "today-early"]],
            ["Yesterday", ["yesterday"]],
            ["Previous 7 Days", ["week", "week-edge"]],
            ["Previous 30 Days", ["month", "month-edge"]],
            ["October", ["october"]],
            ["March", ["march"]],
            ["2025", ["last-year"]],
            ["2019", ["old"]],
        ]);
    });
    test("by name, or not grouped: one heading, shown only under pinned ones", () => {
        const byTitle = Notes.sections(rows, now, "title", true);
        expect(byTitle.map((s: { title: string }) => s.title)).toEqual(["Pinned", "Notes"]);
        expect(byTitle[1].rows[0].id).toBe("last-year");
        const plain = Notes.sections(rows.filter(r => !r.pinned), now, "edited", false);
        expect(plain.map((s: { title: string }) => s.title)).toEqual([""]);
        expect(Notes.sections([], now, "edited", true)).toEqual([]);
        const deleted = Notes.sections(rows, now, "edited", true, false);
        expect(deleted[0].title).toBe("Today");
        expect(deleted[0].rows.map((r: { id: string }) => r.id)).toEqual(["today-late", "pinned-new", "today-early"]);
    });
    test("by the day made", () => {
        const two = [row("a", at(2026, 11, 28), { created: at(2026, 1, 1) }), row("b", at(2026, 1, 1), { created: at(2026, 11, 28) })];
        expect(Notes.sections(two, now, "created", true).map((s: { title: string, rows: { id: string }[] }) => [s.title, s.rows[0].id])).toEqual([["Today", "b"], ["January", "a"]]);
    });
    test("searching: every word, anywhere, plus smart tokens (is:pinned, is:locked, has:checklist, tag:, folder:)", () => {
        const some = [
            row("a", now, { plain: "trip plan\npack bags", pinned: true, tags: ["travel"], folder: "Personal" }),
            row("b", now, { plain: "plan the party", hasChecklist: true, hasUnchecked: true, folder: "Work" }),
            row("c", now, { plain: "bags", locked: true, pictures: ["pic.png"], folder: "Work/Private" }),
        ];
        expect(Notes.found(some, "PLAN  ba").map((r: { id: string }) => r.id)).toEqual(["a"]);
        expect(Notes.found(some, "plan").map((r: { id: string }) => r.id)).toEqual(["a", "b"]);
        expect(Notes.found(some, "is:pinned").map((r: { id: string }) => r.id)).toEqual(["a"]);
        expect(Notes.found(some, "is:locked").map((r: { id: string }) => r.id)).toEqual(["c"]);
        expect(Notes.found(some, "has:checklist").map((r: { id: string }) => r.id)).toEqual(["b"]);
        expect(Notes.found(some, "has:attachments").map((r: { id: string }) => r.id)).toEqual(["c"]);
        expect(Notes.found(some, "tag:travel").map((r: { id: string }) => r.id)).toEqual(["a"]);
        expect(Notes.found(some, "folder:work").map((r: { id: string }) => r.id)).toEqual(["b", "c"]);
        expect(Notes.found(some, "  ").length).toBe(3);
    });
    test("how many", () => {
        expect(Notes.countText(0)).toBe("No Notes");
        expect(Notes.countText(1)).toBe("1 note");
        expect(Notes.countText(42)).toBe("42 notes");
    });
});

describe("folders", () => {
    const rows = [row("a", now), row("b", now, { folder: "Work" }), row("c", now, { folder: "Work" }), row("d", now, { folder: ".deleted", deleted: now - 31 * 86400000 }),
                  row("e", now, { folder: ".deleted", deleted: now - 29 * 86400000 })];
    test("the sidebar", () => {
        expect(Notes.sidebar(["Notes"], [row("a", now)]).map((r: { name: string, count: number }) => [r.name, r.count])).toEqual([["Notes", 1]]);
        expect(Notes.sidebar(["work b", "Notes", ".deleted", "Work", "art"], rows).map((r: { name: string, count: number }) => [r.name, r.count])).toEqual([
            ["All On My Computer", 3], ["Notes", 1], ["art", 0], ["Work", 2], ["work b", 0], ["Recently Deleted", 2],
        ]);
    });
    test("what is in one", () => {
        expect(Notes.inFolder(rows, "*").map((r: { id: string }) => r.id)).toEqual(["a", "b", "c"]);
        expect(Notes.inFolder(rows, "Work").length).toBe(2);
        expect(Notes.inFolder(rows, ".deleted").length).toBe(2);
    });
    test("names", () => {
        expect(Notes.nameFault(" ", [])).not.toBe("");
        expect(Notes.nameFault("a/b", [])).not.toBe("");
        expect(Notes.nameFault(".hidden", [])).not.toBe("");
        expect(Notes.nameFault("work", ["Notes", "Work"])).toBe("That name is taken.");
        expect(Notes.nameFault("Recently Deleted", [])).toBe("That name is taken.");
        expect(Notes.nameFault("Recipes", ["Notes", "Work"])).toBe("");
        expect(Notes.freeName(["Notes"])).toBe("New Folder");
        expect(Notes.freeName(["Notes", "new folder", "New Folder 2"])).toBe("New Folder 3");
    });
    test("a new note's file name, and which deleted ones are due", () => {
        expect(Notes.newId(at(2026, 11, 28, 3, 4), 0)).toBe("20261128-030400-000");
        expect(Notes.newId(at(2026, 1, 2, 13, 14), 0.5)).toMatch(/^20260102-131400-[0-9a-z]{3}$/);
        expect(Notes.expired(rows, now).map((r: { id: string }) => r.id)).toEqual(["d"]);
    });
    test("an entry of the list", () => {
        const e = Notes.entry("Work", "x", note([para("title", "Trip"), para("body", "Pack BAGS")], { pinned: true }));
        expect(e).toMatchObject({ folder: "Work", id: "x", title: "Trip", snippet: "Pack BAGS", pinned: true, plain: "trip\npack bags" });
    });
});

describe("tables", () => {
    const cell = (table: number, row: number, column: number, runs: object[] | string) => para("body", runs, { table, row, column });
    test("a table is its cells in the note and Markdown's table in the file", () => {
        const text = Notes.serialize(note([
            para("title", "Prices"),
            cell(1, 0, 0, "Soup"), cell(1, 0, 1, [run("3", { bold: true })]),
            cell(1, 1, 0, "Bread"), cell(1, 1, 1, ""),
            para("body", "after"),
        ]));
        expect(body(text)).toBe(["# Prices", "| Soup | **3** |", "| --- | --- |", "| Bread |  |", "after", ""].join("\n"));
    });
    test("it reads back the same, and a second table is the note's second", () => {
        const written = note([
            para("body", ""),
            cell(1, 0, 0, "a"), cell(1, 0, 1, "b"), cell(1, 0, 2, "c"),
            cell(1, 1, 0, [run("link", { link: "https://example.com/a" })]), cell(1, 1, 1, "two lines"), cell(1, 1, 2, ""),
            para("body", ""),
            cell(2, 0, 0, "alone"),
            para("body", ""),
        ]);
        expect(there(written).paragraphs).toEqual(written.paragraphs);
    });
    test("a bar in a cell stays the cell's, a backslash before one too", () => {
        const written = note([
            cell(1, 0, 0, "a | b"), cell(1, 0, 1, "c \\| d"),
            cell(1, 1, 0, "ends with \\"), cell(1, 1, 1, [run("x|y", { link: "https://example.com/?a|b" })]),
        ]);
        expect(body(Notes.serialize(written)).split("\n")[0]).toBe("| a \\| b | c \\\\\\| d |");
        expect(there(written).paragraphs).toEqual(written.paragraphs);
    });
    test("a paragraph that looks like a row is no table", () => {
        const written = note([para("body", "| a | b |"), para("body", "| --- | --- |"), para("body", "| c | d |")]);
        expect(body(Notes.serialize(written)).split("\n")[0]).toBe("\\| a | b |");
        expect(there(written).paragraphs).toEqual(written.paragraphs);
    });
    test("a table written by other hands: uneven rows are filled, the rule's colons passed over", () => {
        const read = Notes.parse(["| a | b |", "|:--|--:|:-:|", "| c |", "| d | e | f | g |", "not a row |"].join("\n"), 0);
        const cells = read.paragraphs.filter((p: { table?: number }) => p.table === 1);
        expect(cells.length).toBe(12);
        expect(cells.map((p: object) => Notes.textOf(p)).join(",")).toBe("a,b,,,c,,,,d,e,f,g");
        expect(cells[11]).toMatchObject({ row: 2, column: 3, kind: "body" });
        expect(Notes.textOf(read.paragraphs[12])).toBe("not a row |");
        // A row with no rule under it is words.
        expect(Notes.parse("| a | b |\nnext", 0).paragraphs[0].table).toBeUndefined();
    });
    test("cells left out of a table are written empty; the list's words come from the cells", () => {
        const written = note([cell(1, 0, 0, "Name"), cell(1, 1, 1, "late")]);
        expect(body(Notes.serialize(written))).toBe(["| Name |  |", "| --- | --- |", "|  | late |", ""].join("\n"));
        expect(Notes.titleOf(written)).toBe("Name");
        expect(Notes.snippetOf(written)).toBe("late");
    });
});

describe("tags", () => {
    test("extracts #tags from paragraphs, deduplicates case-insensitively, and ignores headings/numbers", () => {
        const n = Notes.parse("# Shopping List\nBuy coffee #Errands #home and #errands item #42\nCheck #project-x", 1000);
        expect(Notes.tagsOf(n)).toEqual(["Errands", "home", "project-x"]);
        const rowA = Notes.entry("Notes", "a", n);
        const rowB = Notes.entry("Work", "b", Notes.parse("Design doc #home #design", 2000));
        const rowDel = Notes.entry(Notes.deleted, "c", Notes.parse("Old #archived", 3000));
        expect(Notes.allTags([rowA, rowB, rowDel])).toEqual(["design", "Errands", "home", "project-x"]);
        expect(Notes.filterByTags([rowA, rowB], ["home"]).map((r: any) => r.id)).toEqual(["a", "b"]);
        expect(Notes.filterByTags([rowA, rowB], ["home", "DESIGN"]).map((r: any) => r.id)).toEqual(["b"]);
    });
});

describe("nested folders and smart folders", () => {
    test("sidebar indents nested folders under parents, respects collapsed state, and evaluates smart folder rules", () => {
        const now = 10 * 86400000;
        const r1 = Notes.entry("Projects/2026", "n1", Object.assign(Notes.parse("# Launch\n- [ ] Ship #work", now - 86400000), { pinned: true }));
        const r2 = Notes.entry("Projects", "n2", Notes.parse("Backlog #home", now - 20 * 86400000));
        const r3 = Notes.entry("Notes", "n3", Notes.parse("Quick thought #work", now - 2 * 86400000));
        const smarts = [
            { id: "sf1", name: "Active Work", matchMode: "all", rules: [{ kind: "tags", value: "work" }, { kind: "modifiedDays", value: "5" }] },
            { id: "sf2", name: "Pinned or Checklists", matchMode: "any", rules: [{ kind: "pinned", value: "true" }, { kind: "checklists", value: "unchecked" }] },
        ];
        const expanded = Notes.sidebar(["Notes", "Projects", "Projects/2026", "Projects/2026/Q1"], [r1, r2, r3], smarts, []);
        const tree = expanded.filter((e: any) => !e.fixed && !e.smart).map((e: any) => [e.key, e.name, e.depth, e.hasChildren]);
        expect(tree).toEqual([
            ["Projects", "Projects", 0, true],
            ["Projects/2026", "2026", 1, true],
            ["Projects/2026/Q1", "Q1", 2, false],
        ]);
        const folded = Notes.sidebar(["Notes", "Projects", "Projects/2026"], [r1, r2, r3], smarts, ["Projects"]);
        expect(folded.some((e: any) => e.key === "Projects/2026")).toBe(false);
        expect(Notes.inFolder([r1, r2, r3], "smart:sf1", smarts, now).map((r: any) => r.id)).toEqual(["n1", "n3"]);
        expect(Notes.inFolder([r1, r2, r3], "smart:sf2", smarts, now).map((r: any) => r.id)).toEqual(["n1"]);
        // Folder prefix and locked smart rules
        const folderSmart = [{ id: "sf3", name: "In Projects", matchMode: "all", rules: [{ kind: "folder", value: "Projects" }, { kind: "locked", value: "false" }] }];
        expect(Notes.inFolder([r1, r2, r3], "smart:sf3", folderSmart, now).map((r: any) => r.id)).toEqual(["n1", "n2"]);
        expect(Notes.subfolderFault("2026", "Projects", ["Projects", "Projects/2026"])).toBe("That name is taken.");
        expect(Notes.subfolderFault("2027", "Projects", ["Projects", "Projects/2026"])).toBe("");
    });
});

describe("highlight colors", () => {
    test("round-trips all five macOS Notes highlight colors and ==text== shorthand in Markdown", () => {
        const src = 'Plain <mark class="purple">**alpha**</mark> and <mark class="mint">beta</mark> plus ==gamma==';
        const parsed = Notes.parse(src, 1000);
        const runs = parsed.paragraphs[0].runs;
        expect(runs.map((r: any) => [r.text, r.highlight || "", !!r.bold])).toEqual([
            ["Plain ", "", false],
            ["alpha", "purple", true],
            [" and ", "", false],
            ["beta", "mint", false],
            [" plus ", "", false],
            ["gamma", "purple", false],
        ]);
        const serialized = Notes.serialize(parsed);
        expect(serialized).toContain('<mark class="purple">**alpha**</mark>');
        expect(serialized).toContain('<mark class="mint">beta</mark>');
        expect(serialized).toContain('<mark class="purple">gamma</mark>');
        const reparsed = Notes.parse(serialized, 1000);
        expect(reparsed.paragraphs[0].runs).toEqual(runs);
    });
});

describe("note-to-note internal links", () => {
    test("builds, resolves, suggests note links and parses [[Note Title]] wiki links", () => {
        const rows = [
            { key: "Notes/a", folder: "Notes", id: "a", title: "Project Roadmap", modified: 200 },
            { key: "Work/b", folder: "Work", id: "b", title: "Architecture Notes", modified: 300 },
            { key: Notes.deleted + "/c", folder: Notes.deleted, id: "c", title: "Architecture Draft", modified: 400 },
        ];
        const link = Notes.noteLinkOf(rows[1]);
        expect(Notes.isNoteLink(link)).toBe(true);
        expect(Notes.addressOf(link)).toBe(link);
        expect(Notes.resolveNoteLink(rows, link)?.key).toBe("Work/b");

        // [[Wiki Link]] parsing and title resolution
        const parsed = Notes.parse("See [[Project Roadmap]] for dates.", 1000);
        const linkRun = parsed.paragraphs[0].runs.find((r: any) => r.link);
        expect(linkRun?.text).toBe("Project Roadmap");
        expect(Notes.isNoteLink(linkRun?.link)).toBe(true);
        expect(Notes.resolveNoteLink(rows, linkRun?.link)?.key).toBe("Notes/a");

        // Suggestions exclude current note & Recently Deleted
        const hits = Notes.matchingNotes(rows, "arch", "Notes/a");
        expect(hits.map((r: any) => r.key)).toEqual(["Work/b"]);
        expect(Notes.matchingNotes(rows, "https://example.com", "Notes/a")).toEqual([]);
    });
});

describe("generic file and PDF attachments", () => {
    test("round-trips PDF/file attachment filenames, strips hash prefix, and skips non-images for thumbnails", () => {
        const md = "Review\n\n![](../.attachments/a1b2c3d4e5-Quarterly_Report.pdf)\n![](../.attachments/0123456789abcdef0123.png)\n";
        const parsed = Notes.parse(md, 1000);
        const pics = Notes.picturesOf(parsed);
        expect(pics).toEqual(["a1b2c3d4e5-Quarterly_Report.pdf", "0123456789abcdef0123.png"]);
        expect(Notes.isImageAttachment(pics[0])).toBe(false);
        expect(Notes.isImageAttachment(pics[1])).toBe(true);
        expect(Notes.firstImageOf(pics)).toBe("0123456789abcdef0123.png");
        expect(Notes.firstImageOf(["a1b2c3d4e5-Quarterly_Report.pdf"])).toBe("");
        expect(Notes.attachmentDisplayName("a1b2c3d4e5-Quarterly_Report.pdf")).toBe("Quarterly_Report.pdf");
        expect(Notes.attachmentDisplayName("/tmp/.attachments/deadbeef01-Archive.zip")).toBe("Archive.zip");

        const again = Notes.parse(Notes.serialize(parsed), 1000);
        expect(Notes.picturesOf(again)).toEqual(pics);
    });
});

describe("locked notes", () => {
    test("round-trips locked frontmatter, hides body/tags/search plaintext, and preserves title", () => {
        const plain = Notes.parse("Tax Vault\nSecret PIN 4829 #finance\n", 1000);
        const payload = "v1:AAAAAAAAAAAAAAAAAAAAAA==:AAAAAAAAAAAAAAAA:Y2lwaGVydGV4dA==:AAAAAAAAAAAAAAAAAAAAAA==";
        const locked = Notes.lockedNote(plain, payload, "bank PIN");
        const serialized = Notes.serialize(locked);
        expect(serialized).toContain("locked: true");
        expect(serialized).toContain("lock-title: Tax Vault");
        expect(serialized).toContain("lock-hint: bank PIN");
        expect(serialized).toContain(payload);
        expect(serialized).not.toContain("4829");

        const reparsed = Notes.parse(serialized, 2000);
        expect(reparsed.locked).toBe(true);
        expect(reparsed.lockTitle).toBe("Tax Vault");
        expect(reparsed.lockHint).toBe("bank PIN");
        expect(reparsed.lockPayload).toBe(payload);
        expect(Notes.titleOf(reparsed)).toBe("Tax Vault");
        expect(Notes.snippetOf(reparsed)).toBe("Locked");
        expect(Notes.plainOf(reparsed)).toBe("Tax Vault");
        expect(Notes.plainOf(reparsed)).not.toContain("4829");
        expect(Notes.tagsOf(reparsed)).toEqual([]);
        expect(Notes.isEmpty(reparsed)).toBe(false);

        const row = Notes.entry("Notes", "n1", reparsed);
        expect(row.locked).toBe(true);
        expect(row.lockHint).toBe("bank PIN");
        expect(Notes.found([row], "4829")).toEqual([]);
        expect(Notes.found([row], "Tax").map((r: any) => r.id)).toEqual(["n1"]);
    });

    test("resolveStoredNotePath identifies existing notes inside Store.root and rejects external/invalid paths", () => {
        const root = "/home/user/.local/share/ambrosia/notes";
        expect(Notes.resolveStoredNotePath(`${root}/Notes/20261223-120000-abc.md`, root)).toEqual({
            folder: "Notes",
            id: "20261223-120000-abc",
        });
        expect(Notes.resolveStoredNotePath(`file://${root}/Work/Projects/n1.md`, `${root}/`)).toEqual({
            folder: "Work/Projects",
            id: "n1",
        });
        expect(Notes.resolveStoredNotePath("/tmp/external.md", root)).toBeNull();
        expect(Notes.resolveStoredNotePath(`${root}/.attachments/pic.md`, root)).toBeNull();
        expect(Notes.resolveStoredNotePath(`${root}/Notes/.hidden.md`, root)).toBeNull();
        expect(Notes.resolveStoredNotePath(`${root}/Notes/../escape.md`, root)).toBeNull();
        expect(Notes.resolveStoredNotePath(`${root}/top.md`, root)).toBeNull();
    });

    test("linksOf and collectAttachments categorize photos, documents, and web links across unlocked notes", () => {
        const n1 = Notes.parse("# Trip\n![photo](../.attachments/0123456789-beach.png)\n![pdf](../.attachments/abcdef0123-ticket.pdf)\nCheck https://example.com/flight.", 2000);
        const n2 = Notes.parse("# Deleted\nhttps://deleted.example.org", 3000);
        n2.deleted = 3000;
        const r1 = Notes.entry("Notes", "n1", n1);
        const r2 = Notes.entry(".deleted", "n2", n2);
        const all = Notes.collectAttachments([r1, r2]);
        expect(all.photos.length).toBe(1);
        expect(all.photos[0].displayName).toBe("beach.png");
        expect(all.documents.length).toBe(1);
        expect(all.documents[0].displayName).toBe("ticket.pdf");
        expect(all.links.length).toBe(1);
        expect(all.links[0].url).toBe("https://example.com/flight");
        expect(all.links[0].host).toBe("example.com");
    });

    test("replaceTagInNote renames and deletes #tags cleanly without matching prefix collisions", () => {
        const note = Notes.parse("# Sprint\nPlan #work and #workplace (#WORK) items.", 4000);
        expect(Notes.replaceTagInNote(note, "work", "office")).toBe(true);
        expect(Notes.tagsOf(note)).toEqual(["office", "workplace"]);
        expect(Notes.plainOf(note)).toContain("Plan #office and #workplace (#office) items.");

        expect(Notes.replaceTagInNote(note, "office", "")).toBe(true);
        expect(Notes.tagsOf(note)).toEqual(["workplace"]);
        expect(Notes.plainOf(note)).not.toContain("#office");
        expect(Notes.replaceTagInNote(note, "missing", "other")).toBe(false);
    });

    test("balanced-parenthesis URLs, plain == escaping, highlighted mono, mailto autolinks, and Unicode #tags", () => {
        // Balanced vs unmatched trailing delimiters in addressAt & linksOf
        expect(Notes.addressAt("https://en.wikipedia.org/wiki/Rust_(programming_language)).", 0))
            .toBe("https://en.wikipedia.org/wiki/Rust_(programming_language)");
        expect(Notes.addressAt("https://example.com/path]", 0)).toBe("https://example.com/path");
        expect(Notes.addressAt("https://example.com/path}", 0)).toBe("https://example.com/path");
        const wikiNote = Notes.parse("See (https://en.wikipedia.org/wiki/Rust_(programming_language)) and [Rust](https://en.wikipedia.org/wiki/Rust_(programming_language)) and <mailto:hi@example.com>.", 1000);
        const linkRuns = wikiNote.paragraphs[0].runs.filter((r: any) => r.link);
        expect(linkRuns.map((r: any) => [r.text, r.link])).toEqual([
            ["https://en.wikipedia.org/wiki/Rust_(programming_language)", "https://en.wikipedia.org/wiki/Rust_(programming_language)"],
            ["Rust", "https://en.wikipedia.org/wiki/Rust_(programming_language)"],
            ["mailto:hi@example.com", "mailto:hi@example.com"],
        ]);
        expect(Notes.linksOf(wikiNote)).toEqual(["https://en.wikipedia.org/wiki/Rust_(programming_language)"]);

        // Plain ==text== must round-trip without silently becoming a highlight
        const eqNote = note([para("body", "plain ==not highlighted== and x == y")]);
        expect(there(eqNote).paragraphs[0]).toEqual(eqNote.paragraphs[0]);

        // Highlighted run inside a mono paragraph must survive serialize -> parse
        const hlMono = note([para("mono", [run("let "), run("key", { highlight: "mint" }), run(" = 1;")])]);
        expect(body(Notes.serialize(hlMono))).toBe('<code>let <mark class="mint">key</mark> = 1;</code>\n');
        expect(there(hlMono).paragraphs[0]).toEqual(hlMono.paragraphs[0]);

        // Unicode #tags (Latin accents, Korean, Japanese) in tagsOf & replaceTagInNote
        const uni = Notes.parse("Trip [#café] #서울 #日本語 and #Café", 1000);
        expect(Notes.tagsOf(uni)).toEqual(["café", "서울", "日本語"]);
        expect(Notes.replaceTagInNote(uni, "서울", "부산")).toBe(true);
        expect(Notes.tagsOf(uni)).toEqual(["café", "부산", "日本語"]);
    });

    test("isSafeExternalUrl allows web/contact schemes and blocks file/javascript/smb", () => {
        expect(Notes.isSafeExternalUrl("https://example.com")).toBe(true);
        expect(Notes.isSafeExternalUrl("http://localhost:8080")).toBe(true);
        expect(Notes.isSafeExternalUrl("mailto:hi@example.com")).toBe(true);
        expect(Notes.isSafeExternalUrl("tel:+15551234567")).toBe(true);
        expect(Notes.isSafeExternalUrl("file:///etc/passwd")).toBe(false);
        expect(Notes.isSafeExternalUrl("javascript:alert(1)")).toBe(false);
        expect(Notes.isSafeExternalUrl("smb://evil/share")).toBe(false);
        expect(Notes.isSafeExternalUrl("")).toBe(false);
    });

    test("folder named constructor, invalid timestamps, and deeply nested markdown links do not throw", () => {
        const rows = Notes.sidebar(["Notes", "constructor", "constructor/sub"], []);
        expect(rows.some((r: any) => r.key === "constructor/sub")).toBe(true);
        expect(Notes.clock(NaN, false)).toBe("");
        expect(Notes.rowDate(NaN, Date.now(), false)).toBe("");
        expect(Notes.longDate(NaN, false)).toBe("");
        const bad = note([para("body", "Hi")]);
        bad.created = NaN;
        expect(() => Notes.serialize(bad)).not.toThrow();
        const badRow = Object.assign(Notes.entry("Notes", "bad", bad), { modified: NaN, created: NaN });
        const secs = Notes.sections([badRow], Date.now(), "modified", true, true);
        expect(secs.map((s: any) => s.title)).toEqual(["Earlier"]);
        expect(Notes.rowDate(Date.now(), NaN, false)).toBe("");
    });

    test("preserves inline backtick spans verbatim, strips unsafe markdown links, and supports is:unpinned/is:unlocked/has:links", () => {
        const parsed = Notes.parse("==hi== and `==code==` and `**raw**` plus [Bad](javascript:alert(1)) and [Ok](https://example.com)", 1000);
        const runs = parsed.paragraphs[0].runs;
        expect(runs.some((r: any) => r.highlight === "purple" && r.text === "hi")).toBe(true);
        expect(runs.some((r: any) => r.highlight && r.text.includes("code"))).toBe(false);
        expect(runs.some((r: any) => r.link === "javascript:alert(1)")).toBe(false);
        expect(runs.some((r: any) => r.link === "https://example.com")).toBe(true);
        const md = Notes.serialize(parsed);
        expect(md).toContain("`==code==`");
        expect(md).toContain("`**raw**`");
        expect(md).not.toContain("javascript:alert");

        const withLink = Notes.entry("Notes", "l1", Notes.parse("See https://ambrosia.dev", 1000));
        const pinned = Object.assign(Notes.entry("Notes", "p1", Notes.parse("Pinned", 1000)), { pinned: true });
        expect(Notes.found([withLink, pinned], "has:links").map((r: any) => r.id)).toEqual(["l1"]);
        expect(Notes.found([withLink, pinned], "is:unpinned is:unlocked").map((r: any) => r.id)).toEqual(["l1"]);
        expect(Notes.found([withLink, pinned], '"see https" -is:pinned').map((r: any) => r.id)).toEqual(["l1"]);
        expect(Notes.found([withLink, pinned], "-has:links").map((r: any) => r.id)).toEqual(["p1"]);
        expect(Notes.found(null as any, "foo")).toEqual([]);
    });

    test("control honesty: Toolbar Attach calls attach(), Markup/Writing Tools are honestly unavailable, and every writable Notes Settings Prefs key is consumed", () => {
        const qmlDir = join(import.meta.dir, "qml");
        const tb = readFileSync(join(qmlDir, "Toolbar.qml"), "utf8");
        expect(tb).toMatch(/glyph:\s*"attach"[\s\S]*?onClicked:\s*toolbar\.window\.attach\(\)/);
        expect(tb).toMatch(/glyph:\s*"markup"[\s\S]*?usable:\s*false/);
        expect(tb).toMatch(/glyph:\s*"writingTools"[\s\S]*?usable:\s*false/);
        expect(tb).not.toMatch(/glyph:\s*"(?:attach|markup|writingTools)"[\s\S]{0,220}formatShown/);

        const sw = readFileSync(join(qmlDir, "SettingsWindow.qml"), "utf8");
        const writtenKeys = new Set<string>();
        for (const m of sw.matchAll(/Prefs\.([a-zA-Z0-9_]+)\s*=/g))
            writtenKeys.add(m[1]!);
        const consumers = readdirSync(qmlDir)
            .filter(f => f.endsWith(".qml") && f !== "SettingsWindow.qml" && f !== "Prefs.qml")
            .map(f => readFileSync(join(qmlDir, f), "utf8"))
            .join("\n");
        for (const key of writtenKeys) {
            expect(consumers).toContain(`Prefs.${key}`);
        }
        // Explicitly unbacked controls stay disabled in SettingsWindow.
        expect(sw).not.toContain("Prefs.defaultAccount");
        expect(sw).not.toContain("Prefs.mentionNotifications");
        expect(sw).not.toContain("Prefs.onMyMacAccount");
        expect(sw).not.toContain("Prefs.lockedNotesMode");
    });

    test("Round AGC: Notes formats Korean/Arabic longDate, rowDate, and clock cleanly while keeping English defaults", () => {
        const ts = new Date(2026, 11, 31, 7, 10).getTime();
        const nextDay = new Date(2027, 0, 1, 9, 0).getTime();
        const koLoc = { name: "ko_KR", monthName: (i: number) => `${i + 1}월`, dayName: (d: number) => ["일요일", "월요일", "화요일", "수요일", "목요일", "금요일", "토요일"][d] };
        const arLoc = { name: "ar_SA", monthName: () => "ديسمبر", dayName: () => "الخميس" };
        expect(Notes.clock(ts, false, koLoc)).toBe("오전 7:10");
        expect(Notes.longDate(ts, false, koLoc)).toBe("2026년 12월 31일 오전 7:10");
        expect(Notes.rowDate(ts, nextDay, false, koLoc)).toBe("어제");
        expect(Notes.clock(ts, false, arLoc)).toBe("7:10\u202Fص");
        expect(Notes.longDate(ts, false, arLoc)).toBe("31 ديسمبر 2026 الساعة 7:10\u202Fص");
        expect(Notes.rowDate(ts, nextDay, false, arLoc)).toBe("أمس");
        // English default preserved
        expect(Notes.longDate(ts, false)).toBe("December 31, 2026 at 7:10\u202FAM");
    });
});
