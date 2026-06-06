# staxxx-web

Marketing site for **staxxx**, the block-stacking iOS game. Built with Next.js (App Router) + TypeScript. Includes the App Store-required **Privacy Policy** and a **Terms of Service**.

## Pages
- `/` — landing page (hero, features, screenshots, App Store CTA)
- `/privacy` — Privacy Policy (required for App Store; "Data Not Collected")
- `/terms` — Terms of Service
- `/support` — Support page / FAQ (use as the App Store Support URL)

## Local development
```bash
npm install
npm run dev      # http://localhost:3000
npm run build    # production build
```

This site lives in the `website/` subfolder of the `rhiles1/stacks` repo.

## Deploy to Vercel
1. Go to https://vercel.com/new and **Import** the `rhiles1/stacks` repo.
2. Set **Root Directory** to `website` (Edit → choose the `website` folder). This is the key step for a subfolder project.
3. Framework preset auto-detects **Next.js** — leave the rest as defaults. Click **Deploy**.
4. (Optional) Add a custom domain (e.g. `staxxx.app`) under the project's **Domains** tab.

Or deploy from the CLI (run inside `website/`):
```bash
npm i -g vercel
cd website
vercel        # preview
vercel --prod # production
```

## Before you ship — update these placeholders
- **App Store link:** `components/AppStoreButton.tsx` → set `APP_STORE_URL` to your live App Store URL.
- **Domain:** `app/layout.tsx` → `SITE_URL` (used for Open Graph / metadata).
- **Contact email:** `support@staxxx.app` appears in `/privacy`, `/terms`, `/support`. Replace with your real address (and set up that mailbox or change the link).
- **Governing law:** `/terms` → replace `[Your State]`.

## App Store URLs to paste into App Store Connect
- **Privacy Policy URL:** `https://<your-domain>/privacy`
- **Support URL:** `https://<your-domain>/support`
