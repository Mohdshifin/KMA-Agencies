export function parseCsv(text) {
  const rows = [];
  let row = [];
  let cell = "";
  let quoted = false;

  for (let i = 0; i < text.length; i += 1) {
    const char = text[i];
    if (quoted) {
      if (char === '"' && text[i + 1] === '"') {
        cell += '"';
        i += 1;
      } else if (char === '"') {
        quoted = false;
      } else {
        cell += char;
      }
    } else if (char === '"' && cell.length === 0) {
      quoted = true;
    } else if (char === ",") {
      row.push(cell);
      cell = "";
    } else if (char === "\n" || char === "\r") {
      if (char === "\r" && text[i + 1] === "\n") i += 1;
      row.push(cell);
      if (row.some(value => value.trim() !== "")) rows.push(row);
      row = [];
      cell = "";
    } else {
      cell += char;
    }
  }
  if (quoted) throw new Error("The CSV contains an unclosed quoted field.");
  row.push(cell);
  if (row.some(value => value.trim() !== "")) rows.push(row);
  return rows;
}

export function quoteCsv(value) {
  const text = String(value ?? "");
  return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
}

export function preparePriceImport(csvText, products) {
  const rows = parseCsv(csvText);
  if (rows.length < 2) throw new Error("The CSV must contain a header and at least one product row.");
  const header = rows[0].map(value => value.trim().replace(/^\uFEFF/, "").toLowerCase());
  const codeColumn = header.findIndex(value => ["product_code", "product code", "sku", "code"].includes(value));
  const priceColumn = header.findIndex(value => value === "price" || value === "new_price");
  if (codeColumn < 0 || priceColumn < 0) {
    throw new Error("Required CSV columns were not found. Use the downloaded template with product_code and price columns.");
  }

  const byCode = new Map(products.map(product => [String(product.product_code).trim().toLowerCase(), product]));
  const seen = new Set();
  return rows.slice(1).map((values, index) => {
    const productCode = (values[codeColumn] || "").trim();
    const rawPrice = (values[priceColumn] || "").trim();
    const key = productCode.toLowerCase();
    const product = byCode.get(key);
    let reason = "";
    let newPrice = NaN;

    if (!productCode) reason = "Product code is required.";
    else if (!product) reason = "Unknown product code.";
    else if (seen.has(key)) reason = "Duplicate product code in this file.";
    else if (!/^-?(?:\d{1,10}(?:\.\d{1,2})?|\.\d{1,2})$/.test(rawPrice) || !Number.isFinite(Number(rawPrice))) reason = "Enter a valid price with at most two decimal places.";
    else if (Number(rawPrice) < 0) reason = "Price cannot be negative.";
    else newPrice = Number(rawPrice);
    if (key) seen.add(key);

    return {
      rowNumber: index + 2,
      productCode,
      product,
      currentPrice: product?.price ?? null,
      newPrice,
      reason,
      changed: !reason && Number(product.price) !== newPrice
    };
  });
}
