# Crelo website

Public marketing + legal site for **Crelo** (creators ↔ brands).  
**Separate from the iOS app repo.** Host this on GitHub Pages (or any static host) and paste the Privacy / Support URLs into App Store Connect and Google Play Console.

## Honest legal note (read this)

No website, Terms of Service, or Privacy Policy can guarantee that “nothing will affect your company or you as an individual.” Laws vary, and some claims cannot be waived. These pages:

- Match what Crelo actually does today (including that Crelo is **not** a party to creator–brand deals and does **not** process payments)
- Include strong **as-is**, **limitation of liability**, and **indemnity** language
- Urge you to operate through a **company (e.g. LLC)** and to get **counsel + insurance**

**Have a lawyer review before you treat these as final.** Filling placeholders does not equal legal protection.

## Quick start

1. Edit `config/operator.yml` — replace every `REPLACE_…` value:
   - Legal entity name (prefer an LLC, not only your personal name)
   - Address
   - Monitored support email
   - Governing law
   - Public site URL (after Pages is on)
2. Generate legal HTML:
   ```bash
   cd "/Users/uthej/Desktop/Codebase folder/crelo-web"
   ruby scripts/generate.rb
   ```
3. Open `index.html` in a browser to preview locally.

## GitHub Pages (accepted by Apple & Google Play)

Both stores accept a normal public **https** page, including GitHub Pages.

1. Create a GitHub repo (e.g. `crelo-web`) and push this folder.
2. GitHub → **Settings → Pages**:
   - Source: **Deploy from a branch**
   - Branch: `main` / `/ (root)`
3. After it builds, your URLs look like:
   - `https://YOURUSER.github.io/crelo-web/`
   - `https://YOURUSER.github.io/crelo-web/legal/privacy.html`
   - `https://YOURUSER.github.io/crelo-web/legal/terms.html`
   - `https://YOURUSER.github.io/crelo-web/legal/support.html`
4. Put that base URL into `public_base_url` in `config/operator.yml` and re-run `ruby scripts/generate.rb`.
5. In **App Store Connect** and **Google Play Console**, set:
   - Privacy Policy → `…/legal/privacy.html`
   - Support (Apple) → `…/legal/support.html`

## App Store / Play checklist

| Store field | File |
|---|---|
| Privacy Policy URL | `legal/privacy.html` |
| Terms (optional but recommended) | `legal/terms.html` |
| Support URL | `legal/support.html` |

Also keep reading the monitored `support_email` and in-app reports.

## Folder layout

```
crelo-web/
  index.html              Marketing home
  assets/css/site.css
  config/operator.yml     Your company / contact details
  legal/*.html            Generated legal pages
  scripts/generate.rb     Regenerates legal HTML
```

## Sync with the iOS app later

When the public URLs are live, copy the same operator details into the iOS repo’s `scripts/legal_operator.rb` and run `ruby scripts/generate_legal.rb` there so in-app legal text matches the website.
