# Changelog

## Unreleased

## 1.11.2 - 2026-12-06

### Added

- Embedded GitHub release update information and a companion `.zsync` file for Linux AppImage updates with tools such as AppImageUpdate.

### Fixed

- Kept the native title bar compact on Linux Wayland after the GTK upgrade.

### Improved

- Updated Tauri to 2.13, the direct Windows bindings to 0.101, and other dependencies. Building from source now requires Rust 1.92 or newer.
- Documented installation with `deb-get` on Debian and Ubuntu.

## 1.11.1 - 2026-11-21

### Fixed

- Fixed Linux AppImage directory permissions and lowered the build baseline to Ubuntu 22.04. AppImage download names now omit `_linux_`.

## 1.11.0 - 2026-11-20

### Added

- Bookmarks grouped under Categories, Twitch channels, Kick and YouTube, with counts and Back/Forward restoration of open groups.
- **Claude** and **GitHub** color themes with dark and light variants.

### Improved

- Updated Tauri to 2.12.7, wry to 0.57.3 and other locked Rust and npm dependencies.

## 1.10.0 - 2026-11-11

### Added

- **Live channels** submenu in the tray/menu bar that lists up to 25 followed live Twitch channels from the latest complete monitor check and starts playback like **Watch**.
- Optional **Open Watching when starting a stream** playback setting; it stays on by default.

### Improved

- Strengthened test-suite contracts and removed duplicate checks.
- Updated wry to 0.57.2, webbrowser to 1.2.7, uuid to 1.29.2 and other locked Rust and npm dependencies.

## 1.9.0 - 2026-11-07

### Added

- Optional **Twitch codecs** playback setting that also requests HEVC (H.265) and/or AV1 from Twitch; H.264 is always requested and the default is unchanged.

### Improved

- Updated Vite to 8.3.6, jsdom to 31.0.0 and other locked npm dependencies.

## 1.8.0 - 2026-11-07

### Added

- Optional **Show stream details in mpv title** playback setting that shows the broadcaster, category and stream title in mpv for Twitch playback.

### Improved

- Documented why Twitch playback can show ad breaks and lower Source quality than the Twitch website.
- Updated webbrowser to 1.2.6, uuid to 1.29.1, Vitest to 5.1.0, @vitejs/plugin-react to 6.2.1 and other locked Rust and npm dependencies.

## 1.7.1 - 2026-11-03

### Fixed

- Streamlink detection and playback from the Linux AppImage with a host Python Streamlink; Streamlink and the player no longer inherit the AppImage launcher's bundle environment.

### Improved

- Updated tauri-plugin-single-instance to 2.5.5, tao to 0.37.2, wry to 0.57.1, uuid to 1.29.0, webbrowser to 1.2.5 and other locked Rust and npm dependencies.

## 1.7.0 - 2026-10-24

### Added

- Local bookmarks for Kick and YouTube locators from Open channel, with explicit Play, browser chat and Remove actions, and Bookmarks access while signed out of Twitch.

## 1.6.0 - 2026-10-22

### Added

- Best-effort YouTube live playback from a video ID, `@handle` or `UC…` channel ID, including while signed out of Twitch, with explicit browser chat for video IDs.

### Improved

- Updated Tauri to 2.12.5, Tokio to 1.54.1, rustls-webpki to 0.103.16, React to 19.3.1, Vite to 8.3.5, Vitest to 5.0.5 and CI tooling.

## 1.5.5 - 2026-10-15

### Improved

- Updated Tauri to 2.12.4, the single-instance plugin to 2.5.4, zbus to 5.19.0, hyper to 1.12.0, rustls to 0.23.46 and other locked Rust dependencies.
- Raised the minimum supported Rust version to 1.90, as required by Tauri 2.12.

## 1.5.4 - 2026-10-14

### Improved

- Replaced the colored tray icon with a monochrome status-area glyph that follows the macOS menu bar and Windows taskbar appearance and stays outlined on Linux panels.
- Updated Tauri to 2.12.3, the single-instance plugin to 2.5.3, tokio to 1.53.3, keyring-core to 1.0.1, Vitest to 5.0.4 and CI tooling.

## 1.5.3 - 2026-10-09

### Improved

- Updated Tauri to 2.12.2, objc2 to 0.6.5, zeroize to 1.9.1 and tokio-util to 0.7.20.
- Updated Vite to 8.3.4, the React Vite plugin to 6.1.2 and CI tooling.
- Consolidated release notes and added candidate tag commands to release workflow summaries.

## 1.5.2 - 2026-10-04

### Fixed

- Prevented clipped text in native dropdowns while preserving consistent control heights.

### Improved

- Updated the jsdom test dependency to 30.1.2.

## 1.5.1 - 2026-10-04

### Fixed

- Standardized single-line button, input and select heights across browsing, settings and playback while allowing long button labels to wrap.

### Improved

- Updated Tokio to 1.53.2.

## 1.5.0 - 2026-10-03

### Added

- Exact Kick live-channel playback and explicit browser chat, including while signed out of Twitch.
- Service labels in Watching, with independent Stop/Restart controls for Twitch and Kick sessions.

### Improved

- Kick reuses global/player-profile settings and quality policies, with its own low-latency option and no automatic chat.
- Updated UUID, libc and the Rust toolchain action.

## 1.1.0 - 2026-10-01

### Added

- Eight bundled color themes and a validated custom color palette, alongside the existing System/Light/Dark modes.
- A GitHub Pages homepage with installation and project information.

### Improved

- Settings schema 9 preserves existing preferences while adding theme palette selection.
- Updated native credential-store backends, Windows bindings, Tauri and single-instance integration.

### Fixed

- Corrected the German following hint.

## 1.0.0 - 2026-09-25

### Added

- Bundled English, German, Spanish and French interface catalogs, with a saved System or explicit language choice and English fallback.
- Localized native tray, notification and macOS About text, plus accessible interface messages, counts and dates.
- Open channel and Bookmarks shortcut actions, with platform defaults and migration of existing custom shortcut maps.

### Improved

- Switching interface languages updates visible feedback and errors without reopening the affected view.
- Settings schema 8 preserves existing preferences while adding the interface language choice.

### Fixed

- Twitch discovery ignores unused stream metadata that could otherwise reject an otherwise usable response.

## 0.5.0 - 2026-09-23

### Added

- Twitch Teams browsing with direct access to member channels and the existing Watch flow.
- Local channel and category bookmarks, plus hide lists for passive discovery; direct navigation and other browsing views remain reachable.
- Configurable application-local shortcuts with conflict detection, unassign and reset controls.
- Strict `stream-gui-rs://` navigation links for Show, channels, categories and teams, without automatic playback.
- Settings schema 7 migration with safe defaults for the new discovery lists and shortcuts.

### Improved

- Home, Back and Forward navigation retains bounded search, scroll and focus state.
- Installed links activate the existing application instance on Linux and Windows and use bundle activation on macOS.

## 0.4.0 - 2026-09-22

### Added

- Manual update checks against the official GitHub release source, with safe release-page opening and no automatic downloads or installation.
- External Chatterino chat with native discovery, an explicit executable override and Linux support for the official Flatpak; browser chat remains available.
- Up to 16 reusable player profiles with optional quality and low-latency preferences. Running streams keep their settings; Restart applies the selected profile.
- Settings schema 6 migration preserves existing preferences and starts with browser chat and no selected profile.

### Improved

- Update checks announce progress immediately and retain clear failure/retry states.
- Player-profile editing supports keyboard save and focus restoration, including profiles whose player is temporarily unavailable.
- Chatterino capacity errors explain how to continue; independent chat windows remain open after playback stops or Stream GUI RS quits.
- Coordinated settings saves preserve profile changes when requests overlap or Settings is reopened.

## 0.3.0 - 2026-09-20

### Added

- Language filtering for Live and category streams, with saved defaults and Back navigation.
- Direct channel lookup by exact Twitch login, including offline channels.
- Optional low-latency Twitch playback, globally or per channel.
- Application text sizes of 100%, 125% and 150%.
- Previewable support reports with anonymous, allowlisted troubleshooting information.
- About access from the main interface and tray/status menu on every platform, with consistent version, build commit and repository link.

### Improved

- Keyboard focus restoration, wrapping at larger text sizes, and accessible live/offline/unknown channel descriptions.

### Fixed

- Long channel lists scroll within the results pane, keeping the header, navigation and About footer visible without a second page scrollbar.
- The native macOS About panel presents a labeled, underlined repository link.
- Saved preferences stay consistent when Settings closes/reopens or language, global and channel saves overlap; deliberate unsaved edits are retained.
- Tray and notification navigation reveal their destination when a modal dialog was open.

## 0.2.0 - 2026-09-20

### Added

- Optional background monitoring of followed Twitch channels, with native live notifications and click-to-channel navigation.
- Tray/menu-bar controls, Pause/Resume monitoring, and opt-in close-to-background while playback continues.
- Per-channel notification preferences, preserving existing playback, chat and theme settings on upgrade.
- Build commit information in diagnostics and the native macOS About panel, with a clickable repository link.

### Improved

- Quiet startup and recovery after sleep or network interruptions, with notification deduplication and priority for foreground browsing.

### Fixed

- Windows notifications remain actionable from Notification Center after the banner times out, within the running app's retention policy.
- macOS bundles receive a complete ad-hoc signature so notification permission and delivery can work.
- Linux Wayland title bars use compact native controls with working minimize, maximize and close input routing.

## 0.1.0 - 2026-09-19

First public release.

- Browse followed channels, live streams, categories, search results, and channel details on Twitch.
- Sign in through Twitch Device Code authorization and store credentials in the native secure store.
- Launch Streamlink 8.0+ with default, mpv, VLC, or custom players and five quality policies.
- Control multiple sessions with Stop, Restart, Watching, and bounded diagnostics.
- Save global playback settings, per-channel overrides, browser chat, appearance, and shortcuts.
- Provide an installer and Scoop-ready ZIP for Windows x86_64; AppImage, Debian, and RPM packages for Linux x86_64; and a universal macOS disk image.
