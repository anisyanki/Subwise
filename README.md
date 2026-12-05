# Subwise

Subscription and recurring payment manager. Local-first, offline, no bank credentials. Android (Flutter).

- Track subscriptions with custom icons, colors, cycles (weekly / monthly / yearly / every N days)
- Service directory (Netflix, Spotify, Shahid, iCloud, ...) for one-tap setup
- Separate renewal and trial-expiry reminders (local notifications, exact-alarm aware with inexact fallback)
- Monthly and yearly totals per currency (no conversion)
- Subscription calendar, price-change history, payment-method labels
- Household sharing with per-person share
- Duplicate detection and annual-vs-monthly savings estimate
- CSV import / export
- English, Arabic, French UI

Privacy: everything stays on the device. No accounts, no analytics, no ads. Subwise never cancels services on the user's behalf.

Build: GitHub Actions (`build-apk` workflow) regenerates Android scaffolding with `flutter create`, overlays `android-custom/`, runs analyze + tests, and builds a debug arm64 APK.
