# LIGHT Browser

LIGHT is a customizable Android browser for phones and tablets.

## Current build target
- Android phones and tablets: release APK
- Android TV, Windows, iOS, macOS and Linux: not currently shipped

## Current implementation
- Android System WebView (Chromium-based) for page rendering. LIGHT does not bundle a separate Chromium engine.
- Local bookmarks and browsing history.
- Custom home widgets and local notes.
- Desktop-site mode.
- Stock, still-image, animated and muted looping video wallpapers.
- Theme controls for accent colour, HEX input, opacity and font selection.
- Experimental LIGHT JavaScript content scripts with per-domain approval and enable/disable controls.

## Not implemented / not to be represented as available
- LIGHT's own web search index/crawler. Search queries are not redirected to another provider.
- Chrome .crx or Firefox .xpi extension compatibility. The JavaScript content-script feature is not a full browser extension runtime.
- A complete download manager.
- Cloud accounts, Supabase login or cross-device sync.
- Windows installer, Android TV release, iOS, macOS or Linux builds.

## Privacy and security
- Bookmarks, history, notes and preferences are stored locally on the device.
- Browsing history is not uploaded by the current app.
- Imported JavaScript runs in the context of its approved HTTPS website and can interact with that page. Only install scripts from sources you trust. Disabling a script stops future injection; remove scripts you do not need.
- Do not store passwords or secrets in notes or imported scripts.

## Build
The Android APK is built by GitHub Actions. A successful CI build verifies compilation and static analysis; it does not replace testing on a physical Android device.

