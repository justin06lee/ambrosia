import { describe, expect, test } from "bun:test";
// @ts-ignore — QML ES module without TypeScript declarations
import { parseRecentXbel } from "../../shell/recent_docs.mjs";

describe("Ambrosia menu Recent Items Documents XBEL parser", () => {
    test("parses file:// bookmarks sorted newest-first with XML & URI decoding", () => {
        const xml = `<?xml version="1.0" encoding="UTF-8"?>
<xbel version="1.0">
  <bookmark href="file:///home/justin/Documents/Old%20Notes.rtf" added="2026-12-01T10:00:00Z" modified="2026-12-02T10:00:00Z" visited="2026-12-02T12:00:00Z"/>
  <bookmark href="https://example.com/ignored" visited="2026-12-22T10:00:00Z"/>
  <bookmark href="file:///home/justin/Desktop/Budget%20%26%20Plan.pdf" added="2026-12-20T08:00:00Z" modified="2026-12-21T09:00:00Z" visited="2026-12-22T09:30:00Z"/>
  <bookmark href="file:///home/justin/Documents/R%26D%20&amp;%20Specs.md" visited="2026-12-19T14:00:00Z"/>
</xbel>`;
        const docs = parseRecentXbel(xml, 10);
        expect(docs.length).toBe(3);
        expect(docs[0].name).toBe("Budget & Plan.pdf");
        expect(docs[0].path).toBe("/home/justin/Desktop/Budget & Plan.pdf");
        expect(docs[1].name).toBe("R&D & Specs.md");
        expect(docs[2].name).toBe("Old Notes.rtf");
    });

    test("deduplicates paths and respects limit", () => {
        const xml = `<xbel>
  <bookmark href="file:///tmp/a.txt" visited="2026-12-22T01:00:00Z"/>
  <bookmark href="file:///tmp/a.txt" visited="2026-12-22T02:00:00Z"/>
  <bookmark href="file:///tmp/b.txt" visited="2026-12-22T03:00:00Z"/>
  <bookmark href="file:///tmp/c.txt" visited="2026-12-22T04:00:00Z"/>
</xbel>`;
        const docs = parseRecentXbel(xml, 2);
        expect(docs.map((d: { name: string }) => d.name)).toEqual(["c.txt", "b.txt"]);
    });

    test("decodes numeric XML entities and disambiguates duplicate basenames with parent folder", () => {
        const xml = `<xbel>
  <bookmark href="file:///home/justin/Work/README.md" visited="2026-12-22T05:00:00Z"/>
  <bookmark href="file:///home/justin/Personal/README.md" visited="2026-12-22T04:00:00Z"/>
  <bookmark href="file:///home/justin/Notes/Justin&#39;s&#x20;Plan.txt" visited="2026-12-22T03:00:00Z"/>
</xbel>`;
        const docs = parseRecentXbel(xml, 10);
        expect(docs.map((d: { name: string }) => d.name)).toEqual([
            "README.md — Work",
            "README.md — Personal",
            "Justin's Plan.txt",
        ]);
    });

    test("handles single-quoted XBEL attrs, file://localhost/ URIs, newest duplicate ts, and non-double-decoded &amp;lt;", () => {
        const xml = `<xbel>
  <bookmark href='file://localhost/home/justin/Docs/A&amp;lt;B.txt' visited='2026-12-22T01:00:00Z'/>
  <bookmark href="file:///tmp/dup.txt" visited="2026-12-22T02:00:00Z"/>
  <bookmark href="file:///tmp/dup.txt" visited="2026-12-22T09:00:00Z"/>
</xbel>`;
        const docs = parseRecentXbel(xml, 10);
        expect(docs.map((d: { name: string }) => d.name)).toEqual(["dup.txt", "A&lt;B.txt"]);
        expect(docs[1].path).toBe("/home/justin/Docs/A&lt;B.txt");
    });

    test("ignores invalid surrogate/control numeric entities and deduplicates trailing-slash paths", () => {
        const xml = `<xbel>
  <bookmark href="file:///home/justin/Projects/" visited="2026-12-22T03:00:00Z"/>
  <bookmark href="file:///home/justin/Projects" visited="2026-12-22T05:00:00Z"/>
  <bookmark href="file:///home/justin/Safe&#xD800;&#x07;Doc.txt" visited="2026-12-22T01:00:00Z"/>
</xbel>`;
        const docs = parseRecentXbel(xml, 10);
        expect(docs.length).toBe(2);
        expect(docs[0].name).toBe("Projects");
        expect(docs[0].path).toBe("/home/justin/Projects");
        expect(docs[1].name).toBe("Safe&#xD800;&#x07;Doc.txt");
        const badXml = `<xbel><bookmark href="file:///home/justin/evil%00name.txt" visited="2026-12-22T01:00:00Z"/><bookmark href="file:///home/justin/bad%0Aline.txt" visited="2026-12-22T01:00:00Z"/></xbel>`;
        expect(parseRecentXbel(badXml, 10)).toEqual([]);
    });
});
