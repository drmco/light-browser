# LIGHT Browser

LIGHT is a customizable browser for Android phones/tablets, Android TV / Google TV, and Windows.

## Supported release targets
- Android phones and tablets: APK
- Android TV / Google TV: TV-compatible APK
- Windows: EXE installer

iOS, macOS, and Linux are not release targets.

## Engineering direction
- Rust for shared browser and application logic.
- A platform-specific shell for Android/Android TV and Windows.
- Browser-engine integration is a gated engineering decision: Servo is the leading candidate, but it must pass compatibility, memory, Android, and Windows build tests before being treated as production-ready.
- Supabase is reserved for optional account and encrypted sync services. Secrets must never be embedded in client builds.
- Cloudflare is reserved for public website, update metadata, and download delivery. Native binaries are built by GitHub Actions, not Cloudflare.

## Product principles
- Local-first browsing. Account login is optional.
- Privacy by default; no browsing-history sale or ad injection.
- Highly configurable interface with importable/exportable themes and layouts.
- Extension/theme packages must be permissioned and validated before execution.
- Password data, if implemented, must use client-side encryption. Never store plaintext passwords.

## Build status
This repository has been initialized. No release APK, TV APK, or Windows installer is available yet. Builds will only be labelled ready after CI succeeds and platform testing is completed.

## Development
See `docs/architecture.md` for the initial technical boundaries and release gates.
