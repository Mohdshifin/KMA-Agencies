# KMA Agencies – Product Catalogue

A free, static product catalogue (HTML + CSS + JavaScript). No server, database or paid service needed.

## Files

| File | Purpose |
|---|---|
| `index.html`, `style.css`, `script.js` | The website |
| `products.json` | **All product data** (138 products) |
| `images/` | Product photos, plus `logo.png` and `placeholder.png` |
| `assets/favicon.png` | Browser tab icon |
| `update_images.py` | Optional helper that links photos to products |

## 1. First: set your WhatsApp number and contact details

Open `script.js`. The settings are at the very top:

```js
whatsappNumber: "91XXXXXXXXXX",   // replace with your number: country code + number, digits only
currencySymbol: "₹",
phoneDisplay: "", email: "", address: ""   // optional; shown in the Contact section if filled
```

Example: for 98765 43210 in India use `"919876543210"`. Until you do this, WhatsApp buttons will not reach you.

## 2. Managing products (`products.json`)

Each product looks like this:

```json
{
  "id": "stool-honda",
  "name": "STOOL HONDA",
  "price": 434,
  "code": "",
  "category": "Stools",
  "brand": "",
  "description": "",
  "image": "",
  "featured": false
}
```

- **Edit a price or name:** change `"price"` (numbers only, no symbol, e.g. `434` or `434.50`) or `"name"`.
- **Add a product:** copy one whole `{ ... }` block, paste it after another block (put a comma between blocks), and change the values. Give it a unique `id` (lowercase letters, numbers and hyphens).
- **Delete a product:** remove its whole `{ ... }` block (and make sure no comma is left after the last block).
- **Categories:** type the same `"category"` text on products that belong together. New categories appear automatically as filter buttons.
- **Featured products:** set `"featured": true` to show a product in the Featured section.
- Blank fields (`""`) are simply hidden on the website.

Tip: after editing, paste the file into https://jsonlint.com to check for typing mistakes. A missing comma or quote will stop the products from loading.

## 3. Product images

1. Put photos in the `images/` folder. JPG, JPEG, PNG and WebP all work.
2. Name each photo after the product `id`, e.g. `stool-honda.jpg`. Square photos around 600×600 pixels and under 150 KB give the fastest loading.
3. Link the photo to the product, either:
   - **Manually:** set `"image": "stool-honda.jpg"` in `products.json`, or
   - **Automatically:** run `python update_images.py` in the project folder (needs Python); it fills in every matching image.

Products with no photo show `images/placeholder.png`. No internet product pictures are used.

## 4. Preview on your computer

Browsers block `products.json` when you double-click `index.html`. Instead, open a terminal in the project folder and run:

```
python -m http.server 8000
```

Then visit http://localhost:8000. (Not needed once published.)

## 5. Publish free on GitHub Pages

1. Create a free account at https://github.com.
2. Click **+ → New repository**. Name it, for example, `kma-agencies`. Choose **Public** and click **Create repository**.
3. On the new repository page click **uploading an existing file**. Drag in **everything inside the project folder** (`index.html`, `style.css`, `script.js`, `products.json`, `README.md`, and the `images` and `assets` folders). Click **Commit changes**.
4. Go to **Settings → Pages**. Under **Build and deployment**, set **Source: Deploy from a branch**, **Branch: main**, folder **/ (root)**, then **Save**.
5. Wait 1 to 2 minutes and refresh. Your free URL appears at the top: `https://YOUR-USERNAME.github.io/kma-agencies/`.

### Updating the live site

1. Open your repository, click the file (e.g. `products.json`), then the pencil (✎) icon to edit prices directly in the browser.
2. Click **Commit changes**. The site updates in about a minute.
3. For new photos: open the `images` folder, click **Add file → Upload files**, drop them in, and commit. Then set each `"image"` name in `products.json`.

If you do not see a change, refresh with Ctrl+F5.

## 6. Data notes (please review)

- Your list had **no product codes, brands or descriptions**, so these are blank.
- Prices are exactly as in your list (whole numbers). No currency symbol was given; `₹` is added on screen and can be changed in `script.js`.
- **Categories were derived from the first word of each product name** (e.g. "STOOL" → Stools). Edit freely.
- Product names are kept exactly as supplied, including likely spelling variations (e.g. "AGRICUTURAL", "DOPHIN", "SAMRT", "SHOWEL", "HYDROPHONIC", "LILLY").
- Six products are marked **featured** as an initial pick. Change them as you like.
