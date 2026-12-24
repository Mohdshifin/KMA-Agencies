# KMA Agencies catalogue and admin panel

The existing public product catalogue keeps its current HTML/CSS design and WhatsApp enquiry flow. When Supabase is configured, it reads active products from PostgreSQL and listens for live product changes. Without Supabase environment variables it continues to read the existing `products.json`, so the catalogue can still be previewed during setup.

The admin is a React + Vite application styled with Tailwind CSS. It builds to static files deployed as Cloudflare Worker assets; there is no custom backend server. Supabase provides PostgreSQL, authentication, and image storage.

## Existing product data and photos

The checked-in `products.json` contains 138 products and 38 existing image mappings. Apply the two SQL files in `supabase/migrations/` in numeric order:

1. `202612240001_admin_catalogue.sql` creates the tables, constraints, price-history trigger, RLS policies, Storage bucket, and public product realtime publication.
2. `202612240002_seed_existing_products.sql` imports all 138 existing names, prices, categories, featured flags, and mapped image paths. Products with no legacy SKU receive a stable `KMA-<old product id>` code (for example `KMA-STOOL-HONDA`), so CSV updates have a unique identifier.

The existing `images/` folder is deployed with the site, so migrated image paths continue to work without re-uploading. Admin-uploaded/replaced images are stored in Supabase Storage. The seed uses `ON CONFLICT DO NOTHING`; it will not duplicate products if run again.

## Local development

1. Install Node.js 20.19+ or 22.12+.
2. Install dependencies: `npm install`.
3. Copy `.env.example` to `.env` and set the Supabase project URL and **publishable/anon key**:

   ```dotenv
   VITE_SUPABASE_URL=https://YOUR-PROJECT.supabase.co
   VITE_SUPABASE_ANON_KEY=YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
   ```

4. Run `npm run dev`; Vite prints the local URL. `/` is the public catalogue and `/admin.html` is the admin login.
5. Run checks with `npm test` and build with `npm run build`.

Never put a Supabase service-role/secret key in `.env`, frontend code, or Cloudflare configuration. The anon/publishable key is intentionally public; RLS is the security boundary.

## Supabase setup

1. Create a Supabase project on the Free plan.
2. In the project SQL Editor, run `supabase/migrations/202612240001_admin_catalogue.sql`, then `supabase/migrations/202612240002_seed_existing_products.sql`.
   - The first migration creates a public `product-images` bucket (8 MB maximum upload, JPG/PNG/WebP). Images are publicly readable for the catalogue; only listed admins can upload, replace, or remove them.
   - The SQL also enables product-table changes for Supabase Realtime. If you manage database publication settings separately, ensure `public.products` remains in `supabase_realtime`.
3. In **Authentication → Settings**, disable public sign-ups. There is deliberately no registration form in this site.
4. In **Authentication → Users**, invite the administrator's email address. After the user is created, copy its UUID and run this in the SQL Editor:

   ```sql
   insert into public.admin_users (user_id)
   values ('AUTH_USER_UUID')
   on conflict (user_id) do nothing;
   ```

   Only users inserted into `admin_users` can manage products. Keep the SQL Editor/project owner credentials private. To add another administrator, invite that person and insert their Auth user UUID the same way.
5. Set local `.env` variables as shown above. The public site and admin use only the anon/publishable key; database policies enforce access.

### Security model

- Visitors (including signed-in non-admin users) can select **active** products only.
- Admin membership is provisioned outside the public app; RLS controls all product mutations and private admin/history reads.
- Price changes are recorded by a database trigger. The authenticated frontend has no insert/update/delete permission on `price_history`.
- Bulk price import calls a single transactional database function. It validates identifiers/prices and changes only prices, so partial imports, duplicate products, or changes to product names/images are avoided.
- Product prices must be non-negative and have at most two decimal places. Product codes are unique without regard to letter case.
- Product image URLs are public because catalogue visitors need to display them; upload/delete remains admin-only.

## Admin features

Open `/admin.html` and sign in with the invited admin account:

- Dashboard counts, recently updated products, product search, status filters, and pagination.
- Add/edit/delete products, including status, SKU, category, brand, description, price, featured flag, and images.
- Price management table with inline edits. A saved price is reflected on the public catalogue through Supabase Realtime without a source edit or redeployment.
- CSV download and preview. Keep the `product_code` and `price` columns; edit only prices. Invalid/unknown SKUs, duplicate rows, negative prices, and malformed prices are reported and the import is not applied until the complete preview is valid. Cancel is available before applying.
- Paginated price history showing every recorded timestamp, old/new price, product, and admin user ID.

Product images can be JPG/JPEG, PNG, or WebP up to 8 MB. The browser resizes large images to at most 1600 px and converts them to WebP before upload. Old Storage images are removed after a successful replacement/deletion; if cleanup fails, the UI reports the warning.

## Cloudflare deployment

The repository is configured for the Cloudflare **Workers Builds** flow shown in the project settings, with a fixed `npx wrangler deploy` command. `wrangler.jsonc` declares `./dist` as a static-assets directory, so Wrangler deploys the Vite output instead of looking for a Worker script.

1. Connect the repository in **Cloudflare Dashboard → Workers & Pages**. Use the existing project name `kma-agencies` (or update `name` in `wrangler.jsonc` to match the actual Worker name).
2. Configure:
   - Build command: `npm run build`
   - Root directory: `/` (repository root)
   - Deploy command: `npx wrangler deploy`
3. In Workers Builds **Environment variables**, add `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY` for production and preview builds. Vite embeds `VITE_*` values during the build; Wrangler runtime `vars` do not supply build-time values to this static frontend. These are public frontend settings. Do not add the service-role key.
4. Deploy. Visit the Worker URL and `/admin.html`. If the environment values change, trigger a new build because Vite embeds `VITE_*` values in the static bundle.
5. Configure the Supabase Auth site's URL configuration with the deployed Worker URL and any local development URL used for sign-in redirects.

The checked-in Wrangler `vars` set the Supabase project URL for the default environment; `env.preview.vars` provides the preview-environment value when deployed with the `preview` Wrangler environment. Supabase Auth/Database/Storage are accessed directly by the browser, so there is no continuously running backend or VPS.

## Free-tier limits

Free quotas and terms can change; check the provider pages before launch:

- **Supabase Free:** currently includes 500 MB database, 1 GB file storage, 5 GB egress and 5 GB cached egress, and 50,000 monthly active users. Free projects may be paused after one week of inactivity. The old local images remain Cloudflare Pages files and do not consume Supabase Storage until uploaded/replaced there. New admin image uploads consume the 1 GB storage quota.
- **Cloudflare Workers Free:** static assets are deployed from `dist`; Worker runtime limits and build quotas depend on your Cloudflare plan. Check the current [Workers pricing](https://developers.cloudflare.com/workers/platform/pricing/) and [Workers Builds limits](https://developers.cloudflare.com/workers/ci-cd/builds/limits/) before launch.
- This setup uses no paid API. If product images/traffic/database usage exceed free quotas, the provider may require cleanup, reduced usage, or a paid plan.

Current limits: [Supabase pricing](https://supabase.com/pricing) · [Cloudflare Workers pricing](https://developers.cloudflare.com/workers/platform/pricing/).

## Existing catalogue settings

The WhatsApp contact number and optional contact details remain in the `CONFIG` object at the top of `script.js`:

```js
whatsappNumber: "918078210420",
currencySymbol: "₹",
phoneDisplay: "",
email: "",
address: ""
```

`products.json` and `images/` are retained as the offline/fallback catalogue and as the source for the initial migration. After Supabase is configured, manage live products and prices from the admin panel rather than editing the JSON.
