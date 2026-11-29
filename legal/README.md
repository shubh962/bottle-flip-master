# Legal pages (hosting + checklist)

1. Open every `.html` file and replace the yellow `{{PLACEHOLDERS}}` (company, address, email, dates, country, analytics option).
2. Host the folder as static files, e.g. **GitHub Pages**, Netlify, Cloudflare Pages or your own site (must be a public https URL, not a PDF, not behind login).
3. Put the Privacy Policy URL in **Play Console → App content → Privacy policy**.
4. Set `const LEGAL=` in `bottle-flip.html` and `legalBase` in `bottle_flip_flutter/lib/config.dart` to the folder URL (ending with `/`).
5. Publish `app-ads.txt` at the root of your developer website and add the website in Play Console.
6. Re-read the texts whenever you add a service (Firebase, a server, login, new ad network) and update them.

These documents are templates written for how the app currently works. They are not legal advice — have a qualified lawyer review them for your jurisdiction.
