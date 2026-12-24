import React, { useCallback, useEffect, useState } from "react";
import { createRoot } from "react-dom/client";
import { supabase, supabaseConfigured } from "../lib/supabase.js";
import { preparePriceImport, quoteCsv } from "../lib/priceCsv.js";
import "./styles.css";

const PAGE_SIZE = 12;
const HISTORY_PAGE_SIZE = 50;
const money = value => `₹${Number(value).toLocaleString("en-IN", { maximumFractionDigits: 2 })}`;
const parsePrice = value => {
  const text = String(value).trim();
  return /^(?:\d{1,10}(?:\.\d{1,2})?|\.\d{1,2})$/.test(text) ? Number(text) : NaN;
};
const routePath = () => (location.hash.replace(/^#\/?/, "") || "dashboard").split("/");
const dateText = value => value ? new Date(value).toLocaleString("en-IN") : "—";

function App() {
  const [session, setSession] = useState(null);
  const [authLoading, setAuthLoading] = useState(true);
  const [authorized, setAuthorized] = useState(false);
  const [authError, setAuthError] = useState("");
  const [page, setPage] = useState(routePath);
  const [products, setProducts] = useState([]);
  const [productsLoading, setProductsLoading] = useState(false);
  const [productsError, setProductsError] = useState("");
  const [notice, setNotice] = useState(null);

  useEffect(() => {
    const onHash = () => setPage(routePath());
    window.addEventListener("hashchange", onHash);
    return () => window.removeEventListener("hashchange", onHash);
  }, []);

  useEffect(() => {
    if (!supabaseConfigured) {
      setAuthLoading(false);
      return undefined;
    }
    let alive = true;
    supabase.auth.getSession().then(({ data, error }) => {
      if (!alive) return;
      if (error) setAuthError(error.message);
      setSession(data?.session || null);
      setAuthLoading(false);
    });
    const { data: listener } = supabase.auth.onAuthStateChange((_event, nextSession) => {
      setSession(nextSession);
      setAuthorized(false);
      setAuthError("");
    });
    return () => {
      alive = false;
      listener.subscription.unsubscribe();
    };
  }, []);

  useEffect(() => {
    let alive = true;
    async function verifyAdmin() {
      if (!session?.user) {
        setAuthorized(false);
        return;
      }
      const { data, error } = await supabase
        .from("admin_users")
        .select("user_id")
        .eq("user_id", session.user.id)
        .maybeSingle();
      if (!alive) return;
      if (error) {
        setAuthError(`Could not verify admin access: ${error.message}`);
        setAuthorized(false);
        await supabase.auth.signOut();
        setSession(null);
      } else if (!data) {
        setAuthorized(false);
        await supabase.auth.signOut();
        setSession(null);
        setAuthError("This account is not authorized to manage the catalogue.");
      } else {
        setAuthError("");
        setAuthorized(true);
      }
    }
    verifyAdmin();
    return () => { alive = false; };
  }, [session]);

  const notify = useCallback((kind, message) => {
    setNotice({ kind, message });
    window.setTimeout(() => setNotice(null), 6000);
  }, []);

  const loadProducts = useCallback(async () => {
    if (!authorized) return;
    setProductsLoading(true);
    setProductsError("");
    try {
      const { data, error } = await supabase
        .from("products")
        .select("id, product_code, product_name, category, brand, description, price, image_url, image_path, is_active, featured, created_at, updated_at")
        .order("product_name");
      if (error) setProductsError(`Products could not be loaded: ${error.message}`);
      else setProducts(data || []);
    } catch (error) {
      setProductsError(`Products could not be loaded: ${error.message || "Network request failed."}`);
    } finally { setProductsLoading(false); }
  }, [authorized]);

  useEffect(() => { loadProducts(); }, [loadProducts]);

  async function login(email, password) {
    setAuthError("");
    try {
      const { error } = await supabase.auth.signInWithPassword({ email, password });
      if (error) setAuthError(error.message);
    } catch (error) {
      setAuthError(error.message || "Sign-in failed. Check your network and try again.");
    }
  }

  async function logout() {
    try {
      const { error } = await supabase.auth.signOut();
      if (error) return notify("error", `Logout failed: ${error.message}`);
      setSession(null);
      setAuthorized(false);
      location.hash = "/login";
    } catch (error) {
      notify("error", `Logout failed: ${error.message || "Network request failed."}`);
    }
  }

  if (!supabaseConfigured) return <ConfigurationNotice />;
  if (authLoading) return <CenteredMessage>Checking your session…</CenteredMessage>;
  if (!session || !authorized) {
    return <LoginPage onLogin={login} error={authError} loading={Boolean(session)} />;
  }

  const [section, itemId] = page;
  const contentProps = { products, loading: productsLoading, error: productsError, reload: loadProducts, notify };
  let content;
  if (section === "products" && itemId === "new") {
    content = <ProductForm {...contentProps} onDone={() => { location.hash = "/products"; }} />;
  } else if (section === "products" && itemId) {
    content = <ProductForm {...contentProps} isEditing product={products.find(p => p.id === itemId)} onDone={() => { location.hash = "/products"; }} />;
  } else if (section === "products") {
    content = <ProductsPage {...contentProps} />;
  } else if (section === "prices") {
    content = <PriceManagement {...contentProps} />;
  } else if (section === "import") {
    content = <BulkImport {...contentProps} />;
  } else if (section === "history") {
    content = <PriceHistory notify={notify} />;
  } else if (section === "settings") {
    content = <SettingsPage user={session.user} onLogout={logout} />;
  } else {
    content = <Dashboard {...contentProps} />;
  }

  return (
    <div className="admin-shell">
      <aside className="sidebar">
        <a className="admin-brand" href="#/dashboard"><strong>KMA</strong><span>AGENCIES</span></a>
        <p className="sidebar-label">WORKSPACE</p>
        <nav className="side-nav">
          <NavItem to="dashboard" active={section === "dashboard"}>Overview</NavItem>
          <NavItem to="products" active={section === "products"}>All products</NavItem>
          <NavItem to="prices" active={section === "prices"}>Price management</NavItem>
          <NavItem to="import" active={section === "import"}>Bulk price import</NavItem>
          <NavItem to="history" active={section === "history"}>Price history</NavItem>
        </nav>
        <div className="sidebar-bottom">
          <a href="/" target="_blank" rel="noreferrer">View public catalogue ↗</a>
          <NavItem to="settings" active={section === "settings"}>Settings &amp; logout</NavItem>
        </div>
      </aside>
      <main className="admin-main">
        <header className="topbar">
          <div><span className="eyebrow">KMA AGENCIES / ADMIN</span><h1>{pageTitle(section, itemId)}</h1></div>
          <div className="admin-user"><span className="online-dot" />{session.user.email}</div>
        </header>
        {notice && <div className={`notice notice-${notice.kind}`} role="status">{notice.message}</div>}
        {productsError && <div className="notice notice-error" role="alert">{productsError}</div>}
        {content}
      </main>
    </div>
  );
}

function pageTitle(section, id) {
  if (section === "products" && id === "new") return "Add product";
  if (section === "products" && id) return "Edit product";
  return ({
    dashboard: "Dashboard",
    products: "All products",
    prices: "Price management",
    import: "Bulk price import",
    history: "Price history",
    settings: "Settings"
  })[section] || "Dashboard";
}

function NavItem({ to, active, children }) {
  return <a className={`nav-item${active ? " nav-active" : ""}`} href={`#/${to}`}>{children}</a>;
}

function CenteredMessage({ children }) {
  return <div className="center-screen"><div className="spinner" />{children}</div>;
}

function ConfigurationNotice() {
  return (
    <div className="center-screen"><section className="login-card">
      <a className="admin-brand login-brand" href="/"><strong>KMA</strong><span>AGENCIES</span></a>
      <h1>Admin setup required</h1>
      <p>Set <code>VITE_SUPABASE_URL</code> and <code>VITE_SUPABASE_ANON_KEY</code> in your local <code>.env</code> file or Cloudflare Pages environment variables, then rebuild the site.</p>
      <a className="button button-primary" href="/">Return to catalogue</a>
    </section></div>
  );
}

function LoginPage({ onLogin, error, loading }) {
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [busy, setBusy] = useState(false);
  async function submit(event) {
    event.preventDefault();
    setBusy(true);
    await onLogin(email.trim(), password);
    setBusy(false);
  }
  return (
    <div className="center-screen">
      <form className="login-card" onSubmit={submit}>
        <a className="admin-brand login-brand" href="/"><strong>KMA</strong><span>AGENCIES</span></a>
        <p className="eyebrow">SECURE ADMIN ACCESS</p>
        <h1>Sign in to your workspace</h1>
        <p className="muted">Use the admin account created in Supabase. Public registration is disabled.</p>
        {error && <div className="inline-error" role="alert">{error}</div>}
        {loading && <p className="muted">Verifying administrator access…</p>}
        <label>Email address<input autoComplete="username" type="email" required value={email} onChange={e => setEmail(e.target.value)} /></label>
        <label>Password<input autoComplete="current-password" type="password" required value={password} onChange={e => setPassword(e.target.value)} /></label>
        <button className="button button-primary button-full" disabled={busy || loading}>{busy ? "Signing in…" : "Sign in"}</button>
        <a className="back-link" href="/">← Back to catalogue</a>
      </form>
    </div>
  );
}

function StatCard({ label, value, tone, note }) {
  return <article className="stat-card"><span className={`stat-mark ${tone}`} /><p>{label}</p><strong>{value}</strong>{note && <small>{note}</small>}</article>;
}

function Dashboard({ products, loading }) {
  const [query, setQuery] = useState("");
  const active = products.filter(p => p.is_active);
  const recent = [...products].sort((a, b) => new Date(b.updated_at) - new Date(a.updated_at)).slice(0, 6);
  const matches = query.trim()
    ? products.filter(p => `${p.product_name} ${p.product_code} ${p.category}`.toLowerCase().includes(query.trim().toLowerCase())).slice(0, 6)
    : [];
  return <>
    <section className="welcome-row"><div><h2>Catalogue overview</h2><p>Manage your products and keep customer-facing prices up to date.</p></div><a href="#/products/new" className="button button-primary">＋ Add product</a></section>
    <div className="stats-grid">
      <StatCard label="Total products" value={loading ? "—" : products.length} tone="blue" />
      <StatCard label="Active products" value={loading ? "—" : active.length} tone="green" note="Visible in public catalogue" />
      <StatCard label="Inactive products" value={loading ? "—" : products.length - active.length} tone="gray" note="Hidden from visitors" />
      <StatCard label="Price updates" value="Quick access" tone="amber" note="Edit prices without opening each product" />
    </div>
    <section className="panel dashboard-search">
      <div className="panel-heading"><div><h2>Find a product</h2><p>Search by product name, SKU, or category</p></div></div>
      <input className="search-input" type="search" placeholder="Search your catalogue…" value={query} onChange={e => setQuery(e.target.value)} />
      {query && <div className="dashboard-search-results">
        {matches.map(product => <div className="dashboard-result" key={product.id}>
          <span><strong>{product.product_name}</strong><small>{product.product_code} · {product.category}</small></span>
          <b>{money(product.price)}</b><a href={`#/products/${product.id}`}>Edit</a>
        </div>)}
        {!matches.length && <p className="muted">No matching products.</p>}
      </div>}
    </section>
    <section className="panel">
      <div className="panel-heading"><div><h2>Recently updated</h2><p>Latest product changes</p></div><a href="#/products" className="text-link">View all products →</a></div>
      <ProductTable products={recent} compact />
    </section>
    <section className="quick-links">
      <a className="quick-card" href="#/prices"><span>₹</span><div><strong>Update a price</strong><small>Quickly change product prices</small></div><b>→</b></a>
      <a className="quick-card" href="#/import"><span>⇧</span><div><strong>Import prices</strong><small>Preview and apply a CSV price list</small></div><b>→</b></a>
      <a className="quick-card" href="#/history"><span>◷</span><div><strong>Price history</strong><small>Review recorded price changes</small></div><b>→</b></a>
    </section>
  </>;
}

function ProductsPage({ products, loading, reload, notify }) {
  const [query, setQuery] = useState("");
  const [status, setStatus] = useState("all");
  const [pageNo, setPageNo] = useState(1);
  const matching = products.filter(product => {
    const search = `${product.product_name} ${product.product_code} ${product.category} ${product.brand || ""}`.toLowerCase();
    return search.includes(query.toLowerCase()) && (status === "all" || String(product.is_active) === status);
  });
  const pages = Math.max(1, Math.ceil(matching.length / PAGE_SIZE));
  const shown = matching.slice((pageNo - 1) * PAGE_SIZE, pageNo * PAGE_SIZE);
  async function remove(product) {
    if (!window.confirm(`Delete "${product.product_name}"? This cannot be undone.`)) return;
    try {
      const { error } = await supabase.from("products").delete().eq("id", product.id);
      if (error) return notify("error", `Product was not deleted: ${error.message}`);
      let message = "Product deleted.";
      if (product.image_path) {
        try {
          const { error: storageError } = await supabase.storage.from("product-images").remove([product.image_path]);
          if (storageError) message += ` The image could not be removed: ${storageError.message}`;
        } catch (storageError) {
          message += ` The image could not be removed: ${storageError.message || "Network request failed."}`;
        }
      }
      notify(message.includes("could not") ? "error" : "success", message);
      await reload();
    } catch (error) {
      notify("error", `Product deletion failed: ${error.message || "Network request failed."}`);
    }
  }
  return <>
    <section className="toolbar-row">
      <div><h2>Your catalogue</h2><p>{loading ? "Loading…" : `${products.length} products in your catalogue`}</p></div>
      <a href="#/products/new" className="button button-primary">＋ Add product</a>
    </section>
    <div className="filter-row">
      <input className="search-input" type="search" placeholder="Search name, code, category or brand…" value={query} onChange={e => { setQuery(e.target.value); setPageNo(1); }} />
      <select value={status} onChange={e => { setStatus(e.target.value); setPageNo(1); }} aria-label="Filter by status">
        <option value="all">All statuses</option><option value="true">Active</option><option value="false">Inactive</option>
      </select>
    </div>
    <section className="panel table-panel"><ProductTable products={shown} onDelete={remove} />
      {!loading && matching.length === 0 && <p className="empty-table">No products match your search.</p>}
      <Pagination page={pageNo} pages={pages} total={matching.length} onChange={setPageNo} />
    </section>
  </>;
}

function productImage(product) {
  return product.image_url || "/images/placeholder.png";
}

function ProductTable({ products, onDelete, compact = false }) {
  return <div className="table-scroll"><table className="data-table">
    <thead><tr><th>Product</th><th>Code / SKU</th><th>Category</th><th>Price</th><th>Status</th>{!compact && <th>Actions</th>}</tr></thead>
    <tbody>{products.map(product => <tr key={product.id}>
      <td><div className="product-cell"><img src={productImage(product)} alt="" onError={e => { e.currentTarget.src = "/images/placeholder.png"; }} /><span><strong>{product.product_name}</strong>{compact && <small>Updated {dateText(product.updated_at)}</small>}</span></div></td>
      <td>{product.product_code || "—"}</td><td>{product.category || "—"}</td><td className="price-cell">{money(product.price)}</td>
      <td><span className={`status ${product.is_active ? "status-active" : "status-inactive"}`}>{product.is_active ? "Active" : "Inactive"}</span></td>
      {!compact && <td><div className="row-actions"><a href={`#/products/${product.id}`}>Edit</a>{onDelete && <button type="button" className="danger-link" onClick={() => onDelete(product)}>Delete</button>}</div></td>}
    </tr>)}</tbody>
  </table></div>;
}

function Pagination({ page, pages, total, onChange }) {
  return <div className="pagination"><span>{total} result{total === 1 ? "" : "s"}</span><div>
    <button disabled={page <= 1} onClick={() => onChange(page - 1)}>Previous</button><span>Page {page} of {pages}</span><button disabled={page >= pages} onClick={() => onChange(page + 1)}>Next</button>
  </div></div>;
}

function PriceManagement({ products, loading, notify, reload }) {
  const [query, setQuery] = useState("");
  const [drafts, setDrafts] = useState({});
  const [saving, setSaving] = useState("");
  const shown = products.filter(p => `${p.product_name} ${p.product_code}`.toLowerCase().includes(query.toLowerCase()));
  async function savePrice(product) {
    const raw = drafts[product.id];
    if (raw === undefined || raw === "") return notify("error", "Enter a valid non-negative price.");
    const price = parsePrice(raw);
    if (!Number.isFinite(price) || price < 0) return notify("error", "Price must be a valid non-negative number.");
    if (price === Number(product.price)) return;
    setSaving(product.id);
    try {
      const { error } = await supabase.from("products").update({ price }).eq("id", product.id);
      if (error) notify("error", `Price was not saved: ${error.message}`);
      else {
        notify("success", `Price updated for ${product.product_name}.`);
        setDrafts(current => { const next = { ...current }; delete next[product.id]; return next; });
        await reload();
      }
    } catch (error) {
      notify("error", `Price was not saved: ${error.message || "Network request failed."}`);
    } finally { setSaving(""); }
  }
  const csv = ["product_code,product_name,price", ...products.map(p => [p.product_code, p.product_name, p.price].map(quoteCsv).join(","))].join("\r\n");
  return <>
    <section className="toolbar-row"><div><h2>Update prices</h2><p>Changes appear on the public catalogue as soon as they are saved.</p></div>
      <a className="button button-secondary" href={`data:text/csv;charset=utf-8,${encodeURIComponent(csv)}`} download="kma-products-prices.csv">↓ Download CSV</a>
    </section>
    <div className="filter-row"><input className="search-input" type="search" placeholder="Search product name or code…" value={query} onChange={e => setQuery(e.target.value)} /></div>
    <section className="panel table-panel"><div className="table-scroll"><table className="data-table price-table">
      <thead><tr><th>Product</th><th>Product code</th><th>Current price</th><th>New price</th><th></th></tr></thead>
      <tbody>{shown.map(product => <tr key={product.id}>
        <td><div className="product-cell"><img src={productImage(product)} alt="" onError={e => { e.currentTarget.src = "/images/placeholder.png"; }} /><strong>{product.product_name}</strong></div></td>
        <td>{product.product_code}</td><td className="price-cell">{money(product.price)}</td>
        <td><label className="sr-only" htmlFor={`price-${product.id}`}>New price for {product.product_name}</label><input id={`price-${product.id}`} className="price-input" type="number" min="0" step="0.01" value={drafts[product.id] ?? product.price} onChange={e => setDrafts({ ...drafts, [product.id]: e.target.value })} /></td>
        <td><button className="button button-small button-primary" disabled={saving === product.id || Number(drafts[product.id] ?? product.price) === Number(product.price)} onClick={() => savePrice(product)}>{saving === product.id ? "Saving…" : "Save price"}</button></td>
      </tr>)}</tbody>
    </table></div>{loading && <p className="table-hint">Loading products…</p>}</section>
  </>;
}

function ProductForm({ product, isEditing = false, loading, notify, reload, onDone }) {
  const editing = isEditing;
  const [values, setValues] = useState(() => ({
    product_name: product?.product_name || "",
    product_code: product?.product_code || "",
    category: product?.category || "",
    brand: product?.brand || "",
    description: product?.description || "",
    price: product?.price ?? "",
    is_active: product?.is_active ?? true,
    featured: product?.featured ?? false,
    image_url: product?.image_url || "",
    image_path: product?.image_path || ""
  }));
  const [file, setFile] = useState(null);
  const [preview, setPreview] = useState("");
  const [removeImage, setRemoveImage] = useState(false);
  const [saving, setSaving] = useState(false);
  useEffect(() => {
    if (!product) return;
    setValues({
      product_name: product.product_name || "",
      product_code: product.product_code || "",
      category: product.category || "",
      brand: product.brand || "",
      description: product.description || "",
      price: product.price ?? "",
      is_active: product.is_active ?? true,
      featured: product.featured ?? false,
      image_url: product.image_url || "",
      image_path: product.image_path || ""
    });
    setFile(null);
    setRemoveImage(false);
  }, [product]);
  useEffect(() => {
    if (!file) { setPreview(""); return undefined; }
    const url = URL.createObjectURL(file);
    setPreview(url);
    return () => URL.revokeObjectURL(url);
  }, [file]);
  if (editing && !product && !loading) return <div className="panel"><p>Product not found.</p><a className="text-link" href="#/products">← Back to products</a></div>;
  function set(key, value) { setValues(current => ({ ...current, [key]: value })); }
  function chooseFile(event) {
    const selected = event.target.files?.[0];
    if (!selected) return;
    const validType = ["image/jpeg", "image/png", "image/webp"].includes(selected.type) || /\.(jpe?g|png|webp)$/i.test(selected.name);
    if (!validType) { notify("error", "Choose a JPG, JPEG, PNG or WebP image."); event.target.value = ""; return; }
    if (selected.size > 8 * 1024 * 1024) { notify("error", "Images must be 8 MB or smaller."); event.target.value = ""; return; }
    setFile(selected);
    setRemoveImage(false);
  }
  async function optimizedImage(source) {
    const image = new Image();
    const objectUrl = URL.createObjectURL(source);
    try {
      await new Promise((resolve, reject) => {
        image.onload = resolve;
        image.onerror = () => reject(new Error("The selected image could not be opened."));
        image.src = objectUrl;
      });
      const scale = Math.min(1, 1600 / Math.max(image.naturalWidth, image.naturalHeight));
      const canvas = document.createElement("canvas");
      canvas.width = Math.max(1, Math.round(image.naturalWidth * scale));
      canvas.height = Math.max(1, Math.round(image.naturalHeight * scale));
      canvas.getContext("2d").drawImage(image, 0, 0, canvas.width, canvas.height);
      const blob = await new Promise(resolve => canvas.toBlob(resolve, "image/webp", 0.84));
      if (!blob) throw new Error("This browser could not optimize the image.");
      return blob;
    } finally { URL.revokeObjectURL(objectUrl); }
  }
  async function submit(event) {
    event.preventDefault();
    const price = parsePrice(values.price);
    if (!Number.isFinite(price) || price < 0) return notify("error", "Price must be a valid non-negative number.");
    setSaving(true);
    let imageUrl = removeImage ? null : values.image_url || null;
    let imagePath = removeImage ? null : values.image_path || null;
    let uploadedPath = "";
    try {
      if (file) {
        const blob = await optimizedImage(file);
        const path = `${crypto.randomUUID()}.webp`;
        const { error: uploadError } = await supabase.storage.from("product-images").upload(path, blob, { contentType: "image/webp", cacheControl: "3600", upsert: false });
        if (uploadError) throw new Error(`Image upload failed: ${uploadError.message}`);
        uploadedPath = path;
        imagePath = path;
        imageUrl = supabase.storage.from("product-images").getPublicUrl(path).data.publicUrl;
      }
      const payload = {
        product_name: values.product_name.trim(),
        product_code: values.product_code.trim(),
        category: values.category.trim(),
        brand: values.brand.trim() || null,
        description: values.description.trim() || null,
        price,
        image_url: imageUrl,
        image_path: imagePath,
        is_active: values.is_active,
        featured: values.featured
      };
      const result = editing
        ? await supabase.from("products").update(payload).eq("id", product.id)
        : await supabase.from("products").insert(payload);
      if (result.error) throw new Error(result.error.message);

      uploadedPath = "";
      let cleanupWarning = "";
      if (product?.image_path && product.image_path !== imagePath) {
        try {
          const { error: removeError } = await supabase.storage.from("product-images").remove([product.image_path]);
          if (removeError) cleanupWarning = removeError.message;
        } catch (removeError) {
          cleanupWarning = removeError.message || "Network request failed.";
        }
      }
      await reload();
      notify(cleanupWarning ? "error" : "success", cleanupWarning
        ? `Product saved, but its old image could not be removed: ${cleanupWarning}`
        : editing ? "Product changes saved." : "Product added.");
      onDone();
    } catch (error) {
      let message = error.message || "The product could not be saved.";
      if (uploadedPath) {
        try {
          const { error: cleanupError } = await supabase.storage.from("product-images").remove([uploadedPath]);
          if (cleanupError) message += ` Uploaded image cleanup also failed: ${cleanupError.message}`;
        } catch (cleanupError) {
          message += ` Uploaded image cleanup also failed: ${cleanupError.message || "Network request failed."}`;
        }
      }
      notify("error", message);
    } finally { setSaving(false); }
  }
  return <form className="panel form-panel" onSubmit={submit}>
    <div className="panel-heading"><div><h2>{editing ? "Edit product details" : "New product"}</h2><p>Fields marked required must be completed.</p></div></div>
    <div className="form-grid">
      <label>Product name *<input required maxLength="180" value={values.product_name} onChange={e => set("product_name", e.target.value)} /></label>
      <label>Product code / SKU *<input required maxLength="80" value={values.product_code} onChange={e => set("product_code", e.target.value)} /></label>
      <label>Category *<input required maxLength="100" value={values.category} onChange={e => set("category", e.target.value)} /></label>
      <label>Brand<input maxLength="100" value={values.brand} onChange={e => set("brand", e.target.value)} /></label>
      <label>Price (₹) *<input required type="number" min="0" step="0.01" value={values.price} onChange={e => set("price", e.target.value)} /></label>
      <label>Status<select value={String(values.is_active)} onChange={e => set("is_active", e.target.value === "true")}><option value="true">Active</option><option value="false">Inactive</option></select></label>
      <label className="form-wide">Description<textarea rows="4" maxLength="4000" value={values.description} onChange={e => set("description", e.target.value)} /></label>
      <label className="check-label"><input type="checkbox" checked={values.featured} onChange={e => set("featured", e.target.checked)} /> Show in featured products</label>
      <div className="image-field form-wide"><label htmlFor="product-image">Product image</label>
        <div className="image-picker">
          <img src={preview || (removeImage ? "/images/placeholder.png" : values.image_url || "/images/placeholder.png")} alt="Product preview" onError={e => { e.currentTarget.src = "/images/placeholder.png"; }} />
          <div><input id="product-image" type="file" accept=".jpg,.jpeg,.png,.webp,image/jpeg,image/png,image/webp" onChange={chooseFile} />
            <small>JPG, JPEG, PNG or WebP. Maximum 8 MB; resized to 1600 px and WebP when saved.</small>
            {(values.image_url || file) && <label className="check-label"><input type="checkbox" checked={removeImage} onChange={e => { setRemoveImage(e.target.checked); if (e.target.checked) setFile(null); }} /> Remove current image</label>}
          </div>
        </div>
      </div>
    </div>
    <div className="form-actions"><a className="button button-secondary" href="#/products">Cancel</a><button className="button button-primary" disabled={saving}>{saving ? "Saving…" : editing ? "Save changes" : "Add product"}</button></div>
  </form>;
}

function BulkImport({ products, notify, reload }) {
  const [preview, setPreview] = useState(null);
  const [busy, setBusy] = useState(false);
  async function readFile(event) {
    const file = event.target.files?.[0];
    setPreview(null);
    if (!file) return;
    try {
      const result = preparePriceImport(await file.text(), products);
      setPreview(result);
    } catch (error) {
      notify("error", error.message);
    } finally { event.target.value = ""; }
  }
  const changed = preview?.filter(row => row.changed) || [];
  const invalid = preview?.filter(row => row.reason) || [];
  async function applyImport() {
    if (!changed.length) return;
    setBusy(true);
    const updates = changed.map(row => ({ product_id: row.product.id, new_price: row.newPrice }));
    try {
      const { error } = await supabase.rpc("apply_price_updates", { p_updates: updates });
      if (error) notify("error", `Bulk price update failed; no changes were applied: ${error.message}`);
      else {
        notify("success", `${changed.length} product price${changed.length === 1 ? "" : "s"} updated.`);
        setPreview(null);
        await reload();
      }
    } catch (error) {
      notify("error", `Bulk price update failed; no changes were applied: ${error.message || "Network request failed."}`);
    } finally { setBusy(false); }
  }
  return <>
    <section className="panel import-intro"><div className="import-icon">⇧</div><div><h2>Update prices from a CSV</h2><p>Use the product code as the unique identifier. Product names and images are never changed by this import.</p></div>
      <a className="button button-secondary" href={`data:text/csv;charset=utf-8,${encodeURIComponent(["product_code,product_name,price", ...products.map(p => [p.product_code, p.product_name, p.price].map(quoteCsv).join(","))].join("\r\n"))}`} download="kma-products-prices.csv">↓ Download current list</a>
    </section>
    <section className="panel import-steps"><h2>How it works</h2><ol><li>Download the current product list and edit only its <strong>price</strong> column in Excel.</li><li>Upload the saved CSV. Product code is used to match each product; duplicate products will not be created.</li><li>Review invalid rows and the number of prices that will change, then confirm or cancel.</li></ol>
      <label className="button button-primary upload-button">Choose CSV file<input type="file" accept=".csv,text/csv" onChange={readFile} /></label>
    </section>
    {preview && <section className="panel table-panel preview-panel">
      <div className="panel-heading"><div><h2>Import preview</h2><p>{changed.length} price{changed.length === 1 ? "" : "s"} will change{invalid.length ? ` · ${invalid.length} invalid row${invalid.length === 1 ? "" : "s"}` : ""}</p></div>
        <button className="button button-secondary" onClick={() => setPreview(null)}>Cancel import</button></div>
      {invalid.length > 0 && <div className="inline-error">{invalid.length} row(s) contain invalid or unknown product codes or prices. Fix the CSV and upload it again; invalid rows will not be applied.</div>}
      <div className="table-scroll"><table className="data-table"><thead><tr><th>CSV row</th><th>Product code</th><th>Product name</th><th>Current price</th><th>New price</th><th>Result</th></tr></thead>
        <tbody>{preview.map(row => <tr key={`${row.rowNumber}-${row.productCode}`}><td>{row.rowNumber}</td><td>{row.productCode || "—"}</td><td>{row.product?.product_name || "—"}</td><td>{row.product ? money(row.currentPrice) : "—"}</td><td>{Number.isFinite(row.newPrice) ? money(row.newPrice) : "—"}</td><td>{row.reason ? <span className="invalid-cell">{row.reason}</span> : row.changed ? <span className="status status-active">Will update</span> : <span className="muted">No change</span>}</td></tr>)}</tbody>
      </table></div>
      <div className="form-actions"><button className="button button-secondary" onClick={() => setPreview(null)}>Cancel</button><button className="button button-primary" disabled={busy || changed.length === 0 || invalid.length > 0} onClick={applyImport}>{busy ? "Applying…" : `Confirm ${changed.length} price update${changed.length === 1 ? "" : "s"}`}</button></div>
    </section>}
  </>;
}

function PriceHistory({ notify }) {
  const [items, setItems] = useState([]);
  const [loading, setLoading] = useState(true);
  const [page, setPage] = useState(0);
  const [total, setTotal] = useState(0);
  useEffect(() => {
    let alive = true;
    setLoading(true);
    supabase.from("price_history")
      .select("id, product_id, product_code, product_name, old_price, new_price, changed_by, changed_at", { count: "exact" })
      .order("changed_at", { ascending: false }).range(page * HISTORY_PAGE_SIZE, (page + 1) * HISTORY_PAGE_SIZE - 1)
      .then(({ data, error, count }) => {
        if (!alive) return;
        if (error) notify("error", `Price history could not be loaded: ${error.message}`);
        else {
          setItems(data || []);
          setTotal(count || 0);
        }
        setLoading(false);
      })
      .catch(error => {
        if (!alive) return;
        notify("error", `Price history could not be loaded: ${error.message || "Network request failed."}`);
        setLoading(false);
      });
    return () => { alive = false; };
  }, [notify, page]);
  const pages = Math.max(1, Math.ceil(total / HISTORY_PAGE_SIZE));
  return <section className="panel table-panel"><div className="panel-heading"><div><h2>Price change log</h2><p>{total.toLocaleString("en-IN")} price updates, recorded automatically by the database.</p></div></div>
    <div className="table-scroll"><table className="data-table"><thead><tr><th>Date and time</th><th>Product</th><th>Code / SKU</th><th>Product ID</th><th>Previous price</th><th>New price</th><th>Admin user ID</th></tr></thead>
      <tbody>{items.map(item => <tr key={item.id}><td>{dateText(item.changed_at)}</td><td>{item.product_name}</td><td>{item.product_code}</td><td className="uuid">{item.product_id}</td><td>{money(item.old_price)}</td><td className="price-cell">{money(item.new_price)}</td><td className="uuid">{item.changed_by}</td></tr>)}</tbody>
    </table></div>{loading && <p className="table-hint">Loading price history…</p>}{!loading && !total && <p className="empty-table">No price changes have been recorded yet.</p>}
    {total > HISTORY_PAGE_SIZE && <Pagination page={page + 1} pages={pages} total={total} onChange={value => setPage(value - 1)} />}
  </section>;
}

function SettingsPage({ user, onLogout }) {
  return <section className="panel settings-panel"><h2>Account settings</h2><p>Administrator accounts are provisioned in Supabase. Public self-registration is not available.</p>
    <dl><dt>Signed in as</dt><dd>{user.email}</dd><dt>Account ID</dt><dd className="uuid">{user.id}</dd><dt>Catalogue</dt><dd><a href="/" target="_blank" rel="noreferrer">Open public catalogue ↗</a></dd></dl>
    <button className="button button-danger" onClick={onLogout}>Sign out</button>
  </section>;
}

createRoot(document.getElementById("admin-root")).render(<App />);
