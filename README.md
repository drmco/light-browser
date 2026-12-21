# LIGHT Browser

LIGHT is a customizable Android browser for phones and tablets, built with Flutter and Android System WebView (Chromium-based).

## Current Android release scope

- Android phones and tablets.
- APK builds for ARM and ARM64 through GitHub Actions.
- Android TV, Windows, iOS, macOS and Linux are not included in this release.

## Implemented

- Chromium-based page rendering using the Android System WebView supplied by the device.
- Address navigation with HTTP/HTTPS validation. Search text is not silently sent to an unrelated provider.
- Local bookmarks and browsing history.
- Lightweight multi-tab browsing with separate URLs per tab. Switching tabs recreates the WebView at its last URL; the per-tab back/forward stack is not retained.
- Android DownloadManager integration: downloads are saved to the device's public Downloads folder and Android shows download notifications.
- Download list inside LIGHT, with open and remove actions.
- Clear browsing data control for local history, WebView cache and website cookies. Bookmarks and notes are retained.
- Custom home widgets, local notes and desktop-site mode.
- Stock, still-image, animated and muted looping video wallpapers.
- Theme controls for accent colour, HEX input, opacity and font selection.
- Supabase email/password accounts and per-user cloud backup/restore for bookmarks, appearance, widgets and custom widgets. Cloud sync uses a dedicated RLS-protected row per authenticated user; history, downloads and imported scripts remain local.
- Experimental JavaScript content scripts with per-domain approval and enable/disable controls.
- In-app privacy policy and terms information pages.

## Known limitations — not a full feature-complete browser yet

- LIGHT's own search crawler, index and ranking service are not connected. Search queries show an honest unavailable message instead of being silently redirected.
- Chrome .crx and Firefox .xpi extension compatibility is not implemented. The JavaScript content-script feature is limited and is not a full extension runtime.
- Downloads requiring website login/session cookies may not work through Android DownloadManager. Some blob-based downloads and sites with custom download flows may also be unsupported.
- Cloud sync currently covers bookmarks and appearance/widget configuration only; browsing history, downloads and imported scripts are intentionally not uploaded.
- Tab switching restores each tab's last URL, but does not retain each tab's in-page back/forward history or full session state.
- Drag-to-rearrange/resize panels and a complete layout editor are not implemented.
- There is no password manager.
- There is no Windows installer or Android TV release.
- Device-level testing is still required before a public production release.

## Privacy and security

- Bookmarks, history, notes, settings and download records are stored locally by the app.
- Downloaded files are stored in Android's public Downloads folder.
- Browsing history is not uploaded by the current app.
- Websites you visit receive the network and browser information required to serve their content.
- Imported JavaScript runs in the context of its approved HTTPS website and can interact with that page. Only install scripts you trust.
- TLS certificate errors are rejected; LIGHT does not bypass invalid HTTPS certificates.
- Read `docs/privacy-policy.md` and `docs/terms-of-use.md`. These are product disclosures, not legal advice; the operator must add a real support contact and review them before distribution.

## Build and verification

GitHub Actions builds the Android release APK. A successful CI build verifies compilation and static analysis, not real-world compatibility on every device. Test browsing, downloads, cookie clearing, bookmarks, history, rotation, keyboard behaviour, and common websites on physical Android devices before publishing.

## Build locally

With Flutter stable and Android SDK installed:

```sh
flutter pub get
flutter analyze lib
flutter build apk --release --target-platform android-arm,android-arm64
```
