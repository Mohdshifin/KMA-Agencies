/* ============ SETTINGS: edit these in one place ============ */
const CONFIG = {
  // WhatsApp number: country code + number, digits only (e.g. 919876543210). Replace the placeholder below.
  whatsappNumber: "91XXXXXXXXXX",
  currencySymbol: "₹",      // shown before every price
  phoneDisplay: "",         // optional, e.g. "+91 98765 43210"
  email: "",                // optional
  address: "",              // optional
  productsFile: "products.json",
  placeholderImage: "images/placeholder.png"
};
/* =========================================================== */

const $ = id => document.getElementById(id);
let products = [], activeCat = "All";

const money = n => CONFIG.currencySymbol + Number(n).toLocaleString("en-IN");
const waLink = text => "https://wa.me/" + CONFIG.whatsappNumber + (text ? "?text=" + encodeURIComponent(text) : "");
const enquiry = p => `Hello KMA Agencies, I am interested in the product: ${p.name}. Please provide more details.`;

function el(tag, cls, text) {
  const e = document.createElement(tag);
  if (cls) e.className = cls;
  if (text !== undefined) e.textContent = text;
  return e;
}

function card(p) {
  const c = el("article", "card");
  const pic = el("div", "pic");
  const img = document.createElement("img");
  img.src = p.image ? "images/" + p.image : CONFIG.placeholderImage;
  img.alt = p.name;
  img.width = 400; img.height = 400;
  img.loading = "lazy"; img.decoding = "async";
  img.onerror = () => { img.onerror = null; img.src = CONFIG.placeholderImage; };
  pic.appendChild(img);
  const body = el("div", "body");
  body.appendChild(el("h3", "", p.name.toLowerCase()));
  const meta = [p.code && "Code: " + p.code, p.brand].filter(Boolean).join(" | ");
  if (meta) body.appendChild(el("p", "meta", meta));
  if (p.description) body.appendChild(el("p", "desc", p.description));
  body.appendChild(el("p", "price", p.price === "" || p.price == null ? "Price on request" : money(p.price)));
  const a = el("a", "btn btn-wa", "Enquire on WhatsApp");
  a.href = waLink(enquiry(p)); a.target = "_blank"; a.rel = "noopener";
  a.setAttribute("aria-label", "Enquire about " + p.name + " on WhatsApp");
  body.appendChild(a);
  c.append(pic, body);
  return c;
}

function filtered() {
  const q = $("q").value.trim().toLowerCase();
  let list = products.filter(p =>
    (activeCat === "All" || p.category === activeCat) &&
    (!q || (p.name + " " + p.code + " " + p.brand).toLowerCase().includes(q)));
  const s = $("sort").value, byPrice = k => (a, b) => k * ((a.price || 0) - (b.price || 0));
  if (s === "name-asc") list.sort((a, b) => a.name.localeCompare(b.name));
  if (s === "name-desc") list.sort((a, b) => b.name.localeCompare(a.name));
  if (s === "price-asc") list.sort(byPrice(1));
  if (s === "price-desc") list.sort(byPrice(-1));
  return list;
}

function render() {
  const list = filtered();
  const isFiltering = activeCat !== "All" || $("q").value.trim() || $("sort").value !== "default";
  $("grid").replaceChildren(...list.map(card));
  $("empty").hidden = list.length > 0;
  $("count").textContent = list.length + (list.length === 1 ? " product" : " products");
  $("catTitle").textContent = activeCat === "All" ? "All products" : activeCat;
  const feat = products.filter(p => p.featured);
  $("featured").hidden = !feat.length || !!(activeCat !== "All" || $("q").value.trim());
  $("clear").disabled = !isFiltering;
}

function buildChips() {
  const counts = {};
  products.forEach(p => { const k = p.category || "Other"; counts[k] = (counts[k] || 0) + 1; });
  const names = ["All", ...Object.keys(counts).sort()];
  $("chips").replaceChildren(...names.map(n => {
    const b = el("button", "chip", n); b.type = "button";
    b.appendChild(el("small", "", n === "All" ? products.length : counts[n]));
    b.dataset.cat = n; b.setAttribute("aria-pressed", String(n === activeCat));
    return b;
  }));
}

function setCat(c) {
  activeCat = c;
  document.querySelectorAll(".chip").forEach(b => b.setAttribute("aria-pressed", String(b.dataset.cat === c)));
  render();
}

function clearAll() { $("q").value = ""; $("sort").value = "default"; setCat("All"); }

function buildContact() {
  const ul = $("contactList");
  const add = (label, node) => { const li = el("li"); li.append(label + ": ", node); ul.appendChild(li); };
  if (CONFIG.phoneDisplay) { const a = el("a", "", CONFIG.phoneDisplay); a.href = "tel:" + CONFIG.phoneDisplay.replace(/[^+\d]/g, ""); add("Phone", a); }
  if (CONFIG.email) { const a = el("a", "", CONFIG.email); a.href = "mailto:" + CONFIG.email; add("Email", a); }
  if (CONFIG.address) add("Address", document.createTextNode(CONFIG.address));
  const general = waLink("Hello KMA Agencies, I would like to enquire about your products.");
  [$("contactWa"), $("heroWa")].forEach(a => { a.href = general; a.target = "_blank"; a.rel = "noopener"; });
}

async function init() {
  $("year").textContent = new Date().getFullYear();
  buildContact();
  try {
    const res = await fetch(CONFIG.productsFile);
    if (!res.ok) throw new Error(res.status);
    products = await res.json();
  } catch (e) {
    $("grid").replaceChildren(el("p", "empty",
      "Products could not be loaded. If you opened index.html directly from your computer, run a local server instead (see README), or view the published website."));
    return;
  }
  buildChips();
  $("featuredGrid").replaceChildren(...products.filter(p => p.featured).map(card));
  $("q").addEventListener("input", render);
  $("sort").addEventListener("change", render);
  $("chips").addEventListener("click", e => { const b = e.target.closest(".chip"); if (b) setCat(b.dataset.cat); });
  $("clear").addEventListener("click", clearAll);
  $("emptyClear").addEventListener("click", clearAll);
  render();
}
init();
