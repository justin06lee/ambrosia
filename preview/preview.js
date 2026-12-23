// Behaviour for the design preview: theme and accent switching, popups,
// focusable and draggable windows, sliders, and the live clock.
// Keys: D toggles dark mode, A cycles the accent.

const root = document.documentElement;
const ACCENTS = ["blue", "purple", "pink", "red", "orange", "honey", "green", "graphite"];
const params = new URLSearchParams(location.search);

// Continuous-curvature superellipse app-icon mask (R = 0.300, expn = 2.45),
// in objectBoundingBox units, fitted to live macOS 27.2.1.
{
  const r = 0.3, p = 2 / 2.45, steps = 24;
  const points = [];
  const corners = [
    [1 - r, r, (c, s) => [r * s, -r * c]],
    [1 - r, 1 - r, (c, s) => [r * c, r * s]],
    [r, 1 - r, (c, s) => [-r * s, r * c]],
    [r, r, (c, s) => [-r * c, -r * s]],
  ];
  for (const [cx, cy, off] of corners) {
    for (let i = 0; i <= steps; i++) {
      const u = (i / steps) * (Math.PI / 2);
      const [dx, dy] = off(Math.cos(u) ** p, Math.sin(u) ** p);
      points.push(`${(cx + dx).toFixed(4)} ${(cy + dy).toFixed(4)}`);
    }
  }
  const d = `M${points.join("L")}Z`;
  document.getElementById("squircle-path")?.setAttribute("d", d);
  // The same outline as a thin ring, used as a mask for the icons' glassy rim.
  const ring = `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1 1"><path d="${d}" fill="none" stroke="white" stroke-width="0.05"/></svg>`;
  root.style.setProperty("--squircle-ring", `url("data:image/svg+xml,${encodeURIComponent(ring)}")`);
}

// Theme and accent ----------------------------------------------------------

const dark = matchMedia("(prefers-color-scheme: dark)");
const appearance = document.getElementById("appearance");
const setTheme = (mode) => {
  root.dataset.theme = mode;
  appearance?.classList.toggle("on", mode === "dark");
};
const paramTheme = params.get("theme");
setTheme(paramTheme === "dark" || paramTheme === "light" ? paramTheme : (dark.matches ? "dark" : "light"));
dark.addEventListener("change", (e) => setTheme(e.matches ? "dark" : "light"));
appearance?.addEventListener("click", () =>
  setTheme(root.dataset.theme === "dark" ? "light" : "dark"));

const swatches = document.getElementById("swatches");
const setAccent = (name) => {
  if (name === "blue") delete root.dataset.accent;
  else root.dataset.accent = name;
  if (swatches) {
    for (const s of swatches.children) s.classList.toggle("on", s.dataset.accent === name);
  }
};
if (swatches) {
  for (const name of ACCENTS) {
    const s = document.createElement("button");
    s.className = "swatch";
    s.title = name[0].toUpperCase() + name.slice(1);
    s.dataset.accent = name;
    s.style.setProperty("--swatch", `var(--amb-accent-option-${name})`);
    s.addEventListener("click", () => setAccent(name));
    swatches.append(s);
  }
}
const paramAccent = params.get("accent");
setAccent(paramAccent && ACCENTS.includes(paramAccent) ? paramAccent : "blue");

// Popups --------------------------------------------------------------------

const notification = document.getElementById("notification");
const closeAll = (except) => {
  for (const p of document.querySelectorAll("[data-popup].open")) {
    if (p !== except) p.classList.remove("open");
  }
  for (const b of document.querySelectorAll("[data-popup-toggle].active")) {
    if (b.dataset.popupToggle !== except?.id) b.classList.remove("active");
  }
};
for (const button of document.querySelectorAll("[data-popup-toggle]")) {
  button.addEventListener("click", (e) => {
    e.stopPropagation();
    const popup = document.getElementById(button.dataset.popupToggle);
    if (!popup) return;
    closeAll(popup);
    const open = popup.classList.toggle("open");
    button.classList.toggle("active", open);
    if (popup.id === "cc") {
      notification?.classList.toggle("away", open);
      // While opening, on-state fills light up a beat after the modules.
      popup.classList.toggle("opening", open);
      clearTimeout(popup.openingTimer);
      if (open) popup.openingTimer = setTimeout(() => popup.classList.remove("opening"), 400);
    }
  });
}
document.addEventListener("click", (e) => {
  if (!(e.target instanceof Element) || !e.target.closest("[data-popup]")) closeAll();
});
notification?.addEventListener("click", () => notification.classList.add("away"));
// Choosing a menu item closes the menu, as menus do.
for (const item of document.querySelectorAll(".menu-item:not(.disabled)")) item.addEventListener("click", () => closeAll());

// Right-click a file: select it and snap a context menu open at the pointer.
const contextMenu = document.getElementById("context-menu");
const items = document.querySelectorAll(".files .item");
const select = (item) => items.forEach((i) => i.classList.toggle("selected", i === item));
for (const item of items) item.addEventListener("click", () => select(item));
document.addEventListener("contextmenu", (e) => {
  if (!contextMenu || !(e.target instanceof Element)) return;
  const item = e.target.closest(".files .item");
  if (!item) return;
  e.preventDefault();
  closeAll();
  select(item);
  contextMenu.classList.add("open");
  const { width, height } = contextMenu.getBoundingClientRect();
  contextMenu.style.left = `${Math.max(6, Math.min(e.clientX, Math.max(6, innerWidth - width - 6)))}px`;
  contextMenu.style.top = `${Math.max(28, Math.min(e.clientY, Math.max(28, innerHeight - height - 6)))}px`;
});
for (const p of params.getAll("open")) {
  if (!/^[a-z0-9-]+$/i.test(p)) continue;
  const btn = document.querySelector(`[data-popup-toggle="${p}"]`);
  const popup = document.getElementById(p);
  if (btn && popup) {
    popup.classList.add("open");
    btn.classList.add("active");
    if (p === "cc") notification?.classList.add("away");
  }
}

// Control center ------------------------------------------------------------

for (const t of document.querySelectorAll("[data-toggle]")) {
  t.addEventListener("click", () => t.classList.toggle("on"));
}
for (const t of document.querySelectorAll("[data-toggle-child]")) {
  t.addEventListener("click", () => t.querySelector(".toggle")?.classList.toggle("on"));
}
const play = document.getElementById("play");
play?.addEventListener("click", () => {
  const use = play.querySelector("use");
  if (use) use.setAttribute("href", use.getAttribute("href") === "#i-pause" ? "#i-play" : "#i-pause");
});
for (const slider of document.querySelectorAll(".slider")) {
  const set = (e) => {
    const track = slider.querySelector(".slider-track");
    if (!track) return;
    const r = track.getBoundingClientRect();
    if (r.width <= 0) return;
    slider.style.setProperty("--value", Math.min(1, Math.max(0, (e.clientX - r.left) / r.width)).toFixed(3));
  };
  slider.addEventListener("pointerdown", (e) => {
    slider.setPointerCapture(e.pointerId);
    set(e);
    slider.onpointermove = set;
  });
  const stop = () => (slider.onpointermove = null);
  slider.addEventListener("pointerup", stop);
  slider.addEventListener("pointercancel", stop);
}

// Dock: one tooltip that follows the pointer from icon to icon.
const dock = document.querySelector(".dock");
const tip = document.getElementById("dock-tip");
if (dock && tip) {
  for (const app of dock.querySelectorAll(".dock-app")) {
    app.addEventListener("pointerenter", () => {
      const iconEl = app.querySelector(".app-icon");
      if (!iconEl) return;
      const icon = iconEl.getBoundingClientRect();
      const showing = tip.classList.contains("show");
      tip.textContent = app.dataset.name ?? "";
      if (!showing) tip.style.transition = "none";
      tip.style.left = `${icon.left + icon.width / 2}px`;
      tip.style.top = `${dock.getBoundingClientRect().top - 12}px`;
      if (!showing) {
        tip.getBoundingClientRect();
        tip.style.transition = "";
      }
      tip.classList.add("show");
    });
  }
  dock.addEventListener("pointerleave", () => tip.classList.remove("show"));
}

// Windows -------------------------------------------------------------------

const windows = [...document.querySelectorAll("[data-window]")];
const focus = (w) => windows.forEach((x) => x.classList.toggle("active", x === w));
for (const w of windows) {
  w.addEventListener("pointerdown", () => focus(w));
  for (const handle of w.querySelectorAll("[data-drag]")) {
    handle.addEventListener("pointerdown", (e) => {
      if (e.target instanceof Element && e.target.closest("button, input, .controls i")) return;
      const startX = e.clientX - w.offsetLeft;
      const startY = e.clientY - w.offsetTop;
      handle.setPointerCapture(e.pointerId);
      handle.onpointermove = (m) => {
        w.style.left = `${m.clientX - startX}px`;
        w.style.top = `${Math.max(28, m.clientY - startY)}px`;
      };
    });
    const stopDrag = () => (handle.onpointermove = null);
    handle.addEventListener("pointerup", stopDrag);
    handle.addEventListener("pointercancel", stopDrag);
  }
}

// Keys and clock ------------------------------------------------------------

document.addEventListener("keydown", (e) => {
  if (e.metaKey || e.ctrlKey || e.altKey) return;
  if (e.target instanceof Element && e.target.matches("input, textarea, [contenteditable]")) return;
  if (e.key === "d") setTheme(root.dataset.theme === "dark" ? "light" : "dark");
  if (e.key === "a") setAccent(ACCENTS[(ACCENTS.indexOf(root.dataset.accent ?? "blue") + 1) % ACCENTS.length]);
  if (e.key === "Escape") closeAll();
});

const clock = document.getElementById("clock");
const calDay = document.getElementById("cal-day");
const calDate = document.getElementById("cal-date");
const tick = () => {
  const now = new Date();
  const day = now.toLocaleDateString("en-US", { weekday: "short", month: "short", day: "numeric" }).replace(",", "");
  if (clock) clock.textContent = `${day}  ${now.toLocaleTimeString("en-US", { hour: "numeric", minute: "2-digit" })}`;
  if (calDay) calDay.textContent = now.toLocaleDateString("en-US", { weekday: "short" }).toUpperCase();
  if (calDate) calDate.textContent = String(now.getDate());
};
tick();
setInterval(tick, 15_000);
