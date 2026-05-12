# BattCalc PWA — Setup Instructions

## Files
- `index.html` — Main app (all logic inline)
- `manifest.json` — PWA metadata (name, icon, theme)
- `sw.js` — Service worker (offline caching)
- `icon-192.png`, `icon-512.png` — App icons (referenced by the manifest)
- `make-icons.ps1` — Regenerates the two PNG icons (`powershell -ExecutionPolicy Bypass -File make-icons.ps1`)

## How to Host (3 Options)

### Option 1 — GitHub Pages (Free, Easiest)
1. Create a GitHub repo (e.g. `battcalc`)
2. Upload **all files in this folder** to the repo root (keep `index.html`, `manifest.json`, `sw.js`, both `icon-*.png`)
3. Go to Settings → Pages → Branch: main → Save
4. Your URL: `https://yourusername.github.io/battcalc`
5. Open on Android Chrome → Install banner appears automatically

### Option 2 — Your MUET/cPanel Hosting
1. Upload all files to any subdirectory via cPanel File Manager
   e.g. `/public_html/battcalc/`
2. Access at: `https://yourdomain.com/battcalc`
3. Must be HTTPS for PWA install to work

### Option 3 — Netlify Drop (30 seconds)
1. Go to https://app.netlify.com/drop
2. Drag this `BattCalcApp` folder onto the page
3. Get an instant HTTPS URL
4. Open on Android → install

> The service worker serves cached files, so after the first visit you only get
> updates the next time you open the app (HTML is fetched network-first; other
> assets refresh whenever `CACHE` in `sw.js` is bumped).

## Installing on Android (as a PWA)
1. Open the HTTPS URL in **Chrome** (Edge / Brave / Samsung Internet also work)
2. Either tap the **"Add BattCalc to Home Screen"** banner, or use **⋮ menu → Install app / Add to Home screen**
3. The icon lands on your home screen and launches **standalone** (no browser chrome), works **offline** after first load
4. **Long-press the icon** for shortcuts straight into the **Bank**, **Monitor**, or **Load** tab
5. Updates: just reopen the app while online — it picks up the latest version automatically

## Packaging as a real Android app (APK / Play Store)
The PWA above is enough for most uses. If you want an installable `.apk` / `.aab`
(e.g. to publish on the Play Store), wrap the hosted PWA in a **Trusted Web Activity**:

- **Easiest — [PWABuilder](https://www.pwabuilder.com):** paste your HTTPS URL → *Package for Stores* → *Android* → download the package. It generates the TWA project, signing key, and the `assetlinks.json` you must host.
- **CLI — [Bubblewrap](https://github.com/GoogleChromeLabs/bubblewrap):**
  ```
  npm i -g @bubblewrap/cli
  bubblewrap init --manifest https://yourdomain.com/battcalc/manifest.json
  bubblewrap build          # produces app-release-signed.apk + .aab
  ```
- **Digital Asset Links:** for the app to run without a browser address bar, host the generated `assetlinks.json` at `https://yourdomain.com/.well-known/assetlinks.json` (it must contain your APK signing key's SHA-256 fingerprint).
- Requires a JDK + Android SDK locally (Bubblewrap can download them on first run). The app stays a thin shell around the live site — update the site, the app updates.

> Optional: add a `screenshots` array (with `form_factor: "narrow"` entries) to `manifest.json`
> to unlock Chrome's richer install dialog on Android. Drop the PNGs in this folder and
> list them in `sw.js`'s `ASSETS` so they're cached too.

## Notes
- Works 100% offline after first visit (all calc is local JS)
- No server, no database, no backend needed
- Installable PWA: web manifest (with `id`, `scope`, app `shortcuts`), service worker with a
  `fetch` handler, 192/512 PNG + maskable icons, `theme_color` — meets Chrome's Android install criteria
- Deep links: `…/index.html#bank`, `#monitor`, `#load` open straight to that tab (used by the shortcuts)
- Edge-to-edge: uses `viewport-fit=cover` + `env(safe-area-inset-*)` so it sits correctly around notches / gesture bars
- Runtime estimates apply **Peukert's law** — usable capacity derates as the discharge
  current rises above the C20 (20-hour) rate. The Peukert exponent `k` is auto-set per
  chemistry (LiFePO4 ≈ 1.02, AGM/SLA ≈ 1.12, Gel ≈ 1.20) and is editable on the Bank tab
  to match your battery's datasheet. Discharging *slower* than C20 is not credited with
  bonus capacity (the factor is capped at 1.0 — conservative for planning).
- Tested on Chrome Android (primary target)
- Also works in desktop Chrome, Edge, Firefox
