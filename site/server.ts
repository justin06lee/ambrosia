// The review server: serves the site with hot reload and stores verdicts and
// notes in design/review.json, where Claude can read them and reply.
//
//   bun run review            → http://localhost:4747

import { realpathSync, renameSync, statSync, unlinkSync } from "node:fs";
import { join, normalize, resolve, sep } from "node:path";
import homepage from "./index.html";
import type { Review, Verdict } from "./review";

const root = join(import.meta.dir, "..");
const store = join(root, "design/review.json");
const VERDICTS = new Set<Verdict | null>(["approve", "change", "discuss", null]);
// The preview iframe and its assets are plain files from the repo.
const STATIC = ["preview/", "dist/web/", "assets/"];

async function read(): Promise<Review> {
  const file = Bun.file(store);
  if (!(await file.exists())) return { items: {} };
  try {
    const parsed = (await file.json()) as Review;
    return parsed && typeof parsed === "object" && parsed.items && typeof parsed.items === "object"
      ? parsed
      : { items: {} };
  } catch {
    return { items: {} };
  }
}

// Writes go through one queue so two quick clicks can't interleave.
let queue: Promise<void> = Promise.resolve();
const write = (fn: (review: Review) => void) => {
  const next = queue.then(async () => {
    const review = await read();
    fn(review);
    const tmp = `${store}.tmp.${process.pid}.${Date.now()}`;
    try {
      await Bun.write(tmp, `${JSON.stringify(review, null, 2)}\n`);
      renameSync(tmp, store);
    } catch (err) {
      try { unlinkSync(tmp); } catch {}
      throw err;
    }
  });
  queue = next.catch(() => {});
  return next;
};

const LOCAL_HOSTS = new Set(["127.0.0.1", "localhost", "::1", "[::1]"]);
function isLocalOrigin(origin: string | null): boolean {
  if (!origin) return true;
  try {
    const parsed = new URL(origin);
    return (parsed.protocol === "http:" || parsed.protocol === "https:") && LOCAL_HOSTS.has(parsed.hostname.toLowerCase());
  } catch {
    return false;
  }
}

const rawPort = Number(process.env.PORT ?? 4747);
const server = Bun.serve({
  hostname: process.env.HOST ?? "127.0.0.1",
  port: Number.isInteger(rawPort) && rawPort > 0 && rawPort <= 65535 ? rawPort : 4747,
  // No hot module reload: Bun's HMR re-imports the markdown docs incorrectly
  // after they change. A plain page refresh rebuilds them correctly.
  development: { hmr: false, console: true },
  routes: {
    "/": homepage,
    "/api/review": { GET: async () => Response.json(await read(), { headers: { "cache-control": "no-store" } }) },
    "/api/review/:id": {
      POST: async (req) => {
        if (!isLocalOrigin(req.headers.get("origin")))
          return new Response("forbidden origin", { status: 403 });
        if (!(req.headers.get("content-type") ?? "").toLowerCase().includes("application/json"))
          return new Response("unsupported media type", { status: 415 });
        const id = req.params.id;
        if (!/^[a-z0-9-]{1,80}$/.test(id) || id === "constructor" || id === "prototype" || id === "tostring" || id === "valueof")
          return new Response("bad id", { status: 400 });
        const body = (await req.json().catch(() => null)) as { verdict?: Verdict | null; message?: unknown } | null;
        if (!body) return new Response("bad body", { status: 400 });
        if (body.verdict !== undefined && !VERDICTS.has(body.verdict)) return new Response("bad verdict", { status: 400 });
        const message = typeof body.message === "string" ? body.message.trim().slice(0, 8000) : "";
        await write((review) => {
          const item = Object.prototype.hasOwnProperty.call(review.items, id)
            ? review.items[id]!
            : (review.items[id] = { thread: [] });
          if (!Array.isArray(item.thread)) item.thread = [];
          if (body.verdict !== undefined) item.verdict = body.verdict;
          if (message) item.thread.push({ author: "you", text: message, at: new Date().toISOString() });
        });
        return Response.json(await read(), { headers: { "cache-control": "no-store" } });
      },
    },
  },
  async fetch(req) {
    let decoded = "";
    try {
      decoded = decodeURIComponent(new URL(req.url).pathname);
    } catch {
      return new Response("Bad Request", { status: 400 });
    }
    const path = normalize(decoded).replace(/^\/+/, "");
    if (!STATIC.some((prefix) => path.startsWith(prefix))) return new Response("Not found", { status: 404 });
    const full = resolve(root, path.endsWith("/") ? `${path}index.html` : path);
    if (!full.startsWith(root + sep)) return new Response("Not found", { status: 404 });
    const file = Bun.file(full);
    if (!(await file.exists())) return new Response("Not found", { status: 404 });
    try {
      const realRoot = realpathSync(root);
      const realFull = realpathSync(full);
      if (!statSync(realFull).isFile()) return new Response("Not found", { status: 404 });
      const allowed = STATIC.some((prefix) => {
        try {
          const realPrefix = realpathSync(resolve(realRoot, prefix));
          return realFull === realPrefix || realFull.startsWith(realPrefix + sep);
        } catch {
          return false;
        }
      });
      if (!allowed) return new Response("Not found", { status: 404 });
    } catch {
      return new Response("Not found", { status: 404 });
    }
    return new Response(file, { headers: { "x-content-type-options": "nosniff" } });
  },
});

console.log(`ambrosia design review: ${server.url}`);
