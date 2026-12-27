import { afterAll, beforeAll, expect, test } from "bun:test";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync, existsSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";

const SCRIPT = join(import.meta.dir, "ambrosia-icloud");

let tmpRoot = "";
let server: ReturnType<typeof Bun.serve>;
let baseUrl = "";
let calEvents: Record<string, { etag: string; ics: string }> = {};
let pushedPuts: string[] = [];
let deletedPaths: string[] = [];
let drivePostBodies: unknown[] = [];
let driveRoadmapText = "Ambrosia iCloud Drive Sync OK\n";
let driveRoadmapEtag = "drive-etag-1";
let driveRoadmapName = "Roadmap";
let driveRoadmapFail = false;
let driveDownloadHits = 0;
let photoSunsetBytes = new Uint8Array([0xff, 0xd8, 0xff, 0xd9]);
let photoSunsetTag = "photo-tag-1";
let photoDownloadHits = 0;
let note1Title = "Packing List";
let note1Body = "- Charger\n- AirPods";
let reminder1Title = "Buy espresso, beans; roast\\dark";
let remindersPayload: Array<Record<string, unknown>> | null = null;
let remindersContinuation = "";
let driveCustomItems: Array<Record<string, unknown>> | null = null;
let driveCustomBodies: Record<string, string> = {};
let photosPages: Array<{ records: Array<Record<string, unknown>>; continuationMarker?: string }> | null = null;
let notesPages: Array<{ records: Array<Record<string, unknown>>; continuationMarker?: string }> | null = null;

async function runIcloud(args: string[], stdinText = "") {
  const proc = Bun.spawn(["python3", SCRIPT, ...args], {
    stdin: stdinText ? new TextEncoder().encode(stdinText) : undefined,
    stdout: "pipe",
    stderr: "pipe",
    env: {
      ...process.env,
      HOME: tmpRoot,
      XDG_CONFIG_HOME: join(tmpRoot, ".config"),
      XDG_DATA_HOME: join(tmpRoot, ".local", "share"),
      AMBROSIA_ICLOUD_NO_KEYRING: "1",
      AMBROSIA_ICLOUD_CALDAV_URL: `${baseUrl}/caldav/`,
      AMBROSIA_ICLOUD_CARDDAV_URL: `${baseUrl}/carddav/`,
      AMBROSIA_ICLOUD_IDMSA_URL: `${baseUrl}/idmsa`,
      AMBROSIA_ICLOUD_SETUP_URL: `${baseUrl}/setup`,
      AMBROSIA_ICLOUD_DRIVE_DIR: join(tmpRoot, "iCloud Drive"),
      AMBROSIA_ICLOUD_PHOTOS_DIR: join(tmpRoot, "Pictures", "iCloud Photos"),
    },
  });
  const [stdoutBuf, stderrBuf, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  const stdout = stdoutBuf.trim();
  const stderr = stderrBuf.trim();
  return { code, stdout, stderr, json: stdout ? JSON.parse(stdout) : null };
}

beforeAll(() => {
  tmpRoot = mkdtempSync(join(tmpdir(), "ambrosia-icloud-test-"));
  calEvents = {
    "evt-1": {
      etag: '"e1"',
      ics: "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VEVENT\r\nUID:evt-1\r\nSUMMARY:Design Review\r\nDTSTART:20261216T100000Z\r\nDTEND:20261216T110000Z\r\nBEGIN:VALARM\r\nACTION:DISPLAY\r\nUID:alarm-nested-uid\r\nTRIGGER:-PT15M\r\nEND:VALARM\r\nEND:VEVENT\r\nEND:VCALENDAR",
    },
  };
  pushedPuts = [];
  deletedPaths = [];
  drivePostBodies = [];

  server = Bun.serve({
    port: 0,
    async fetch(req) {
      const url = new URL(req.url);
      const path = url.pathname;
      const method = req.method;

      // --- Mock CalDAV ---
      if (path === "/caldav/" && method === "PROPFIND") {
        const auth = req.headers.get("authorization") ?? "";
        if (!auth.includes(btoa("justin@icloud.com:abcd-efgh-ijkl-mnop"))) {
          return new Response("Unauthorized", { status: 401 });
        }
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:"><D:response><D:propstat><D:prop><D:current-user-principal><D:href>/caldav/principal/</D:href></D:current-user-principal></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/caldav/principal/" && method === "PROPFIND") {
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:caldav"><D:response><D:propstat><D:prop><C:calendar-home-set><D:href>/caldav/home/</D:href></C:calendar-home-set></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/caldav/home/" && method === "PROPFIND") {
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:caldav" xmlns:A="http://apple.com/ns/ical/"><D:response><D:href>/caldav/home/work/</D:href><D:propstat><D:prop><D:resourcetype><D:collection/><C:calendar/></D:resourcetype><D:displayname>Work</D:displayname><A:calendar-color>#FF3B30FF</A:calendar-color><C:supported-calendar-component-set><C:comp name="VEVENT"/></C:supported-calendar-component-set></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/caldav/home/work/" && method === "REPORT") {
        const items = Object.entries(calEvents)
          .map(
            ([uid, ev]) =>
              `<D:response><D:href>/caldav/home/work/${uid}.ics</D:href><D:propstat><D:prop><D:getetag>${ev.etag}</D:getetag><C:calendar-data>${ev.ics}</C:calendar-data></D:prop></D:propstat></D:response>`,
          )
          .join("");
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:caldav">${items}</D:multistatus>`,
          { status: 207 },
        );
      }
      if (path.startsWith("/caldav/home/work/") && method === "PUT") {
        const uid = path.split("/").pop()!.replace(/\.ics$/, "");
        const body = await req.text();
        pushedPuts.push(uid);
        calEvents[uid] = { etag: `"e-${pushedPuts.length}"`, ics: body };
        return new Response("", { status: 201, headers: { ETag: `"e-${pushedPuts.length}"` } });
      }
      if (path.startsWith("/caldav/home/work/") && method === "DELETE") {
        const uid = path.split("/").pop()!.replace(/\.ics$/, "");
        deletedPaths.push(uid);
        delete calEvents[uid];
        return new Response("", { status: 204 });
      }

      // --- Mock CardDAV ---
      if (path === "/carddav/" && method === "PROPFIND") {
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:"><D:response><D:propstat><D:prop><D:current-user-principal><D:href>/carddav/principal/</D:href></D:current-user-principal></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/carddav/principal/" && method === "PROPFIND") {
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav"><D:response><D:propstat><D:prop><C:addressbook-home-set><D:href>/carddav/home/</D:href></C:addressbook-home-set></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/carddav/home/" && method === "PROPFIND") {
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav"><D:response><D:href>/carddav/home/card/</D:href><D:propstat><D:prop><D:resourcetype><D:collection/><C:addressbook/></D:resourcetype><D:displayname>Contacts</D:displayname></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }
      if (path === "/carddav/home/card/" && method === "REPORT") {
        const vcf = "BEGIN:VCARD\r\nVERSION:3.0\r\nUID:c-1\r\nFN:Tim Cook\r\nEMAIL:tcook@apple.com\r\nTEL:+1-408-996-1010\r\nORG:Apple\r\nEND:VCARD";
        return new Response(
          `<?xml version="1.0"?><D:multistatus xmlns:D="DAV:" xmlns:C="urn:ietf:params:xml:ns:carddav"><D:response><D:href>/carddav/home/card/c-1.vcf</D:href><D:propstat><D:prop><D:getetag>"v1"</D:getetag><C:address-data>${vcf}</C:address-data></D:prop></D:propstat></D:response></D:multistatus>`,
          { status: 207 },
        );
      }

      // --- Mock iCloud Web Auth + 2FA ---
      if (path === "/idmsa/appleauth/auth/signin" && method === "POST") {
        return new Response(JSON.stringify({ authType: "hsa2" }), {
          status: 409,
          headers: { scnt: "mock-scnt", "X-Apple-ID-Session-Id": "mock-sid" },
        });
      }
      if (path === "/idmsa/appleauth/auth" && method === "GET") {
        return new Response(JSON.stringify({ trustedDevices: [] }), { status: 200 });
      }
      if (path === "/idmsa/appleauth/auth/verify/trusteddevice/securitycode" && method === "POST") {
        const body = (await req.json()) as { securityCode?: { code?: string } };
        if (body.securityCode?.code !== "123456") return new Response("Bad code", { status: 400 });
        return new Response("", { status: 204 });
      }
      if (path === "/idmsa/appleauth/auth/2sv/trust" && method === "GET") {
        return new Response("", {
          status: 204,
          headers: { "x-apple-twosv-trust-token": "trust-xyz", "x-apple-session-token": "sess-xyz" },
        });
      }
      if (path === "/setup/setup/ws/1/accountLogin" && method === "POST") {
        return new Response(
          JSON.stringify({
            dsInfo: { fullName: "Justin Lee", appleId: "justin@icloud.com" },
            webAccessDisabled: false,
            webservices: {
              drivews: { url: `${baseUrl}/drivews` },
              docws: { url: `${baseUrl}/docws` },
              ckdatabasews: { url: `${baseUrl}/ck` },
              reminders: { url: `${baseUrl}/reminders` },
            },
          }),
          { status: 200, headers: { "Content-Type": "application/json" } },
        );
      }

      // --- Mock Tier 2 Services ---
      if (path === "/drivews/retrieveItemDetailsInFolders") {
        const text = await req.text();
        drivePostBodies.push(text ? JSON.parse(text) : null);
        if (driveCustomItems !== null) {
          return Response.json([{ items: driveCustomItems }]);
        }
        return Response.json([
          {
            items: [
              { type: "FILE", name: driveRoadmapName, extension: "txt", docwsid: "doc-roadmap", etag: driveRoadmapEtag, downloadUrl: `${baseUrl}/files/roadmap.txt` },
              { type: "FILE", name: "BlockedLocal", extension: "txt", downloadUrl: "file:///etc/passwd" },
              { type: "FILE", name: "BlockedRedirect", extension: "txt", downloadUrl: `${baseUrl}/files/evil-redirect` },
            ],
          },
        ]);
      }
      if (path.startsWith("/files/custom/")) {
        const key = path.slice("/files/custom/".length);
        if (key in driveCustomBodies) return new Response(driveCustomBodies[key]);
        return new Response("Not Found", { status: 404 });
      }
      if (path === "/files/evil-redirect") {
        return new Response("", { status: 302, headers: { Location: "file:///etc/passwd" } });
      }
      if (path === "/files/roadmap.txt") {
        driveDownloadHits += 1;
        if (driveRoadmapFail) return new Response("Temporary failure", { status: 503 });
        return new Response(driveRoadmapText);
      }
      if (path === "/ck/database/1/com.apple.photos.cloud/production/private/records/query") {
        if (photosPages !== null) {
          const reqBody = (await req.json().catch(() => ({}))) as { continuationMarker?: string };
          const pageIdx = reqBody.continuationMarker ? Number(reqBody.continuationMarker.replace(/^p/, "")) : 0;
          const page = photosPages[pageIdx] ?? { records: [] };
          return Response.json(page);
        }
        return Response.json({
          records: [
            {
              recordName: "IMG_0001",
              recordChangeTag: photoSunsetTag,
              fields: {
                filenameEnc: { value: "sunset.jpg" },
                resOriginalRes: { value: { downloadURL: `${baseUrl}/files/sunset.jpg` } },
              },
            },
            {
              recordName: "IMG_0002",
              recordChangeTag: "photo-tag-2",
              fields: {
                // Real iCloud CloudKit Photos encodes filenameEnc as Base64 UTF-8 ("IMG_1234.jpg")
                filenameEnc: { value: "SU1HXzEyMzQuanBn" },
                resOriginalRes: { value: { downloadURL: `${baseUrl}/files/sunset2.jpg` } },
              },
            },
            {
              recordName: "IMG_0003",
              recordChangeTag: "photo-tag-3",
              fields: {
                // Colliding filename with IMG_0001 must deduplicate rather than overwrite
                filenameEnc: { value: "sunset.jpg" },
                resOriginalRes: { value: { downloadURL: `${baseUrl}/files/sunset2.jpg` } },
              },
            },
          ],
        });
      }
      if (path === "/files/sunset.jpg") {
        photoDownloadHits += 1;
        return new Response(photoSunsetBytes);
      }
      if (path === "/files/sunset2.jpg") {
        photoDownloadHits += 1;
        return new Response(new Uint8Array([0xff, 0xd8, 0xff, 0xd9]));
      }
      if (path === "/ck/database/1/com.apple.notes/production/private/records/query") {
        if (notesPages !== null) {
          const reqBody = (await req.json().catch(() => ({}))) as { continuationMarker?: string };
          const pageIdx = reqBody.continuationMarker ? Number(reqBody.continuationMarker.replace(/^n/, "")) : 0;
          const page = notesPages[pageIdx] ?? { records: [] };
          if ((page as { errorStatus?: number }).errorStatus)
            return new Response("Server Error", { status: (page as { errorStatus?: number }).errorStatus });
          return Response.json(page);
        }
        return Response.json({
          records: [
            {
              recordName: "note-1",
              fields: { Title: { value: note1Title }, Snippet: { value: note1Body } },
            },
            {
              recordName: "note-2",
              fields: { Title: { value: "Packing List" }, Snippet: { value: "- Passport" } },
            },
          ],
        });
      }
      if (path === "/reminders/rd/startup") {
        const list = remindersPayload ?? [
          {
            guid: "rem-1",
            title: reminder1Title,
            description: "Line 1\nLine 2, extra",
            dueDate: [20261225, 2026, 12, 25, 9, 30, 0],
            completedDate: null,
          },
        ];
        const body: Record<string, unknown> = { Reminders: list };
        if (remindersContinuation) body.continuationMarker = remindersContinuation;
        return Response.json(body);
      }

      return new Response("Not Found", { status: 404 });
    },
  });
  baseUrl = `http://127.0.0.1:${server.port}`;
});

afterAll(() => {
  server.stop(true);
  rmSync(tmpRoot, { recursive: true, force: true });
});

test("Tier 1: App-Specific Password sign-in configures Mail and syncs CalDAV + CardDAV 2-way", async () => {
  const login = await runIcloud(["login-app", "--apple-id", "justin@icloud.com", "--name", "Justin Lee"], "abcd-efgh-ijkl-mnop");
  expect(login.code).toBe(0);
  expect(login.json.ok).toBe(true);
  expect(login.json.state.signedIn).toBe(true);
  expect(login.json.state.hasAppPassword).toBe(true);

  // Mail account auto-configured for ambrosia-mail
  const mailAccs = JSON.parse(readFileSync(join(tmpRoot, ".config", "ambrosia", "mail-accounts.json"), "utf8"));
  expect(mailAccs[0].id).toBe("icloud");
  expect(mailAccs[0].email).toBe("justin@icloud.com");
  expect(mailAccs[0].imapHost).toContain("imap.mail.me.com");

  // Initial sync pulls CalDAV event & CardDAV contact (and prunes stale deleted .vcf files)
  const staleVcf = join(tmpRoot, ".local", "share", "ambrosia", "contacts", "deleted-old.vcf");
  const contactsDirPath = join(tmpRoot, ".local", "share", "ambrosia", "contacts");
  await Bun.$`mkdir -p ${contactsDirPath}`.quiet();
  writeFileSync(staleVcf, "BEGIN:VCARD\r\nUID:deleted-old\r\nFN:Old Contact\r\nEND:VCARD\r\n", "utf8");
  const sync1 = await runIcloud(["sync"]);
  expect(sync1.code).toBe(0);
  expect(sync1.json.results.calendar.events).toBe(1);
  expect(sync1.json.results.contacts.contacts).toBe(1);
  expect(existsSync(staleVcf)).toBe(false);
  expect(existsSync(join(contactsDirPath, "c-1.vcf"))).toBe(true);

  const calFile = join(tmpRoot, ".local", "share", "ambrosia", "calendars", "icloud-work.ics");
  expect(readFileSync(calFile, "utf8")).toContain("SUMMARY:Design Review");

  const contactsIdx = JSON.parse(readFileSync(join(tmpRoot, ".local", "share", "ambrosia", "contacts", "index.json"), "utf8"));
  expect(contactsIdx[0].name).toBe("Tim Cook");
  expect(contactsIdx[0].emails).toEqual(["tcook@apple.com"]);

  // 2-way CalDAV: add a local event and delete evt-1, verify PUT & DELETE hit server
  const localAdded = [
    "BEGIN:VCALENDAR",
    "VERSION:2.0",
    "BEGIN:VEVENT",
    "UID:evt-local-2",
    "SUMMARY:Lunch with Team",
    "DTSTART:20261217T120000Z",
    "DTEND:20261217T130000Z",
    "END:VEVENT",
    "END:VCALENDAR",
  ].join("\r\n");
  writeFileSync(calFile, localAdded, "utf8");

  const sync2 = await runIcloud(["sync", "calendar"]);
  expect(sync2.code).toBe(0);
  expect(pushedPuts).toContain("evt-local-2");
  expect(deletedPaths).toContain("evt-1");
  expect(sync2.json.results.calendar.pushed).toBe(1);
  expect(sync2.json.results.calendar.deleted).toBe(1);
});

test("Tier 2: iCloud Web 2FA flow unlocks Drive, Photos, Notes, and Reminders sync + clean logout", async () => {
  const web1 = await runIcloud(["login-web", "--apple-id", "justin@icloud.com"], "my-apple-pw");
  expect(web1.code).toBe(0);
  expect(web1.json.status).toBe("2fa_required");

  const v2 = await runIcloud(["verify-2fa", "--code", "123456"]);
  expect(v2.code).toBe(0);
  expect(v2.json.status).toBe("ok");
  expect(v2.json.state.hasWebSession).toBe(true);
  expect(v2.json.state.displayName).toBe("Justin Lee");

  const syncAll = await runIcloud(["sync"]);
  expect(syncAll.code).toBe(0);
  // Drive POST must serialize the JSON list payload (R2495 regression)
  expect(Array.isArray(drivePostBodies[0])).toBe(true);
  expect((drivePostBodies[0] as Array<{ drivewsid?: string }>)[0]?.drivewsid).toBe("FOLDER::com.apple.CloudDocs::root");
  expect(readFileSync(join(tmpRoot, "iCloud Drive", "Roadmap.txt"), "utf8")).toContain("Ambrosia iCloud Drive Sync OK");
  // Non-HTTP downloadUrl (file://) and HTTP->file:// redirects must be rejected and never written locally
  expect(existsSync(join(tmpRoot, "iCloud Drive", "BlockedLocal.txt"))).toBe(false);
  expect(existsSync(join(tmpRoot, "iCloud Drive", "BlockedRedirect.txt"))).toBe(false);
  expect(existsSync(join(tmpRoot, "Pictures", "iCloud Photos", "sunset.jpg"))).toBe(true);
  // Base64 CloudKit filenameEnc ("SU1HXzEyMzQuanBn") decodes to IMG_1234.jpg, and colliding names deduplicate
  expect(existsSync(join(tmpRoot, "Pictures", "iCloud Photos", "IMG_1234.jpg"))).toBe(true);
  expect(syncAll.json.results.photos.downloaded).toBe(3);
  expect(syncAll.json.results.photos.photos).toBe(3);
  // Colliding note titles deduplicate instead of overwriting each other
  expect(readFileSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list.md"), "utf8")).toContain("- Charger");
  expect(readFileSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list-note-2.md"), "utf8")).toContain("- Passport");
  const remIcs = readFileSync(join(tmpRoot, ".local", "share", "ambrosia", "reminders", "icloud-reminders.ics"), "utf8");
  expect(remIcs).toContain("SUMMARY:Buy espresso\\, beans\\; roast\\\\dark");
  expect(remIcs).toContain("DESCRIPTION:Line 1\\nLine 2\\, extra");
  expect(remIcs).toContain("DUE:20261225T093000");

  // Logout wipes credentials and resets state
  const out = await runIcloud(["logout"]);
  expect(out.code).toBe(0);
  expect(out.json.state.signedIn).toBe(false);
  expect(out.json.state.hasAppPassword).toBe(false);
  expect(out.json.state.hasWebSession).toBe(false);
});

test("Redirect handler blocks HTTPS downgrades and strips auth headers on untrusted cross-host redirects", async () => {
  const py = `
import importlib.machinery, importlib.util, urllib.error, urllib.request
loader = importlib.machinery.SourceFileLoader("ambrosia_icloud_mod", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader(loader.name, loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

h = mod._SafeRedirectHandler()
assert h.max_redirections == 5

def make_req(url):
    return urllib.request.Request(url, headers={
        "Authorization": "Basic c2VjcmV0",
        "Cookie": "sid=abc",
        "X-Apple-ID-Session-Id": "sess-1",
        "scnt": "tok-1",
        "Accept": "application/json",
    })

# 1. HTTPS -> HTTP downgrade refused
try:
    h.redirect_request(make_req("https://caldav.icloud.com/a"), None, 302, "Found", {}, "http://caldav.icloud.com/b")
    raise AssertionError("expected downgrade error")
except urllib.error.HTTPError as e:
    assert e.code == 403 and "downgrade" in e.reason.lower()

# 2. Trusted Apple HTTPS partition redirect preserves Authorization
r_apple = h.redirect_request(make_req("https://caldav.icloud.com/a"), None, 302, "Found", {}, "https://p123-caldav.icloud.com/b")
assert r_apple.get_header("Authorization") == "Basic c2VjcmV0"

# 3. Untrusted cross-host redirect strips sensitive headers but keeps Accept
r_ext = h.redirect_request(make_req("https://caldav.icloud.com/a"), None, 302, "Found", {}, "https://evil.example.com/b")
for k in ("Authorization", "Cookie", "X-apple-id-session-id", "Scnt"):
    assert r_ext.get_header(k) is None, f"leaked {k}"
assert r_ext.get_header("Accept") == "application/json"

# 4. Suffix-spoofed domain (noticloud.com) is treated as untrusted
r_spoof = h.redirect_request(make_req("https://caldav.icloud.com/a"), None, 302, "Found", {}, "https://noticloud.com/b")
assert r_spoof.get_header("Authorization") is None
assert r_spoof.get_header("Cookie") is None

# 5. Non-HTTP redirect refused
try:
    h.redirect_request(make_req("https://caldav.icloud.com/a"), None, 302, "Found", {}, "file:///etc/passwd")
    raise AssertionError("expected non-http error")
except urllib.error.HTTPError as e:
    assert e.code == 403

print("REDIRECT_HARDENING_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("REDIRECT_HARDENING_OK");
});

test("CardDAV _parse_vcard unescapes RFC 6350 text, falls back to N:, strips mailto:/tel:, and deduplicates", async () => {
  const py = `
import importlib.util, importlib.machinery
loader = importlib.machinery.SourceFileLoader("ambrosia_icloud", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader(loader.name, loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

vcf = "\\ufeff" + "\\r\\n".join([
    "BEGIN:VCARD",
    "VERSION:4.0",
    "UID:v4-1",
    "N:Kim\\\\, Jr.;Minji;;;",
    "item1.ORG:Acme\\\\, Inc.;Engineering",
    "item1.EMAIL;TYPE=work:mailto:minji@example.com",
    "EMAIL:minji@example.com",
    "TEL;VALUE=uri:tel:+82-10-5555-0100",
    "TEL:+82-10-5555-0100",
    "END:VCARD",
])
parsed = mod._parse_vcard(vcf)
assert parsed["name"] == "Minji Kim, Jr.", parsed
assert parsed["org"] == "Acme, Inc.", parsed
assert parsed["emails"] == ["minji@example.com"], parsed
assert parsed["phones"] == ["+82-10-5555-0100"], parsed
print("VCARD_PARSE_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("VCARD_PARSE_OK");
});

test("CloudKit filenameEnc decoding, ICS escaping, and case-insensitive/parameterized VEVENT UID extraction", async () => {
  const py = `
import importlib.util, importlib.machinery, tempfile
from pathlib import Path
loader = importlib.machinery.SourceFileLoader("ambrosia_icloud_r2676", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader(loader.name, loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

assert mod._decode_cloudkit_filename("SU1HXzEyMzQuanBn", "fallback.jpg") == "IMG_1234.jpg"
assert mod._decode_cloudkit_filename("plain-photo.heic", "fallback.jpg") == "plain-photo.heic"
assert mod._decode_cloudkit_filename(None, "fallback.jpg") == "fallback.jpg"
assert mod._ck_field({"Title": None, "Body": {"value": "hi"}}, "Title") is None
assert mod._ck_field({"Title": None, "Body": {"value": "hi"}}, "Body") == "hi"
assert mod._escape_ics_text("a,b;c\\\\d\\ne") == "a\\\\,b\\\\;c\\\\\\\\d\\\\ne"
assert mod._format_reminder_due([20261231, 2026, 12, 31, 14, 5, 0]) == "20261231T140500"

ics = "\\r\\n".join([
    "BEGIN:VCALENDAR",
    "begin:vevent",
    "UID;VALUE=TEXT:param-uid-42",
    "SUMMARY:Param UID Event",
    "BEGIN:VALARM",
    "UID:nested-alarm-uid",
    "END:VALARM",
    "end:vevent",
    "END:VCALENDAR",
])
evts = mod._extract_vevents(ics)
assert list(evts.keys()) == ["param-uid-42"], evts

with tempfile.TemporaryDirectory() as d:
    assert mod._read_regular_text(Path(d)) is None
    p = Path(d) / "small.txt"
    p.write_text("hello", encoding="utf-8")
    assert mod._read_regular_text(p, 10) == "hello"
    assert mod._read_regular_text(p, 2) is None

print("ICLOUD_R2676_HELPERS_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("ICLOUD_R2676_HELPERS_OK");
});

test("DAV resolve_href blocks cross-host credential leakage, HTTPS downgrade, and invalid 2FA codes + 0600 state file", async () => {
  const py = `
import importlib.util, importlib.machinery, os, stat
loader = importlib.machinery.SourceFileLoader("ambrosia_icloud_r2731", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader(loader.name, loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

# Same-origin relative and trusted Apple partition HTTPS hrefs allowed
assert mod.resolve_href("https://caldav.icloud.com/", "/123/calendars/") == "https://caldav.icloud.com/123/calendars/"
assert mod.resolve_href("https://caldav.icloud.com/", "https://p42-caldav.icloud.com/123/") == "https://p42-caldav.icloud.com/123/"

# Cross-host untrusted href refused (prevents Basic auth SSRF/leakage)
for bad in (
    "https://evil.example.com/steal",
    "http://caldav.icloud.com/downgrade",
    "http://169.254.169.254/latest/meta-data/",
    "file:///etc/passwd",
):
    try:
        mod.resolve_href("https://caldav.icloud.com/", bad)
        raise AssertionError(f"should have refused {bad}")
    except RuntimeError:
        pass

print("ICLOUD_R2731_HREF_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("ICLOUD_R2731_HREF_OK");

  // Whitespace-padded Apple ID still stores/fetches app_password cleanly and writes 0600 icloud.json
  const paddedLogin = await runIcloud(["login-app", "--apple-id", "  justin@icloud.com  "], "abcd-efgh-ijkl-mnop");
  expect(paddedLogin.code).toBe(0);
  expect(paddedLogin.json.state.appleId).toBe("justin@icloud.com");
  const mode = (await Bun.file(join(tmpRoot, ".config", "ambrosia", "icloud.json")).stat()).mode & 0o777;
  expect(mode).toBe(0o600);

  // Invalid non-numeric 2FA code rejected locally before hitting server
  const bad2fa = await runIcloud(["verify-2fa", "--code", "abc!"]);
  expect(bad2fa.code).toBe(1);
  expect(bad2fa.json.ok).toBe(false);

  await runIcloud(["logout"]);
});

test("sync_drive deduplicates colliding filenames and sync_notes preserves locally locked notes", async () => {
  const py = `
import importlib.util, importlib.machinery, json, os, tempfile
from pathlib import Path

loader = importlib.machinery.SourceFileLoader("ambrosia_icloud_r2769", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader(loader.name, loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

with tempfile.TemporaryDirectory() as td:
    tmp = Path(td)
    os.environ["HOME"] = td
    os.environ["XDG_DATA_HOME"] = str(tmp / "data")
    os.environ["XDG_CONFIG_HOME"] = str(tmp / "cfg")

    # 1. sync_drive colliding filenames deduplicated via docwsid hash
    drive_payload = [{
        "items": [
            {"type": "FILE", "name": "report", "extension": "pdf", "docwsid": "doc-1", "downloadUrl": "https://cvws.icloud-content.com/f1"},
            {"type": "FILE", "name": "report", "extension": "pdf", "docwsid": "doc-2", "downloadUrl": "https://cvws.icloud-content.com/f2"},
        ]
    }]
    def fake_drive_req(jar, url, method="GET", body=None):
        if "retrieveItemDetailsInFolders" in url:
            return (200, {}, json.dumps(drive_payload).encode("utf-8"))
        if url.endswith("/f1"):
            return (200, {}, b"PDF-ONE")
        if url.endswith("/f2"):
            return (200, {}, b"PDF-TWO")
        return (404, {}, b"")
    mod._web_request = fake_drive_req
    st = {"webservices": {"drivews": "https://p42-drivews.icloud.com"}, "counts": {}, "lastSync": {}}
    res = mod.sync_drive(st)
    assert res["downloaded"] == 2 and res["driveFiles"] == 2
    files = sorted(p.name for p in mod.drive_dir().iterdir() if p.is_file())
    assert len(files) == 2 and "report.pdf" in files
    contents = sorted(p.read_bytes() for p in mod.drive_dir().iterdir() if p.is_file())
    assert contents == [b"PDF-ONE", b"PDF-TWO"]

    # 2. sync_notes preserves locally locked notes and flattens multiline titles
    ndir = mod.notes_icloud_dir()
    locked_file = ndir / "secret-note.md"
    locked_orig = "---\\nlocked: true\\nlock-title: Secret Note\\n---\\n<!-- ambrosia-locked-v1 -->\\nCIPHERTEXT\\n"
    locked_file.write_text(locked_orig, encoding="utf-8")
    notes_payload = {
        "records": [
            {"recordName": "r1", "fields": {"Title": {"value": "Secret Note"}, "Body": {"value": "should not overwrite"}}},
            {"recordName": "r2", "fields": {"Title": {"value": "Line1\\nLine2"}, "Body": {"value": "hello"}}},
        ]
    }
    mod._web_request = lambda jar, url, method="GET", body=None: (200, {}, json.dumps(notes_payload).encode("utf-8"))
    st2 = {"webservices": {"ckdatabasews": "https://p42-ckdatabasews.icloud.com"}, "counts": {}, "lastSync": {}}
    nres = mod.sync_notes(st2)
    assert nres["synced"] == 1
    assert locked_file.read_text(encoding="utf-8") == locked_orig
    other = ndir / "line1-line2.md"
    assert other.read_text(encoding="utf-8").startswith("# Line1 Line2\\n")

print("ICLOUD_R2769_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("ICLOUD_R2769_OK");
});

test("Hardening: _safe_xml_fromstring blocks DOCTYPE/ENTITY & oversize; _read_regular_text blocks symlinks", async () => {
  const py = `
import importlib.machinery, importlib.util, os, tempfile
from pathlib import Path

loader = importlib.machinery.SourceFileLoader("ambrosia_icloud", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader("ambrosia_icloud", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

# 1. Valid XML parses cleanly
el = mod._safe_xml_fromstring(b'<D:multistatus xmlns:D="DAV:"><D:response><D:href>/cal/</D:href></D:response></D:multistatus>')
assert mod._xml_find_text(el, ["href"]) == "/cal/"

# 2. DOCTYPE / ENTITY billion-laughs payload is rejected
for bad in [
    b'<!DOCTYPE foo [<!ENTITY xxe "boom">]><r>&xxe;</r>',
    b'<?xml version="1.0"?><!entity a "b"><r/>',
]:
    try:
        mod._safe_xml_fromstring(bad)
        raise AssertionError("should have rejected DOCTYPE/ENTITY")
    except ValueError:
        pass

# 3. Oversized payload is rejected
try:
    mod._safe_xml_fromstring(b"<r/>", max_bytes=2)
    raise AssertionError("should have rejected oversize XML")
except ValueError:
    pass

# 4. _read_regular_text reads regular files, rejects symlinks and oversized files
with tempfile.TemporaryDirectory() as td:
    p = Path(td) / "ok.txt"
    p.write_text("hello", encoding="utf-8")
    assert mod._read_regular_text(p) == "hello"
    assert mod._read_regular_text(p, max_bytes=3) is None
    sym = Path(td) / "link.txt"
    sym.symlink_to(p)
    assert mod._read_regular_text(sym) is None

print("ICLOUD_R2779_OK")
`;
  const proc = Bun.spawn(["python3", "-c", py], { stdout: "pipe", stderr: "pipe" });
  const [stdout, stderr, code] = await Promise.all([
    new Response(proc.stdout).text(),
    new Response(proc.stderr).text(),
    proc.exited,
  ]);
  expect(stderr).toBe("");
  expect(code).toBe(0);
  expect(stdout.trim()).toBe("ICLOUD_R2779_OK");
});

test("Tier 2 non-destructive safety: Drive, Photos, Notes & Reminders preserve local edits, keep conflict copies beside them, and never resurrect deleted items", async () => {
  // Start with a clean fake-server Tier 2 session
  driveRoadmapText = "Cloud Roadmap v1\n";
  driveRoadmapEtag = "drive-etag-v1";
  photoSunsetBytes = new Uint8Array([0xff, 0xd8, 0x01, 0xd9]);
  note1Body = "- Charger\n- AirPods";
  reminder1Title = "Buy espresso, beans; roast\\dark";

  // Clean local Tier-2 folders from earlier tests
  rmSync(join(tmpRoot, "iCloud Drive"), { recursive: true, force: true });
  rmSync(join(tmpRoot, "Pictures", "iCloud Photos"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "reminders"), { recursive: true, force: true });

  expect((await runIcloud(["login-web", "--apple-id", "justin@icloud.com"], "my-apple-pw")).code).toBe(0);
  expect((await runIcloud(["verify-2fa", "--code", "123456"])).code).toBe(0);

  // Initial sync downloads Drive, Photos, Notes, and Reminders
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect((await runIcloud(["sync", "photos"])).code).toBe(0);
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);

  const driveFile = join(tmpRoot, "iCloud Drive", "Roadmap.txt");
  const photo1 = join(tmpRoot, "Pictures", "iCloud Photos", "sunset.jpg");
  const photo2 = join(tmpRoot, "Pictures", "iCloud Photos", "IMG_1234.jpg");
  const note1 = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list.md");
  const note2 = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list-note-2.md");
  const remFile = join(tmpRoot, ".local", "share", "ambrosia", "reminders", "icloud-reminders.ics");

  expect(readFileSync(driveFile, "utf8")).toBe("Cloud Roadmap v1\n");
  expect(existsSync(photo1)).toBe(true);
  expect(existsSync(photo2)).toBe(true);
  expect(readFileSync(note1, "utf8")).toContain("- Charger");
  expect(existsSync(note2)).toBe(true);

  // 1. User edits Drive file, Photo 1, Note 1, and marks Reminder 1 completed + adds a local reminder
  writeFileSync(driveFile, "My local Roadmap edits\n", "utf8");
  writeFileSync(photo1, new Uint8Array([0xff, 0xd8, 0x99, 0x99, 0xd9]));
  writeFileSync(note1, "# Packing List\n\n- Charger\n- Local camera\n", "utf8");
  const editedRem = readFileSync(remFile, "utf8")
    .replace("STATUS:NEEDS-ACTION", "STATUS:COMPLETED")
    .replace("END:VCALENDAR", "BEGIN:VTODO\r\nUID:local-only-rem\r\nSUMMARY:Local task\r\nSTATUS:NEEDS-ACTION\r\nEND:VTODO\r\nEND:VCALENDAR");
  writeFileSync(remFile, editedRem, "utf8");

  // User deletes Photo 2 and Note 2 locally
  rmSync(photo2);
  rmSync(note2);

  // 2. Re-sync while remote is UNCHANGED: local edits must NOT be overwritten, deleted files must NOT come back
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect((await runIcloud(["sync", "photos"])).code).toBe(0);
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);

  expect(readFileSync(driveFile, "utf8")).toBe("My local Roadmap edits\n");
  expect(existsSync(join(tmpRoot, "iCloud Drive", "Roadmap (iCloud copy).txt"))).toBe(false);
  expect(Array.from(readFileSync(photo1))).toEqual([0xff, 0xd8, 0x99, 0x99, 0xd9]);
  expect(existsSync(photo2)).toBe(false);
  expect(readFileSync(note1, "utf8")).toBe("# Packing List\n\n- Charger\n- Local camera\n");
  expect(existsSync(note2)).toBe(false);
  const remAfterUnchanged = readFileSync(remFile, "utf8");
  expect(remAfterUnchanged).toContain("STATUS:COMPLETED");
  expect(remAfterUnchanged).toContain("UID:local-only-rem");

  // 3. Now remote changes while local edits exist -> keep local untouched AND place cloud version beside it
  driveRoadmapText = "Cloud Roadmap v2\n";
  driveRoadmapEtag = "drive-etag-v2";
  photoSunsetBytes = new Uint8Array([0xff, 0xd8, 0x02, 0xd9]);
  photoSunsetTag = "photo-tag-v2";
  note1Body = "- Charger\n- Cloud umbrella";
  reminder1Title = "Buy espresso v2";

  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect((await runIcloud(["sync", "photos"])).code).toBe(0);
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);

  // Drive: local untouched, cloud copy beside it
  expect(readFileSync(driveFile, "utf8")).toBe("My local Roadmap edits\n");
  const driveConflict = join(tmpRoot, "iCloud Drive", "Roadmap (iCloud copy).txt");
  expect(existsSync(driveConflict)).toBe(true);
  expect(readFileSync(driveConflict, "utf8")).toBe("Cloud Roadmap v2\n");

  // Photos: local untouched, cloud copy beside it, deleted photo still deleted
  expect(Array.from(readFileSync(photo1))).toEqual([0xff, 0xd8, 0x99, 0x99, 0xd9]);
  const photoConflict = join(tmpRoot, "Pictures", "iCloud Photos", "sunset (iCloud copy).jpg");
  expect(existsSync(photoConflict)).toBe(true);
  expect(Array.from(readFileSync(photoConflict))).toEqual([0xff, 0xd8, 0x02, 0xd9]);
  expect(existsSync(photo2)).toBe(false);

  // Notes: local untouched, cloud copy beside it, deleted note still deleted
  expect(readFileSync(note1, "utf8")).toBe("# Packing List\n\n- Charger\n- Local camera\n");
  const noteConflict = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list (iCloud copy).md");
  expect(existsSync(noteConflict)).toBe(true);
  expect(readFileSync(noteConflict, "utf8")).toContain("- Cloud umbrella");
  expect(existsSync(note2)).toBe(false);

  // Reminders: local completed VTODO + local-only VTODO preserved, conflict copy added for remote change
  const remAfterConflict = readFileSync(remFile, "utf8");
  expect(remAfterConflict).toContain("STATUS:COMPLETED");
  expect(remAfterConflict).toContain("UID:local-only-rem");
  expect(remAfterConflict).toContain("SUMMARY:Buy espresso v2 (iCloud copy)");

  // 4. User trashes/removes Roadmap.txt from ~/iCloud Drive -> next sync MUST NOT bring it back
  rmSync(driveFile);
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(existsSync(driveFile)).toBe(false);

  // User deletes rem-1 from icloud-reminders.ics -> next sync MUST NOT bring it back
  writeFileSync(
    remFile,
    "BEGIN:VCALENDAR\r\nVERSION:2.0\r\nBEGIN:VTODO\r\nUID:local-only-rem\r\nSUMMARY:Local task\r\nSTATUS:NEEDS-ACTION\r\nEND:VTODO\r\nEND:VCALENDAR\r\n",
    "utf8",
  );
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  const remAfterDelete = readFileSync(remFile, "utf8");
  expect(remAfterDelete).not.toContain("UID:rem-1\r\n");
  expect(remAfterDelete).toContain("UID:local-only-rem");

  await runIcloud(["logout"]);
});

test("Tier 2 sync edge cases (Round RG): conflict copy once per cloud version, cloud renames, rev-skip downloads + retry, Reminders conflict/delete/semantic hash", async () => {
  // Clean reset
  driveRoadmapName = "Roadmap";
  driveRoadmapText = "Cloud Roadmap v1\n";
  driveRoadmapEtag = "etag-rg-1";
  driveRoadmapFail = true; // First sync fails -> must retry on next sync!
  driveDownloadHits = 0;
  photoSunsetBytes = new Uint8Array([0xff, 0xd8, 0x10, 0xd9]);
  photoSunsetTag = "ptag-rg-1";
  photoDownloadHits = 0;
  note1Title = "Packing List";
  note1Body = "- Charger\n- AirPods";
  remindersPayload = [
    { guid: "rem-keep", title: "Keep me", description: "Original desc", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
    { guid: "rem-drop", title: "Drop me remotely", description: "", dueDate: null, completedDate: null },
    { guid: "rem-edit-drop", title: "Edited locally then dropped remotely", description: "", dueDate: null, completedDate: null },
  ];
  remindersContinuation = "";

  rmSync(join(tmpRoot, "iCloud Drive"), { recursive: true, force: true });
  rmSync(join(tmpRoot, "Pictures", "iCloud Photos"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "reminders"), { recursive: true, force: true });

  expect((await runIcloud(["login-web", "--apple-id", "justin@icloud.com"], "my-apple-pw")).code).toBe(0);
  expect((await runIcloud(["verify-2fa", "--code", "123456"])).code).toBe(0);

  // A. Earlier failed Drive download MUST retry on next sync
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  const driveFile = join(tmpRoot, "iCloud Drive", "Roadmap.txt");
  expect(existsSync(driveFile)).toBe(false);
  expect(driveDownloadHits).toBe(1);

  driveRoadmapFail = false;
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(driveFile, "utf8")).toBe("Cloud Roadmap v1\n");
  expect(driveDownloadHits).toBe(2);

  // B. Unchanged rev skips downloading Drive & Photos completely
  expect((await runIcloud(["sync", "photos"])).code).toBe(0);
  const photoHitsAfterFirst = photoDownloadHits;
  expect(photoHitsAfterFirst).toBe(3);

  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect((await runIcloud(["sync", "photos"])).code).toBe(0);
  expect(driveDownloadHits).toBe(2); // ZERO re-downloads!
  expect(photoDownloadHits).toBe(photoHitsAfterFirst); // ZERO re-downloads!

  // C. Conflict copy is written ONCE per cloud version: deleting or editing it does NOT recreate or make "(iCloud copy 2)"
  writeFileSync(driveFile, "Local edited Roadmap\n", "utf8");
  driveRoadmapText = "Cloud Roadmap v2\n";
  driveRoadmapEtag = "etag-rg-2";
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  const conflict1 = join(tmpRoot, "iCloud Drive", "Roadmap (iCloud copy).txt");
  const conflict2 = join(tmpRoot, "iCloud Drive", "Roadmap (iCloud copy 2).txt");
  expect(readFileSync(driveFile, "utf8")).toBe("Local edited Roadmap\n");
  expect(readFileSync(conflict1, "utf8")).toBe("Cloud Roadmap v2\n");

  // User edits conflict copy -> next sync must NOT create "(iCloud copy 2)"
  writeFileSync(conflict1, "User merged conflict copy\n", "utf8");
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(conflict1, "utf8")).toBe("User merged conflict copy\n");
  expect(existsSync(conflict2)).toBe(false);

  // User deletes conflict copy -> next sync must NOT recreate it while cloud is still v2
  rmSync(conflict1);
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(existsSync(conflict1)).toBe(false);
  expect(existsSync(conflict2)).toBe(false);

  // D. Cloud rename (Notes retitled on phone, unedited vs edited) must keep syncing instead of marking deletedLocally
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  const noteOld = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list.md");
  expect(readFileSync(noteOld, "utf8")).toContain("# Packing List");

  // Unedited note-1 retitled in cloud -> local file renamed to trip-checklist.md and updated,
  // while note-2 (whose collision suffix is no longer needed) cleanly renames from packing-list-note-2.md -> packing-list.md!
  note1Title = "Trip Checklist";
  note1Body = "- Charger\n- Passport";
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  const noteRenamed = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "trip-checklist.md");
  const note2Old = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "packing-list-note-2.md");
  expect(readFileSync(noteRenamed, "utf8")).toContain("# Trip Checklist");
  expect(readFileSync(noteRenamed, "utf8")).toContain("- Passport");
  expect(existsSync(note2Old)).toBe(false);
  expect(readFileSync(noteOld, "utf8")).toContain("- Passport");

  // Locally edited note retitled again in cloud -> keep edited local file AND write cloud version under new name!
  writeFileSync(noteRenamed, "# Trip Checklist\n\n- My local extra item\n", "utf8");
  note1Title = "Final Checklist";
  note1Body = "- Cloud updated item";
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  const noteFinal = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "final-checklist.md");
  expect(readFileSync(noteRenamed, "utf8")).toContain("- My local extra item");
  expect(readFileSync(noteFinal, "utf8")).toContain("# Final Checklist");
  expect(readFileSync(noteFinal, "utf8")).toContain("- Cloud updated item");

  // E. Reminders: semantic hash ignores Reminders app DTSTAMP/CREATED/LAST-MODIFIED rewrites,
  //    conflict copy stays deleted/ticked, remote deletes drop ONLY unedited synced items on complete non-empty lists
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  const remFile = join(tmpRoot, ".local", "share", "ambrosia", "reminders", "icloud-reminders.ics");
  let remTxt = readFileSync(remFile, "utf8");
  // Simulate Reminders app rewriting the file with DTSTAMP/CREATED/LAST-MODIFIED on rem-keep & rem-drop,
  // while user actually edits rem-edit-drop's SUMMARY and adds a local-only reminder.
  remTxt = remTxt
    .replace("UID:rem-keep\r\n", "UID:rem-keep\r\nDTSTAMP:20261227T010000Z\r\nCREATED:20261227T010000Z\r\nLAST-MODIFIED:20261227T010000Z\r\n")
    .replace("UID:rem-drop\r\n", "UID:rem-drop\r\nDTSTAMP:20261227T010000Z\r\nLAST-MODIFIED:20261227T010000Z\r\n")
    .replace("SUMMARY:Edited locally then dropped remotely", "SUMMARY:My local edited reminder")
    .replace("END:VCALENDAR", "BEGIN:VTODO\r\nUID:local-never-synced\r\nSUMMARY:Pure local\r\nSTATUS:NEEDS-ACTION\r\nEND:VTODO\r\nEND:VCALENDAR");
  writeFileSync(remFile, remTxt, "utf8");

  // Remote updates rem-keep (must update cleanly despite DTSTAMP/LAST-MODIFIED rewrite!),
  // and drops rem-drop (unedited -> must disappear!) and rem-edit-drop (locally edited -> must be KEPT!).
  remindersPayload = [
    { guid: "rem-keep", title: "Keep me updated from cloud", description: "Original desc", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
  ];
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  const remAfterDrop = readFileSync(remFile, "utf8");
  expect(remAfterDrop).toContain("SUMMARY:Keep me updated from cloud");
  expect(remAfterDrop).not.toContain("(iCloud copy)"); // No false conflict from DTSTAMP rewrite!
  expect(remAfterDrop).not.toContain("UID:rem-drop"); // Unedited remote deletion propagated!
  expect(remAfterDrop).toContain("SUMMARY:My local edited reminder"); // Locally edited item kept!
  expect(remAfterDrop).toContain("UID:local-never-synced"); // Local-only item kept!

  // Empty or truncated remote response MUST NEVER delete anything
  remindersPayload = [];
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  expect(readFileSync(remFile, "utf8")).toContain("UID:rem-keep");

  remindersPayload = [{ guid: "rem-other", title: "Partial page", description: "", dueDate: null, completedDate: null }];
  remindersContinuation = "next-page-token";
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  expect(readFileSync(remFile, "utf8")).toContain("UID:rem-keep");
  remindersContinuation = "";

  // Reminders conflict copy: once created, ticking it off or deleting it sticks!
  writeFileSync(
    remFile,
    readFileSync(remFile, "utf8").replace("SUMMARY:Keep me updated from cloud", "SUMMARY:Local keep edit"),
    "utf8",
  );
  remindersPayload = [
    { guid: "rem-keep", title: "Keep me cloud v3", description: "Original desc", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
  ];
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  expect(readFileSync(remFile, "utf8")).toContain("UID:rem-keep-icloud-copy");

  // User deletes the conflict copy -> next sync MUST NOT bring it back while cloud is still v3
  const withoutConflictCopy = readFileSync(remFile, "utf8").replace(/BEGIN:VTODO\r\nUID:rem-keep-icloud-copy[\s\S]*?END:VTODO\r\n/, "");
  writeFileSync(remFile, withoutConflictCopy, "utf8");
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  expect(readFileSync(remFile, "utf8")).not.toContain("UID:rem-keep-icloud-copy");

  // Restore mock defaults for any later tests
  driveRoadmapName = "Roadmap";
  driveRoadmapFail = false;
  note1Title = "Packing List";
  remindersPayload = null;
  remindersContinuation = "";
  await runIcloud(["logout"]);
});

test("Tier 2 sync rename collisions, swaps, edited-rename tracking, VALARM/TZID hash, and CloudKit pagination (Round RJ)", async () => {
  rmSync(join(tmpRoot, "iCloud Drive"), { recursive: true, force: true });
  rmSync(join(tmpRoot, "Pictures", "iCloud Photos"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud"), { recursive: true, force: true });
  rmSync(join(tmpRoot, ".local", "share", "ambrosia", "reminders"), { recursive: true, force: true });

  expect((await runIcloud(["login-web", "--apple-id", "justin@icloud.com"], "my-apple-pw")).code).toBe(0);
  expect((await runIcloud(["verify-2fa", "--code", "123456"])).code).toBe(0);

  const driveDir = join(tmpRoot, "iCloud Drive");

  // 1. Rename + new file reusing old name (listed BEFORE the renamed file!):
  //    a.txt (doc-a) is renamed to b.txt while a brand-new file (doc-new) takes a.txt.
  driveCustomBodies = { "a1": "original-A\n", "new1": "brand-new-A\n" };
  driveCustomItems = [
    { type: "FILE", name: "a", extension: "txt", docwsid: "doc-a", etag: "e-a-1", downloadUrl: `${baseUrl}/files/custom/a1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "a.txt"), "utf8")).toBe("original-A\n");

  // Cloud renames doc-a -> b.txt, AND doc-new takes a.txt and is listed FIRST!
  driveCustomItems = [
    { type: "FILE", name: "a", extension: "txt", docwsid: "doc-new", etag: "e-new-1", downloadUrl: `${baseUrl}/files/custom/new1` },
    { type: "FILE", name: "b", extension: "txt", docwsid: "doc-a", etag: "e-a-2", downloadUrl: `${baseUrl}/files/custom/a1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "a.txt"), "utf8")).toBe("brand-new-A\n");
  expect(readFileSync(join(driveDir, "b.txt"), "utf8")).toBe("original-A\n");
  expect(existsSync(join(driveDir, "a (iCloud copy).txt"))).toBe(false);

  // Next cloud update to doc-new must still update a.txt (not marked deletedLocally!)
  driveCustomBodies["new2"] = "brand-new-A-v2\n";
  driveCustomItems = [
    { type: "FILE", name: "a", extension: "txt", docwsid: "doc-new", etag: "e-new-2", downloadUrl: `${baseUrl}/files/custom/new2` },
    { type: "FILE", name: "b", extension: "txt", docwsid: "doc-a", etag: "e-a-2", downloadUrl: `${baseUrl}/files/custom/a1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "a.txt"), "utf8")).toBe("brand-new-A-v2\n");

  // 2. Two files swap names in the cloud (new revs, same contents): must actually swap locally!
  driveCustomItems = [
    { type: "FILE", name: "b", extension: "txt", docwsid: "doc-new", etag: "e-new-3", downloadUrl: `${baseUrl}/files/custom/new2` },
    { type: "FILE", name: "a", extension: "txt", docwsid: "doc-a", etag: "e-a-3", downloadUrl: `${baseUrl}/files/custom/a1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "a.txt"), "utf8")).toBe("original-A\n");
  expect(readFileSync(join(driveDir, "b.txt"), "utf8")).toBe("brand-new-A-v2\n");
  expect(existsSync(join(driveDir, "a (iCloud copy).txt"))).toBe(false);
  expect(existsSync(join(driveDir, "b (iCloud copy).txt"))).toBe(false);

  // Swap when ONE file is locally edited: edited file must NEVER be overwritten!
  writeFileSync(join(driveDir, "a.txt"), "MY-LOCAL-EDIT-A\n", "utf8");
  driveCustomItems = [
    { type: "FILE", name: "a", extension: "txt", docwsid: "doc-new", etag: "e-new-4", downloadUrl: `${baseUrl}/files/custom/new2` },
    { type: "FILE", name: "b", extension: "txt", docwsid: "doc-a", etag: "e-a-4", downloadUrl: `${baseUrl}/files/custom/a1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "a.txt"), "utf8")).toBe("MY-LOCAL-EDIT-A\n");
  expect(readFileSync(join(driveDir, "b.txt"), "utf8")).toBe("original-A\n");
  expect(readFileSync(join(driveDir, "a (iCloud copy).txt"), "utf8")).toBe("brand-new-A-v2\n");

  // 3. Edit c.txt locally, cloud renames c.txt -> d.txt with v2, then cloud updates d.txt -> v3:
  //    d.txt must be tracked and updated cleanly in place (NO "d (iCloud copy).txt" beside untouched d.txt!).
  driveCustomBodies["c1"] = "C-v1\n";
  driveCustomBodies["c2"] = "C-v2\n";
  driveCustomBodies["c3"] = "C-v3\n";
  driveCustomItems = [
    { type: "FILE", name: "c", extension: "txt", docwsid: "doc-c", etag: "e-c-1", downloadUrl: `${baseUrl}/files/custom/c1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  writeFileSync(join(driveDir, "c.txt"), "C-local-edit\n", "utf8");

  driveCustomItems = [
    { type: "FILE", name: "d", extension: "txt", docwsid: "doc-c", etag: "e-c-2", downloadUrl: `${baseUrl}/files/custom/c2` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "c.txt"), "utf8")).toBe("C-local-edit\n");
  expect(readFileSync(join(driveDir, "d.txt"), "utf8")).toBe("C-v2\n");

  // Next cloud update to doc-c (d.txt -> v3) must update untouched d.txt directly!
  driveCustomItems = [
    { type: "FILE", name: "d", extension: "txt", docwsid: "doc-c", etag: "e-c-3", downloadUrl: `${baseUrl}/files/custom/c3` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "c.txt"), "utf8")).toBe("C-local-edit\n");
  expect(readFileSync(join(driveDir, "d.txt"), "utf8")).toBe("C-v3\n");
  expect(existsSync(join(driveDir, "d (iCloud copy).txt"))).toBe(false);

  // 4. Reminders VALARM & TZID/VALUE parameters must be counted by _vtodo_semantic_hash:
  //    a local reminder where user ONLY added a VALARM or ONLY changed TZID/VALUE counts as edited
  //    (so cloud update preserves it + creates conflict copy, and cloud delete does NOT drop it!).
  remindersPayload = [
    { guid: "rem-alarm", title: "Take medicine", description: "", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
    { guid: "rem-tz", title: "Flight check-in", description: "", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
  ];
  remindersContinuation = "";
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  const remFile = join(tmpRoot, ".local", "share", "ambrosia", "reminders", "icloud-reminders.ics");
  let remTxt = readFileSync(remFile, "utf8");
  // User adds an early-reminder VALARM to rem-alarm, and changes rem-tz DUE to have TZID=America/New_York
  remTxt = remTxt
    .replace(
      "UID:rem-alarm\r\nSUMMARY:Take medicine\r\nDUE:20261225T093000\r\nSTATUS:NEEDS-ACTION\r\nEND:VTODO",
      "UID:rem-alarm\r\nSUMMARY:Take medicine\r\nDUE:20261225T093000\r\nSTATUS:NEEDS-ACTION\r\nBEGIN:VALARM\r\nACTION:DISPLAY\r\nTRIGGER:-PT15M\r\nEND:VALARM\r\nEND:VTODO",
    )
    .replace(
      "UID:rem-tz\r\nSUMMARY:Flight check-in\r\nDUE:20261225T093000",
      "UID:rem-tz\r\nSUMMARY:Flight check-in\r\nDUE;TZID=America/New_York:20261225T093000",
    );
  writeFileSync(remFile, remTxt, "utf8");

  // Cloud updates rem-alarm title AND deletes rem-tz remotely -> BOTH local edits must be preserved!
  remindersPayload = [
    { guid: "rem-alarm", title: "Take medicine v2", description: "", dueDate: [20261225, 2026, 12, 25, 9, 30, 0], completedDate: null },
  ];
  expect((await runIcloud(["sync", "reminders"])).code).toBe(0);
  const remAfter = readFileSync(remFile, "utf8");
  expect(remAfter).toContain("TRIGGER:-PT15M");
  expect(remAfter).toContain("UID:rem-alarm-icloud-copy");
  expect(remAfter).toContain("DUE;TZID=America/New_York:20261225T093000");

  // 5. Photos & Notes CloudKit pagination via continuationMarker fetches ALL pages!
  photosPages = [
    {
      records: [
        { recordName: "P_PAGE_1", recordChangeTag: "t1", fields: { filenameEnc: { value: "page1.jpg" }, resOriginalRes: { value: { downloadURL: `${baseUrl}/files/sunset.jpg` } } } },
      ],
      continuationMarker: "p1",
    },
    {
      records: [
        { recordName: "P_PAGE_2", recordChangeTag: "t2", fields: { filenameEnc: { value: "page2.jpg" }, resOriginalRes: { value: { downloadURL: `${baseUrl}/files/sunset2.jpg` } } } },
      ],
    },
  ];
  notesPages = [
    {
      records: [{ recordName: "n-page-1", fields: { Title: { value: "Page One Note" }, Snippet: { value: "first page" } } }],
      continuationMarker: "n1",
    },
    {
      records: [{ recordName: "n-page-2", fields: { Title: { value: "Page Two Note" }, Snippet: { value: "second page" } } }],
    },
  ];
  const psync = await runIcloud(["sync", "photos"]);
  expect(psync.code).toBe(0);
  expect(psync.json.results.photos.partial).toBe(false);
  expect(existsSync(join(tmpRoot, "Pictures", "iCloud Photos", "page1.jpg"))).toBe(true);
  expect(existsSync(join(tmpRoot, "Pictures", "iCloud Photos", "page2.jpg"))).toBe(true);

  const nsync = await runIcloud(["sync", "notes"]);
  expect(nsync.code).toBe(0);
  expect(nsync.json.results.notes.partial).toBe(false);
  expect(existsSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "page-one-note.md"))).toBe(true);
  expect(existsSync(join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud", "page-two-note.md"))).toBe(true);

  // Restore mock defaults
  driveCustomItems = null;
  driveCustomBodies = {};
  photosPages = null;
  notesPages = null;
  remindersPayload = null;
  remindersContinuation = "";
  await runIcloud(["logout"]);
});

test("Tier 2 crash-safe rename recovery, delete-and-recreate ID takeover, and Settings partial visibility", async () => {
  const login = await runIcloud(["login-web", "--apple-id", "justin@icloud.com"], "pw");
  expect(login.code).toBe(0);
  const v = await runIcloud(["verify-2fa", "--code", "123456"]);
  expect(v.code).toBe(0);

  // 1a. Interrupted rename (os.replace fails on first move out of temp names):
  //     Must roll back so neither file is left as .ambrosia-rename-*.tmp and neither is marked deletedLocally!
  const pyRollback = await new Promise<{ code: number; stdout: string; stderr: string }>((resolve) => {
    const proc = Bun.spawn(
      [
        "python3",
        "-c",
        `
import importlib.machinery, importlib.util, os, tempfile, json
from pathlib import Path

loader = importlib.machinery.SourceFileLoader("amb_icloud", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader("amb_icloud", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    (root / "a.txt").write_bytes(b"AAA")
    (root / "b.txt").write_bytes(b"BBB")
    entries = {
        "k1": {"name": "a.txt", "hash": mod._sha256_bytes(b"AAA"), "rev": "r1", "deletedLocally": False},
        "k2": {"name": "b.txt", "hash": mod._sha256_bytes(b"BBB"), "rev": "r2", "deletedLocally": False},
    }
    real_replace = os.replace
    calls = {"n": 0}
    def flaky_replace(src, dst):
        calls["n"] += 1
        # Calls 1 & 2 stage a.txt -> tmp1, b.txt -> tmp2; call 3 is first move out of tmp -> fail!
        if calls["n"] == 3:
            raise OSError("simulated interruption moving out of tmp")
        return real_replace(src, dst)

    os.replace = flaky_replace
    raised = False
    try:
        mod._stage_cloud_renames(entries, root, [("k1", root / "b.txt"), ("k2", root / "a.txt")])
    except OSError:
        raised = True
    finally:
        os.replace = real_replace

    leftover_tmps = [p.name for p in root.iterdir() if p.name.startswith(".ambrosia-rename-")]
    a_ok = (root / "a.txt").exists() and (root / "a.txt").read_bytes() == b"AAA"
    b_ok = (root / "b.txt").exists() and (root / "b.txt").read_bytes() == b"BBB"

    # Next sync succeeds cleanly without marking either entry deletedLocally
    mod._stage_cloud_renames(entries, root, [("k1", root / "b.txt"), ("k2", root / "a.txt")])
    s1 = mod._sync_file_safely(entries, "k1", root / "b.txt", lambda: b"AAA", remote_rev="r1")
    s2 = mod._sync_file_safely(entries, "k2", root / "a.txt", lambda: b"BBB", remote_rev="r2")
    print(json.dumps({
        "raised": raised,
        "leftover_tmps": leftover_tmps,
        "a_ok": a_ok,
        "b_ok": b_ok,
        "s1": s1,
        "s2": s2,
        "final_a": (root / "a.txt").read_bytes().decode() if (root / "a.txt").exists() else None,
        "final_b": (root / "b.txt").read_bytes().decode() if (root / "b.txt").exists() else None,
        "del1": entries["k1"].get("deletedLocally"),
        "del2": entries["k2"].get("deletedLocally"),
    }))
`,
      ],
      { stdout: "pipe", stderr: "pipe" },
    );
    Promise.all([proc.exited, new Response(proc.stdout).text(), new Response(proc.stderr).text()]).then(([code, stdout, stderr]) =>
      resolve({ code, stdout, stderr }),
    );
  });
  expect(pyRollback.code).toBe(0);
  const rb = JSON.parse(pyRollback.stdout);
  expect(rb.leftover_tmps).toEqual([]);
  expect(rb.a_ok).toBe(true);
  expect(rb.b_ok).toBe(true);
  expect(rb.final_a).toBe("BBB");
  expect(rb.final_b).toBe("AAA");
  expect(rb.del1).toBe(false);
  expect(rb.del2).toBe(false);

  // 1b. Hard crash / power cut right after staging into .ambrosia-rename-*.tmp:
  //     Next sync must recover leftovers from the journal before checking deletedLocally!
  const pyCrash = await new Promise<{ code: number; stdout: string; stderr: string }>((resolve) => {
    const proc = Bun.spawn(
      [
        "python3",
        "-c",
        `
import importlib.machinery, importlib.util, os, tempfile, json
from pathlib import Path

loader = importlib.machinery.SourceFileLoader("amb_icloud", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader("amb_icloud", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    (root / "a.txt").write_bytes(b"AAA")
    (root / "b.txt").write_bytes(b"BBB")
    entries = {
        "k1": {"name": "a.txt", "hash": mod._sha256_bytes(b"AAA"), "rev": "r1", "deletedLocally": False},
        "k2": {"name": "b.txt", "hash": mod._sha256_bytes(b"BBB"), "rev": "r2", "deletedLocally": False},
    }
    # Simulate power cut: journal + staged .tmp files exist, original paths are gone
    tmp1 = root / ".ambrosia-rename-999-0-1.tmp"
    tmp2 = root / ".ambrosia-rename-999-1-2.tmp"
    os.replace(root / "a.txt", tmp1)
    os.replace(root / "b.txt", tmp2)
    (root / ".ambrosia-rename-journal.json").write_text(json.dumps([
        {"key": "k1", "orig": "a.txt", "dest": "b.txt", "tmp": tmp1.name},
        {"key": "k2", "orig": "b.txt", "dest": "a.txt", "tmp": tmp2.name},
    ]))
    # Next sync calls _stage_cloud_renames then _sync_file_safely
    mod._stage_cloud_renames(entries, root, [("k1", root / "b.txt"), ("k2", root / "a.txt")])
    s1 = mod._sync_file_safely(entries, "k1", root / "b.txt", lambda: b"AAA", remote_rev="r1")
    s2 = mod._sync_file_safely(entries, "k2", root / "a.txt", lambda: b"BBB", remote_rev="r2")
    leftover = [p.name for p in root.iterdir() if p.name.startswith(".ambrosia-rename-")]
    print(json.dumps({
        "leftover": leftover,
        "s1": s1,
        "s2": s2,
        "final_a": (root / "a.txt").read_bytes().decode() if (root / "a.txt").exists() else None,
        "final_b": (root / "b.txt").read_bytes().decode() if (root / "b.txt").exists() else None,
        "del1": entries["k1"].get("deletedLocally"),
        "del2": entries["k2"].get("deletedLocally"),
    }))
`,
      ],
      { stdout: "pipe", stderr: "pipe" },
    );
    Promise.all([proc.exited, new Response(proc.stdout).text(), new Response(proc.stderr).text()]).then(([code, stdout, stderr]) =>
      resolve({ code, stdout, stderr }),
    );
  });
  expect(pyCrash.code).toBe(0);
  const cr = JSON.parse(pyCrash.stdout);
  expect(cr.leftover).toEqual([]);
  expect(cr.final_a).toBe("BBB");
  expect(cr.final_b).toBe("AAA");
  expect(cr.del1).toBe(false);
  expect(cr.del2).toBe(false);

  // 2a. Delete-and-recreate (safe-save giving a new cloud ID each time) on an UNEDITED local file:
  //     3 saves -> 0 conflict copies, a.txt updated in place each time!
  const driveDir = join(tmpRoot, "iCloud Drive");
  driveCustomBodies = { s1: "save-1\n", s2: "save-2\n", s3: "save-3\n", s4: "save-4\n", s5: "save-5\n" };
  driveCustomItems = [
    { type: "FILE", name: "safe", extension: "txt", docwsid: "safe-id-1", etag: "e1", downloadUrl: `${baseUrl}/files/custom/s1` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "safe.txt"), "utf8")).toBe("save-1\n");

  for (const [n, id] of [[2, "safe-id-2"], [3, "safe-id-3"], [4, "safe-id-4"]] as const) {
    driveCustomItems = [
      { type: "FILE", name: "safe", extension: "txt", docwsid: id, etag: `e${n}`, downloadUrl: `${baseUrl}/files/custom/s${n}` },
    ];
    expect((await runIcloud(["sync", "drive"])).code).toBe(0);
    expect(readFileSync(join(driveDir, "safe.txt"), "utf8")).toBe(`save-${n}\n`);
  }
  expect(existsSync(join(driveDir, "safe (iCloud copy).txt"))).toBe(false);
  expect(existsSync(join(driveDir, "safe (iCloud copy 2).txt"))).toBe(false);
  expect(existsSync(join(driveDir, "safe (iCloud copy 3).txt"))).toBe(false);

  // 2b. Same delete-and-recreate when the local file WAS edited: must preserve local edit & write conflict copy!
  writeFileSync(join(driveDir, "safe.txt"), "MY-LOCAL-SAFE-EDIT\n", "utf8");
  driveCustomItems = [
    { type: "FILE", name: "safe", extension: "txt", docwsid: "safe-id-5", etag: "e5", downloadUrl: `${baseUrl}/files/custom/s5` },
  ];
  expect((await runIcloud(["sync", "drive"])).code).toBe(0);
  expect(readFileSync(join(driveDir, "safe.txt"), "utf8")).toBe("MY-LOCAL-SAFE-EDIT\n");
  expect(readFileSync(join(driveDir, "safe (iCloud copy).txt"), "utf8")).toBe("save-5\n");

  // 2c. Delete-and-recreate during a PARTIAL listing (Notes page 2 returns HTTP 500):
  //     Must NOT take over the old owner's file when the listing is partial!
  const notesDir = join(tmpRoot, ".local", "share", "ambrosia", "notes", "iCloud");
  notesPages = [
    { records: [{ recordName: "note-old-id", recordChangeTag: "t1", fields: { Title: { value: "Partial Guard" }, Snippet: { value: "original body" } } }] },
  ];
  expect((await runIcloud(["sync", "notes"])).code).toBe(0);
  expect(readFileSync(join(notesDir, "partial-guard.md"), "utf8")).toContain("original body");

  // Now page 1 has a brand-new ID with the same title, and page 2 fails (HTTP 500 -> partial: true):
  notesPages = [
    {
      records: [{ recordName: "note-new-id", recordChangeTag: "t2", fields: { Title: { value: "Partial Guard" }, Snippet: { value: "replacement body" } } }],
      continuationMarker: "n1",
    },
    { errorStatus: 500 } as unknown as { records: unknown[] },
  ];
  const nPartial = await runIcloud(["sync", "notes"]);
  expect(nPartial.code).toBe(0);
  expect(nPartial.json.results.notes.partial).toBe(true);
  // Original file must NOT be overwritten on a partial listing; conflict copy written instead!
  expect(readFileSync(join(notesDir, "partial-guard.md"), "utf8")).toContain("original body");
  expect(readFileSync(join(notesDir, "partial-guard (iCloud copy).md"), "utf8")).toContain("replacement body");

  // 3. Partial flag must be persisted in icloud.json status AND surfaced to the user in AppleAccount / Settings UI!
  const st = await runIcloud(["status"]);
  expect(st.code).toBe(0);
  expect(st.json.partial?.notes).toBe(true);
  const aaHeader = readFileSync(join(import.meta.dir, "..", "settings", "src", "appleaccount.h"), "utf8");
  const aaCpp = readFileSync(join(import.meta.dir, "..", "settings", "src", "appleaccount.cpp"), "utf8");
  const aaQml = readFileSync(join(import.meta.dir, "..", "settings", "qml", "AppleAccountPage.qml"), "utf8");
  expect(aaHeader).toContain("Q_PROPERTY(QVariantMap partial READ partial");
  expect(aaCpp).toContain('QStringLiteral("partial")');
  expect(aaQml).toContain("AppleAccount.partial");

  driveCustomItems = null;
  driveCustomBodies = {};
  notesPages = null;
  await runIcloud(["logout"]);
});

test("Tier 2 sync post-swap pre-save crash updates entry names and cleans stale journal temps (Round RR)", async () => {
  const pyPostSwap = await new Promise<{ code: number; stdout: string; stderr: string }>((resolve) => {
    const proc = Bun.spawn(
      [
        "python3",
        "-c",
        `
import importlib.machinery, importlib.util, tempfile, json
from pathlib import Path

loader = importlib.machinery.SourceFileLoader("amb_icloud", ${JSON.stringify(SCRIPT)})
spec = importlib.util.spec_from_loader("amb_icloud", loader)
mod = importlib.util.module_from_spec(spec)
loader.exec_module(mod)

with tempfile.TemporaryDirectory() as td:
    root = Path(td)
    # Simulate a swap (k1: a.txt -> b.txt, k2: b.txt -> a.txt) where files are ALREADY swapped on disk,
    # the rename journal is gone, AND the process died before save_state() so entries still hold old names.
    (root / "a.txt").write_bytes(b"BBB")
    (root / "b.txt").write_bytes(b"AAA")
    # Also plant a stale atomic temp file left from a crash while writing the rename journal.
    stale_jtmp = root / "..ambrosia-rename-journal.json.99999.abcd1234.tmp"
    stale_jtmp.write_text("partial-json")
    entries = {
        "k1": {"name": "a.txt", "hash": mod._sha256_bytes(b"AAA"), "rev": "r1", "deletedLocally": False},
        "k2": {"name": "b.txt", "hash": mod._sha256_bytes(b"BBB"), "rev": "r2", "deletedLocally": False},
    }

    # Sync 1 after crash: remote has k1 -> b.txt (rev r1) and k2 -> a.txt (rev r2)
    mod._stage_cloud_renames(entries, root, [("k1", root / "b.txt"), ("k2", root / "a.txt")])
    s1 = mod._sync_file_safely(entries, "k1", root / "b.txt", lambda: b"AAA", remote_rev="r1")
    s2 = mod._sync_file_safely(entries, "k2", root / "a.txt", lambda: b"BBB", remote_rev="r2")
    stale_exists_after = stale_jtmp.exists()
    k1_name_after_s1 = entries["k1"]["name"]
    k2_name_after_s1 = entries["k2"]["name"]

    # Now user deletes b.txt locally; next sync must treat it as deletedLocally, NOT resurrect it!
    (root / "b.txt").unlink()
    mod._stage_cloud_renames(entries, root, [("k1", root / "b.txt"), ("k2", root / "a.txt")])
    s1_del = mod._sync_file_safely(entries, "k1", root / "b.txt", lambda: b"AAA", remote_rev="r1")
    s2_del = mod._sync_file_safely(entries, "k2", root / "a.txt", lambda: b"BBB", remote_rev="r2")

    print(json.dumps({
        "s1": s1,
        "s2": s2,
        "stale_exists_after": stale_exists_after,
        "k1_name_after_s1": k1_name_after_s1,
        "k2_name_after_s1": k2_name_after_s1,
        "s1_del": s1_del,
        "s2_del": s2_del,
        "b_exists_after_del": (root / "b.txt").exists(),
        "a_content": (root / "a.txt").read_bytes().decode(),
        "k1_deletedLocally": entries["k1"].get("deletedLocally"),
    }))
`,
      ],
      { stdout: "pipe", stderr: "pipe" },
    );
    Promise.all([proc.exited, new Response(proc.stdout).text(), new Response(proc.stderr).text()]).then(([code, stdout, stderr]) =>
      resolve({ code, stdout, stderr }),
    );
  });
  expect(pyPostSwap.code).toBe(0);
  const res = JSON.parse(pyPostSwap.stdout);
  expect(res.stale_exists_after).toBe(false);
  expect(res.k1_name_after_s1).toBe("b.txt");
  expect(res.k2_name_after_s1).toBe("a.txt");
  expect(res.s1_del).toBe("skipped_deleted");
  expect(res.b_exists_after_del).toBe(false);
  expect(res.k1_deletedLocally).toBe(true);
  expect(res.a_content).toBe("BBB");
});

test("Round XQ: corrupt icloud.json returns JSON error (no traceback) for status/set-service/sync, and logout backs up and recovers", async () => {
  const home = mkdtempSync(join(tmpdir(), "ambrosia-xq-icloud-"));
  try {
    const cfgDir = join(home, ".config/ambrosia");
    mkdirSync(cfgDir, { recursive: true });
    const cfgFile = join(cfgDir, "icloud.json");
    const broken = "{corrupt icloud state";
    writeFileSync(cfgFile, broken);

    const env = {
      ...process.env,
      HOME: home,
      XDG_CONFIG_HOME: join(home, ".config"),
      XDG_DATA_HOME: join(home, ".local/share"),
      AMBROSIA_ICLOUD_NO_KEYRING: "1",
    };

    const runCli = async (args: string[]) => {
      const proc = Bun.spawn(["python3", SCRIPT, ...args], { env, stdout: "pipe", stderr: "pipe" });
      const [code, stdout, stderr] = await Promise.all([
        proc.exited,
        new Response(proc.stdout).text(),
        new Response(proc.stderr).text(),
      ]);
      return { code, stdout: stdout.trim(), stderr: stderr.trim() };
    };

    for (const args of [["status"], ["set-service", "drive", "off"], ["sync"]]) {
      const r = await runCli(args);
      expect(r.code).toBe(1);
      expect(r.stderr).not.toContain("Traceback");
      const parsed = JSON.parse(r.stdout);
      expect(parsed.ok).toBe(false);
      expect(String(parsed.error || "")).toContain("corrupt");
      // File bytes MUST stay untouched until explicit logout/reset!
      expect(readFileSync(cfgFile, "utf8")).toBe(broken);
    }

    // Explicit logout MUST succeed, back up the corrupt file beside it, and reset to clean signed-out state!
    const rOut = await runCli(["logout"]);
    expect(rOut.code).toBe(0);
    expect(rOut.stderr).not.toContain("Traceback");
    const outJson = JSON.parse(rOut.stdout);
    expect(outJson.ok).toBe(true);
    expect(outJson.recoveredFromCorrupt).toBe(true);
    expect(typeof outJson.backupPath).toBe("string");
    expect(readFileSync(outJson.backupPath, "utf8")).toBe(broken);

    // Subsequent status succeeds cleanly with signedIn: false
    const rAfter = await runCli(["status"]);
    expect(rAfter.code).toBe(0);
    const afterJson = JSON.parse(rAfter.stdout);
    expect(afterJson.signedIn).toBe(false);
  } finally {
    rmSync(home, { recursive: true, force: true });
  }
});

test("Round XT: corrupt icloud.json logout clears Mail icloud entry & secrets without icloud.json, surfaces cleanup warnings, and refuses if backup rename fails", async () => {
  const home = mkdtempSync(join(tmpdir(), "ambrosia-xt-icloud-"));
  try {
    const cfgDir = join(home, ".config/ambrosia");
    const mailDir = join(home, ".local/share/ambrosia/mail");
    const dataDir = join(home, ".local/share/ambrosia/icloud");
    mkdirSync(cfgDir, { recursive: true });
    mkdirSync(mailDir, { recursive: true });
    mkdirSync(dataDir, { recursive: true });

    const env = {
      ...process.env,
      HOME: home,
      XDG_CONFIG_HOME: join(home, ".config"),
      XDG_DATA_HOME: join(home, ".local/share"),
      AMBROSIA_ICLOUD_NO_KEYRING: "1",
    };

    const runCli = async (args: string[], extraEnv: Record<string, string> = {}) => {
      const proc = Bun.spawn(["python3", SCRIPT, ...args], { env: { ...env, ...extraEnv }, stdout: "pipe", stderr: "pipe" });
      const [code, stdout, stderr] = await Promise.all([
        proc.exited,
        new Response(proc.stdout).text(),
        new Response(proc.stderr).text(),
      ]);
      return { code, stdout: stdout.trim(), stderr: stderr.trim() };
    };

    // Case 1: corrupt icloud.json + mail-accounts.json has icloud + non-icloud + secrets.json has icloud password
    const cfgFile = join(cfgDir, "icloud.json");
    const mailAccFile = join(cfgDir, "mail-accounts.json");
    const secretsFile = join(dataDir, "secrets.json");
    writeFileSync(cfgFile, "{corrupt");
    writeFileSync(mailAccFile, JSON.stringify([
      { id: "icloud", provider: "icloud", email: "fake@icloud.example", password: "secret-app-pw" },
      { id: "work", provider: "imap", email: "me@work.example", password: "keep-me" },
    ]));
    writeFileSync(secretsFile, JSON.stringify({
      "fake@icloud.example:app_password": "secret-app-pw",
      "other@icloud.example:web_session": "tok",
    }));

    const r1 = await runCli(["logout"]);
    expect(r1.code).toBe(0);
    const j1 = JSON.parse(r1.stdout);
    expect(j1.ok).toBe(true);
    expect(j1.cleanSignOut).toBe(true);
    // Mail accounts.json MUST have removed icloud while keeping non-icloud account!
    const remainingAccs = JSON.parse(readFileSync(mailAccFile, "utf8"));
    expect(remainingAccs.length).toBe(1);
    expect(remainingAccs[0].id).toBe("work");
    // secrets.json MUST be cleared!
    expect(JSON.parse(readFileSync(secretsFile, "utf8"))).toEqual({});

    // Case 2: corrupt icloud.json + corrupt mail/accounts.json & corrupt secrets.json ->
    // cleanSignOut MUST be false and warnings MUST explain what couldn't be cleared (persisted in lastError too)!
    writeFileSync(cfgFile, "{corrupt2");
    writeFileSync(mailAccFile, "{broken mail accounts");
    writeFileSync(secretsFile, "{broken secrets");
    const r2 = await runCli(["logout"]);
    expect(r2.code).toBe(0);
    const j2 = JSON.parse(r2.stdout);
    expect(j2.ok).toBe(true);
    expect(j2.cleanSignOut).toBe(false);
    expect(Array.isArray(j2.warnings)).toBe(true);
    expect(j2.warnings.length).toBeGreaterThanOrEqual(2);
    expect(String(j2.state.lastError || "")).toContain("could not clear");

    // Case 3: read-only config dir so backup rename os.replace(cfg, bak) fails ->
    // MUST stop with {"ok": false, "error": ...} (exit 1) and NOT delete the broken icloud.json!
    writeFileSync(cfgFile, "{corrupt3");
    const chmodRo = Bun.spawnSync(["chmod", "555", cfgDir]);
    expect(chmodRo.exitCode).toBe(0);
    const r3 = await runCli(["logout"]);
    Bun.spawnSync(["chmod", "755", cfgDir]);
    expect(r3.code).toBe(1);
    const j3 = JSON.parse(r3.stdout);
    expect(j3.ok).toBe(false);
    expect(String(j3.error || "")).toContain("back up");
    expect(existsSync(cfgFile)).toBe(true);
    expect(readFileSync(cfgFile, "utf8")).toBe("{corrupt3");
  } finally {
    Bun.spawnSync(["chmod", "-R", "u+rwx", home]);
    rmSync(home, { recursive: true, force: true });
  }
});

test("Round XY: realistic libsecret secret-tool clear (exit 1 + empty stderr on 0 matches) gives cleanSignOut=true for app-password-only logout and warns only when items remain or stderr errors occur", async () => {
  const home = mkdtempSync(join(tmpdir(), "ambrosia-xy-secret-tool-"));
  try {
    const fakeBin = join(home, "bin");
    const cfgDir = join(home, ".config/ambrosia");
    mkdirSync(fakeBin, { recursive: true });
    mkdirSync(cfgDir, { recursive: true });
    const dbPath = join(home, "keyring.json");

    // Realistic fake matching libsecret tool/secret-tool.c:
    // - clear exits 0 if deleted, exits 1 with EMPTY stderr if 0 items matched
    // - search --all prints item attributes to stderr (g_printerr) and exits 0 even on 0 matches
    // - lookup prints secret to stdout and exits 0, or exits 1 with empty stderr if absent
    const fakeTool = join(fakeBin, "secret-tool");
    writeFileSync(
      fakeTool,
      `#!/usr/bin/env python3
import json, os, pathlib, sys
db = pathlib.Path(os.environ["FAKE_KEYRING_DB"])
def load():
    return json.loads(db.read_text("utf-8")) if db.exists() else []
def save(items):
    db.write_text(json.dumps(items, indent=2), "utf-8")
def parse_attrs(args):
    attrs = {}
    i = 0
    while i < len(args):
        if args[i].startswith("--"):
            i += 1
            continue
        if i + 1 < len(args):
            attrs[args[i]] = args[i + 1]
            i += 2
        else:
            sys.stderr.write("secret-tool: must specify attribute and value pairs\\n")
            sys.exit(2)
    return attrs
def matches(item, attrs):
    return all(item.get(k) == v for k, v in attrs.items())

if len(sys.argv) < 2:
    sys.exit(2)
cmd = sys.argv[1]
attrs = parse_attrs(sys.argv[2:])
items = load()
if cmd == "store":
    secret = sys.stdin.read()
    items = [it for it in items if not matches(it, attrs)]
    entry = dict(attrs)
    entry["_secret"] = secret
    items.append(entry)
    save(items)
    sys.exit(0)
elif cmd == "lookup":
    for it in items:
        if matches(it, attrs):
            sys.stdout.write(it.get("_secret", ""))
            sys.exit(0)
    sys.exit(1)
elif cmd == "clear":
    fail_err = os.environ.get("FAKE_SECRET_TOOL_ERR", "")
    if fail_err:
        sys.stderr.write(f"secret-tool: {fail_err}\\n")
        sys.exit(1)
    stubborn = os.environ.get("FAKE_SECRET_TOOL_STUBBORN", "")
    kept = []
    removed = 0
    for it in items:
        if matches(it, attrs):
            if stubborn and it.get("kind") == stubborn:
                kept.append(it)
            else:
                removed += 1
        else:
            kept.append(it)
    save(kept)
    sys.exit(0 if removed > 0 else 1)
elif cmd == "search":
    for idx, it in enumerate(items):
        if matches(it, attrs):
            sys.stderr.write(f"[/org/freedesktop/secrets/item/{idx}]\\n")
            for k, v in it.items():
                if k != "_secret":
                    sys.stderr.write(f"attribute.{k} = {v}\\n")
    sys.exit(0)
sys.exit(2)
`,
      { mode: 0o755 },
    );

    const baseEnv: Record<string, string> = {
      ...process.env as Record<string, string>,
      PATH: `${fakeBin}:/usr/bin:/bin`,
      HOME: home,
      XDG_CONFIG_HOME: join(home, ".config"),
      XDG_DATA_HOME: join(home, ".local/share"),
      DBUS_SESSION_BUS_ADDRESS: "unix:path=/tmp/fake-bus",
      FAKE_KEYRING_DB: dbPath,
    };
    delete baseEnv.AMBROSIA_ICLOUD_NO_KEYRING;

    const runCli = async (args: string[], extraEnv: Record<string, string> = {}) => {
      const proc = Bun.spawn(["python3", SCRIPT, ...args], { env: { ...baseEnv, ...extraEnv }, stdout: "pipe", stderr: "pipe" });
      const [code, stdout, stderr] = await Promise.all([
        proc.exited,
        new Response(proc.stdout).text(),
        new Response(proc.stderr).text(),
      ]);
      return { code, stdout: stdout.trim(), stderr: stderr.trim() };
    };

    // Case 1: Normal app-password-only account in keyring (only 1 of 4 kinds exists -> other 3 exit 1 with empty stderr!).
    // Must produce cleanSignOut: true and NO warnings!
    const rLogin = await runCli(["login-app", "--apple-id", "normal@icloud.example", "--password", "xxxx-yyyy-zzzz-wwww", "--skip-verify"]);
    expect(rLogin.code).toBe(0);
    expect(JSON.parse(readFileSync(dbPath, "utf8")).length).toBe(1);
    const rLogout1 = await runCli(["logout"]);
    expect(rLogout1.code).toBe(0);
    const j1 = JSON.parse(rLogout1.stdout);
    expect(j1.ok).toBe(true);
    expect(j1.cleanSignOut).toBe(true);
    expect(j1.warnings).toBeUndefined();
    expect(j1.state.lastError).toBe("");
    expect(JSON.parse(readFileSync(dbPath, "utf8"))).toEqual([]);

    // Case 2: Corrupt icloud.json with keyring-only app_password (discovered from stderr of secret-tool search --all)
    writeFileSync(dbPath, JSON.stringify([
      { service: "ambrosia-icloud", account: "orphan@icloud.example", kind: "app_password", _secret: "pw" },
    ]));
    writeFileSync(join(cfgDir, "icloud.json"), "{broken");
    const rLogout2 = await runCli(["logout"]);
    expect(rLogout2.code).toBe(0);
    const j2 = JSON.parse(rLogout2.stdout);
    expect(j2.cleanSignOut).toBe(true);
    expect(JSON.parse(readFileSync(dbPath, "utf8"))).toEqual([]);

    // Case 3: Stubborn keyring item survives clear -> search catches it -> cleanSignOut: false naming remaining kind!
    writeFileSync(dbPath, JSON.stringify([
      { service: "ambrosia-icloud", account: "stuck@icloud.example", kind: "app_password", _secret: "pw" },
    ]));
    writeFileSync(join(cfgDir, "icloud.json"), "{broken2");
    const rLogout3 = await runCli(["logout"], { FAKE_SECRET_TOOL_STUBBORN: "app_password" });
    expect(rLogout3.code).toBe(0);
    const j3 = JSON.parse(rLogout3.stdout);
    expect(j3.cleanSignOut).toBe(false);
    expect(String(j3.state.lastError || "")).toContain("still holds credentials");
    expect(String(j3.state.lastError || "")).toContain("app_password");

    // Case 4: Real secret-tool stderr error (keyring locked / D-Bus error) -> cleanSignOut: false with stderr error!
    const rLogout4 = await runCli(["logout"], { FAKE_SECRET_TOOL_ERR: "Cannot autolaunch D-Bus" });
    expect(rLogout4.code).toBe(0);
    const j4 = JSON.parse(rLogout4.stdout);
    expect(j4.cleanSignOut).toBe(false);
    expect(String(j4.state.lastError || "")).toContain("Cannot autolaunch D-Bus");
  } finally {
    rmSync(home, { recursive: true, force: true });
  }
});
