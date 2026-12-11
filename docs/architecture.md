# LIGHT architecture and release gates

## Targets
- Android handset/tablet APK
- Android TV / Google TV APK with remote-friendly focus navigation
- Windows x64 installer

## Shared core
Rust owns browser-independent state and policy: profiles, tab metadata, bookmarks, history metadata, settings, layout definitions, theme validation, sync payload boundaries, and permission decisions.

## Platform shells
Each target owns lifecycle, input, storage integration, notifications, downloads, and operating-system permissions. TV is a distinct Android product flavor with focus-first navigation and no touch-only controls.

## Browser engine gate
Servo is the candidate engine, not an assumed capability. Before committing to it, a proof-of-integration must establish:
1. Android arm64 build and render a real page.
2. Windows x64 build and render a real page.
3. Navigation, cookies, storage, downloads, media, permissions, and accessibility behavior.
4. Measured idle and multi-tab memory on the target tablet and a Windows machine.
5. Extension API compatibility limits documented honestly.

If Servo cannot meet the required web compatibility or platform integration, the engine decision must be revisited rather than hiding the gap behind mock UI.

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
