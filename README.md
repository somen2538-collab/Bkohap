# Chief Pi — Digital Gift Cards

A digital gift-card storefront with a static access-key screen, animated ocean hero, and product catalog. Built with HTML, CSS, and JavaScript for GitHub Pages.

![Chief Pi](assets/logo.svg)

## Features

- Responsive storefront (desktop + mobile)
- Search across titles, brands, categories and descriptions
- Category chips (Gaming, Streaming, Shopping, Food, Travel)
- Sorting: newest, price low → high, price high → low
- Promotional banner slider with auto-rotate
- Product cards with brand gradients, prices and stock badges
- Product detail modal with region, delivery, ID and price
- “Buy on Telegram” button and “Copy order details”
- Catalog data stored in Supabase, with `products.json` fallback
- Banner data stored in Supabase, with `banners.json` fallback
- Admin page with Supabase sign-in, plus local-only mode

## Project structure

- `login.html`, `keygate.js`, `keygate-config.js` — static key-entry screen
- `site-guard.js` — client-side page gate
- `index.html`, `app.js` — storefront
- `products.json`, `banners.json` — fallback catalog and banners
- `supabase-config.js` — project URL and publishable key
- `supabase/schema.sql` — tables, RLS policies and admin allow-list
- `admin.html` — catalog and banner manager (cloud or local)
- `profile.html`, `profile.js` — access status and exit button
- `tools/key-hash.html` — creates key hashes in your browser
- `assets/` — logo and artwork

## Run locally

The catalog is loaded with `fetch`, so use a local web server (not `file://`):

```bash
python3 -m http.server 8765
```

Open <http://localhost:8765>. The browser key check requires HTTPS for the Web Crypto API; it works on the published HTTPS site.

## Deploy with GitHub Pages

1. Push this folder to a GitHub repository.
2. Open **Settings → Pages**.
3. Under **Build and deployment**, choose **Deploy from a branch**.
4. Select `main` and `/ (root)`, then save.
5. Optionally add a custom domain. Drop a `CNAME` file containing the domain
   in the repository root, then point its DNS at GitHub Pages.

All internal links are relative, so the site works both at a domain root and
under a project subpath such as `https://user.github.io/repo/`.

## Customize

### Supabase setup

The site is already pointed at a live project in `supabase-config.js`, and the schema below is already applied there. To use a different project, edit `supabase-config.js` and run this once:

1. Open the project’s **SQL Editor** and run [`supabase/schema.sql`](supabase/schema.sql). This creates `products`, `banners`, `admins`, RLS policies and update triggers.
2. Go to **Authentication → Users → Add user**, create the admin email/password, and enable **Auto Confirm User**.
3. Back in **SQL Editor**, run this with your email:

   ```sql
   insert into public.admins (user_id)
   select id from auth.users where email = 'you@example.com'
   on conflict do nothing;
   ```

4. In **Authentication → Providers → Email**, turn off **Allow new users to sign up** so nobody else can create an account.
5. Open `/admin.html`, click **Sign in to cloud**, and use the admin email/password.
6. Click **Push local catalog** once to copy `products.json` and `banners.json` into Supabase.

After that the storefront reads live from Supabase. If the tables are missing or the network fails, it falls back to the JSON files.

The **anon/publishable key** in `supabase-config.js` is safe to expose. Never put the `service_role` key in this repo.

### Admin page

Open `admin.html` from the published site (for example, `/admin.html`) or through your local server. It has two tabs:

- **Catalog** — add, edit and delete gift-card items.
- **Slider banners** — add, edit, reorder and delete homepage banners.

**Cloud mode:** after signing in, every change is written to Supabase immediately. The cloud bar shows the signed-in admin.

**Local mode:** when signed out, changes stay in the browser’s `localStorage`. Use **Export products.json** / **Export banners.json** to commit them, or sign in and click **Push local catalog** to copy them up.

The admin page is not linked from the storefront. Writes are restricted by RLS to users listed in `public.admins`.

### Products

In cloud mode, edit products in `admin.html`. The fallback `products.json` uses this shape:

```json
{
  "id": "steam-50",
  "title": "Steam Wallet $50",
  "brand": "Steam",
  "mark": "STEAM",
  "category": "Gaming",
  "price": 48.5,
  "originalPrice": 50,
  "currency": "USD",
  "gradient": ["#1b2838", "#2a475e"],
  "description": "Top up your Steam wallet…",
  "region": "Global",
  "delivery": "Instant",
  "stock": "in",
  "featured": true,
  "createdAt": "2026-11-20"
}
```

- `stock`: `in`, `limited`, or `out`
- `featured`: shows a “Popular” badge
- `mark`: short label shown on the card artwork

### Telegram and support

Open `app.js` and change:

```js
const CONFIG = {
  telegram: "ChiefPiSupport",
  email: "support@chiefpi.example",
  currency: "USD",
};
```

Replace `ChiefPiSupport` with your Telegram username (without `@`).

### Static access key page

The visitor page asks for a key in `XXXX-XXXX-XXXX-XXXX-XX` format. **Get Key** opens the Chief Pi Telegram support link. To allow keys, generate each key's SHA-256 hash with [`tools/key-hash.html`](tools/key-hash.html), then add its hash string to `window.CHIEF_PI_ACCESS_KEY_HASHES` in `keygate-config.js`:

```js
window.CHIEF_PI_ACCESS_KEY_HASHES = [
  'paste-the-64-character-hash-here',
];
```

The plain keys are not stored in the repository.

This is a static, client-side gate. The hashes and page code are public, and visitors can bypass the check with browser tools; it cannot securely protect private content without a server. At least one hash must be listed, otherwise every visitor is redirected to `login.html` and told that key access is not set up. The profile page remains in place and its Exit button clears this browser's access state.

### Colors

The palette is defined at the top of `styles.css`:

```css
:root {
  --green: #0e9f6e;
  --green-dark: #064e3b;
  --bg: #f8f9fb;
  --text: #111827;
  --muted: #6b7280;
}
```

## Product catalog

The storefront reads its catalog and slider from Supabase. If Supabase is unavailable or the tables are missing, it falls back to `products.json` and `banners.json`. Use `admin.html` to edit the live catalog, or edit the JSON files as a fallback. This repository does not include a checkout or payment processor.

## Disclaimer

Gift card names and logos belong to their respective owners. Chief Pi is an independent reseller storefront and is not affiliated with Steam, PlayStation, Xbox, Nintendo, Netflix, Spotify, Amazon, Apple, Google, Razer, Starbucks, eBay, Uber or Airbnb.
