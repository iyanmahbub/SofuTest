# SufoStore

## Download

Get SufoStore (SofuTest) from the release assets, or download the verified unsigned CI build below.

[![Download IPA from Releases](https://img.shields.io/badge/Download_IPA-Releases-2563EB?style=for-the-badge&logo=apple&logoColor=white)](https://github.com/iyanmahbub/SofuTest/releases)
[![Download verified CI build](https://img.shields.io/badge/Download-CI_Build-475569?style=for-the-badge&logo=github&logoColor=white)](https://github.com/iyanmahbub/SofuTest/actions/runs/47695670908/artifacts/16006857126)

- **Release downloads:** open a release and select its `.ipa` under **Assets**, when available. Review that release's signing requirements and notes.
- **Verified CI build:** unsigned IPA built from [`2683993`](https://github.com/iyanmahbub/SofuTest/commit/2683993e08a7e4cbf6b4cec00438bdc00e2155d4); [device build and full simulator QA passed](https://github.com/iyanmahbub/SofuTest/actions/runs/47695670908). GitHub sign-in is required; download the artifact ZIP and extract the `.ipa`. CI artifacts expire and are not permanent release downloads.

> **Before installing:** the CI IPA requires a valid signing identity and provisioning. Passing CI does not certify physical-device installation or compatibility. See [Installation](#installation) for available routes and requirements.

## Final feature matrix

The five requested audit batches are complete (29 pinned references). “Complete” means the documented source-review scope—not all upstream features ported or physical-device certification. Batches 3–5 add audit evidence only; existing implementation files remain unchanged.

| Area | Available implementation | Verification / limits |
| --- | --- | --- |
| Signing & certificates | Existing Zsign pipeline, imported pairs, Apple ID adapter, profile review, expiry reminders and Certificate Expiry Shortcut | Native build evidence is tracked separately; real identities/devices required for signing and renewal |
| Store & updates | OmniSource, private STVIP1 feeds, source management, scheduled catalog refresh and update controls | Network/authentication and system install prompts remain external requirements |
| Workspace & files | Modular navigation, IPA Vault, Cloner, Documents snapshots and bounded read-only IPA inspection | Inspection is heuristic, not a malware verdict; snapshots are not full-device backups |
| Installation & pairing | Existing OTA/paired-device paths, pairing guidance, PiP and Live Activity | Delivery/handoff is not proof of successful installation or launch |
| Portal & companion | Responsive multilingual portal, release/source links, QR/handoff and packaged terminal companion | Browser does not receive Apple credentials; a-Shell companion has separate execution requirements |
| JIT & App Store commerce | Explicit availability/confirmation boundaries | No linked native debugger adapter or authenticated App Store IPA downloader |
| Ecosystem imports | Selected Batch 1–2 adaptations with provenance; all 29 audits recorded | No signer replacement, remote key-upload portal, unlicensed code or untested native build stack added |

See [SOURCE_AUDIT_TRACKER.md](SOURCE_AUDIT_TRACKER.md#batch-5--final-ecosystem-sweep) for all revisions, selection decisions and final verification evidence. Earlier audit summaries below describe their historical checkpoints and are superseded by this matrix for batch-completion status.

## Current audit summary

All four requested source-audit batches are complete: 18 pinned references, cloned and removed one at a time. Batches 1–2 contain selected functional additions; Batches 3–4 are audit-only because the reviewed candidates required existing-behavior changes, unresolved reuse permission, incompatible trust boundaries or further native integration. No feature parity, benchmark gain or hardware certification is implied. See [decisions and validation](SOURCE_AUDIT_TRACKER.md#final-audit-scope-and-completion) and [tracked-blob inventories](Docs/source-audits/).

Batch 4 preserves every pre-existing implementation, UI, service, script, dependency and project file. No remote certificate-signing upload, browser credential cache, guest loader, commerce downloader or unlinked debugger facade was added. The existing App Store Fetcher and JIT limitations remain explicit. Device builds for Batches 2 and 3 passed; their simulator results and the final Batch 4 run must be assessed independently.

The feature/release notes below retain their named historical scope. Earlier references to later batches being reserved or unauthorized are superseded by this final audit summary. Runtime claims require the corresponding CI/device evidence.

[![GitHub Release](https://img.shields.io/github/v/release/iyanmahbub/SofuTest?include_prereleases)](https://github.com/iyanmahbub/SofuTest/releases)
[![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/iyanmahbub/SofuTest/total)](https://github.com/iyanmahbub/SofuTest/releases)
[![GitHub License](https://img.shields.io/github/license/iyanmahbub/SofuTest?color=%23C96FAD)](./LICENSE)

SufoStore (the SofuTest repository) is an on-device iOS signing, installation and app-management workspace built on [RyukSign](https://github.com/faroukbmiled/RyukSign), itself a fork of [Feather](https://github.com/claration/Feather) by [claration](https://github.com/claration). It preserves the existing signing pipeline, Library, sources, tweak tools and update controls while adding a modular interface and the official OmniSource catalog.

**Quick links:** [Web portal](https://iyanmahbub.github.io/SofuTest/) · [Releases](https://github.com/iyanmahbub/SofuTest/releases) · [Public app source](app-repo.json) · [Repository directory](repos.json) · [VIP setup & security](VIP_SECURITY.md)

> **Implementation status:** revision [`2683993`](https://github.com/iyanmahbub/SofuTest/commit/2683993e08a7e4cbf6b4cec00438bdc00e2155d4) passed native device builds and full simulator QA in [this CI run](https://github.com/iyanmahbub/SofuTest/actions/runs/47695670908). Source inspection and offline tests do not establish signing, installation, pairing or hardware compatibility. See [the audit tracker](SOURCE_AUDIT_TRACKER.md) for pinned references, selected changes, candidates not ported and validation limits.
<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/images/Image-dark.png"><source media="(prefers-color-scheme: light)" srcset=".github/images/Image-light.png"><img alt="RyukSign" src=".github/images/Image-light.png"></picture></p>

*Upstream RyukSign artwork; not a screenshot of the current modular SofuTest interface.*

## Features

From Feather:

- Sign and install apps with a `.p12` and `.mobileprovision` pair (Zsign)
- [AltStore](https://faq.altstore.io/distribute-your-apps/make-a-source#apps) repository support
- Detailed app and certificate info
- Signing options for appearance, Files app support, compatibility patching and Liquid Glass
- No tracking or analytics

Added in RyukSign:

- **Tweak Manager:** import, organize and inject `.dylib`, `.deb`, `.framework`, `.bundle` and `.appex` files, with per file settings and a dependency inspector
- **Downloads:** background downloads with Live Activities, Dynamic Island and an in-app overlay
- **File Transfer:** upload IPAs and tweaks from a browser or mount over WebDAV, with optional password
- **Updates:** see which Library apps have a newer version in your sources, pick or pin the source, or ignore an app
- **Sources:** offline copies that open instantly, favorites, sorting and combined news
- Curated repositories and a configurable tab bar

## Latest changes

### Sequential source audit — Batch 1

References were cloned one at a time under `/tmp/audit/` and removed after each pass. No backup branch was created, and no native dependency was switched. The [tracker](SOURCE_AUDIT_TRACKER.md) and [file inventories](Docs/source-audits/) distinguish complete blob coverage from focused code review and runtime evidence.

- **RyukSign base:** all upstream application source paths remain. Restored the structured Activity Logs entry point and existing legacy repository-key restore/reset controls, kept separate from OmniSource and STVIP1. Log history displays and exports redacted data.
- **KorSign adaptations:** safe, bounded `App Name Version.ipa` exports, collision suffixes without overwriting, visible export errors, and coalesced import progress. Removed a task-group extraction timeout that could not cancel its synchronous worker. These are selected adaptations, not a port of the custom ZIP/native dependency forks or a claimed benchmark speedup.
- **Odysseus adaptations:** surfaced existing catalog controls for duplicate combining, refresh interval, hidden sources and Browse All Apps section order. Scheduled Store refresh now records successful network updates; section-order recovery rejects duplicates and invalid rows. Primary Store styling stays intact.
- **Preserved custom layers:** twelve-tab modular workspace, IPA Vault, Cloner, Documents snapshots, public sources and encrypted private VIP feeds. No new Swift file or extra native build script was added in this batch.

This pass does **not** certify 100% upstream behavior or implement every discovered candidate. Extraction pause/resume, alternative native transports, broader persistence/ownership refactors and remaining semantic differences are explicitly recorded rather than represented by stubs. Batches 2–4 are reserved for later runs.

The older change notes below describe their named revisions; their historical navigation descriptions are not the current UI contract.

### Modular workspace (`648146c`)

- **12 configurable tabs:** Home, Store, Library, Certificates, Settings, Games, Sources, Files, Updates, LiveContainer, Cloner and Tools. Enable, hide and reorder them in **Settings → Customize Tabs**, including Settings itself. Home/Store/Library/Certificates are enabled by default.
- **Independent navigation controls:** a circular Settings button with Global Search directly above it. Settings stays reachable even when its tab is hidden; the original navigation remains available in Settings.
- **Store:** pinned Today/Games/Apps/Sources switcher, in-Store search pill, recent searches, catalog-derived exploration chips, featured cards, and horizontal three-row charts ordered by recent updates—not claimed download popularity. Existing GET actions and screenshot/detail/source-selection pages are reused.
- **Global Search:** loaded Store apps/games, Library metadata, configured sources, certificate nicknames and settings, including OmniSource/VIP membership.
- **Themes & icons:** Store Blue, Sky Mint, Berry Sunset and Obsidian Frost presets; Light, Dark, Clear and Tinted adaptive system-material surfaces; synchronized accent tint and bundled alternate-icon selection. This is an independent implementation inspired by VexSign, not a wholesale asset port.
- **Home & Certificates:** signing-identity summary, expiry progress, timestamped fresh/verified OCSP evidence, identity switching, tunnel controls and quick import. The existing DNS banner is accompanied by trust limitations; installed-app slot occupancy is not fabricated.
- **Library & utilities:** Apps/Files toggle preserving the original Library; bounded read-only IPA/plist/image/hex inspection; sequential 1–20 numbered clones through the existing signer; an authenticated private-copy IPA vault; memory/disk image caching; and an iOS 18+ Control Center workspace launcher.
- **Documents snapshots:** encrypted Documents plus native identity/source/settings backups, optional foreground source/certificate-change snapshots, and non-destructive restore into a new folder. Automatic snapshots require an in-memory password; foreign Feather/FeatherPlus/Ksign archive migration is not assumed compatible.

See [Modular implementation status](MODULAR_IMPLEMENTATION.md) for exact limits, resource bounds and device-testing requirements.

### OmniSource, VIP feeds & updates fix (`678f07c`)

- **Updates compiler collision resolved:** there is one `UpdatesSettingsView`. The primary screen retains its update/status/history controls and composes the secondary screen's Wi-Fi-only, night-only, hold-all and pinned-certificate controls through `UpdateSchedulingControlsSections`. Existing preference keys are preserved.
- **Official built-in public Store:** [iyanmahbub/OmniSource](https://github.com/iyanmahbub/OmniSource) is registered and loaded automatically, including first launch. Its primary feed falls back to the mirror on network, HTTP or decoding failure. One-tap Sync is available in **OmniSource & VIP Membership**.
  - Primary: `https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json`
  - Mirror: `https://raynmahbub.github.io/OmniSource/apps.json`
  - The official JSON inspected on **2026-12-04 contained 128 apps**. Counts change; listing does not establish security or device compatibility, and first-load display requires network access and successful parsing.
- **Zero-server VIP unlock:** owner-issued `STVIP1` payloads use AES-256-GCM with a SHA-256-derived key. Decrypted feed configuration is stored in device-only Keychain storage (`kSecAttrAccessibleWhenUnlockedThisDeviceOnly`), never ordinary source storage or settings backups. Access codes are not saved.
- **Scoped authentication:** the PAT is attached only to a validated GitHub Contents API feed request. Redirects are blocked and the VIP catalog is memory-only. Lock/sign-out cancels pending work, clears the catalog and removes saved credentials; expiry and stale-detail guards are included.
- **Membership UI:** available from Store, original Discover, Sources and Settings. It replaces the locked third-party premium upsell while retaining management for already-active legacy premium users.

#### Generate an owner-issued VIP payload

```sh
python3 -m venv .venv
.venv/bin/pip install cryptography
.venv/bin/python scripts/generate_vip_payload.py --output /path/outside/repository/unlock.payload
```

The tool prompts invisibly for a high-entropy **16–256-character printable ASCII code**, the repository/JSON URL and a fine-grained PAT. Restrict that PAT to the intended repository with **Contents: read-only**. The requested `--code`, `--url` and `--token` flags are also supported, but prompts avoid exposing secrets through shell history/process arguments. Output is encrypted, exclusive-create and mode 0600; no plaintext secret file is generated.

Recipients enter the encrypted token **and** its code. Code-only unlock requires an owner-bundled matching ciphertext in [vip-payloads.json](RyukSign/Resources/vip-payloads.json), which is intentionally empty by default. Optional `--bundle-output` and `--expires-at` flags support bundling and expiry.

**Security boundaries:** SHA-256 is a fast KDF, so weak codes are unsafe against offline guessing. Recipients can recover/share the decrypted read token; this is not DRM or a billing service. Private images/IPAs requiring authentication are not downloaded through the public asset pipeline. Never embed a PAT in asset URLs. Read [VIP_SECURITY.md](VIP_SECURITY.md) before issuing payloads.

## Installation

| Route | Current behavior |
|---|---|
| **Computer install** | Download an IPA from Releases and use a trusted signing/install tool such as Sideloadly or AltServer. Follow that tool's account, USB/pairing and device-trust requirements. |
| **Direct OTA** | Offered by the portal only when a signed asset, matching verified package/manifest metadata and a fresh structured publisher certificate report exist. Availability is not an installation guarantee. |
| **a-Shell / a-Shell mini / iSH** | The portal's shell script downloads an IPA only. It does not sign, install, create pairing records or automatically hand off private certificates. |
| **Browser signing workspace** | Local file review and native handoff only. No browser signing engine or signing server is included; no signed IPA is produced. |
| **Optional DNS profile** | Routes 13 domains to its configured resolver. Routing is not proof of filtering, and DNS cannot restore a revoked certificate or guarantee anti-revocation protection. |

Review the [installation portal](https://iyanmahbub.github.io/SofuTest/) and [download script](Docs/methods/install.sh) before running commands. Back up app data before replacing an existing installation.

### Compatibility & trust boundaries

- The project targets iOS 16+, but that deployment target is **not** a guarantee that every tool, app or install route works on every supported OS. The Control Center launcher requires iOS 18+.
- Native `.p12` signing and Apple ID/SideSign account controls remain available. Free-account provisioning, App ID and active-app limits still apply; containers are not universally compatible or unlimited.
- The tunnel manager detects available capabilities and falls back to LocalDevVPN when an integrated signed Packet Tunnel extension is absent. Pairing remains device-specific. A six-digit Live Activity or a URL handler is not proof of working automatic pairing.
- Native OCSP results must be fresh and signature-verified to establish reported status. The **website** reads publisher status JSON; it does not independently query or cryptographically verify Apple's responder. Legacy unverified reports are not treated as ready.
- Certificate/profile membership review compares the `.p12` identity certificate with the profile's certificate list. It does not independently validate the profile CMS signature, Apple trust chain or target-device eligibility.
- The private vault protects **copies**, not installed apps or originals in Library. It uses device file protection and authentication, not a separate encrypted hidden-installed-app container.
- Cellular policy controls the new metadata-check action and shares the existing preference; it is not a global network firewall. **Proven zero-byte installed-app renewal, native one-tap JIT, App Store IPA purchase/download, full tracker/Mach-O auditing and cross-signer archive migration remain incomplete.**
- GPS routes are imported/previewed on a map; device GPS injection is not implemented. Nearby IPA exchange is file transfer with approval, not silent remote installation.
- No analytics is not the same as no network activity. Apple ID signing contacts Apple and may use an anisette service. Remote/server installation modes can transmit signing material to the configured service: review the selected mode rather than assuming every path is entirely local.

### Custom URL scheme (`sofutest://`)

| URL | Current action |
|---|---|
| `sofutest://install?url=...` | Download an IPA through the existing importer; not an installation confirmation. |
| `sofutest://source?url=...` | Request repository import through the existing source handler. |
| `sofutest://pairingFile?data=...` | Parsed, but automatic pairing-record import is not implemented. |
| `sofutest://certificate?data=...&password=...` | Offer shared-certificate reuse, subject to team membership checks and device authentication. Prefer native file import; URL query secrets may be logged or retained by other software. |
| `sofutest://jit?bundleID=...` | Parsed, but the root handler does not implement JIT activation. |
| `sofutest://refresh` | Request a source/update check; not automatic renewal of installed apps. |

### References & attribution

Existing Feather/RyukSign and SideSign credits are retained. New modular code is independently implemented; a design/reference link does **not** claim the referenced code has been ported or audited.

- **Foundation & signing references:** `faroukbmiled/RyukSign`, `claration/feather`, `Nyasami/Ksign`, `mirazbakis/Odysseus`, `8yy/BatSign`, `mirazbakis/AltLoad`, `SideStore/SideStore`, `FrizzleM/SideInstaller`, `lungustefan/MultiStore`, `huzaifah1530-bot/SideKick`, `altstoreio/AltStore`.
- **Theme, utilities & engine references:** `raynmahbub/VexSign`, `TomerGamerTV/FeatherPlus`, `SideStore/anisette-servers`, `Dadoum/anisette-v3-server`, `yazdipour/TeleStore`, `StikDebug/StikJIT`, `iCrazeiOS/AppInspect`, `nowsecure/ipa-extract-info`, `majd/ipatool`.
- **Additional ecosystem/UX references:** `lgg/awesome-ios-sideloading`, `korboybeats/KorSign`, `ihateios/SignOs`, `NuzProjects/Quill`, `cc158999/EnSign`, `Mesutcydev/ForgeSign-iOS`, `xsxs18-dev/SwiftIPA`, `dylldev/wax-signer`, `Ventspew/DefianceSign`, `murk-sus/SayoSign`, `NexSideloading/NexStore`, `barismd/BariStore`, `illixion/Apparition`, `AhmedBafkir/DLiPA`, `LiveContainer/LiveContainer`, `yodaluca23/Feather-Installer`, `username252510/Purple-Installer`.

## How it works

Apps are signed on device with Zsign using your certificate pair, then installed one of two ways.

**Local server.** RyukSign hosts the IPA on a local HTTPS server (certificates from [backloop.dev](https://backloop.dev/)) and opens `itms-services://?action=download-manifest&url=<PLIST_URL>`. On iOS 18 this needs the `Associated Domains`, `Custom Network Protocol`, `MDM Managed Associated Domains` and `Network Extensions` entitlements. Without them, the manifest can be served by an external server such as [plistserver](https://github.com/nekohaxx/plistserver) while the IPA stays local.

**Pairing.** With a [pairing file](https://github.com/jkcoxson/idevice_pair) and a VPN, RyukSign connects to `10.7.0.1` over AFC, uploads the IPA to `/PublicStaging/` and installs it directly, like `ideviceinstaller` but on device. A computer is needed once to create the pairing file.

## Building

Requires Xcode 27. See [CONTRIBUTING.md](.github/CONTRIBUTING.md) for details.

```bash
git clone --recursive --branch arena/8538cf29-sofutest https://github.com/iyanmahbub/SofuTest.git
cd SofuTest
make deps
open RyukSign.xcworkspace
```

`make deps` fetches the SSL pack for the local install server. Set your own team in Xcode to sign.

## Validation

For the latest OmniSource/VIP changes, **8 offline crypto/protocol tests and 8 modular structural regression tests passed**, and 15 changed/added Swift files passed grammar parsing. The duplicate updates declaration was checked to occur exactly once. Native XCTest cases include a synthetic Python-to-CryptoKit interoperability vector but have not been executed here.

```sh
# After installing cryptography in the virtualenv above:
.venv/bin/python -m unittest discover -s tests -p 'test_vip_payload.py' -v
.venv/bin/python -m unittest discover -s tests -p 'test_modular_additions.py' -v
```

These checks are not Swift type checking, an Xcode build, a security audit or device acceptance. The website checks cover the portal structure and deployment paths; see [portal validation](Docs/VALIDATION.md). See [VIP security notes](VIP_SECURITY.md) and [modular implementation notes](MODULAR_IMPLEMENTATION.md) for unverified behavior and remaining work.

## Contributing

Read the [contribution guide](.github/CONTRIBUTING.md).

## Acknowledgements

- [faroukbmiled](https://github.com/faroukbmiled) — RyukSign foundation
- [mirazbakis](https://github.com/mirazbakis) — Odysseus/AltLoad references
- [8yy](https://github.com/8yy) — BatSign references
- [raynmahbub](https://github.com/raynmahbub) — VexSign theme/utility design reference
- [korboybeats](https://github.com/korboybeats) — KorSign UX, haptic feedback, and FilePickerFix enhancements.

- [claration](https://github.com/claration), author of [Feather](https://github.com/claration/Feather)
- [idevice](https://github.com/jkcoxson/idevice), used to talk to `installd`
- [backloop.dev](https://backloop.dev/), localhost with a public SSL certificate
- [Vapor](https://github.com/vapor/vapor), HTTP server
- [Zsign](https://github.com/zhlynn/zsign), on-device signing
- [ElleKit](https://github.com/tealbathingsuit/ellekit), tweak injection
- [LiveContainer](https://github.com/LiveContainer/LiveContainer), fixes and help
- [Nuke](https://github.com/kean/Nuke), image caching
- [Asspp](https://github.com/Lakr233/Asspp), HTTP server reference
- [plistserver](https://github.com/nekohaxx/plistserver), hosted at https://api.palera.in

## License

[GPL-3.0](./LICENSE), the same license as Feather. Preserve all upstream notices. SideSign components retain their own **AGPL-3.0** terms; bundled dependencies retain their respective licenses. Contributions follow the applicable component license.

## Disclaimer

Use this repository and the linked official release/portal pages as SofuTest entry points. Third-party repositories and apps are not automatically audited or endorsed. Signing does not make an app safe; review its publisher, permissions and device requirements. Back up data before installing or replacing apps. SofuTest is independent software and is not affiliated with Apple.

### Native integration status (December 2026)

- The modular workspace is now the app-level default root. **Settings → Modular workspace → Use modular navigation** restores the preserved legacy navigation; the same setting remains accessible there.
- IPA Explorer includes a read-only **Audit Report** for privacy usage strings, registered schemes, embedded framework-name hints, minimum iOS and bounded Mach-O architecture headers. It is not a malware scanner or complete binary/signature validator.
- Library and `sofutest://jit` requests use a confirmation-gated JIT service boundary. **No native debugger adapter is linked**, so this build cannot enable JIT; LocalDevVPN alone is not debugger attachment.
- Store links to an App Store Fetcher availability screen. **Authenticated App Store bundle search, owned-build enumeration and IPA downloading remain unimplemented.** Developer signing login is not a commerce session. Existing source downloads/imports are preserved.
- Automatic anisette selection deprioritizes endpoints after recognized HTTP 503 / connection-timeout failures for 60 seconds. Pre-session sign-in can fail over; established sessions retain their server identity. This is not a guarantee against Apple service or account failures.

Source-contract tests: `python -m unittest discover -s tests -p 'test_native_wrappers.py'`.
New XCTest architecture fixtures require Xcode and have not been executed in the Linux workspace. Tree-sitter checks syntax only, not Swift type checking or device compatibility.

### Release train automation

See [the release-train operation and safety guide](Docs/RELEASE_TRAIN.md) for Stable/Nightly/Dev identities, required repository variables and signing secrets, bounded build repair, integrity feeds, and manual-only sequential orchestration.

## Batch 2: additive source audit

NexStore, Ksign, Quill and feather were inventoried and reviewed sequentially at pinned revisions; temporary checkouts were removed. Existing implementation files, dependencies and UI are unchanged from the Batch 1 checkpoint. [Decisions and limits](SOURCE_AUDIT_TRACKER.md#batch-2--additive-preservation-pass) distinguish equivalent functionality and deferred integrations from actual additions.

The new **Certificate Expiry** Shortcuts action reads the selected imported/Apple ID signing certificate and returns calendar days until expiry. It requires authentication, does not upload credentials or renew a certificate, and reports missing expiry metadata as an error. Expiry is not proof of revocation status, provisioning eligibility or installation. Find it under Shortcuts → Apps → SufoStore after installing a build containing this change. Native build, test and system discovery remain subject to CI/device verification.

## Batch 3: preservation-first audit

SideStore, SideKick, MultiStore, SideInstaller and AltLoad were inventoried sequentially at pinned revisions and their temporary checkouts removed. This pass adds audit evidence only—not new app functionality. Existing code, UI, signing behavior, dependencies and project membership are unchanged from Batch 2. Native engine/model replacements and source with unresolved or restrictive reuse terms were not grafted into the app. [The tracker](SOURCE_AUDIT_TRACKER.md#batch-3--additive-preservation-pass) records reviewed areas, existing equivalents, deferred candidates and license boundaries; an absent mapped path is not proof of a missing feature.

## Batch 4: final source review

LiveContainer, DLiPA, StikJIT, AppInspect, Feather-Installer and Purple-Installer were reviewed sequentially. DLiPA provides documentation/images rather than app source; AppInspect lacks a tracked root reuse license; StikJIT and LiveContainer need substantial native lifecycle/target integration. The web installers rely on third-party signing services that receive private signing material, so those flows were not adopted. No application code was copied in this batch. Detailed per-reference decisions, revisions and validation limits are in the [tracker](SOURCE_AUDIT_TRACKER.md#batch-4--final-preservation-pass).

## Odysseus capability wiring

The [feature-by-feature source audit](SOURCE_AUDIT_TRACKER.md#odysseus-capability-wiring-verification) traces Apple ID provisioning/export, OCSP policies, Discover/source selection, Library expiry/status, source tools, Get and availability-gated Liquid Glass into the existing app. Targeted Library/policy/trust-result fixes are recorded in `58740ff`; the subsequent source-only recheck adds no duplicate implementation. Local project/grammar checks are not native build or device certification. CI verification is deferred for this pass by request.

### Optional Discover navigation layout

Open global **Search → Customize Tabs → Discover Navigation Layout** to use the upstream-style Discover, Sources, Library and Settings tabs (plus native Search on iOS 18+). In that layout, **Settings → Customize Tabs** edits its order, optional extra tabs, or switches back. Its tab order/visibility is stored separately from the existing default layout; all custom destinations remain available. iPad sidebar adaptation and iOS 26 glass/minimization use native SwiftUI behavior. See the [source-only navigation audit](SOURCE_AUDIT_TRACKER.md#odysseus-root-navigation-design-merge-source-only) for preservation and validation limits.

### KorSign import and installation controls

Library **+** opens the preferred import action; hold it to choose Files/URL/file manager and save that preference. The Library installation toolbar button opens automation settings for launch/reopen/next-import pickers, panel dismissal and optional Home Screen minimization. The download bubble previews supported embedded PNG app icons; its expanded card pauses/resumes/stops extraction cooperatively before the commit boundary.

An unconfirmed server installation shows **Finished — check Home Screen**, retains the signed copy and does not mark the app installed. Signed-copy cleanup requires confirmation. **Free Up Space** now clears only caches/logs and refuses to run during registered work; temporary files and pending/untracked imports are preserved. Activity Logs has a direct, redacted Share action. See the [KorSign verification pass](SOURCE_AUDIT_TRACKER.md#korsign-capability-completion-source-only) for detailed scope and validation limits. No performance benchmark or native/device certification is claimed by these local checks.

### Dynamic DNS and certificate evidence

**Settings → General → Dynamic DNS → Configure** and **Certificates → Network & trust → Configure** open the same native DNS controls. Prepare/share a removable DNS-over-HTTPS profile, then review installation in iOS Settings. Neither an HTTP acknowledgement nor a detected tunnel verifies that DNS filtering is active. The opt-in provider request runs before server installs; it sends no signing material and a failed request does not become an installation-success signal.

Certificate details now expose the existing local OCSP evidence with a native status pill, timestamps, responder and revocation details. Stale/unverified evidence stays Unknown; no `.p12` or password is uploaded to NexStore's remote checker. DNS cannot restore a revoked certificate. See the [NexStore audit](SOURCE_AUDIT_TRACKER.md#nexstore-native-integration-verification) for validation limits.

### Source compatibility and refresh status

Source loading accepts the existing AltStore `apps` feed plus JSON app lists, `data` lists, and common ESign/Scarlet-style `bundleID`/`bundleid`, `down`/`download`, and `icon` aliases. Canonical keys retain priority; this is not universal support for every proprietary or encrypted source schema. Screenshot lists and device groups now feed the existing galleries. Sources retain previously loaded apps on refresh failure and show a compact failure reason/time in the existing row. Pull to refresh to retry; a failed request alone does not prove a repository is permanently dead.

### Update continuity and recovery

In **Settings → App Updates → Continuity & Recovery**, enable optional Self-Heal and the Home Screen update badge, manage automatic-update holds, and review the **Install Ledger**. Update context menus offer **Skip This Version** and **Hold Updates**. Skips can be cleared in App Updates; held apps resume through Ignored Updates.

Automatic update signing can reuse the newest retained library copy's certificate and bundle ID. Invalid pinned identities stop signing rather than silently switching teams. Opt-in Self-Heal requires a retained signed archive and a fresh OCSP-valid same-team replacement; it keeps the old archive and queues installation through the normal consent flow. **Neither same-team signing nor an unchanged bundle ID guarantees data/keychain survival. Back up important app data.** Cross-team automatic replacement is deliberately not performed.

Night-only automatic installs remain queued until midnight–6 AM with SufoStore open and unlocked; iOS background execution is not guaranteed. Shortcuts provide **Check Updates** and **Install Updates**, with authentication and honest queue—not completion—results. Ambiguous sources still need selection in Updates. Rescued downloads restore as **Add to Library**, never silently sign/install after relaunch. Resume support depends on the server and iOS; force-quit, unavailable resume data, or expired URLs can require a fresh transfer. The ledger only reconciles a changed installed version/build with matching expected build/team; unknown and same-build reinstalls remain unverified.

### Pre-sign review and retained originals

**Signing → Pre-Sign Bundle Review** shows main/extension/Watch bundle IDs, bounded Mach-O architecture/encryption findings, selected-profile identifier/App Group compatibility and actual embedded-profile expiry when readable. Known encryption/profile/group blockers stop normal signing before the engine runs. **Sign Without Watch App**, **Sign Without App Extensions** and **Sign Without App Groups** modify this run only; these choices remove functionality and access to shared group data. Unknown evidence is not a successful validation. Profile CMS authenticity, Apple trust, all entitlement capabilities and installed-device eligibility are not fully verified by this metadata review.

**Tools → Retained Original IPAs** (also linked from signing) enables future successful-import retention with a 256 MB–2 GB budget. Oldest retained originals are evicted, oversized originals are skipped, and identical bytes are not duplicated. Reimport for manual review or use **Refresh with Existing Signing Identity** to retain the newest matching library identity and exact bundle ID. iOS still controls installation; same identity/ID cannot guarantee app data or keychain survival. This refresh requires a retained original and a valid imported-certificate identity; Apple-ID account renewal remains in its existing account flow.

Wildcard/placeholder iCloud entitlements are filtered before signing, while concrete capabilities remain. OTA page/icon requests require the current install token; IPA/manifest paths are scoped by their random install UUID. Never publish an active install URL: possession of that URL grants access during that local server session. No remote certificate/password upload or ForgeSign application-source reuse was introduced.

### Signing-result reuse, copied links and Spotlight

Settings → Files & Compression includes **Reuse Identical Signing Results** (off by default) and **Clear Signing Result Cache**. Reuse hashes the complete post-edit bundle, identity/profile/entitlement bytes and engine settings; unsupported/symlinked trees bypass it. A hit skips the signing engine, not workspace preparation, packaging, review or library registration. Cache storage is disposable and capped at 2 GiB; exceeding the budget clears it. Existing compression **None/Speed** settings and uncompressed local-install packaging remain unchanged.

Library offers a native **Paste** action when the clipboard advertises text/URLs. It reads only after your tap, accepts HTTP(S) `.ipa` URLs without embedded credentials and opens the existing URL-import confirmation. No automatic clipboard polling or automatic download is added.

Settings → Installation → **Index Library in Spotlight** is off by default. It indexes app names, identifiers and versions; turning it off or enabling app lock removes the app's index. Results route to the Library rather than launching an install. System index updates/removal are asynchronous.

Installation also accepts a **Custom HTTPS Manifest Fallback** implementing the existing `genPlist` query protocol. It is tried after default providers fail and receives app metadata and a temporary payload URL. Trust the provider before configuring it. This is not remote IPA hosting/upload and cannot bypass network blocks on the local payload. The Settings bug-report shortcut now targets this repository with correctly encoded prefilled issue text; GitHub submission remains manual.

### Authorized App Groups and anisette server identity

Signing → Pre-Sign Bundle Review → **Choose Main App Groups** enables run-specific choices from the selected profile. **Validate and Add Group** accepts only an exact profile-authorized ID; typing a new ID does not grant authorization. Managed/custom group overrides are blocked when nested apps/extensions remain because the existing single-profile bridge cannot preserve independent extension profiles. This is deliberately **not** multi-profile extension signing. Turning management off retains the existing selected-profile signing model, not a promise that original extension profiles survive.

New sign-ins prefer the known Mac anisette endpoint; explicit choices and existing server-scoped sessions remain intact. Remote v3 data acquisition validates the server's own client info/User-Agent and uses that identity in Apple request configuration. Settings → Apple ID retains **Check Anisette Health**; availability does not prove Apple authentication or future compliance.

The existing Installation → Server & SSL → Certificate → **On Device** flow generates its own CA/server certificate and serves HTTPS manifests locally. Install the profile and explicitly enable trust as instructed; offline here means no external manifest provider, not offline certificate issuance or guaranteed offline iOS verification.

Tweak injection rewires common rootful/rootless Substrate paths to the existing compatible runtime. Substitute/libhooker references require their actual provider in Frameworks; missing providers block rather than silently substitute incompatible APIs. Rewiring does not prove arbitrary tweak ABI compatibility. Signing transitions and installation progress now respect system Reduce Motion.
