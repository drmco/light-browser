# LIGHT architecture and release gates

## Targets
- Android handset/tablet APK
- Android TV / Google TV APK with remote-friendly focus navigation
- Windows x64 installer

## Shared core
Rust owns browser-independent state and policy: profiles, tab metadata, bookmarks, history metadata, settings, layout definitions, theme validation, sync payload boundaries, and permission decisions.

## Platform shells
Each target owns lifecycle, input, storage integration, notifications, downloads, and operating-system permissions. TV is a distinct Android product flavor with focus-first navigation and no touch-only controls.

## Browser engine
LIGHT uses the platform-provided Chromium embedder rather than bundling a second Chromium runtime:
- Android and Android TV: Android System WebView (Chromium-based, updated by the device provider).
- Windows: Microsoft Edge WebView2 Runtime (Chromium-based).

This avoids shipping a full standalone browser engine inside the app and keeps the application package smaller. It does not make web pages memory-free: Chromium renderers, JavaScript, media, and page content still consume RAM. The browser shell must keep only one active page view for now, avoid creating hidden WebViews, release views when leaving a page, and later add lazy-loaded/suspended background tabs. Memory must be measured on real target devices before publishing any RAM claim. WebView is not the full Chrome desktop product and does not provide Chrome extensions automatically.

## Customization system
The core stores a versioned layout tree and theme tokens. Platform shells render only supported capabilities. Layouts are validated for duplicate IDs, invalid dimensions, unsupported components, and version compatibility before import. Themes are data, not arbitrary executable code.

## Account and sync boundary
Browsing must work without an account. Supabase may store encrypted sync records and account metadata. Client-side encryption is required for sensitive sync payloads. No service-role key or server secret may ship in an APK or EXE. Public tables require RLS and owner-scoped policies.

## Distribution
GitHub Actions builds native artifacts. Cloudflare may serve the website, signed update manifests, and downloads. Update packages must be verified before installation.

## Release gates
A target is releasable only after:
- reproducible CI build;
- unit and integration tests;
- signing and checksum generation;
- install/upgrade/uninstall checks;
- smoke tests on physical Android and Android TV devices, plus Windows;
- memory and crash testing;
- privacy and permission review.
