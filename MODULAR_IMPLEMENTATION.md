# Additive modular workspace — 2026-12-04

> Follow-up: the duplicate UpdatesSettingsView noted below is now resolved, and OmniSource/VIP support is documented in [VIP_SECURITY.md](VIP_SECURITY.md). The validation numbers below describe the original modular-workspace commit.

## Scope and preservation

This is a substantial **partial implementation**, not a claim that every requested engine is complete or device-verified.

The checkout initially pointed to the original base while its working files already matched the published branch. After fetching, a mixed reset aligned the branch/index with `6d250bc` without writing, deleting, moving, stashing, or replacing any working-tree file.

All changes to pre-existing files are insertions only:

- `VariedTabbarView.swift`: composes the original navigation through a new shell modifier; original navigation remains accessible in Settings.
- `SettingsView.swift`: inserts modular settings links, retaining every previous control.
- `LibraryAppMenu.swift`: inserts the read-only archive explorer entry.
- Widget bundle: registers an availability-gated Control Center launcher alongside existing widgets and activities.
- Info.plist: adds Face ID consent text and Documents-in-place support; existing file-sharing setting and app display name remain unchanged.

No existing methods, signing pipelines, models, files, views, licenses, website files or workflows were removed or replaced. The existing display name may still be RyukSign; Files uses the installed app's name.

## Implemented on disk

| Area | Implementation |
| --- | --- |
| Navigation | Twelve independently enabled/reordered tabs; Home/Store/Library/Certificates defaults. Settings is hideable. Independent Settings circle stays available, with Global Search directly above it. An empty tab selection falls back to Home without changing saved preferences. |
| Legacy compatibility | Original tab navigation can still be opened. New Library wrapper preserves the entire original Library and adds the Files segment. Legacy tab-selection publications are bridged into the modular shell. |
| Store | Pinned Today/Games/Apps/Sources segmented control, direct floating Store search field, local recents and source-derived exploration chips, featured cards, horizontal three-row recently-updated chart, existing GET and rich app detail pages, original Discover/Sources/directory routes. Charts are not represented as download popularity. |
| Global search | Loaded catalog apps/games, Library metadata, configured source names/URLs, certificate nicknames and settings titles/keywords. Settings matches open the existing Settings screen; unloaded repositories remain accessible through source management. |
| Themes | Four requested preset names; Light/Dark/Clear/Tinted modes; adaptive system materials, accent propagation, Reduce Transparency fallback, live preview, and alternate-icon selection restricted to the icons actually bundled in Info.plist. No VexSign icon assets or private Liquid Glass API are copied. |
| Home / identities | Existing Store signing identity, remaining expiry, signature-verified/fresh OCSP evidence with timestamp, identity-mode/certificate switcher, tunnel controller, existing DNS banner plus explicit limitations, centered quick-import menu. No fabricated installed-app slot count. |
| Quick import | Files IPA import through existing DownloadManager, direct HTTPS download review, GitHub release asset lookup through existing service, public Telegram link discovery, native certificate and source/QR screens. Downloads require explicit approval. |
| Certificates | Existing accounts, anisette selection/failover, native .p12 manager and feed importer; separate bounded comparison of a .p12 identity's DER certificate with the profile's DeveloperCertificates list. Membership labels explicitly do not validate provisioning CMS signatures, Apple trust or device eligibility. |
| Cache | Actor-isolated memory/disk image data cache, request coalescing, HTTPS input, bounded responses, disk trimming and bounded thumbnail decoding. Cache is disposable; no account credentials/cookies are stored. |
| Explorer | Read-only ZIP directory, safe path/resource limits, plist/XML metadata, image thumbnails and bounded hex previews using the existing ZIPFoundation dependency. The Library menu opens a Files archive picker, not an automatic export of the selected app. |
| Cloner | Sequential 1–20 numbered clone jobs through the existing FR signer, numbered icons, duplicate-ID refusal, stop-after-current behavior, wizard admission guard, no automatic installation or deletion of originals. Existing AppClonerView remains accessible. Other legacy signing entry points retain their existing concurrency behavior. |
| Vault | Explicit-authentication private IPA copies in Application Support with complete file protection, fail-closed authentication, inactive/background privacy shielding and a guarded inspection navigation stack. Originals remain visible in Library. This is not an encrypted hidden-installed-app container. |
| Documents backup | Encrypted Documents snapshots plus the existing encrypted native source/certificate/settings backup in Documents/Backups. Documents excludes Backups and symlinks and is limited to 256 MB. Password is session-only. Foreground source/certificate-change snapshots are opt-in, debounced and rate-limited. Documents restore validates archive entries and restores to a new unique folder without replacing existing files. |
| Cellular policy | UI shares the existing allowMobileDataRefresh preference; the new certificate/source metadata check gates starting on the observed path. This does not retrofit all legacy network requests or guarantee installed-app renewal. |
| Control Center | iOS 18+ workspace launcher. It does not perform unattended signing or falsely report an app refresh. |

## Not complete / not claimed

- Native one-tap JIT provider integration over a validated tunnel.
- Apple ID App Store IPA purchase/download support from ipatool.
- Complete Mach-O entitlements, tracker database and security-audit engine. Read-only archive and Info.plist inspection are not malware detection.
- Verified one-tap Feather/FeatherPlus/Ksign archive migration. Existing native `.ryukbackup` import remains available; foreign schemas are not assumed compatible.
- Proven zero-byte renewal of installed apps, live installed-app quota, universal cellular pairing handshake, or guaranteed DNS anti-revocation protection.
- Source-supplied video preview integration. Existing detail pages retain screenshots, zoom preview, metadata, history and source selection.
- A wholesale VexSign theme/assets port. The new material-based UI is independently implemented and inspired by the references.
- Completion of six detailed engine specifications: the received request supplied the first engine specification and then ended; the reference list was not treated as evidence of implemented functionality.

## Credits and licensing

The new independent Swift sources use GPL-3.0-or-later headers. No source/assets were copied from the external reference repositories. Existing Feather/RyukSign credits (including claration, faroukbmiled, mirazbakis and 8yy), SideSign's AGPL-3.0 notices and bundled dependency licenses remain untouched. The in-app credits page retains links to every repository supplied in the request, including VexSign, FeatherPlus, Feather, SideStore anisette servers, Dadoum's server, TeleStore, StikJIT, AppInspect, ipa-extract-info, ipatool, AltLoad, Odysseus, BatSign, SignOs, Quill, SayoSign, BariStore, SideInstaller, Ksign and RyukSign. Reference links are not claims that upstream code has been ported.

## Validation and known baseline issue

- `python -m unittest discover -s tests -p 'test_modular_additions.py' -v`: **8 offline structural tests passed**.
- Tree-sitter Swift grammar parsing: all 24 added/edited Swift files parsed without error. This is syntax checking, not Swift type checking or an Apple SDK build.
- Whole-repository declaration scan: no added top-level type collides with another declaration. No new `@AppStorage` wrapper owners were introduced. Existing keys are reused through existing services where intended; new preferences are namespaced under `SofuTest.modular`.
- Historical finding at `648146c` (**resolved by the OmniSource/VIP follow-up**): a pre-existing app-target `UpdatesSettingsView` was declared in both `Views/Settings/UpdatesSettingsView.swift` and `Views/Settings/Updates/UpdatesSettingsView.swift`. The follow-up extracts the scheduling sections and composes them into the primary screen, preserving every control. Other repeated names exist across independent package/widget targets and need target-aware analysis, not blanket deletion.
- Addition-only line-subsequence checks passed for every touched pre-existing file. Website and workflow diffs are empty. `git diff --check` passed.
- Native XCTest cases were added for tab persistence/corrupt data/recovery and public Telegram parser validation. **Not run**: no Swift toolchain, Apple SDK, Xcode or iPhone is available in this environment.
- Authentication, app-switcher privacy, icons, Control Center behavior, signing/cloning, encrypted snapshot round trips, Files exposure, remote services and real-device layout still require Xcode/device testing. No successful build, installation or full acceptance is asserted.

Push commits use both `[skip ci]` and `[skip actions]`; no workflow is manually dispatched. Verify GitHub run records for the exact pushed commit rather than inferring deployment/build success.
