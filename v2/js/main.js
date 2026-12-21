// ---------- Menu (data lives in js/menu.js) ----------
const TYPE_LABELS = { savory: "Savory", sweet: "Sweet" };

const escapeHTML = (s = "") =>
  String(s).replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]));

const typeLabel = (type) => TYPE_LABELS[type] || type.charAt(0).toUpperCase() + type.slice(1);

function menuCard(item) {
  const price = item.price ? `<span class="price">$${escapeHTML(item.price)}</span>` : "";
  const badge = item.badge ? `<span class="badge">${escapeHTML(item.badge)}</span>` : "";
  const ingredients = item.ingredients ? `<p class="ingredients">${escapeHTML(item.ingredients)}</p>` : "";
  return `
    <article class="menu-item" data-type="${escapeHTML(item.type)}">
      <div class="menu-photo">
        <img src="assets/menu/${encodeURIComponent(item.photo)}.jpg" alt="${escapeHTML(item.name)} kolache"
             loading="lazy" width="900" height="1200" onerror="this.parentElement.classList.add('no-photo'); this.remove();">
        ${badge}
      </div>
      <div class="menu-text">
        <h3>${escapeHTML(item.name)} ${price}</h3>
        <p class="description">${escapeHTML(item.description)}</p>
        ${ingredients}
      </div>
    </article>`;
}

function renderMenu() {
  const grid = document.getElementById("menuGrid");
  const filters = document.getElementById("menuFilters");
  const items = (window.MENU || []).filter((item) => item.available !== false);

  if (!items.length) {
    grid.innerHTML = `<p class="menu-empty">Fresh Kouchies coming soon!</p>`;
    return;
  }
  grid.innerHTML = items.map(menuCard).join("");

  // One filter button per type that's actually on the menu
  const types = [...new Set(items.map((item) => item.type))];
  if (types.length < 2) return;
  filters.innerHTML = ["all", ...types]
    .map((t, i) => `<button type="button" class="filter${i === 0 ? " active" : ""}" data-filter="${escapeHTML(t)}" aria-pressed="${i === 0}">${t === "all" ? "All" : escapeHTML(typeLabel(t))}</button>`)
    .join("");

  filters.addEventListener("click", (e) => {
    const btn = e.target.closest(".filter");
    if (!btn) return;
    filters.querySelectorAll(".filter").forEach((b) => {
      b.classList.toggle("active", b === btn);
      b.setAttribute("aria-pressed", b === btn);
    });
    grid.querySelectorAll(".menu-item").forEach((card) => {
      card.hidden = btn.dataset.filter !== "all" && card.dataset.type !== btn.dataset.filter;
    });
  });
}

renderMenu();

// ---------- Merch (data lives in js/merch.js) ----------
function renderMerch() {
  const grid = document.getElementById("merchGrid");
  const shop = document.getElementById("shopMerch");
  const store = (window.MERCH_STORE_URL || "").trim();
  const available = (window.MERCH || []).filter((item) => item.available !== false);
  if (window.MERCH_SHUFFLE) {
    for (let i = available.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [available[i], available[j]] = [available[j], available[i]];
    }
  }
  const items = available.slice(0, window.MERCH_SHOW || undefined);

  if (store) {
    shop.href = store;
    shop.target = "_blank";
    shop.rel = "noopener";
  }
  if (!items.length) {
    grid.hidden = true;
    return;
  }
  grid.innerHTML = items.map((item) => {
    const link = (item.link || store || "").trim();
    // A full web address is used as-is; anything else is a file in assets/merch/
    const src = /^https:\/\//.test(item.photo || "") ? escapeHTML(item.photo) : `assets/merch/${encodeURIComponent(item.photo)}.jpg`;
    const photo = item.photo
      ? `<img src="${src}" alt="${escapeHTML(item.name)}" loading="lazy" width="900" height="900" onerror="this.parentElement.classList.add('no-photo'); this.remove();">`
      : "";
    const price = item.price ? `<span class="price">$${escapeHTML(item.price)}</span>` : "";
    const inner = `
      <div class="merch-photo${item.photo ? "" : " no-photo"}">${photo}</div>
      <p class="merch-name">${escapeHTML(item.name)} ${price}</p>`;
    return link
      ? `<a class="merch-item" href="${escapeHTML(link)}" target="_blank" rel="noopener">${inner}</a>`
      : `<div class="merch-item">${inner}</div>`;
  }).join("");
}

renderMerch();

// ---------- Background videos: seamless loop ----------
// A clip never ends exactly where it starts, so instead of a hard restart we run two
// copies of the video and crossfade into a fresh copy just before the current one ends.
// Videos only play while they are on screen.
function loopVideo(first) {
  if (!first || matchMedia("(prefers-reduced-motion: reduce)").matches) return;

  const fadeFor = (v) => Math.min(1.2, v.duration * 0.25); // seconds the two copies overlap (shorter for short clips)
  const second = first.cloneNode(true);
  second.removeAttribute("autoplay");
  second.style.opacity = "0";
  first.after(second);
  [first, second].forEach((v) => { v.loop = false; v.muted = true; });

  let active = first, idle = second, fading = false;

  function crossfade() {
    const FADE = fadeFor(active);
    fading = true;
    idle.style.zIndex = 2;
    active.style.zIndex = 1;
    idle.currentTime = 0;
    idle.play().catch(() => {});
    const start = performance.now();
    requestAnimationFrame(function step(now) {
      const p = Math.min((now - start) / (FADE * 1000), 1);
      idle.style.opacity = p;
      if (p < 1) return requestAnimationFrame(step);
      active.pause();
      active.style.opacity = 0;
      [active, idle] = [idle, active];
      fading = false;
    });
  }

  requestAnimationFrame(function tick() {
    if (!fading && active.duration && active.currentTime >= active.duration - fadeFor(active)) crossfade();
    requestAnimationFrame(tick);
  });

  new IntersectionObserver(([entry]) => {
    const playing = fading ? [active, idle] : [active];
    if (entry.isIntersecting) {
      [first, second].forEach((v) => { v.preload = "auto"; });
      playing.forEach((v) => v.play().catch(() => {}));
    } else {
      playing.forEach((v) => v.pause());
    }
  }, { rootMargin: "150px" }).observe(first);
}
loopVideo(document.querySelector(".hero-video"));
loopVideo(document.querySelector(".catering-video"));

// ---------- Catering form ----------
// Orders post to Netlify, which emails them. If that fails, the customer gets a ready-to-send email instead.
// A box is 12: two half dozens, so it holds one or two kinds. The choices come from js/menu.js.
(function orderForm() {
  const HALF = 6;
  const ORDER_EMAIL = "hello@hotkouchies.com";
  const form = document.getElementById("orderForm");
  const msg = document.getElementById("formMsg");
  const lines = document.getElementById("boxLines");
  const addBox = document.getElementById("addBox");
  const total = document.getElementById("orderTotal");

  const menu = (window.MENU || []).filter((item) => item.available !== false);
  const types = [...new Set(menu.map((item) => item.type))];
  const plural = (n, word, many) => `${n} ${n === 1 ? word : many}`;

  // Every way to fill a box: split between two types, or all one type
  const mixes = [];
  types.forEach((a, i) => types.slice(i + 1).forEach((b) => mixes.push([a, b])));
  types.forEach((t) => mixes.push([t, t]));
  const mixLabel = ([a, b]) => (a === b ? `${HALF * 2} ${typeLabel(a)}` : `${HALF} ${typeLabel(a)} + ${HALF} ${typeLabel(b)}`);

  const kinds = (type) => menu.filter((item) => item.type === type)
    .map((item) => `<option value="${escapeHTML(item.name)}">${escapeHTML(item.name)}</option>`).join("");
  const choose = `<option value="">Choose one</option>`;

  function fillHalves(line) {
    const [a, b] = mixes[line.querySelector(".box-mix").value];
    const [first, second] = line.querySelectorAll(".box-kind");
    const keep = [first.value, second.value];
    const [firstLabel, secondLabel] = line.querySelectorAll(".box-kind-label");
    firstLabel.textContent = a === b ? `First ${HALF}` : `${HALF} ${typeLabel(a)}`;
    secondLabel.textContent = a === b ? `Second ${HALF}` : `${HALF} ${typeLabel(b)}`;
    first.innerHTML = choose + kinds(a);
    second.innerHTML = (a === b ? `<option value="same">Same (all ${HALF * 2})</option>` : choose) + kinds(b);
    [first, second].forEach((select, i) => {
      if (keep[i] && [...select.options].some((o) => o.value === keep[i])) select.value = keep[i];
    });
  }

  function addLine() {
    const line = document.createElement("fieldset");
    line.className = "box-line";
    line.innerHTML = `
      <legend class="sr-only"></legend>
      <div class="box-line-head"><span class="box-line-name"></span><button type="button" class="box-remove">Remove</button></div>
      <div class="box-row">
        <label>Boxes of ${HALF * 2} <input type="number" class="box-qty" min="1" max="50" value="1" required></label>
        <label>Fill your Kouchie box <select class="box-mix">${mixes.map((m, i) => `<option value="${i}">${escapeHTML(mixLabel(m))}</option>`).join("")}</select></label>
      </div>
      <div class="form-row">
        <label><span class="box-kind-label"></span> <select class="box-kind" required></select></label>
        <label><span class="box-kind-label"></span> <select class="box-kind" required></select></label>
      </div>`;
    lines.append(line);
    fillHalves(line);
    update();
    return line;
  }

  const qty = (line) => Math.max(0, Math.floor(Number(line.querySelector(".box-qty").value)) || 0);

  // e.g. "2 boxes: 6 The Morning After + 6 Blue Balls"
  function describe(line) {
    const [first, second] = [...line.querySelectorAll(".box-kind")].map((select) => select.value);
    const fill = second === "same" || second === first ? `${HALF * 2} ${first}` : `${HALF} ${first} + ${HALF} ${second}`;
    return `${plural(qty(line), "box", "boxes")}: ${fill}`;
  }

  function update() {
    const all = [...lines.children];
    all.forEach((line, i) => {
      line.querySelector("legend").textContent = `Box choice ${i + 1}`;
      line.querySelector(".box-line-name").textContent = `Box choice ${i + 1}`;
      line.classList.toggle("only", all.length === 1);
    });
    const boxes = all.reduce((sum, line) => sum + qty(line), 0);
    total.textContent = `${plural(boxes, "box", "boxes")} · ${boxes * HALF * 2} Kouchies`;
  }

  lines.addEventListener("change", (e) => {
    if (e.target.matches(".box-mix")) fillHalves(e.target.closest(".box-line"));
  });
  lines.addEventListener("input", update);
  lines.addEventListener("click", (e) => {
    if (!e.target.matches(".box-remove")) return;
    e.target.closest(".box-line").remove();
    update();
    addBox.focus();
  });
  addBox.addEventListener("click", () => addLine().querySelector(".box-qty").focus());

  const now = new Date();
  form.date.min = [now.getFullYear(), now.getMonth() + 1, now.getDate()].map((n) => String(n).padStart(2, "0")).join("-");

  form.addEventListener("submit", async (e) => {
    e.preventDefault();
    const button = form.querySelector("[type=submit]");
    const name = form.name.value.trim();
    const email = form.email.value.trim();
    const order = [...lines.children].map(describe).join("\n");
    const day = new Date(`${form.date.value}T12:00`).toLocaleDateString("en-US", { weekday: "long", month: "long", day: "numeric" });
    form.order.value = order;
    form.total.value = total.textContent;
    form.subject.value = `New Kouchie order: ${name}, pickup ${day}`;

    button.disabled = true;
    msg.textContent = "Sending your order...";
    try {
      const res = await fetch("/", {
        method: "POST",
        headers: { "Content-Type": "application/x-www-form-urlencoded" },
        body: new URLSearchParams(new FormData(form)).toString(),
      });
      if (!res.ok) throw new Error(`Form returned ${res.status}`);
      msg.textContent = `Thanks, ${name}! For ${day}:\n${order}\nWe'll confirm by email at ${email}.`;
      form.reset();
      lines.innerHTML = "";
      addLine();
    } catch (err) {
      const body = `Name: ${name}\nEmail: ${email}\nPickup: ${day}\n\n${order}\n${total.textContent}`;
      const link = document.createElement("a");
      link.href = `mailto:${ORDER_EMAIL}?subject=${encodeURIComponent(form.subject.value)}&body=${encodeURIComponent(body)}`;
      link.textContent = `Email it to ${ORDER_EMAIL}`;
      const preview = ["localhost", "127.0.0.1"].includes(location.hostname);
      msg.textContent = preview ? "Preview only: orders send once the site is live on Netlify.\n" : "Sorry, your order didn't go through.\n";
      msg.append(link);
    } finally {
      button.disabled = false;
    }
  });

  addLine();
})();

// ---------- Header: big logo at the top, compact once you scroll ----------
const siteHeader = document.querySelector(".site-header");
const updateHeader = () => siteHeader.classList.toggle("scrolled", window.scrollY > 40);
window.addEventListener("scroll", updateHeader, { passive: true });
updateHeader();

// ---------- Logo: play the peach jiggle + sparkle twinkle once shortly after load ----------
const logoAnim = document.querySelector(".logo-anim");
if (logoAnim) {
  setTimeout(() => logoAnim.classList.add("intro"), 700);
  setTimeout(() => logoAnim.classList.remove("intro"), 700 + 2000);
}

// ---------- Buttons with the peach icon: play the jiggle once on click/tap ----------
document.querySelectorAll(".btn .kicon").forEach((icon) => {
  const btn = icon.closest(".btn");
  btn.addEventListener("click", () => {
    btn.classList.remove("is-popping");
    void btn.offsetWidth; // restart the animation if clicked again
    btn.classList.add("is-popping");
    clearTimeout(btn._popTimer);
    btn._popTimer = setTimeout(() => btn.classList.remove("is-popping"), 1800);
  });
});

// Placeholder links (href="#") shouldn't jump to the top of the page
document.querySelectorAll('a[href="#"]').forEach((a) => a.addEventListener("click", (e) => e.preventDefault()));

// ---------- Newsletter signup (hidden in index.html until there's a newsletter) ----------
// Front-end only: it doesn't save anything. Connect it to Netlify Forms before bringing it back.
const signup = document.getElementById("signupForm");
if (signup) {
  signup.addEventListener("submit", (e) => {
    e.preventDefault();
    document.getElementById("signupMsg").textContent = "You're in the Kouchie Crew! ♥";
    signup.reset();
  });
}

document.getElementById("year").textContent = new Date().getFullYear();
