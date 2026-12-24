// Review state: a verdict and a notes thread per item. With the review server
// running it lives in design/review.json (so Claude can read and reply there);
// as a static site it falls back to this browser's localStorage.

export type Verdict = "approve" | "change" | "discuss";
export interface Message {
  author: "you" | "claude";
  text: string;
  at: string;
}
export interface ItemReview {
  verdict?: Verdict | null;
  thread: Message[];
}
export interface Review {
  items: Record<string, ItemReview>;
}

const KEY = "ambrosia-review";
let mode: "server" | "local" = "local";
let state: Review = { items: {} };
const listeners = new Set<() => void>();

const FORBIDDEN_IDS = new Set(["__proto__", "constructor", "prototype"]);
export const storageMode = () => mode;
export const getItem = (id: string): ItemReview =>
  !FORBIDDEN_IDS.has(id) && Object.prototype.hasOwnProperty.call(state.items, id) ? state.items[id]! : { thread: [] };
export const allItems = () => state.items;
export const onChange = (fn: () => void) => listeners.add(fn);
const emit = () => listeners.forEach((fn) => fn());

function validReview(parsed: unknown): Review | null {
  if (!parsed || typeof parsed !== "object") return null;
  const candidate = parsed as { items?: unknown };
  if (!candidate.items || typeof candidate.items !== "object" || Array.isArray(candidate.items)) return null;
  return parsed as Review;
}

async function fetchServer(): Promise<Review | null> {
  try {
    const res = await fetch("/api/review", { cache: "no-store" });
    if (!res.ok) return null;
    return validReview(await res.json());
  } catch {
    return null;
  }
}

export async function load() {
  const remote = await fetchServer();
  if (remote) {
    mode = "server";
    state = remote;
    // Pick up Claude's replies (written straight into the file) while open.
    setInterval(refresh, 8000);
    addEventListener("focus", refresh);
  } else {
    try {
      const parsed = validReview(JSON.parse(localStorage.getItem(KEY) ?? '{"items":{}}'));
      state = parsed ?? { items: {} };
    } catch {
      state = { items: {} };
    }
  }
}

async function refresh() {
  const remote = await fetchServer();
  if (remote && JSON.stringify(remote) !== JSON.stringify(state)) {
    state = remote;
    emit();
  }
}

async function update(id: string, change: { verdict?: Verdict | null; message?: string }) {
  if (mode === "server") {
    try {
      const res = await fetch(`/api/review/${encodeURIComponent(id)}`, {
        method: "POST",
        headers: { "content-type": "application/json" },
        body: JSON.stringify(change),
      });
      if (res.ok) {
        const next = validReview(await res.json());
        if (next) state = next;
      }
    } catch {
      return;
    }
  } else {
    if (FORBIDDEN_IDS.has(id)) return;
    const item = Object.prototype.hasOwnProperty.call(state.items, id)
      ? state.items[id]!
      : (state.items[id] = { thread: [] });
    if (!Array.isArray(item.thread)) item.thread = [];
    if (change.verdict !== undefined) item.verdict = change.verdict;
    const cleanMsg = typeof change.message === "string" ? change.message.trim().slice(0, 8000) : "";
    if (cleanMsg) item.thread.push({ author: "you", text: cleanMsg, at: new Date().toISOString() });
    try {
      localStorage.setItem(KEY, JSON.stringify(state));
    } catch {}
  }
  emit();
}

export const setVerdict = (id: string, verdict: Verdict | null) => update(id, { verdict });
export const addMessage = (id: string, message: string) => update(id, { message });

/** The whole review as markdown, to paste into a chat. */
export function toMarkdown(titles: Map<string, string>): string {
  const label: Record<Verdict, string> = { approve: "looks right", change: "change it", discuss: "discuss" };
  const lines = ["# ambrosia design review", ""];
  for (const [id, title] of titles) {
    const item = getItem(id);
    const msgs = Array.isArray(item.thread) ? item.thread : [];
    if (!item.verdict && msgs.length === 0) continue;
    lines.push(`## ${title}${item.verdict ? ` (${label[item.verdict]})` : ""}`, "");
    for (const m of msgs) {
      const who = m.author === "claude" ? "claude" : "you";
      lines.push(`- **${who}:** ${String(m.text ?? "").replace(/\r?\n+/g, " ")}`);
    }
    lines.push("");
  }
  return lines.join("\n");
}
