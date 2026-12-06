# Source audit tracker

**Latest completion status — Batch 5:** All five authorized audit passes are complete, covering 29 references. This supersedes earlier final/future-batch scope notes retained below as history. Final build/artifact evidence is separate from audit completion.

**Final scope status:** Batches 1–4 completed as bounded audit passes (18 references). Batch 4 and the final completion table below supersede earlier authorization/status notes, which are retained as history. Batches 3–4 are audit-only; deferred features are not claimed implemented. Native CI evidence is recorded separately from source review.

**Current status (Batch 2):** Batches 1 and 2 have now been processed sequentially. Earlier authorization/status notes below record the Batch 1 checkpoint; this update supersedes their future-Batch-2 wording. Batches 3–4 are not authorized.

Work branch: `arena/8538cf29-sofutest`. Batch 1 is processed sequentially; later batches are not authorized for this run.

## Evidence and limits

A file inventory reads every tracked blob, fingerprints its contents, records text/binary classification, and compares mapped paths. It is not a claim that every line has received semantic review or that every feature works on hardware. Focused implementation review and runtime evidence are recorded separately. No local Xcode is available. GitHub Actions is the native build/test environment.

The intact-base checkpoint is `a3b92c4477572bd47ad49e5154f5c13ba06b7c55`. This identifies the preserved cumulative code, not a backup branch. No branch switch or `main` modification is involved.

## Batch 1

### 1. faroukbmiled/RyukSign

- Reference: `4f4df5af8a88dd13e02b1d2b04a66b07dbe9c53f`, GPL-3.0. Cloned alone into `/tmp/audit/RyukSign`.
- Inventory: [all 400 tracked entries](Docs/source-audits/ryuksign.json): 322 identical files, 74 changed, two submodules, two absent at their original paths.
- Absent paths are infrastructure, not removed application implementations: `update_repo.yml` is superseded by the gated `update-repo.yml`; the package lock lives in the top-level workspace rather than the project workspace. Do not restore a second release updater or competing package lock.
- Reviewed difference categories: signing/Apple ID adapters, bounded archive decoding, OTA verification/cancellation, download/activity phases, modular navigation, sources/VIP controls, backup/restore, logs, update scheduling and test replacement. Existing Zsign/IDevice dependencies are retained; no native toolchain is replaced.
- Found two UI reachability regressions: structured Activity Logs became unreachable behind the new diagnostic console; legacy repository-key restore/reset controls were removed while their implementation remained. Restored those entry points without removing diagnostics or OmniSource/STVIP1. Legacy access is labelled separately from SufoStore VIP.
- Structured log display/export now redacts diagnostic secrets instead of re-exposing the raw log. The original categorised console, refresh and clear remain available.
- Preservation: upstream application source paths are still present. IPA Vault, Cloner, Documents snapshots, twelve-tab customization, public catalog and private-feed modules remain in place.
- Verification: inventory complete; focused review and restoration implemented. Full upstream behavior is **not certified**. External legacy-key service, signing, OTA, device pairing and certificate trust need their actual environments. Native CI status is recorded at the end of the batch.

### 2. korboybeats/KorSign

- Reference: `f20892f43177476ef769b2ac76fc038f87d963ec`, GPL-3.0 verified in the cloned root LICENSE. The first checkout was removed before cloning `/tmp/audit/KorSign`.
- Inventory: [471 tracked entries](Docs/source-audits/korsign.json), with `KorSign/` mapped to `RyukSign/`: 92 identical, 240 different, 137 absent at mapped paths, two submodules. Different branding/project paths and a vendored ZIP library are not automatically missing application features.
- Focused review: import/extraction, archive creation/export, progress throttling, storage persistence, installation ownership/probing, HTTP upload staging, haptics and app-opening preferences.
- Added: bounded, sanitized `App Name Version.ipa` names; collision suffixes that never overwrite an export; propagated move errors rather than returning nonexistent files; nil-safe metadata and Files handoff. This adapts the GPL export implementation in `Utilities/Handlers/ArchiveHandler.swift`.
- Added: import progress coalescing through the existing `ProgressGate`, with validation/extraction on the utility queue. Removed the task-group timer that could not stop the synchronous extractor and could not enforce its advertised deadline. Cleanup still waits for the extractor's real completion.
- Kept: existing compression controls, original Zip engine, signing/import integrity gates, device dependencies and current installation evidence rules. No 45%/75% speed claim is made without a local benchmark.
- Not ported in this bounded pass: the checkpoint-enabled ZIPFoundation fork, extraction pause/resume, alternate native upload transport, persistence-model rewrite, early OTA queue advancement and archive-owner refactor. These are identified candidates, not represented as completed or safe drop-ins. Several couple to different native dependency forks; adopting them needs separate compatibility and cancellation tests.
- Verification: inventory complete; selected functional adaptations implemented. This is not certification of every performance/UX difference.

### 3. mirazbakis/Odysseus

- Reference: `6ec6d6062ed6ccc3460fdb6b16323c03dbcc4cbd`, GPL-3.0 (vendored SideSign retains AGPL notices). The KorSign checkout was removed before cloning `/tmp/audit/Odysseus`.
- Inventory: [317 tracked entries](Docs/source-audits/odysseus.json), mapping `Feather/` to `RyukSign/`: 125 identical, 135 different, 56 absent at mapped paths, one submodule.
- Focused review: combined catalog/source selection, GET pipeline, Apple ID/OCSP, source defaults, settings/layout, diagnostics, pairing, install presentation and license/dependency boundaries.
- Existing equivalents retained: combined catalog/detail pages, signer/OCSP, Native Search/Glass, QR import, current diagnostics, pairing wizard/PiP/Live Activity, source import/export, original Library plus expiry and identity cards. The missing alternate root/library/install sheet paths are not copied as duplicate navigation stacks.
- Found working backend preferences with no settings entry points: duplicate combining, scheduled catalog refresh, hidden sources and Browse All Apps section order. Added complete NimbleViews controls in Settings → Sources using those existing keys and catalog rebuild observers. Hiding a source does not delete it or affect STVIP1 storage.
- Wired Store entry to scheduled refresh and successful network loads to the refresh timestamp. Failed fetches do not advance it. Clamped source batch concurrency to avoid a zero-stride crash. Added deterministic checks for interval boundaries, disabled refresh and backwards clock changes.
- Deduplicated/validated stored section order before ForEach rendering and on save. Section-order controls explicitly describe the Browse All Apps page; they do not falsely promise to reorder the separate primary Store design.
- Not ported: a second source-error toast manager, competing default-source installer, background-audio keeper, alternate root/library and OSLog exporter. Existing services cover some of these; others require explicit behavioral evaluation. Network reachability diagnostics and every remaining semantic difference are not claimed implemented.
- Verification: inventory complete and selected missing controls wired. Not an exhaustive semantic review or a claim of production parity with all Odysseus behavior.

## Later runs

- Batch 2: NexStore, Ksign, Quill, feather — not processed in this run.
- Batch 3: SideStore, SideKick, MultiStore, SideInstaller, AltLoad — not processed in this run.
- Batch 4: LiveContainer, DLiPA, StikJIT, AppInspect, Feather-Installer, Purple-Installer — not processed in this run.

## Validation

- Python project parse: `pbxproj.XcodeProject.load` accepted the project. No new Swift files were introduced: all app/test additions are in existing target members, so no duplicate explicit references or synchronized-group exceptions were added.
- Local tests: 110 Python tests passed (eight environment-dependent skips); 15 workflow-helper tests passed. Project structural validation and `git diff --check` passed. Five new native regression tests cover export naming/collisions/failure, progress coalescing, layout recovery and refresh scheduling; execution requires the native run.
- Grammar checks: all changed files were parsed; no new tree-sitter diagnostic was introduced. The tree-sitter Swift grammar reports the same pre-existing missing-token diagnostic in `AppFileHandler` before and after this pass; it is not treated as a new compiler error or as proof of compiler success.
- Prior native checkpoint `a3b92c4` had successful preflight/device stages while simulator QA was still running when this audit began. It cannot certify these new changes.

Inventory manifests record the revision they compared against, rather than pretending to describe uncommitted changes. Full native CI and physical-device behavior must be reported separately; duplicate-skipped PR checks do not establish native success.

## Batch 2 — additive preservation pass

Authorized after Batch 1. Preservation checkpoint: `31cf6699e6d27cfea93824e5a595a849dd41de9e`. Existing implementation files are not to be edited. Only README/tracker and necessary project membership changes are explicit exceptions. File inventories cover every tracked blob; focused semantic review does not certify every upstream behavior.

### 1. NexSideloading/NexStore

- Reference `d4c7fc15cf187de1f0704ed6d23b36236e614a16`, GPL-3.0. Cloned alone under `/tmp/audit/NexStore`.
- [Inventory](Docs/source-audits/nexstore.json): 222 entries; 34 identical, 148 different, 38 absent at mapped paths, two submodules. `NexStore/` is mapped to `RyukSign/`.
- Focused review: dynamic DNS, certificate status/catalog, signing entitlements, install preview, download/storage paths and dependency boundaries.
- Dynamic DNS already exists locally. The current entitlement editor adds profile comparisons beyond the reference's file picker. Certificate feeds, install preview and downloads already have local equivalents; no duplicate managers/views were added.
- Important security difference: the reference certificate checker posts the `.p12` contents **and password** to a remote checker. This was inspected, not executed or ported. Existing local certificate/verified-OCSP behavior is retained; no private signing material was transmitted during this audit.
- Decision: no demonstrated additive improvement from this reference within the untouched-source constraint. Branding, native dependency swaps and background-audio changes are not improvements by themselves.
- Checkout removed before the next reference is cloned.

### 2. Nyasami/Ksign

- Reference `c14dedc0c9dadb669021cce83435b14f781b8412`, GPL-3.0. NexStore checkout removed first.
- [Inventory](Docs/source-audits/ksign.json): 253 entries; 42 identical, 116 different, 93 absent at mapped paths, two submodules. `Ksign/` maps to `RyukSign/`.
- Focused review: file models, hex/plist/text editors, archive extraction/repacking, batch signing/install UI, download browser, source import and entitlements.
- Existing equivalents: file browser, bounded IPA/plist/hex inspection, tweak/dependency UI, download/import tools and batch signing/install queues. File names alone are not counted as net-new features.
- Writable general-purpose editors are a potential extension, not an established speed/safety improvement. Integrating them would change current read-only behavior and existing navigation, so they are not grafted into this preservation pass.
- Rejected as a drop-in: app repacking through a shared temporary `Payload` directory with pre-emptive destination removal. Current unique workspaces and collision-safe exports remain untouched. No native/archive dependency was switched.
- Checkout removed before the next reference is cloned.

### 3. NuzProjects/Quill

- Reference `69c0e66cbafa9ac5cb409d89364266c365966c0e`, GPL-3.0. Ksign checkout removed first.
- [Inventory](Docs/source-audits/quill.json): 359 entries; 12 identical, 82 different, 263 absent at mapped paths, two submodules. Its reorganized `Core/Features/Services` layout makes path absence particularly unsuitable as a feature-parity metric.
- Focused review: `Services/Shortcuts/QuillShortcuts.swift`, app inspection, source-health/source-creation tools, change history, package tests, sharing/widgets and their registration dependencies.
- Selected additive feature: a real certificate-expiry Shortcuts/Siri action, adapted from Quill's `CertificateDaysLeftIntent`. It reads the existing selected identity (imported certificate or Apple ID certificate), returns calendar days, requires authentication, makes no network request and does not sign, renew or mutate an identity. Missing metadata is an error, not a false zero-day success.
- Entry point: Shortcuts → Apps → SufoStore → Certificate Expiry; AppShortcutsProvider supplies the system tile/Siri phrase. No existing toolbar, navigation root, source manager or AppIntent was changed.
- New deterministic native tests cover expiry boundaries, same-day expiry, midnight, the 23-hour daylight-saving transition and metadata/action registration. This is an added automation capability, not a measured speed benchmark or a claim that every Quill feature was ported.
- Deferred under preservation: iCloud capability/data migration, share-extension targets, Spotlight indexing, source-creator/health navigation, and signing/update replacement. These need existing app/entitlement/storage changes or further integration review. Current modules are left intact.
- Checkout removed before the next reference is cloned.

### 4. claration/feather

- Reference `2cdc50c712033ab0f5079d02daaf4cf89c2f5a8d`, GPL-3.0. Quill checkout removed first.
- [Inventory](Docs/source-audits/feather.json): 226 entries; 69 identical, 128 different, 27 absent at mapped paths, two submodules. `Feather/` maps to `RyukSign/`.
- Focused review: original signing/options, certificate handling, source metadata, update manager, entitlements picker, archive/install views and native package references.
- Existing descendants cover signing, certificate import, sources, updates and entitlements. No duplicate UpdateManager, alternate application root or older archive/install presentation was introduced.
- Package pins and native submodule URLs were deliberately not reverted to the reference versions. Those would replace existing behavior rather than add a demonstrated improvement.
- Decision: no additional port from this reference within the untouched-source constraint. Checkout removed after inspection.

### Batch 2 validation checkpoint

- Existing tracked files modified: only the expressly authorized README, tracker and additive project registrations. All pre-existing implementation, UI, tests, services, workflow and script bytes match `31cf669`.
- Zero deleted lines/files. No dependency pins, entitlements, resources or privacy manifest changed. Both new Swift files have explicit source membership with unique uppercase 24-hex IDs; synchronization exceptions avoid duplicate compilation. AppIntents.framework is linked for the app.
- Local checks: 110 Python tests pass; 15 CI-helper tests pass; Python project parse, unique-ID check, new Swift grammar parse, whitespace and byte-preservation checks pass. These are not Swift type checking or native runtime proof.
- Five new XCTest methods are registered for native CI. Simulator/system Shortcuts discovery and certificate metadata access require native execution. No native success is claimed at this checkpoint.
- Prior Batch 1 push run `47649221554`: preflight and device IPA build succeeded; simulator QA remained in progress when this checkpoint was recorded.

## Batch 3 — additive preservation pass

Authorized after Batch 2; this supersedes the earlier future-batch authorization notes. Checkpoint: `a0db31d9ef11e74f6c8d8ea4a20920e905859a57`. Existing implementation files remain byte-for-byte preserved. README/tracker and necessary project membership are the requested exceptions. Batch 4 remains outside scope. Inventories fingerprint every tracked blob; focused review is not exhaustive semantic/runtime certification.

### 1. SideStore/SideStore

- Reference `613382511840fe3a8bcbb604eeb16edee492ce8e`, AGPL-3.0 root license. [Inventory](Docs/source-audits/sidestore.json): 667 entries, eight different, 657 absent at mapped paths, two submodules; `AltStore/` mapped to `RyukSign/`. Different architecture explains most absent paths.
- Focused review: refresh/install AppIntents, pairing metadata/storage and callback export, anisette server persistence/provider layout, native dependency and application-target boundaries.
- Existing equivalents include Apple ID signing/anisette, refresh automation, pairing import and status. SideStore's database-backed operation graph, Minimuxer protocols, VPN integration and on-device anisette require dependency/entitlement/lifecycle replacement, not additive drop-ins. None imported.
- Security exclusion: pairing callback export builds and logs a URL containing the pairing payload. It was inspected only; no pairing records were exported and no equivalent logging was added.
- No code copied, no license boundary changed. Deferred: richer protocol-specific pairing metadata UI and install progress intents need explicit integration with current services. No disconnected helper/view added just to claim a port.
- Checkout removed immediately after review, before SideKick.

### 2. huzaifah1530-bot/SideKick

- Reference `306e922f54c13d8d3a8bb676b6970a6464f1deac`. [Inventory](Docs/source-audits/sidekick.json): 369 entries; four different, 364 absent at mapped paths, one submodule. `SideKick/` maps to `RyukSign/`.
- Root repository has no tracked LICENSE/COPYING grant. Third-party notices document AGPL SideStore-derived components; that does not establish a blanket reuse grant for every SideKick-owned source file. No implementation copied in this batch.
- Focused review: GitHub update scanner's bounded task group and superseded-result checks; certificate export/replacement policy; managed-storage cleanup; Swift package test boundaries; upstream SideStore integration patches and supported-feature caveats.
- Existing app has GitHub discovery, credentials, update controls, storage tools and sharing. Actions-artifact baselines, multi-token per-app selection and linked LiveContainer discovery are separate integration candidates, not functionality obtainable by duplicating the scanner struct.
- Deferred pending license clarification and authorized model/navigation changes: those update/history and storage workflows. Existing install identity, credential isolation and source ownership are not replaced. No speculative UI or unsupported compatibility claim added.
- Checkout removed immediately after review, before MultiStore.

### 3. lungustefan/MultiStore

- Reference `209df7374ce50fe26a675b77d1454f16fb0b5138`, AGPL-3.0. [Inventory](Docs/source-audits/multistore.json): 564 entries; eight different, 553 absent at mapped paths, three submodules. Actual app directory is `AltStore/`, mapped accordingly.
- Focused review: account manager/context actions, persisted per-app signing-account relationships, grouped refresh design, Keychain namespace and account migration documentation.
- Existing app already scopes saved Apple ID accounts, provisioning cache and owned records to account/team. MultiStore's Core Data account relationships and operation contexts cannot be transplanted without changing the existing model and signing lifecycle.
- Deferred: independently grouped multi-account refresh requires explicit ownership migration and integration tests, not a duplicate AccountManager. Developer Portal App ID counts must not be represented as verified installed-device slots. No entitlement, account session or refresh behavior changed; no AGPL implementation copied.
- Checkout removed immediately after review, before SideInstaller.

### 4. FrizzleM/SideInstaller

- Reference `5fb683b7c79a7351bd1b0de85464c24230d7189f`, custom `LICENSE.md` (non-commercial/source-distribution restrictions, not GPL). [Inventory](Docs/source-audits/sideinstaller.json): 413 entries; two different, 411 absent at mapped paths; actual `ios-app/` mapped to `RyukSign/`.
- Focused review: device/app Shortcuts, pairing state and engine boundaries, real DeviceConnection FFI, live-activity files, Rust device/simulator packaging and license terms.
- Real connection/install behavior depends on SideInstallerFFI, Rust slices and its engine lifecycle. It is not a Swift-only drop-in. Native source/target/toolchain replacement and license restrictions exclude copying this implementation into the preserved app.
- Existing independent pairing wizard, PiP and Live Activity remain untouched. Observed in-memory connection state is not proof that a new service connection works; no stronger device-compatibility claim is made.
- Deferred: device-derived app entities and tunnel verification automation require supported current-device APIs and integration tests. No copied FFI, scripts, pairing exports or dummy Shortcuts added.
- Checkout removed immediately after review, before AltLoad.

### 5. mirazbakis/AltLoad

- Reference `630edf116ea966586c935db2e08ad325da39822f`, custom source-available license v6 (November 2026), explicitly not open source. [Inventory](Docs/source-audits/altload.json): 238 entries; 12 different, 225 absent at mapped paths, one submodule; actual `ios/App/` mapped to `RyukSign/`.
- Focused review: in-place versus saved/latest refresh modes, account certificate inventory comparison, problem-report redaction/consent, JIT AppIntents and native FFI boundaries, reuse/build-distribution restrictions.
- No implementation copied: license excludes unrestricted reuse/distribution into a similar application. Neither source availability nor the README's performance claims establish compatibility or measured improvements here.
- In-place provisioning refresh is a substantive candidate, but needs device protocol support and changes to the current signing/install pipeline; it is not safely achieved by adding the reference's preference enum. JIT entities similarly require its debugger lifecycle. Both deferred rather than presented as working features.
- Existing redacted diagnostics, Apple ID inventory/OCSP and signing paths remain untouched. Developer-account inventory is not substituted for verified OCSP revocation evidence. No credentials, pairing material or diagnostics sent to reference services.
- Checkout removed immediately after review. All five references were cloned individually and removed before proceeding.

### Batch 3 selection outcome

This batch is **audit-only**: no demonstrated safe, licensed, independently reachable net-new app integration met the untouched-existing-source constraint. No dummy backend, duplicate navigation or disconnected Swift files were added to inflate the result. Deferred candidates and their concrete integration blockers are recorded above. This does not claim feature parity with any reference.

### Batch 3 validation checkpoint

- All existing implementation/project/workflow/test files are byte-identical to Batch 2 checkpoint `a0db31d`. Only README and this tracker receive additive text; five new JSON inventories are added. Zero deleted lines/files; no new Swift files, registrations, dependencies or frameworks required.
- Local verification: 110 Python tests pass; 15 CI-helper tests pass; Python pbxproj parse/unique-ID checks, inventory revision/count consistency, checkout cleanup and whitespace checks pass.
- Swift grammar scan: 374 files; six grammar diagnostics are byte-identical to the baseline (`AppInstaller`, `BatchJobRunner`, `OnDevicePairing`, `WebManagerServer`, `AppStoreHelper`, `AppFileHandler`). No new diagnostic. Grammar parsing is not native compilation.
- Existing `ci-test-build.yml` supports push and workflow_dispatch. Documentation/Docs-only pushes are intentionally excluded, so this batch requires explicit dispatch on the active branch after push. Existing workflow files are preserved; device and simulator builds use macos-latest.
- Batch 2 native run `47650524472` was still in progress at this checkpoint; native success is not inferred from local checks or PR dedup jobs. Final CI results will be reported separately.

## Batch 4 — final preservation pass

Authorized after Batch 3. Preservation checkpoint `2860a9413690ab9fd12eff9c1de55f4a1af8fc97`. The six repositories listed below are the entire remaining Batch 4 list in this tracker. Existing implementation files remain untouched; README/tracker updates and any necessary new-file membership are the explicit requested exceptions. Inventory coverage is not exhaustive semantic/runtime certification.

### 1. LiveContainer/LiveContainer

- Reference `5e25b29094b47cce3112de078d5cf63ac363bb8d`, AGPL-3.0. [Inventory](Docs/source-audits/livecontainer.json): 252 entries; four different, 247 absent at mapped paths, one submodule; `LiveContainer/` maps to `RyukSign/`. SwiftUI, loader and extension directories are independently inventoried too.
- Focused review: guest/container models, storage management, shared utility/signing layout, SideStore hooks and native launch/multitasking boundaries; compared local LiveContainer manager and consent-based certificate import.
- Existing app already provides LiveContainer handoff/management entry points. The reference runs guests through loader hooks, private UIKit interfaces, entitlements and additional processes/extensions; copying guest UI alone does not supply that runtime.
- Deferred: real guest/container hosting and shared-account integration require explicit lifecycle, storage and entitlement changes. No duplicate guest store, app-group access assumption, native hook or AGPL implementation copied. Existing independent integrations remain intact.
- Checkout removed immediately after review, before DLiPA.

### 2. AhmedBafkir/DLiPA

- Reference `8bc61ee9d4642f2706b99e9012425c58077015b7`. [Inventory](Docs/source-audits/dlipa.json): seven tracked blobs, one different and six absent: README plus six images. No app source, project or reuse license is present in this checkout.
- Reviewed the complete tracked documentation/file list. README describes App Store commerce login, storefront search, free acquisition and historical-version downloads, but offers no implementation to audit or port. Release binaries were not reverse-engineered or executed.
- Existing App Store Fetcher explicitly states that authenticated commerce/download is unavailable; that honest limitation remains. Apple Developer signing login is not reused as a purchase session. No fake search results, download buttons or unsupported commerce backend added.
- Checkout removed immediately after review, before StikJIT.

### 3. StikDebug/StikJIT

- Reference `a9ccad90c7a8cb547f77ff338890e6633a65ac43`, MPL-2.0. [Inventory](Docs/source-audits/stikjit.json): 29 entries, three different and 26 absent; `Sources/` maps to `RyukSign/`.
- Focused review: public API/integration requirements, endpoint probing, DDI and debugger session layout, bundled script/FFI resources, project and release compatibility requirements.
- This is a real debugger implementation, not just a URL handler. It requires its idevice FFI, DDI/script resources, tunnel lifecycle and iOS 17.4+ deployment; README recommends Xcode 27.1 and uses xcode-27 CI rather than proving compatibility with this app's macos-latest pipeline.
- Deferred rather than replacing the current explicit unavailable-adapter state: linkage/deployment/resource integration and physical-device debugger validation. A probe-only helper would not make JIT work. No Rust/native build scripts, opaque binaries or misleading Enable JIT success added.
- Checkout removed immediately after review, before AppInspect.

### 4. iCrazeiOS/AppInspect

- Reference `31a6f57dca0d01a1b83960fe24a83ebc27d154a6`. [Inventory](Docs/source-audits/appinspect.json): 216 entries, two different and 214 absent. This is an Electron/Bun TypeScript desktop application, not an iOS Swift target. No tracked root reuse license found.
- Focused review: Mach-O parser/load-command layout, security-analysis boundaries, JSON export and safe-regex implementation, desktop packaging and README feature scope. No package lifecycle scripts executed.
- Existing IPA Explorer supplies bounded architecture, plist/privacy/scheme and framework hints plus read-only audit UI. Full symbols, relocations, decompilation-adjacent metadata and desktop file analysis are not equivalent and are not claimed implemented.
- Deferred pending reuse permission and independent bounded native-parser design: richer binary/security reporting. No unlicensed parser/regex tables copied, Electron bundled into the portal, or heuristic hints relabelled as a malware verdict.
- Checkout removed immediately after review, before Feather-Installer.

### 5. yodaluca23/Feather-Installer

- Reference `31a2a8dd2748cb2773f39b65bb4690fab9945903`, MIT. [Inventory](Docs/source-audits/feather-installer.json): eight tracked blobs, three different and five absent.
- Focused review: entire small file inventory, signing/upload and polling flow, certificate/password handling, encrypted fragment/QR handoff and Cloudflare download proxy. No JavaScript executed or remote signing services contacted.
- The core signing flow uploads the p12, profile and password to ipasign.cc; encrypted handoff uses additional third-party image hosting. This is a materially different trust boundary from the existing portal's no-credential-upload design, not an automatic improvement.
- Existing portal has responsive/themed install guidance, QR/handoff and source links. Remote private-key upload, worker deployment and new CDN/runtime dependencies were not added. No supported signing backend is implied by an install-link button.
- Checkout removed immediately after review, before Purple-Installer.

### 6. username252510/Purple-Installer

- Reference `572ab3a0abb6d99b380ae8cdd29630693d51e76a`, MIT. [Inventory](Docs/source-audits/purple-installer.json): 19 entries; two different and 17 absent.
- Focused review: inline release-selection and signing JavaScript, certificate persistence, API request construction, OTA/QR links, stylesheet and complete asset inventory. No signing endpoint contacted or credentials supplied.
- The reference stores p12/profile/password records in browser localStorage and sends signing material to a third-party signing backend. That persistence/trust model is not adopted. Existing portal release links, QR, appearance and installation guidance already cover non-signing presentation needs.
- No replacement portal, third-party branding, hosted signing facade or private certificate browser cache added. Release selection alone would not justify duplicating the existing feed/release system.
- Checkout removed immediately after review. No additional Batch 4 references were listed in the tracker.

### Final audit scope and completion

- **Batch 1: completed selected implementation pass** — three references; focused adaptations and explicit deferrals recorded above.
- **Batch 2: completed additive implementation pass** — four references; certificate-expiry automation and explicit exclusions recorded above.
- **Batch 3: completed audit-only pass** — five references; no safe selected app port within preservation/license boundaries.
- **Batch 4: completed audit-only pass** — six references; no safe selected app/portal port within preservation/license boundaries.
- All 18 requested references have tracked-blob inventories and focused-review decisions. “Completed” describes these bounded audit passes, not exhaustive semantic review, runtime certification, feature parity or implementation of deferred candidates.
- Existing implementation/project/workflow files remain byte-identical to `2860a94`. No new Swift files or framework registrations are required. All six temporary checkouts were removed sequentially. No reference app, browser script or native build script was executed.

### Batch 4 local validation and native handoff

- 110 Python tests pass; 15 CI-helper tests pass. Python pbxproj loading, unique project IDs, manifest revision/count consistency, whitespace and sequential-checkout cleanup checks pass.
- Swift grammar: 374 files scanned; six baseline diagnostics remain byte-identical to `2860a94`; no new diagnostic. This does not replace Swift type checking.
- Existing tracked changes are additive README/tracker text only; zero deleted lines/files. All implementation, tests, project membership, workflows, scripts and dependencies are preserved. Six inventory JSON files are new.
- Existing workflow supports workflow_dispatch; documentation-only pushes are excluded automatically. Explicit dispatch on the active branch follows the final audit push. Device and simulator native jobs use macos-latest; no local Mac or native/Rust scripts introduced.
- Prior push `47650524472` (Batch 2) and dispatch `47650816521` (Batch 3) both completed their device IPA jobs successfully. Simulator QA was still in progress at this checkpoint; neither PR dedup nor local grammar results are reported as simulator success.

## Batch 5 — final ecosystem sweep

Authorized after Batch 4. Checkpoint `c5bff12f1fcbc3a48a4ebcb68600c6f881825690`. Quick focused scans target anisette failover, certificate utilities and UX; inventories still fingerprint all tracked blobs. Existing implementation remains untouched. Batches 1–4 completion remains scoped to their recorded audit/selected implementation passes, not deferred features or hardware certification.

### 1. altstoreio/AltStore

- Reference `56854e66fef2eac32dad88dcbad1dc131d430e60`, AGPL-3.0. [Inventory](Docs/source-audits/altstore.json): 917 entries (one identical, six different, 904 absent, six submodules), `AltStore/` mapped to `RyukSign/`.
- Scanned anisette-fetch operation and server/daemon split, marketplace installation APIs, permission/certificate layout. Existing anisette endpoint failover is already session-aware; desktop AltServer/daemon data acquisition is a different architecture.
- No desktop/plugin/marketplace entitlement stack or alternate database imported. Marketplace installation evidence is not interchangeable with ordinary sideloading. No safe independent improvement selected; no AGPL source copied.
- Checkout removed before ForgeSign-iOS.

### 2. Mesutcydev/ForgeSign-iOS

- Reference `a2d3913d4a22e85051956dbbe1904436a42d3478`. [Inventory](Docs/source-audits/forgesign.json): 173 entries; two different, 171 absent; `App/` mapped. No root reuse license found; vendored component rights do not automatically license application-owned files.
- Scanned bounded transfer tests/network policy, certificate/OTA workflow and AltSign 503/client-identity patch. Existing implementation already bounds downloads and applies anisette identity/failover safeguards; replacing authentication/native OpenSSL bootstrap is not additive.
- No source copied. More detailed per-extension provisioning audit remains a candidate requiring current signer/UI integration and reuse review. No change to existing install evidence, libraries or dependency preparation.
- Checkout removed before BatSign.

### 3. 8yy/BatSign

- Reference `d60dbee57228e74d4502c24ff825f154fa33c45b`, GPL-3.0. [Inventory](Docs/source-audits/batsign.json) maps actual `Feather/` application paths.
- Scanned signing/update/health service layout and retry/revocation paths. Current app already has serial batch signing, certificate health, update scheduling, per-app holds and native activity reporting.
- Automatic certificate replacement/self-heal and silent installs alter identity and install policy; README promises alone do not establish safety or device success. These are not layered over preserved consent/evidence rules. No duplicate queue or service selected.
- Checkout removed before EnSign.

### 4. cc158999/EnSign

- Reference `f21cac6c24ac5b94619516dc4557ff8db2c929df`. [Inventory](Docs/source-audits/ensign.json): 36 entries, two different and 34 absent; documentation/assets/screenshots, no app source or root reuse license.
- Scanned English auto-update and URL-scheme documentation. Server-assisted self-update is not a local certificate utility, and documentation does not provide an audited backend implementation. Existing local signing/source-update paths preserved; no remote key upload introduced.
- Checkout removed before SignOs.

### 5. ihateios/SignOs

- Reference `a424b3542590ebab0ec46f6bfaf458556f2b11cb`, GPL-3.0. [Inventory](Docs/source-audits/signos.json), actual `Feather/` mapped.
- Scanned automatic-update manager, certificate status persistence and cloner/health layout. Existing Cloner, tweak tools and update scheduling cover these categories; no evidence of a safer independent replacement selected.
- Automatic certificate switching, network-derived status persistence and “data always survives”/speed claims are not adopted as guarantees. Existing verified-OCSP and identity-consent distinctions remain intact. No duplicate managers or native dependencies added.
- Checkout removed before SwiftIPA.

### 6. xsxs18-dev/SwiftIPA

- Reference `7b2ccbdd42fd23da1ae20f4316a300fecc505d89`, MIT (native dependencies retain their terms). [Inventory](Docs/source-audits/swiftipa.json), `SwiftIPA/` mapped.
- Scanned certificate/profile validation, inspector service and signing-cache keys/invalidation references. Existing app has pair review, expiry reminders, presets, bounded IPA inspection and original-preserving signing workspaces.
- Cached signed-output reuse is a candidate, not a safe standalone utility: validity depends on identity/profile/entitlements/tweak inputs and current pipeline integration. Adding an unused cache would not improve performance. Native Zsign/xtool replacement and duplicate certificate storage skipped.
- Checkout removed before wax-signer.

### 7. dylldev/wax-signer

- Reference `f5b745a15500cc48deda487ae6ad53e285d9fe6d`, Apache-2.0 with component notices. [Inventory](Docs/source-audits/wax-signer.json), `App/` mapped; other source/server/test directories inventoried unchanged.
- Scanned identity-readiness and expiry-reminder utilities, Keychain/OTA-host architecture and explicit evidence limits. Existing app already reviews identity/profile readiness, reminders and alternative install hosting.
- Shared public TLS-key feed, alternate server deployment and storage/keychain-model replacement are not independent improvements to the existing trust policy. No alternate install backend or competing reminder scheduler selected. Reference's device results do not certify this app.
- Checkout removed before BariStore.

### 8. barismd/BariStore

- Reference `aa1092c8ff348b31e49112a18460ae20c845766f`, MIT with component notices. [Inventory](Docs/source-audits/baristore.json): 113 entries; four different, 109 absent at original paths.
- Scanned a-Shell runtime/doctor, network/certificate references and launcher architecture. Current portal already packages an adapted terminal companion and its regression suite; original-path absence is not absence from the runtime archive.
- Runtime replacement, iOS-version assumptions and foreground execution requirements are not native-app enhancements. No second launcher, duplicate Python stack or untested runtime archive regeneration selected. Existing companion retained unchanged.
- Checkout removed before DefianceSign.

### 9. Ventspew/DefianceSign

- Reference `f56aae30baab1cf32e8d78e29446af5212aa9668`, GPL-3.0 plus component notices. [Inventory](Docs/source-audits/defiancesign.json), `DefianceSign/` mapped.
- Scanned certificate/Keychain storage references, utility layout, feature documentation and auxiliary service boundaries. Existing app has device-bound credential facilities and certificate review; wholesale persistence migration would change preserved behavior.
- No duplicate Keychain wrapper, certificate store, service deployment or alternate UI root selected. Marketing/privacy claims are not treated as an implementation or security audit. No native dependency changed.
- Checkout removed before SayoSign.

### 10. murk-sus/SayoSign

- Reference `69fb936b56992dc6d287c0fce56408de76374344`, GPL-3.0. [Inventory](Docs/source-audits/sayosign.json), `app/Sources/` mapped; C/Rust/core/test trees inventoried too.
- Scanned app-group authorization helper, Apple ID anisette/client identity references and native-engine layout. Existing entitlement/profile review and anisette failover cover the general utilities; replacement C signer, Rust auth and hooking engine are materially different dependencies.
- Deferred per-extension group/entitlement enforcement requires current signing pipeline integration and fixtures. No profile-derived group list is represented as permission to invent entitlements. Existing signing, hooks and localization remain untouched.
- Checkout removed before Apparition.

### 11. illixion/Apparition

- Reference `85cd669d8b8563bcb2ada927f6950f4737df1460`, MIT with dependency terms. [Inventory](Docs/source-audits/apparition.json): 517 entries, five different and 512 absent at original paths.
- Scanned anisette-source compatibility documentation, desktop/device/companion architecture, report-privacy fixtures and native/Rust source layout. Its paired-Mac anisette provider is a real separate service requirement, not a URL failover algorithm that can replace the current session-aware client.
- No Rust service/toolchain, remote credential bridge or native deployment stack transplanted. Existing on-device credentials, redacted diagnostics and install evidence remain untouched. Multi-platform companion pairing and richer redacted diagnostics are deferred integrations, not completed features.
- Checkout removed after review. All eleven Batch 5 repositories were cloned individually in order and removed before the next.

### Batch 5 selection and overall completion

**All five requested audit batches are 100% complete within their stated audit scope: 29 reference repositories inventoried and focused-reviewed.** This is not 100% feature parity, exhaustive line-by-line semantic review, or implementation of every candidate. Batches 1–2 have the selected functional changes recorded above; Batches 3–5 are audit-only. Batch 5 selected no independently reachable safe net-new integration consistent with untouched existing behavior. No stubs, duplicate structures or untested native scripts were added.

### Batch 5 local verification checkpoint

- 110 top-level Python tests pass; 15 CI-helper tests pass; packaged terminal-runtime regression suite: 144 tests pass, nine environment-dependent skips. Runtime suite emits unclosed socket/log ResourceWarnings; these are warnings, not native verification.
- Python pbxproj loading, unique IDs, 11 manifest revision/count checks, whitespace, checkout cleanup and byte-preservation checks pass. 374 Swift files grammar-scanned: six unchanged baseline parser diagnostics, no new diagnostic. No local Xcode/type checking claimed.
- Only additive README/tracker text and 11 new manifests; every existing implementation, test, workflow, service, resource and project file matches `c5bff12`. Zero deleted lines/files. No new Swift files or framework membership required.
- Final native workflow is explicitly dispatched after push because Docs/Markdown-only pushes are path-filtered. Device/simulator native jobs use macos-latest. End-to-end device signing/install/JIT/commerce are not established by an unsigned CI artifact; final CI/artifact evidence is reported separately.

## Odysseus capability wiring verification

Reference cloned to `/tmp/odysseus_verify`: `6ec6d6062ed6ccc3460fdb6b16323c03dbcc4cbd`; local checkpoint `ff1be92`. Checkout deleted after focused review. The earlier complete tracked-blob inventory remains `Docs/source-audits/odysseus.json`; this pass traces the requested main-screen capabilities rather than creating duplicate modules.

| Capability | Decision | Evidence / change |
| --- | --- | --- |
| Apple ID sign-in, device/App ID registration and development profiles | ALREADY COMPLETE (source wiring) | Settings → Apple ID & Accounts → ODAppleIDView → ODAppleIDManager; portal registers missing device/App ID and downloads Apple's profile. Seven-day expiry is Apple's free-account policy, not locally invented. |
| Password-protected p12 export with device authentication | ALREADY COMPLETE (source wiring) | ODAppleIDView authentication/password alerts → manager re-encrypts export; protected temporary file. Device-owner authentication may use passcode, not necessarily Face ID. |
| Real OCSP query/signature check/date/reason | ADDED / COMPLETED (trust-result gap) | Existing request/parser/SecKeyVerifySignature/trust code retained. Previously unverifiable signatures could still yield valid/revoked statuses; now only verified answers reach definitive status mapping, otherwise the check fails explicitly. Live responder/device validation remains external. |
| Warn / Block / Allow | ADDED / COMPLETED (key mismatch) | One-tap pipeline now reads the same ODRevocationPolicy as Settings and SigningHandler. Current policy falls back to the legacy choice until explicitly overridden; regression XCTest covers precedence. |
| Featured, New & Updated, Recently Added and category shelves | ALREADY COMPLETE (source wiring) | Store featured/chart presentation plus Store → Browse all apps → ODDiscoverView; no alternate root or shelf copy added. |
| Multi-source merge and source picker | ALREADY COMPLETE (source wiring) | ODCatalog.build groups offers, ODAppPageView lists “Available from N sources” and selects an offer for Get. |
| Library countdown and live OCSP badges | ADDED / COMPLETED | LibraryCellView now renders existing expiry pills and observed status results with timestamp; stale/unverified evidence is labelled Unknown / stale. Imported identity expiry is bounded by its profile expiry; saved Apple ID signing record supplies its own expiry. Refresh is scheduled once per Library appearance under the existing frequency policy, not once per row. |
| QR and bulk source import/export | ALREADY COMPLETE (source wiring) | Sources → Add → scanner and import/export section; existing implementations reused. |
| Native Get and iOS 26 glass | ALREADY COMPLETE (source wiring) | ODGetButton → download/import/sign/install pipeline; ODTheme/NimbleViews gate native glass by OS availability. No successful-install guarantee inferred from handoff. |
| Library header visibility | ADDED / COMPLETED (CI-observed gap) | Library uses inline navigation and a top safe-area Apps/Files picker rather than a crowded principal toolbar slot; existing header controls remain. Prior CI failed its Library picker/Settings reachability assertions; new CI must confirm this fix. |

These statuses mean implementations and entry points were inspected, not that live Apple authentication, signing, responder correctness, device trust or installation have been certified. Targeted fixes above are the decision-gate exception to preservation: no existing feature/file is removed, no new Swift module is introduced, and custom OmniSource/STVIP1/root/Vault/Cloner implementations remain untouched. Existing project membership already covers all edited files.

### Source-only recheck (CI deferred by request)

Re-cloned the same pinned upstream revision and verified every inventoried upstream blob hash against `Docs/source-audits/odysseus.json`. Current mapped comparison: 123 identical, 137 different, 56 absent at mapped paths; absent upstream paths are not evidence of absent capabilities because implementations and entry points differ. Consulted `Docs/integrity/ryuksign-file-audit.json`: all 365 baseline paths remain present. Presence does not imply byte identity with upstream.

The feature decisions above still apply, including the targeted fixes already committed in `58740ff`. No further confirmed Swift/UI gap was identified in this recheck; no implementation, project membership or custom feature was modified. No new Swift file or framework registration is needed. Password-protected export uses device-owner authentication (biometry or passcode); free-account profile lifetime is determined by Apple. OCSP signature/trust code exists, but this source review is not an independent protocol-security certification. Apple ID Library records currently show profile expiry; live OCSP badges are associated with imported certificate identities, not inferred from the currently selected Apple ID certificate for historical signing records.

Local validation: Python project parse passed; 529 tracked Swift files grammar-scanned with six previously known parser diagnostics, none in the files fixed by `58740ff`; 110 Python tests passed. Grammar parsing is not Swift type checking. Temporary checkout removed. No CI run triggered or awaited during this source-only pass; native/device acceptance remains outside this result.

## Odysseus root navigation design merge (source-only)

Reference: fresh clone of `mirazbakis/Odysseus` at `6ec6d6062ed6ccc3460fdb6b16323c03dbcc4cbd`. Revalidated 316 upstream blob hashes using the existing manifest. `Feather/Views/Odysseus/ODRootView.swift` uses native TabView, not a bespoke animated tab-button implementation: Discover/sparkles, Sources/globe.desk, Library/square.stack.3d.up.fill, Settings/gearshape.fill; Search role on iOS 18+, sidebarAdaptable on iPad, and onScrollDown minimization on iOS 26. Selection/glass animations are supplied by the OS; no invented animation layer was copied.

| Capability | Decision in this pass | Wiring / preservation |
| --- | --- | --- |
| Upstream root tab design and items | [ADDED / COMPLETED] | Opt-in Discover Navigation Layout in global Search → Customize Tabs; uses the existing main shell, not another root. Exact four default labels/icons, dedicated native Search role on iOS 18+, sidebar adaptation, availability-gated iOS 26 minimize/glass. Earlier systems use native tabItem fallback, as upstream. |
| Tab customization | [ADDED / COMPLETED] | Separate `.discover` order/visibility preference; original profile/default remains unchanged. All 12 destinations remain available as optional extras; four upstream primary tabs stay enabled. Discover layout Settings has a Customize Tabs entry for editing or exiting the layout. Existing baseline TabBarSettingsView is byte-preserved. Shared label/haptic preferences remain shared. |
| Apple ID login, device/App ID registration, profile signing | [ALREADY COMPLETE] | Existing Settings/ODAppleIDManager portal and signing paths retained. Seven-day free-account validity comes from Apple. |
| Protected p12 export | [ALREADY COMPLETE] | Existing password encryption and device-owner authentication retained; authentication supports biometry or passcode. |
| OCSP query, cryptographic verification, date/reason and policies | [ALREADY COMPLETE] | Prior `58740ff` trust-result/policy fixes retained without edits. No live responder/security certification inferred. |
| Discover shelves/categories and multi-source picker | [ALREADY COMPLETE] | Existing ODDiscoverView and ODSearchView are reused in the new layout; existing Store layout is unchanged. |
| Library expiry/status badges | [ALREADY COMPLETE] | Prior Library fixes retained. Imported-certificate OCSP evidence is not inferred for historical Apple ID signing records. |
| QR and bulk source import/export | [ALREADY COMPLETE] | Existing SourcesAddView/scanner retained, reachable from Sources tab. |
| One-Tap Get and Liquid Glass components | [ALREADY COMPLETE] | Existing pipeline and native availability-gated effects reused without replacing engines. |

No baseline implementation file is edited: checked against all 365 paths in `Docs/integrity/ryuksign-file-audit.json`. Only existing custom Swift files/tests and documentation changed; no new file, duplicate root or project/framework registration. Added native XCTest coverage for profile persistence/isolation and launch mapping; native tests are authored but not executed locally. Local Python tests: 111 pass; CI helpers: 15 pass. Python pbxproj parse and changed-Swift grammar checks pass; these are not Xcode type checking or pixel/device verification. Temporary checkout removed before commit. No CI run triggered/awaited and no push performed in this pass.

### Final execution-report recheck

Repeated the fresh-clone comparison at the same pinned upstream revision: all 316 inventoried regular blobs match their recorded hashes. All 365 baseline paths remain present. Existing implementations and the opt-in navigation merge from `7abe613` were rechecked; no new Swift/UI gap was identified, so this repeat adds only audit text. The current pass changes no baseline or custom implementation file. Earlier targeted edits in `58740ff` did change Library baseline-derived files; preservation here means retaining those existing features, not claiming byte identity with the original upstream repository.

Verification repeated: 111 Python tests pass; 15 CI-helper tests pass; Python pbxproj loading and explicit-ID uniqueness pass; all cumulatively edited Swift files pass grammar parsing. The reference checkout was deleted. No Swift file was added, so no PBXFileReference/PBXGroup/PBXSourcesBuildPhase or Apple framework change was required. Native XCTest sources are present but have not been executed as part of this source-only review. No CI run is requested or awaited. The report commit uses `[skip ci]` so the requested branch push does not request push/pull-request CI builds.

Execution inventory since `ff1be92` (every changed tracked path; no created/deleted tracked files):

- `RyukSign/Backend/Certificates/ODOCSPChecker.swift`: require verified OCSP signature/trust result before definitive status mapping; used by certificate checks and signing gates (`58740ff`).
- `RyukSign/Backend/Certificates/ODRevocationPolicy.swift`: preserve legacy policy until explicitly overridden by current Settings preference (`58740ff`).
- `RyukSign/Backend/Odysseus/ODSignPipeline.swift`: use current Settings policy for One-Tap Get/signing (`58740ff`).
- `RyukSign/Views/Library/LibraryCellView.swift`: render profile-bounded expiry, trusted/fresh imported-certificate status and checked/revoked details; Apple ID signing-record expiry fallback (`58740ff`).
- `RyukSign/Views/Library/LibraryView.swift`: single scheduled status refresh and safe-area Apps/Files picker rather than crowded principal item (`58740ff`).
- `RyukSignTests/NativeRuntimeTests.swift`: native policy-precedence regression test (`58740ff`); not locally executed.
- `RyukSign/Backend/Modular/TabCustomizationManager.swift`: independent Discover profile, primary items, persistence/reset and profile-aware launch mapping; existing Customize Tabs wrapper hosts opt-in controls (`7abe613`).
- `RyukSign/Views/Modular/SofuModularRootView.swift`: same-shell native Discover layout, exact upstream primary labels/icons, native Search/sidebar/minimize, older-system fallback and Settings customization entry (`7abe613`).
- `RyukSignTests/SofuModularTests.swift`: native profile-isolation/persistence/primary-item/launch tests (`7abe613`); not locally executed.
- `tests/test_modular_additions.py`: source assertions accept the profile-specific fallback and explicit existing preference bindings, retaining other owner guards (`7abe613`).
- `tests/test_native_store_polish.py`: source assertions cover opt-in layout, independent preferences, symbols, reused destinations and native behavior (`7abe613`).
- `README.md`: user entry points and verification limitations (`c430d9a`, `7abe613`).
- `SOURCE_AUDIT_TRACKER.md`: feature decisions, comparison evidence, preservation limits and execution inventory (`58740ff` onward).

The pre-existing untracked `Docs/integrity/` reports were read but not modified or included in these commits. Zero deleted files does not mean zero removed lines: the diff includes targeted line replacements, reported explicitly in the final diff statistics.

## KorSign capability completion (source-only)

Reference: `korboybeats/KorSign` at `f20892f43177476ef769b2ac76fc038f87d963ec`, GPL-3.0. Fresh clone `/tmp/korsign_verify`; all 469 inventoried regular blob hashes match `Docs/source-audits/korsign.json`. Current mapped comparison: 92 identical, 240 different, 137 absent at mapped paths; two submodule entries remain outside that regular-file count. Mapped absence is not proof of absent functionality.

The user explicitly approved targeted baseline edits after the audit demonstrated that strict byte-preservation blocked the missing integrations. All 365 baseline paths remain present. Existing app features are retained; 37 baseline-derived files receive targeted changes in this pass, including routing existing haptic calls through the existing preference policy. No new file, replacement root, model migration, vendored ZIP fork, Rust script, IDeviceKitten slice, project or workflow change is introduced.

| Requested capability | Decision | Main-screen wiring / scope |
| --- | --- | --- |
| Extraction pause, resume and stop | [ADDED / COMPLETED] | Download owns NSCondition-based control; existing ZIPFoundation extraction checks at chunk progress and entry boundaries; cancellation wakes paused worker, cleanup waits for unwind, and move seals the control before committing. Expanded download card exposes controls. Existing Zip remains available for other operations. |
| Coalesced import progress | [ALREADY COMPLETE] | Existing ProgressGate and main-thread observation retained with 256 KiB extraction buffers. No comparative speed claim or benchmark. |
| Bubble/card icon preview | [ADDED / COMPLETED] | Bounded Info.plist and embedded PNG preview extraction with CRC checks; observed icon appears in bubble badge and expanded card. Asset-catalog-only icons honestly fall back to normal progress UI. |
| Library → Installation settings | [ADDED / COMPLETED] | Direct toolbar button plus import-menu action present the existing InstallationView. |
| Preferred Library import action | [ADDED / COMPLETED] | Tap + uses remembered Files/URL/file-manager choice; hold opens menu and preference picker. Existing import actions remain. |
| Picker on launch/reopen/after install | [ADDED / COMPLETED] | Existing launch preference now has a consumer; queue-owned pending request selects Library and presents while active/idle. Added separate reopen and after-install toggles. Foreground transitions, not transient inactive events, request reopen. After-install waits for panel dismissal/cleanup. |
| Auto-close installation panel | [ADDED / COMPLETED] | Existing preference now consumed after successful/unverified finished runs, not failed runs. Next-import also dismisses the panel when necessary. |
| Sequential installs | [ALREADY COMPLETE] | Existing InstallQueue and batch engine retained; unverified outcome advances without claiming success. |
| Finished — check Home Screen fallback | [ADDED / COMPLETED] | AppInstaller exposes explicit unverified outcome after delivered payload/progress disappearance; card shows fallback without Open-as-confirmed button. Pipeline gets an unverified diagnostic, not a false installed state. Timeouts without sufficient delivery evidence remain failures. |
| Optional Home Screen minimization | [ADDED / COMPLETED] | Reuses existing UIApplication suspend helper after foreground return plus payload/install evidence, with delay and opt-in preference. iOS exposes no authoritative install-prompt-dismiss callback; this readiness inference requires device validation. |
| Delete signed copy only after confirmation | [ADDED / COMPLETED] | Only confirmed installed result registers ownership and stages InstallCleanup. Unverified/cancelled/failed copies remain. Batch unverified result is reported as unverified error and never stages deletion. |
| Auto-Sign removes unsigned input only after success | [ALREADY COMPLETE] | AutoSignManager success guard precedes deleteApp; failed input remains. No edit to this already-complete manager. |
| Safe Free Up Space | [ADDED / COMPLETED] | Work leases cover downloads/imports/signing/installation/self-update; shared lock excludes cleanup and newly starting workers. Bulk safe categories narrowed to caches/logs, preserving untracked temporary/pending work. Manual storage deletion also refuses active work. |
| Granular haptics | [ADDED / COMPLETED] | Existing settings/policy retained. Bypassing app-owned feedback calls now route through navigation/action/result categories; existing legacy migration runs from shell startup. OS-owned control haptics are not suppressed. |
| Custom theme color matching | [ADDED / COMPLETED] | Convert selected wide-gamut UIColor to clamped six-digit sRGB before saving existing tint key; no theme replacement or palette migration. |
| FilePickerFix | [ALREADY COMPLETE] | Existing tweak resource/build phase and TweakHandler injection retained untouched. |
| Malformed-import protections | [ALREADY COMPLETE] | Existing archive signature, path traversal/symlink, entry-count, size and metadata gates retained; extraction additionally validates entry CRC. |
| Clean export names | [ALREADY COMPLETE] | Existing ArchiveHandler bounded App Name Version.ipa, collision-safe move/error handling retained untouched. |
| Revision-aware updates / ignores | [ADDED / COMPLETED] | Self updater recognizes -rN, compares numerically, selects highest eligible release and keeps exact revision identity in existing ignore set. Nonstable channel routing retained; adapter updated and idempotency tests pass. Source-catalog version semantics are not replaced by this self-update rule. |
| Transfer-size/state diagnostics | [ADDED / COMPLETED] | Completed/failed transfer sizes, HTTP status or error domain/code and extraction timing/bytes supplement existing install-state evidence without logging account secrets. Concurrent staging gets unique subdirectories. |
| Direct Activity Logs Share | [ADDED / COMPLETED] | Toolbar Share sits beside existing ellipsis menu; both reuse one redacted, protected-file export helper. |
| Prebuilt IDeviceKitten | [ALREADY COMPLETE] | Slices/build integration retained; no Rust scripts or native dependency swap. |

### Validation and limitations

- Python test suite: 112 pass; CI-helper suite: 15 pass. Native XCTest cases authored for cooperative pause/resume/cancel/commit, cleanup leases, real ZIP fixture extraction/permissions, wide-gamut tint conversion, haptic preferences and revision comparison; not executed without Xcode.
- Python pbxproj parse and explicit object-ID uniqueness pass. Project unchanged: no newly added Swift file or framework requires registration.
- Changed Swift grammar checked against HEAD: no new diagnostics; known parser limitations are not native compiler failures and do not prove native type correctness.
- Existing 365 baseline paths remain; no tracked file is deleted. Temporary reference/API verification checkouts removed before commit. No CI triggered or awaited; commit uses `[skip ci]` and is not pushed by this pass.
- No native build, runtime extraction speed comparison, live OTA/Apple prompt, SpringBoard/biometry or physical-device acceptance is claimed. Full native verification is still required when the user lifts the CI hold.

### Exact file-by-file execution log

Every path below was modified, not created. Haptic-only files preserve their existing actions and replace bypassing feedback calls with existing AppHaptics policy calls.

- `README.md` — User entry points, safe-cleanup scope and source-only validation limits.
- `RyukSign/Backend/AppleID/SofuAccountRefreshCoordinator.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Backend/Observable/AppInstaller.swift` — Explicit unverified outcome, confirmation-only success, prompt-readiness minimization and installation work lease; Library install panel.
- `RyukSign/Backend/Observable/BatchJobRunner.swift` — Reports unverified installation as unverified error without staging deletion; batch install flow.
- `RyukSign/Backend/Observable/Download.swift` — Condition-based import control with commit boundary, preview publisher and guarded work-lease lifetime; all existing downloads/imports.
- `RyukSign/Backend/Observable/DownloadManager+Delegates.swift` — Unique staging directories, safe suggested filename, transfer size/state logs and failed-transfer lease release; network download callbacks.
- `RyukSign/Backend/Observable/DownloadManager.swift` — Route pause/resume/cancel to extraction control, wait for worker unwind and avoid treating cancellation as successful import; import cards and bubble. Import error haptic now uses policy.
- `RyukSign/Backend/Observable/InstallQueue.swift` — Pending automatic-import requests, foreground/launch scheduling, unverified result handling, confirmation-only cleanup, delayed panel retirement and next-picker request; existing queue window.
- `RyukSign/Backend/Observable/SelfUpdateManager.swift` — Revision comparison/selection/identity and self-update work lease; Settings update flow, existing channel isolation preserved.
- `RyukSign/Backend/Observable/StorageManager.swift` — Lock-coordinated work leases and cleanup exclusion, cache/log-only safe bulk scope and protected manual deletion; Settings Storage.
- `RyukSign/Backend/Storage/Storage+Certificate.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Backend/Storage/Storage+Imported.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Backend/Storage/Storage+Signed.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Backend/Storage/Storage+Sources.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Extensions/Color+userTint.swift` — Bounded sRGB conversion helper for wide-gamut picker colors; Appearance custom tint.
- `RyukSign/RyukSignApp.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Utilities/CertificateAutoImporter.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Utilities/FR.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Utilities/Handlers/AppFileHandler.swift` — Existing ZIPFoundation entry extraction with pause/cancel checkpoints, CRC verification, bounded icon preview, coalesced progress, commit boundary and work lease; every IPA import.
- `RyukSign/Utilities/Handlers/SigningHandler.swift` — Work lease protects signing files against cleanup; existing signing engines and options unchanged.
- `RyukSign/Views/Common/Toast/Toast.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Download/DownloadBubbleView.swift` — Observed import-icon badge in existing bubble; existing progress ring retained.
- `RyukSign/Views/Download/DownloadItemCardView.swift` — Observed icon preview and extraction pause/resume controls in expanded card.
- `RyukSign/Views/Download/DownloadPhaseStyle.swift` — Cancel availability follows real import control/commit boundary; all existing download item controls.
- `RyukSign/Views/Download/DownloadProgressModel.swift` — Observe icon changes through existing main-thread coalescing model; bubble/card UI.
- `RyukSign/Views/Library/Batch/BatchSignView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Library/Install/InstallCardView.swift` — Unverified finished label/question symbol and no confirmed Open button; Library installation panel.
- `RyukSign/Views/Library/LibraryCellView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Library/LibraryView.swift` — Preferred-action primary + button/hold menu, direct Installation toolbar action, active/idle automatic picker consumer; existing Library, Files and URL actions retained. Existing feedback routed through policy.
- `RyukSign/Views/Modular/HomeDashboardView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Modular/SofuModularRootView.swift` — Consume pending queue requests to select Library; initialize launch automation and existing haptic preference migration. Existing navigation profiles retained.
- `RyukSign/Views/Odysseus/Design/ODTheme.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Settings/Appearance/AppearanceView.swift` — Save selected custom tint through sRGB helper; existing ColorPicker.
- `RyukSign/Views/Settings/Installation/InstallationView.swift` — Launch/reopen/after-install/panel-close/minimize toggles using consumed preference keys; Settings and Library toolbar.
- `RyukSign/Views/Settings/Logs/LogsHistoryView.swift` — Direct Share beside menu; one redacted protected export helper for both entry points; Activity Logs.
- `RyukSign/Views/Settings/Storage/AutoCleanupView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Settings/Storage/StorageView.swift` — Accurate cache/log-only confirmation and no false success when active-work cleanup is skipped; Free Up Space.
- `RyukSign/Views/Signing/SigningView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Sources/Apps/DownloadButtonView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Sources/Apps/SourceUpdatesView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Sources/Apps/UpdateAllView.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSign/Views/Sources/SourcesAddView+Repositories.swift` — Haptic-only integration: existing screen/storage/certificate feedback now respects navigation/action/result preferences; action logic and existing UI are unchanged.
- `RyukSignTests/NativeRuntimeTests.swift` — Native tests for control state, cleanup exclusion, revision identity, sRGB/haptics and ZIP fixture/permissions; authored, not locally run.
- `SOURCE_AUDIT_TRACKER.md` — Pinned-reference comparison, feature matrix, authorization/preservation evidence and complete execution log.
- `scripts/configure_channel.py` — Keep existing release-channel adapter idempotent against revised updater source; no workflow/build transport changes.
- `tests/test_native_store_polish.py` — Source regression checks for actual extraction control, cleanup, preferred import and direct redacted log sharing; local Python suite.

Additional local packaged-runtime regression suite: 144 tests pass with nine environment-dependent skips. This is separate from native XCTest execution. Final grammar review compares error nodes with the pre-pass commit, rather than claiming unchanged baseline parser diagnostics are compiler validation.

## NexStore native integration verification

Reference: `NexSideloading/NexStore` at `d4c7fc15cf187de1f0704ed6d23b36236e614a16`, GPL-3.0. Fresh checkout `/tmp/nexstore_verify`; all 220 regular blobs match the existing 222-entry manifest `Docs/source-audits/nexstore.json` (two entries are submodules). Mapped comparison remains 34 identical, 148 different, 38 absent at mapped paths. This is a source inventory, not native/runtime certification.

The user approved inclusion of three narrow baseline-derived wiring edits after the preservation conflict was identified: AppInstaller, SettingsView and CertificatesInfoView. All 365 baseline paths remain present. Existing Odysseus/KorSign/custom flows remain in place. No replacement manager for OCSP, new root, new Swift file, new framework, native slice, project or workflow change is introduced. Other edits repair confirmed gaps in existing additive files.

| Capability / fix | Decision | Evidence / implementation |
| --- | --- | --- |
| Dynamic DNS provider request | [ADDED / COMPLETED] | Existing unused helper used GET; upstream requires POST enablePPQ. Strict allowlist, bounded timeout, HTTP status handling and coalesced visible acknowledgement/error state. Enabled existing preference is now consumed before server installs only, never exports or idevice. No arbitrary ten-second sleep or success guarantee copied. |
| DNS profile generation | [ADDED / COMPLETED] | Validate endpoint ID, build XML through PropertyListSerialization, export unique protected files only on explicit Prepare. Existing profile identity/removability retained. No interpolation of arbitrary XML/path/query input. |
| Native DNS Settings/Certificates wiring | [ADDED / COMPLETED] | Settings adds existing DNS banner/configuration entry; unified Certificates hub already hosts that same banner. Native NavigationStack/Form/Section/Toggle/LabeledContent/ShareLink, inherited accent, standard type styles and SF Symbols; no foreign palette/cards added. |
| DNS status/guidance | [ADDED / COMPLETED] | Removed green protection claim inferred from available VPN interfaces. Route is observational only; profile/filtering status always unverified. Provider acknowledgement is explicitly HTTP evidence, not protection. Guidance explains manual profile installation, DNS privacy, Apple-service side effects, blocked OCSP and inability to restore revoked certificates. Domain list retained as reference, not claimed as enforced rules. |
| Real local OCSP and signature verification | [ALREADY COMPLETE] | Existing Apple responder/parser/cryptographic checks retained. NexStore's checker posts p12 bytes and password to certchecker.novadev.vip; that path was not run, copied or used. No signing material transmitted. This review is not independent protocol-security certification. |
| Certificate detail badges | [ADDED / COMPLETED] | Existing certificate-details Form now hosts shared CertificateOCSPSection with existing NBPillView, inherited accent/semantic error/secondary colors, timestamps/responder/revoked date/reason and manual refresh. Optional automatic refresh honors enabled frequency; no fabricated Valid from saved flag. Saved flag remains separately labelled. |
| OCSP cache correctness | [ADDED / COMPLETED] | Shared freshness predicate rejects future checkedAt, implausibly future producedAt (five-minute clock tolerance), expired nextUpdate, old or unverified evidence. Scheduled refresh no longer treats those as fresh; simultaneous checks coalesce by identity key. Signing cache now uses the same freshness test and current Settings policy instead of the legacy preference for the fetch decision. |
| Signing compatibility / Liquid Glass | [ALREADY COMPLETE] | Existing SigningOptionsView and SigningHandler compatibility/Mach-O patching already implement upstream category and additional options; unchanged. |
| Files app support | [ALREADY COMPLETE] | Existing signing toggles → InfoPlistPlan.apply set UISupportsDocumentBrowser and UIFileSharingEnabled; unchanged. |
| Local server / plistworker route | [ALREADY COMPLETE] | Existing ServerInstaller/ManifestService use query-item encoding and service fallback; reference force-unwrapped/double-encoded fixed-host route is not an additive reliability fix. Existing TLS/install evidence and KorSign queue retained. |
| Repository/source handling | [ALREADY COMPLETE] | Current catalog merging, import validation, source picker and source controls cover reviewed reference behavior. No additional reference-specific repair demonstrated, so no duplicate UI or networking added. |
| Certificate info / native polish | [ADDED / COMPLETED] | Native detailed evidence adopted through existing form/pill primitives rather than remote-checker branding or a second certificate-card hierarchy. Existing entitlement/device/profile sections retained. |

### Exact file-by-file execution log

Every listed path is modified, not created:

- `RyukSign/Utilities/NovaDNSDynamic.swift`: validated resolver/profile serialization, unique export, allowlisted POST protocol, bounded status-aware request and coalesced NovaDNSRequestStatus; consumed by DNS controls and opted-in server installation.
- `RyukSign/Views/Settings/Certificates/DNSProtectionBannerView.swift`: native configuration sheet, explicit profile preparation/sharing, observed route/provider HTTP evidence and honest guidance; same view in Settings and unified Certificates hub.
- `RyukSign/Views/Settings/SettingsView.swift`: adds the existing Configure entry adjacent to the retained Dynamic DNS toggle; General section.
- `RyukSign/Backend/Observable/AppInstaller.swift`: consumes opt-in provider request before server install; retains cancellation/preflight/fallback/queue behavior and proceeds normally on DNS request failure with a diagnostic.
- `RyukSign/Backend/Certificates/ODOCSPChecker.swift`: adds result freshness predicate; existing cryptographic network/parser implementation retained.
- `RyukSign/Backend/Certificates/ODCertificateStatusStore.swift`: coalesces in-flight checks and refreshes stale/unverified/expired evidence under the existing frequency policy; existing persistence/notifications/flag synchronization retained.
- `RyukSign/Backend/Odysseus/ODSignPipeline.swift`: signing-cache lookup uses freshness predicate; fetch decision uses current policy like the existing gate, fixing a remaining legacy-key mismatch.
- `RyukSign/Views/Settings/Certificates/CertificatesHubView.swift`: adds reusable native certificate-status Section in the existing additive file; not a duplicate root or manager.
- `RyukSign/Views/Settings/Certificates/Info/CertificatesInfoView.swift`: inserts that Section and distinguishes saved revoked flag from current evidence; existing profile/entitlement/Files sections retained.
- `RyukSignTests/NativeRuntimeTests.swift`: native tests for plist shape/removability, unsafe endpoint rejection, unique export, POST request privacy and freshness boundaries; authored, not run locally.
- `tests/test_native_store_polish.py`: source regressions for native entry points, honest DNS labels, POST protocol, no remote checker, cache coalescing/freshness and current signing policy.
- `README.md`: user entry points, privacy/protection caveats and link to this report.
- `SOURCE_AUDIT_TRACKER.md`: pinned comparison, feature decisions, authorization/preservation evidence and complete execution log.

### Local verification

Python tests: 113 pass; CI-helper tests: 15 pass. Python pbxproj loading and explicit object-ID uniqueness pass. Edited Swift grammar has no new diagnostics versus pre-pass HEAD; grammar parsing is not Swift type checking. All 365 baseline paths remain present; no tracked file deleted. No new Swift files/frameworks require registration. The reference checkout is removed before commit. No CI dispatched, triggered or awaited; commit uses `[skip ci]` and is not pushed in this pass. Provider/resolver availability, actual DNS profile installation/filtering, Apple OCSP behavior, native visuals and device signing/install remain unverified. No provider API or private certificate service was called during the audit.

## Ksign verification and source UX gap-fill

Reference: `Nyasami/Ksign` at `c14dedc0c9dadb669021cce83435b14f781b8412`, GPL-3.0. Fresh shallow clone in `/tmp/ksign_verify`; same reference as the existing full inventory `Docs/source-audits/ksign.json`. Verified SHA-256 for all **251 regular blobs** (253 entries including two submodules). Current mapped comparison: **42 identical, 116 different, 93 absent at mapped paths**. Missing mapped paths do not establish missing capabilities. Source inspection and local checks are not native/device certification.

### Decision table and end-to-end wiring

| Capability | Decision | Existing flow / confirmed completion |
| --- | --- | --- |
| Dylib/deb injection | [ALREADY COMPLETE] | Signing → Tweaks → manual documents or library specs → TweakHandler; deb extraction, injection targeting and dependency handling already exist. No parallel importer added. |
| Framework injection | [ALREADY COMPLETE] | Existing TweakExtractor/extraction and Web Manager supply library framework entries → Add From Library → TweakInjectionSpec → TweakHandler framework placement/load command. Manual + remains a dylib/deb picker; existing framework route is documented in TweakDetailView. No duplicate folder picker added. |
| Plug-in stripping | [ALREADY COMPLETE] | Signing → Advanced → Frameworks & PlugIns toggles → Options.removeFiles → SigningHandler removal; quick presets also support removing app extensions. |
| Watch app stripping | [ALREADY COMPLETE] | Advanced → Strip Embedded Watch/ Bundles → IPASlimmerService.stripWatchBundles → SigningHandler calls slimAppBundle. Existing invalid-placeholder cleanup retained. |
| Custom bundle ID / cloning / randomization | [ALREADY COMPLETE] | Existing identity/property editor, cloner and identifier protections feed signing options and InfoPlistPlan. No second randomizer added. |
| Custom app icons | [ALREADY COMPLETE] | Existing signing icon binding/picker and preset icon → SigningHandler icon modification. Unchanged. |
| AltStore repository decoding | [ALREADY COMPLETE] | Existing ASRepository app/version model is consumed by add-source validation, cached/network source loading and catalog. Canonical fields and version priority retained. |
| ESign source-list import / icon caching | [ALREADY COMPLETE] | Existing ASDeobfuscator/ASDecrypt import URLs and shared Nuke ImagePipeline cache; bounded custom AppImageCache remains unchanged. Encrypted source-list import is not claimed as arbitrary encrypted JSON decoding. |
| Common ESign/Scarlet-style JSON compatibility | [ADDED / COMPLETED] | Shared ASRepository accepts bare nonempty app arrays and data arrays; App accepts bundleID/bundleid, down/download, icon aliases and missing icons. Canonical keys have priority. No claim that Ksign independently supports these aliases; these are self-audit gap fills. Categorized/dictionary/proprietary schemas remain unsupported unless they match these explicitly documented shapes. |
| Screenshots / gallery metadata | [ADDED / COMPLETED] | Replaced explicit screenshots-decoding stub with string/object/mixed/device lists, ordered deduplication and web-URL filtering. Populates legacy screenshotURLs only when absent/empty, retaining device lists. Existing Sources detail/preview and Discover galleries now receive data without any UI restyling. |
| Source health / dead-link handling | [ADDED / COMPLETED] | Existing HTTP errors/cache fallback previously logged failures but gave no source-row evidence. Loader now publishes sanitized failure/time keyed by original URL; existing row displays secondary native caption/SF Symbol. Keeps loaded apps, clears error on successful refresh, prunes deleted URLs. Covers official catalog and regular fetch. No automatic deletion or false permanent-dead claim, no per-app URL health crawler. Existing pull-to-refresh is the retry mechanism. |
| Search/filtering | [ALREADY COMPLETE] | Existing source/app searchable lists, UIKit list support and ODCatalog search/merge/categories retained. No unsupported speed claims or replacement search index. |
| Certificate expiry reminders | [ALREADY COMPLETE] | Existing Certificates toggle → CertificateReminders; import/delete, nickname edits and app lifecycle reschedule; 24-hour/expiry notifications, serialized stale-request removal and 40-request cap. Permission denial remains respected. No extra notification scheduler added. |
| Quick-sign presets | [ALREADY COMPLETE] | Signing toolbar quick presets and saved SigningPresetsMenu → temporary options/icon → signer; Settings → Signing Options → Presets management. No duplicate presets model. |
| Large-IPA handling | [ALREADY COMPLETE] | Existing disk preflight, ZIPFoundation 256-KiB streamed entry extraction with CRC and pause/cancel checks, bounded icon metadata reads, unique work directories and serialized pipeline retained. This does not certify all native signer peak memory use or zip-bomb resistance. |
| Orphan prevention | [ALREADY COMPLETE] | Existing StorageWorkLease registration protects active imports/signing/install work from cleanup; unique workspace cleanup, ownership-aware leftovers and confirmed-only signed-payload deletion remain. No Ksign shared-Payload repacking or destructive destination replacement adopted. |

### Preservation authorization and exact execution log

The user approved targeted edits to the existing shared parser, then separately approved refresh-failure wiring in the existing source view model/row. These are the only three application-code paths modified, and all three are baseline-derived according to `Docs/integrity/ryuksign-file-audit.json`. All **365 baseline paths** remain present. Existing Odysseus/KorSign/NexStore/custom implementations and their files remain unchanged in this pass. Preservation means no deletion/replacement of feature flows, not a claim that approved files are byte-identical.

Every path below is an existing modified file:

- `AltSourceKit/Sources/AltSourceKit/Models/ASRepository.swift`: shared decode support for list/data wrappers and common aliases, optional icons, description fallback; complete screenshot decoder and legacy gallery-property fallback. Existing source-import validation, network loading and disk-cache decode already use this model, so no disconnected parser or additional root is introduced.
- `RyukSign/Views/Sources/SourcesViewModel.swift`: in-memory RefreshFailure model, sanitized category/HTTP reason, timestamp; sendable tuple outcomes from child tasks, publication on main-actor fetch path; preserve previous apps, clear errors on success and prune removed sources. Existing official/public routing, authenticated regular routing, cache, batching and refresh semantics retained.
- `RyukSign/Views/Sources/SourcesCellView.swift`: native VStack/Label caption in the existing row, secondary semantic color and combined accessibility; observes existing shared view model. No new theme, card, banner, branding or replacement screen.
- `RyukSignTests/NativeRuntimeTests.swift`: five XCTest cases covering canonical priority/version selection, aliases/wrappers/missing icons, screenshot mixtures/deduplication/unsafe URLs, device groups/legacy priority, malformed/empty/PAL rejection. Authored but not run locally.
- `tests/test_native_store_polish.py`: source regression for aliases, stub removal, gallery-property wiring, retained cached apps and native failure row.
- `tests/test_vip_payload.py`: updates existing official public-catalog assertion from try? to explicit do/catch and requires failure handling; official routing still asserted.
- `README.md`: exact supported formats, native gallery/status behavior and retry/dead-link caveat.
- `SOURCE_AUDIT_TRACKER.md`: reference evidence, decision matrix, authorization and complete file-level wiring inventory.

### Verification limits

114 Python tests and 15 CI-helper tests pass. Python pbxproj parse and explicit object-ID uniqueness pass; edited Swift grammar has no new diagnostics versus pre-pass HEAD. Native XCTest cases have not been executed: no Swift/Xcode compiler is available here, so no type-check, device appearance, notification delivery, injection, peak-memory or signing/install runtime certification is claimed. No live repository health requests were needed for this patch. No new/deleted files or Swift sources/frameworks/project entries; existing Swift package and target membership retained. Protected native dependency slices and workflows unchanged. Temporary Ksign checkout removed before commit. No CI dispatched/awaited; commit uses `[skip ci]`, and no push is performed.

### Ksign repeat-request verification — 2026-12-04

Re-cloned `Nyasami/Ksign` into `/tmp/ksign_verify` after implementation commit `8a96eaa6d53cb1a8476c9b7d2ca0eb041d03f4f2`. Upstream remains `c14dedc0c9dadb669021cce83435b14f781b8412`; all 251 regular-file hashes match the pinned inventory. Current mapped comparison remains 42 identical, 116 different and 93 absent at mapped paths (two submodules excluded).

Decision gate for this repeat: **[ALREADY COMPLETE]** for the supported capabilities in the table above, including the prior pass's JSON aliases/wrappers, screenshot decoding/gallery properties and native source-refresh failure row. Rechecked injection framework dispatch, Watch-strip setting-to-signer path, preset consumers, reminder lifecycle hooks, streaming archive extraction and failure publication/row consumption. No additional demonstrated gap warrants a change; no duplicate feature or parser introduced. The supported-format and native-runtime limitations above still apply; this is not universal repository-schema or memory-safety certification.

Execution log: only `SOURCE_AUDIT_TRACKER.md` is modified to record this repeat verification. All Swift/UI files, tests, README, 365 baseline paths, existing additions, project, frameworks, native slices and workflows remain unchanged in this pass. Re-ran local Python tests (114 pass), CI-helper tests (15 pass), Python pbxproj parsing/object-ID uniqueness, and grammar comparison of the four Swift files from the prior implementation (no new diagnostics). No Swift/Xcode compiler or device tests were run. Temporary checkout removed before commit. Documentation-only commit uses `[skip ci]`; no CI dispatch/wait or push performed. Pre-existing untracked `Docs/integrity/` remains excluded.

## BatSign complete-capability verification and targeted completion — 2026-12-04

Fresh `git clone --depth 1 https://github.com/8yy/BatSign.git /tmp/batsign_verify`, revision **d60dbee57228e74d4502c24ff825f154fa33c45b**, GPL-3.0. All **248 regular blobs** verified against the existing 250-entry `Docs/source-audits/batsign.json` (two submodules excluded). Mapped comparison: **47 identical, 131 different, 70 absent at mapped paths**. Inventoried all 137 upstream application Swift files, including the BS shell/queue/watcher/ledger, background processing and ancillary source/signing/settings screens. Missing mapped paths are not proof of missing capability.

This corrects the historical inventory's broad category-level coverage: ledger callers, real intent execution, certificate-continuity policy, recovery metadata and install-window consumers had genuine gaps. User explicitly authorized targeted edits to existing files after those gaps were reported. No new Swift source, framework, replacement dependency, duplicate queue, duplicate theme or additional root was created. Existing implementation paths remain; approved changes below are not a claim of byte-for-byte preservation.

### Feature decision table

| Capability | Decision | Main-app wiring / scope |
| --- | --- | --- |
| Per-app certificate continuity | [ADDED / COMPLETED] | Existing pin preference consumed by automatic import signing and default source Get pipeline. Select newest retained matching signed copy, reuse certificate relationship and exact bundle ID, prevent conflicting bundle-ID plist overrides; invalid pinned signing identity fails closed. Explicit identity selection is not overridden. No guarantee of container/keychain continuity. |
| Automatic certificate Self-Heal | [ADDED / COMPLETED] | Native opt-in App Updates toggle/manual check → existing foreground coordinator → local OCSP store → fresh valid same-team replacement → existing ODSignPipeline, keeping ID and old archive → normal install queue/window. Six-hour per-archive attempt throttle and newest-copy check. Runs while active/unlocked, respects hold; does not create certificates, switch teams or silently bypass iOS consent. |
| Tweak Vault and one-tap injection | [ALREADY COMPLETE] | Existing Tweaks library/import/extraction/default rules → Add From Library → per-tweak injection specs → signing handler. Existing deb/dylib/framework support richer than a second vault. Unchanged. |
| Transient signing retry | [ADDED / COMPLETED] | Existing AutoSignManager and ODSignPipeline retry once after one second for allowlisted network/POSIX busy/interrupted/try-again errors (bounded underlying-error traversal). Never retry cancellation, no-space, deterministic sign failure or certificate failures as transient. Shared Apple signing-operation gate protects automatic signing. |
| Download handover/relaunch rescue | [ADDED / COMPLETED] | Existing URLSession/resume bytes lacked reconstructible metadata/task mapping. Protected hashed metadata and resume filenames, task descriptions/background task reassociation, recovered paused models and network-path retries added. Existing callbacks still verify hashes/import. Recovered transfers intentionally use Add to Library, not restored installation authorization. Completion/cancel retires metadata. Server/iOS resume limitations remain. |
| Install ledger/relaunch reconciliation | [ADDED / COMPLETED] | AppInstaller records baseline/expected evidence before install work; confirmed installed outcome marks completed. Failure/cancel/unknown does not invent completion. Existing launch hook now compares changed installed version/build plus matching expected build/team; same-build or unavailable evidence stays pending. Native ledger view linked from App Updates. Completed history bounded, unresolved entries retained. |
| Unified OneView/progress/Speed/ETA/Live Activities | [ALREADY COMPLETE] | Existing OD source Get → download/import/sign/install phase reporting, in-app progress/queue and DownloadManager ActivityKit speed/ETA; existing Live Activity target retained. No BatSign-branded second overlay. Instant phases need not have meaningful transfer ETA. |
| Certificate health expiry/reminders | [ALREADY COMPLETE] | Existing certificate cells use native expiry progress/pills (not copied foreign rings); existing CertificateReminders lifecycle/import/delete hooks schedule bounded notifications. Verified local OCSP details retained. |
| Per-app Skip This Version | [ADDED / COMPLETED] | Existing update context menu → persisted version map → checker snapshot/candidate filter. Newer non-skipped versions can surface. Clear action in App Updates. |
| Hold Updates / Hold All | [ADDED / COMPLETED] | Existing per-app ignore/resume manager retained and menu labelled Hold Updates; Hold All now gates pending-update automation and automatic installation. Existing Ignored Updates restores per-app holds; manual installs remain available. |
| Wi-Fi-only download policy | [ADDED / COMPLETED] | Existing request policy extended to resumed requests and network-path pause/retry; reacts to defaults changes. Waiting-for-connectivity enabled. Existing in-flight callbacks remain URLSession controlled. |
| Night-only install window | [ADDED / COMPLETED] | No longer merely gates metadata checks. Automatic signed UUIDs persist until actual install starts; queue activation checks active/unlocked/window/hold. Foreground coordinator flushes eligible work, cancels remove deferred requests. Local midnight–6 AM, no background execution promise. |
| Pending-update Home Screen badge | [ADDED / COMPLETED] | Native opt-in toggle requests badge permission; checker recomputation updates count, disabling clears badge. Existing tab badges unchanged. |
| Face ID / device authentication lock | [ALREADY COMPLETE] | AppLockManager + app-root lock overlay/lifecycle + NSFaceIDUsageDescription already wired. New intents respect lock; no alternate lock. |
| Default launch tab | [ALREADY COMPLETE] | Existing TabCustomizationManager preference and root launch mapping retained. |
| Check for Updates Shortcut | [ADDED / COMPLETED] | Replaced unobserved notification/success stub with awaited source load/checker computation; authenticated, reports loaded-catalog pending count and cached-source caveat. |
| Install Pending Updates Shortcut | [ADDED / COMPLETED] | Added intent in existing registered intent file/provider; authenticated/open-app action downloads only unambiguous/pinned eligible updates with explicit install action; queue/window and iOS consent retained. Reports queued downloads, not completed installs. |
| Superseded copies / duplicate cleanup | [ALREADY COMPLETE] | Existing InstallCleanup confirmed-only staging, ownership-aware StorageManager leftovers and active-work leases retained. No deletion of installed apps/data or unverified payloads imported from upstream. |
| Sources/preferences backup/restore | [ALREADY COMPLETE] | Existing BackupView/BackupManager component selection, sources/settings restore validation and optional encrypted backup richer than source-only JSON export. No upstream managed-key list copied. |
| Core signing/options/entitlements/icons, library/bulk operations | [ALREADY COMPLETE] | Existing signing views/handlers, serial batch runner, identity/icon/entitlement editors, library inspection/export and install queue cover reviewed reference capabilities; unchanged unless explicitly listed below. |
| Source add/import/cache/search/details/news/version history/screenshots | [ALREADY COMPLETE] | Existing Sources/Discover/catalog and prior parser/gallery corrections retained. No alternate BS source shell or network stack copied. |
| Server/manifest, pairing/tunnel, archive/compression, storage/reset/about/appearance | [ALREADY COMPLETE] | Existing settings and backend consumers retained; native SofuTest navigation/theme and prebuilt IDeviceKitten slices preserved. Upstream private device/workspace probes are not imported as public API or runtime guarantees. |
| Background keepalive/activity history | [ALREADY COMPLETE] | Existing BackgroundTaskManager, Live Activities and ActivityTimelineStore retained; repair now logs to existing timeline. iOS execution limits remain; no unrestricted background/silent-install claim. |

### Exact file-by-file execution log

Every path is an existing modified file; no file added/deleted:

- `RyukSign/Backend/Observable/AutoSignManager.swift`: consume identity continuity, reject invalid pinned certificate, protect shared signing operation, allowlisted one-retry loop; don't delete a signed input; automatic install enters existing policy coordinator. Adds continuity/retry helpers in the same file.
- `RyukSign/Backend/Odysseus/ODSignPipeline.swift`: same continuity on default Get/update path without overriding explicit identity; preserve exact ID against prefix/suffix and conflicting plist overrides; one transient retry; automatic installs routed to policy while manual/account paths retain default behavior.
- `RyukSign/Backend/Updates/AltLoadRefreshEngine.swift`: existing coordinator gains opt-in same-team Self-Heal and persistent deferred automatic UUIDs; foreground minute tick/check-interval monitoring, lock/window/hold gates and throttled repair logging. Metadata checks are no longer incorrectly described as installs.
- `RyukSign/Backend/Observable/InstallQueue.swift`: automatic queue activation respects current policy; cancel/skip discards deferred intent; existing manual/export flows retained.
- `RyukSign/Backend/Observable/AppInstaller.swift`: records actual install attempt baseline/expected evidence and retires deferred UUID on start; marks ledger completion only on confirmed installed outcome; unknown/cancel/failure remains unresolved for conservative reconciliation.
- `RyukSign/Backend/Updates/InstallLedger.swift`: observable persistence, backward-compatible optional evidence fields, changed-build/team reconciliation and reusable native Form view. Existing launch reconciliation and recent-update history consumers now receive real records.
- `RyukSign/Backend/Observable/DownloadManager.swift`: protected hashed recovery descriptors/resume bytes, background task reattachment, path/default-policy recovery, task ownership mapping, and resumed-request policy. Existing session/download/import/hash verification architecture retained.
- `RyukSign/Backend/Observable/DownloadManager+Delegates.swift`: retire metadata at transfer completion, persist/mark network-loss pause for path-driven retry. Existing validation/error/import callbacks retained.
- `RyukSign/Backend/Observable/SkippedUpdatesManager.swift`: version-specific skip map/clear notification alongside existing per-app hold set.
- `RyukSign/Backend/Observable/AppUpdateChecker.swift`: version filter, awaited check operation, unambiguous pending-download action, badge publication. Existing source pinning and version ranking retained.
- `RyukSign/Views/Sources/Apps/SourceUpdatesView.swift`: native context-menu Skip This Version / Hold Updates actions using existing manager; no replacement list.
- `RyukSign/Views/Settings/Updates/AppUpdatesSettingsView.swift`: inserts existing-style recovery Section, clear-skips action and ledger NavigationLink.
- `RyukSign/Views/Settings/UpdateSchedulingControlsSections.swift`: native opt-in recovery/continuity/badge toggles/buttons/status, honest continuity/consent text; inherited theme, Form/Section, captions and SF Symbols only.
- `RyukSign/Backend/AppIntents/CheckUpdatesIntent.swift`: real authenticated awaited Check Updates plus InstallPendingUpdatesIntent in existing registered source; lock checks and honest queue results.
- `RyukSign/Backend/AppIntents/SufoCertificateExpiryIntent.swift`: registers two new actions in existing AppShortcutsProvider; existing expiry action unchanged.
- `RyukSign/RyukSignApp.swift`: starts existing policy coordinator from app root for all navigation profiles; monitor coalesces duplicate modular-root task. Existing lock, reminders and ledger launch hooks retained.
- `RyukSignTests/NativeRuntimeTests.swift`: five new XCTest cases for retry domains, local window boundaries, ledger evidence/legacy decoding and download-recovery integrity metadata. Authored, not executed here.
- `tests/test_native_store_polish.py`: source regressions for real intent consumers, ledger outcomes, queue gates, same-team OCSP evidence, persisted rescue and skip/badge consumers.
- `README.md`: native entry points and precise consent, resume, continuity and reconciliation caveats.
- `SOURCE_AUDIT_TRACKER.md`: pinned inventory, corrected historical gap assessment, authorization, feature decisions and execution/validation evidence.

### Local verification and limits

115 Python tests and 15 CI-helper tests pass. Python pbxproj parsing and explicit object-ID uniqueness pass; changed Swift grammar introduces no new diagnostics relative to pre-pass HEAD. All 365 baseline paths retained; the 10 baseline-derived files modified are AppInstaller, AppUpdateChecker, AutoSignManager, DownloadManager, DownloadManager+Delegates, InstallQueue, SkippedUpdatesManager, RyukSignApp, AppUpdatesSettingsView and SourceUpdatesView. Other edits are existing additive code/tests/docs. No new Swift/frameworks need registration; project/workflows/native dependency slices remain unchanged. Temporary reference checkout removed before commit. Commit uses `[skip ci]`; no CI dispatched/awaited or push performed.

These are source/local-parser checks, not Swift type checking or native-runtime certification. No Xcode/compiler is available here. Native tests, device/private installed-app evidence, notification delivery/badges, Shortcut discovery, background transfer restoration, force-quit/lock timing, OTA consent, memory peaks and actual app data survival remain unverified. Recovery only covers persisted network transfers; a process dying mid-import may require reimport. No automatic cross-team migration, permanent-dead-source proof, universal repository support or unattended iOS install guarantee is claimed.

## ForgeSign-iOS complete-capability verification and independent gap-fill — 2026-12-04

Fresh shallow clone: `Mesutcydev/ForgeSign-iOS`, `/tmp/forgesign_verify`, revision **a2d3913d4a22e85051956dbbe1904436a42d3478**. Verified all **173 regular blobs** against `Docs/source-audits/forgesign.json`; mapped comparison remains **two different / 171 absent**. Inventoried the complete application/service/view layout plus bridge/vendor/test/build metadata, not merely README claims. Mapped absence is not functional absence. No root application reuse license found: **no ForgeSign application source copied**. New behavior is independently implemented with existing SofuTest APIs and native UI; no vendor/native dependency replaced.

User approved targeted existing-file edits for the confirmed pre-sign/fallback/retention/entitlement/token/lifecycle gaps, resolving the preservation conflict. All 365 baseline paths remain. Eight baseline-derived files were edited: ServerInstaller, ServerInstaller+Compute, BackgroundTaskManager, FR, AppFileHandler, SigningHandler, LibraryCellView and SigningView. Other edits are existing additive UI/tests/docs. Existing complete feature paths remain unless a targeted fix is explicitly described below.

### Feature audit and decisions

| Capability / fix | Decision | Evidence / integration |
| --- | --- | --- |
| Pre-sign architecture/encryption review | [ADDED / COMPLETED] | Existing inspector only exposed main-executable architecture headers. Independent bounded thin/fat slice/load-command inspection now supplies main/nested bundle rows inside Signing's native Form. No decryption or full binary verification claim; truncated/unsupported tables stay Unknown. |
| Per-bundle profile/App Group audit | [ADDED / COMPLETED] | Resolve effective bundle IDs including overrides; compare every discovered app/appex against the profile actually selected by this signer. Show original group requirements versus selected grants, expired profile, key/profile membership and device-list evidence. SigningView and shared SigningHandler both check known blockers before invoking engine. This is selected-profile metadata review, not automatic multi-profile assignment, CMS authenticity, full entitlement verification or device install certification. |
| Sign Without Watch App | [ADDED / COMPLETED] | Conditional native button updates temporary removeFiles with Watch and invokes the normal review/sign action. No global stripping preference changed. Existing global Watch-strip option is reflected by review. |
| Sign Without App Extensions | [ADDED / COMPLETED] | Conditional native action adds PlugIns/Extensions to current-run removeFiles, then rechecks/signs through the existing pipeline. |
| Sign Without App Groups | [ADDED / COMPLETED] | Conditional native action sets existing temporary removeAppGroups option and re-enters normal review/sign; existing entitlement-removal path retained. Shared-group features/data access can break; UI explicitly warns. |
| Keep original imported IPA / bounded storage | [ADDED / COMPLETED] | Existing private vault is a separate manual-copy feature, not import retention. New opt-in store in the existing inspector file copies only successful imports off-main, hashes streaming for deduplication, uses protected atomic staging, excludes backup, skips over-budget files and evicts oldest retained files. Native Tools/signing links expose toggle, budget and originals. No parallel root or duplicate vault. |
| Retained-original in-place refresh | [ADDED / COMPLETED] | Restore a private staging copy into existing import path; explicit refresh finds newest matching Signed certificate relationship, keeps exact bundle ID, disables PPQ randomization and conflicting ID overrides through existing preservingBundleIdentifier pipeline, retains library inputs and queues normal install. No identity means manual review instead. No cross-team migration or data/keychain survival guarantee. Apple-ID renewal remains separate existing account coordinator. |
| Actual embedded-profile countdown | [ADDED / COMPLETED] | Existing library expiry used the imported signing profile. Added bounded actual library-bundle embedded.mobileprovision decode/countdown to signed Library cells; per-bundle preflight also displays embedded expiry. This is the retained library artifact's profile, not proof of the currently installed sandbox's profile. |
| Wildcard/placeholder iCloud entitlement filtering | [ADDED / COMPLETED] | Filter wildcard/placeholder entries only in iCloud/ubiquity namespaces in the final entitlement dictionary before either existing signing engine. Preserve concrete identifiers/services and unrelated keychain entitlements. File-picker success still requires device validation. |
| Apple provisioning / anisette identity and failover | [ALREADY COMPLETE] | Existing ODAppleIDManager, server-specific anisette handling, identity normalization/failover and safe certificate issuance/reuse retained. ensureCertificate throws on capacity rather than revoking another tool's certificate. Explicit user revocation UI remains a separate deliberate action. No ForgeSign/AltSign bridge/bootstrap copied. |
| SMS oneTimeCode autofill | [ALREADY COMPLETE] | Existing Apple two-factor field uses textContentType .oneTimeCode. Unchanged. |
| Bundle-ID leakage across selections | [ADDED / COMPLETED] | Initialize each SigningView from batchBase.resolved(for:) and reset temporary state when app UUID changes. Remove redundant onAppear re-resolution that could overwrite user edits on navigation return. Existing per-app/batch resolution helpers retained. |
| Apps named with Payload / correct IPA wrapper | [ALREADY COMPLETE] | ArchiveHandler/AppArchiver explicitly construct Payload/<actual app name>.app; no substring path replacement used. Unchanged. |
| Stop keepalive on foreground return | [ADDED / COMPLETED] | Existing refcounted manager now separates requested-work lifetime from active background assertion/audio. Foreground notification stops resources; later resign-active can restart only while work is still requested. Explicit stop prevents resurrection. |
| Safari OTA fallback | [ALREADY COMPLETE] | Existing AppInstaller fallbackPage/server page route retained. Newly scoped URL remains consumed by existing fallback UI. |
| HTTP Range | [ALREADY COMPLETE] | Existing Vapor streamFile Range handling plus bounded byte-count payload stream retained. No second HTTP server/Range parser added. |
| Per-install token scope | [ADDED / COMPLETED] | IPA/manifest URLs already contain random server UUID. Previously unscoped /install and fixed icons now require that install's token query; route allowlist rejects other tokens/paths, generated page/icon URLs include token. Health endpoint carries no app data. Possession of a current scoped URL remains bearer authorization. |
| Certificate/profile deletion prompts | [ALREADY COMPLETE] | Existing certificate-pair destructive confirmation covers its profile; no new standalone imported-profile manager introduced. Existing deliberately confirmed account certificate revocation retained. |
| Readable-width iPad signing | [ADDED / COMPLETED] | Preserve existing native two-column Form layout, centered with 1200-point maximum width; no foreign theme, typography or glass-card hierarchy imported. |
| Certificate/profile storage, remembered selection, library history/share/reinstall, source feeds | [ALREADY COMPLETE] | Existing certificate manager/library/storage/source/caching functionality retained; no additional ForgeSign storage/index model copied. Existing security/privacy boundaries and encrypted backup remain. |
| Dylib injection, identifier/icon/entitlement controls, Files support | [ALREADY COMPLETE] | Existing tweak library/handlers/signing options already cover these reference categories. No additional injection engine or UI copied. |
| Responsive import/cancel and bounded network artwork | [ALREADY COMPLETE] | Existing streamed extraction/CRC/cancellation, original-preserving unique workspaces and downsampled bounded image cache retained. Retention hashing/copy runs on the existing detached import path. |
| Logs, accessibility/adaptive theme, release/build scripts and dependency helpers | [ALREADY COMPLETE] | Existing native logs/share, dynamic type/semantic surfaces and project/dependency conventions retained. No adoption of reference branding, build tools, binary fixtures or release pipeline; this task does not trigger CI. No claim that source review proves contrast or pixel/device behavior. |

The reference also supports automatic Apple Account provisioning of multiple bundle profiles and passing only matching profiles to its native bridge. That distinct bridge strategy is **not ported**: current SofuTest engines use one selected profile and the new review reports mismatches rather than pretending additional imported profiles will be used. Removing unsupported products or selecting a suitable wildcard profile is offered through the existing signing model. This audit does not claim universal provisioning parity or adopt the reference's permissive unmatched-main-profile signing fallback.

### Exact file-by-file execution log

All paths below are existing modified files:

- `RyukSign/Views/Modular/IPAInspectorReportView.swift`: independent bounded Mach-O facts, per-bundle profile/group review, native Section/fallback actions, original-IPA store/settings/restore/explicit identity-preserving refresh, and embedded-profile expiry component. Existing archive inspector remains unchanged above these additions. Includes conservative evidence/privacy/scope text.
- `RyukSign/Views/Signing/SigningView.swift`: inserts that native Section in existing identity Form; per-app state initialization/reset, async pre-sign known-blocker gate, run-only fallback entry point and readable-width iPad layout; existing signing/log/post-action path retained.
- `RyukSign/Utilities/Handlers/SigningHandler.swift`: shared known-blocker review on copied workspace before modification/native signing; final iCloud/ubiquity placeholder filter using existing entitlement-write mechanism. No new engine or framework.
- `RyukSign/Utilities/Handlers/AppFileHandler.swift`: read-only current copied archive URL for successful-import retention before cleanup.
- `RyukSign/Utilities/FR.swift`: successful import stores opt-in original before temporary cleanup; retention failure logs without discarding imported Library app.
- `RyukSign/Views/Modular/SofuToolsHubView.swift`: existing Tools list links native retained-original controls; private vault remains separate and unchanged.
- `RyukSign/Views/Library/LibraryCellView.swift`: adds actual library embedded-profile countdown alongside retained certificate/OCSP evidence.
- `RyukSign/Utilities/BackgroundTaskManager.swift`: foreground-stop/background-resume observer lifecycle while preserving process-wide audio refcount and explicit work stop.
- `RyukSign/Backend/Server/ServerInstaller.swift`: route-level install-token authorization helper/check; existing scoped payload/manifest and Range stream unchanged.
- `RyukSign/Backend/Server/ServerInstaller+Compute.swift`: generated page/icon endpoints carry per-install query token consumed by route guard.
- `RyukSignTests/NativeRuntimeTests.swift`: three authored native tests for bounded encryption-header facts, placeholder sanitization and current/wrong/missing OTA tokens; not executed locally.
- `tests/test_native_store_polish.py`: preflight/UI/core consumers, run-only actions, retention/hash, embedded countdown and lifecycle/token source regressions.
- `tests/test_modular_additions.py`: explicitly permits only two new retention AppStorage owners in the authorized existing additive file; unrelated preference ownership guard remains.
- `README.md`: user entry points, evidence/provisioning limits and precise retention/refresh/OTA bearer-URL caveats.
- `SOURCE_AUDIT_TRACKER.md`: pinned comparison, license/non-reuse decision, corrected gap assessment, full capability/implementation inventory and verification limits.

### Local verification / release boundary

116 Python tests and 15 CI-helper tests pass. Python pbxproj parse and explicit object-ID uniqueness pass. Changed Swift grammar has no new diagnostics versus pre-pass HEAD; no Swift/Xcode compiler is available, so this is not type checking. All 365 baseline paths retained, no files added/deleted, no new Swift membership/framework registration required, project/native slices/workflows unchanged. Temporary checkout removed before commit. Commit uses `[skip ci]`; requested push targets only arena/8538cf29-sofutest. No CI dispatch/wait commands used.

Native XCTest/device checks are not executed. Untested: native compilation, profile CMS/trust chain/device eligibility, nested entitlement semantics of both signing engines, file-picker behavior, large-IPA peak memory/cancellation during original retention, interrupted copy/eviction recovery, audio/background transitions, actual OTA Range/token/Safari behavior, iPad pixels and installed app data survival. Optional retention failure or over-budget originals do not fail normal import; reimport is required if no original was retained. No claim of malware safety, universal provisioning, automatic certificate revocation, silent installation or guaranteed app-data continuity.

## Final SwiftIPA / Quill / wax-signer verification — 2026-12-04

Fresh `--depth 1` clones under `/tmp/final_repos_verify/` matched the existing inventories exactly for regular files:

| Reference | Revision | Verified regular blobs | License |
| --- | --- | ---: | --- |
| xsxs18-dev/SwiftIPA | `7b2ccbdd42fd23da1ae20f4316a300fecc505d89` | 88 | MIT |
| NuzProjects/Quill | `69c0e66cbafa9ac5cb409d89364266c365966c0e` | 357 | GPL-3.0 |
| dylldev/wax-signer | `f5b745a15500cc48deda487ae6ad53e285d9fe6d` | 435 | Apache-2.0 with component notices |

Reference inspection covered requested capability implementations and their consumers: SwiftIPA SigningEngine/SigningCache/IPAService/options/bug report, Quill clipboard app lifecycle/Spotlight index/slimming/signing UI, wax OTAInstallModel/InstallSection/manifest-host configuration. Full inventories remain in `Docs/source-audits/{swiftipa,quill,wax-signer}.json`; blob verification is not universal semantic/runtime parity. Implementations below are independent adaptations, not copied source or foreign UI. User approved targeted existing-file changes after the gap report; no duplicate file/folder or replacement engine/model introduced.

| Requested capability | Decision | Main-app evidence and boundary |
| --- | --- | --- |
| Optional fast packaging | [ALREADY COMPLETE] | Files & Compression exposes Compression Level None/Speed; ArchiveHandler consumes this for export. Local-install archiving already forces NoCompression. Existing code untouched; no duplicate toggle. |
| Deterministic identical-input result reuse | [ADDED / COMPLETED] | ZsignHandler computes streaming SHA256 over the fully modified bundle's relative paths, permissions, file kinds/sizes/content; P12/profile/password/entitlements and engine/fallback/remove-profile inputs are included. Thus options/icons/tweaks/slimming are represented by the exact bytes sent to the engine. Opt-in native Files & Compression toggle plus clear action. Hit restores a private copy and skips engine only, preserving review, registration and packaging. Does not reuse final IPA archives or skip preparation; no guaranteed speedup claim. Unknown/symlinked/over-100k-entry trees bypass; optional I/O failures fall back. Disposable 2-GiB cache clears on overflow; no credentials stored, only digest and signed bundle. |
| Original-preserving repeated signing | [ALREADY COMPLETE] | SigningHandler.copy copies the library bundle into a unique workspace before mutation. AppArchiver wraps a copied bundle. Prior retained originals are protected copies. Existing source-preserving flow untouched. Re-signing an explicitly selected already-signed library artifact still intentionally uses that selected artifact. |
| Prefilled Settings GitHub issue shortcut | [ADDED / COMPLETED] | Existing wired action incorrectly targeted upstream RyukSign; now targets iyanmahbub/SofuTest. URLComponents/queryItems correctly encode body/title. No new competing report screen or automatic submission. |
| Clipboard IPA quick import | [ADDED / COMPLETED] | Library advertises native Paste when clipboard has text/URLs without reading content first. Deliberate tap accepts HTTP(S) IPA path with host/no credentials and opens existing import confirmation; existing DownloadManager handles confirmed import. No silent polling/download, no clipboard data logging. Native permission/invalid-input behavior requires device QA. |
| CoreSpotlight library indexing/open | [ADDED / COMPLETED] | Opt-in Installation setting; shared primary-root lifecycle reconciles after saves, foreground and preference/lock changes. Own domain is rebuilt (including deleted-item cleanup), never all system indexes. Names/IDs/versions only; app-lock-enabled suppresses/purges, result handler checks unlocked/current library UUID and routes via existing Library highlight. No install side effect. System indexing is asynchronous; failures retry on later lifecycle events. |
| Unused localization slimming | [ALREADY COMPLETE] | SigningAdvancedView owns existing toggle; SigningHandler.modify calls IPASlimmerService on the copied workspace. Current implementation strips root .lproj folders except en/Base; nested/localization-language selection parity is not claimed. Untouched. |
| Plain-language compatibility / estimated time | [ADDED / COMPLETED] | Existing native pre-sign known-blocker section retained and augmented with broad tens-of-seconds-to-minutes estimate, factors and functionality-loss warnings. Not a measured per-device/size prediction or installation guarantee. |
| Configurable HTTPS install-host fallback | [ADDED / COMPLETED] | Installation native Section stores validated credential/query/fragment-free HTTPS endpoint. ManifestService appends it after default provider candidates and probes same genPlist protocol. UI discloses metadata/temporary bearer payload URL sent to provider. This is custom manifest fallback only, not wax's authenticated remote-upload/bucket infrastructure; payload must remain reachable. No silent IPA upload or TLS trust bypass. |

### Exact modified-file execution log

- `RyukSign/Utilities/Handlers/ZsignHandler.swift`: independent optional snapshot-cache key/restore/store/clear in existing engine consumer, after input mutation and existing shared preflight; native engines otherwise unchanged.
- `RyukSign/Views/Settings/Files & Compression/FilesCompressionView.swift`: native cache preference and clear button beside existing compression controls.
- `RyukSign/Views/Library/LibraryView.swift`: deliberate native Paste action feeding existing URL confirmation/download path.
- `RyukSign/Views/Modular/SofuPrimaryRootLifecycle.swift`: opt-in own-domain CoreSpotlight reconciliation, lock suppression, library-save/foreground observers and Spotlight continuation routing, retaining documents/VIP/catalog lifecycle.
- `RyukSign/Views/Settings/Installation/InstallationView.swift`: native Spotlight preference and custom HTTPS manifest endpoint with validation/privacy/functional limitations.
- `RyukSign/Backend/Server/ManifestService.swift`: endpoint validator plus fallback candidate integration into existing manifest probing.
- `RyukSign/Views/Modular/IPAInspectorReportView.swift`: time-range/factors and plain-language warning in existing preflight Section; no replacement inspector.
- `RyukSign/Views/Settings/SettingsView.swift`: correct repository destination and properly encoded prefilled issue body/title.
- `RyukSign.xcodeproj/project.pbxproj`: registers CoreSpotlight SDK framework file reference `FADE00040000000000000001`, Frameworks group and main-app build-file entry `FADE00040000000000000002`. No new Swift file or sources membership needed; existing files retain membership.
- `RyukSignTests/NativeRuntimeTests.swift`: authored endpoint rejection and deterministic cache-key/content/settings/symlink tests; native tests not run here.
- `tests/test_native_store_polish.py`: consumer/privacy/cache/endpoint/report integration source regression.
- `tests/test_modular_additions.py`: narrow explicit permission for one Spotlight AppStorage owner in authorized lifecycle file.
- `README.md`, `SOURCE_AUDIT_TRACKER.md`: usage, decisions, provenance and exact limitations.

Local verification: 117 Python tests, 15 CI-helper tests pass. PBX parse/unique uppercase object IDs and changed-Swift differential grammar checks pass; all 365 baseline paths retained, no file additions/deletions. No custom Rust, native slice or workflow modifications. Clones removed before commit. Direct current-branch commit/push uses [skip ci]; no CI dispatch/wait. Pre-existing untracked Docs/integrity remains excluded.

No Xcode/Swift toolchain or native/device runtime certification. Remaining QA: native typechecking and XCTest, real cache-hit output equivalence/cancellation/disk-pressure races and corrupt-cache recovery, clipboard permissions, Spotlight results under both navigation modes/system index failures, remote manifest protocol/DNS/device installation and dynamic-type/iPad layout. Cache saves signed bundle snapshots (not final IPA), can be evicted by iOS, and does not cache the provisioning decision or promise data continuity. All complete baseline behaviors remain unless targeted correction is explicitly listed.

## SayoSign targeted capability verification — 2026-12-04

Fresh shallow clone `/tmp/sayosign_verify` at **69fb936b56992dc6d287c0fce56408de76374344** matched all **146 regular-file SHA256 hashes** in `Docs/source-audits/sayosign.json`. GPL-3.0 reference; inspected group model/tests/Core/SignView, anisette identity and Apple request paths, LocalCA/Installer/settings, hook/core references and reduced-motion signing UI. Independent targeted adaptation only: no SayoSign C/Rust engine, signing model, branding or source files transplanted. User explicitly approved existing-file safe completions and conservative blocking where the single-profile bridge cannot preserve extension identity.

| Requested capability | Decision | Execution evidence / limitation |
| --- | --- | --- |
| Parse profile-authorized App Groups / granular toggles / custom validation | [ADDED / COMPLETED] | Native preflight Section reads selected profile Entitlements; optional run options provide exact-ID toggles and custom Validate and Add Group action. Shared handler revalidates profile grants, rejects unauthorized custom entitlements and writes the selected main dictionary before either engine. Empty selection means remove groups; nil preserves prior unmanaged behavior. Older saved options decode nil. No authorization inferred from typed strings. |
| Extensions keep independent profiles/groups | **UNRESOLVED; safe guard added** | Current Zsign bridge and Native Light wrapper accept one profile. Zsign's internal asset-list support is not exposed by this Swift bridge. No engine replaced/modified. Managed/custom group overrides block if nonremoved nested app/appex rows remain rather than silently imposing main choices. This is not multi-profile signing; ordinary unmanaged recursive signing retains its existing single-profile limitations. Full requested capability cannot honestly be labeled complete. |
| Server-reported v3 client info / User-Agent | [ADDED / COMPLETED] | Existing remote fetch previously used default headers. SideSign's existing manager now fetches validated server v3 identity before new remote acquisition and passes both overrides into its client request path. ODAppleIDManager applies returned User-Agent to GrandSlam/AppleAuth/DeveloperServices before authentication and after session refresh. Same-server short-lived data cache retains its matching identity; malformed/missing identity fails rather than inventing defaults. No secret headers logged. Native/service verification remains outstanding; not a universal 2026 compliance certification. |
| Prefer Mac-based server | [ADDED / COMPLETED] | Known Mac ADI built-in moved first for new automatic sign-ins. Explicit pin, health checks, cooldown/failover and server-scoped session identity remain. No forced live-session migration or unsupported claims about all listed providers. |
| Check Server diagnostics | [ALREADY COMPLETE] | Existing AnisetteHealthSection in Apple ID settings/setup exposes Check Anisette Health, selected status and timestamp. Existing action remains; response check now requires nonempty bounded CR/LF-free client_info and user_agent. Health does not mean Apple accepted login. |
| Optional local-CA / offline manifest serving | [ALREADY COMPLETE] | Installation Server & SSL On Device picker → LocalCertificate.prepare/profile/trust → ServerInstaller TLS/SNI localhost → plist/payload endpoints. AppInstaller resolves external ManifestService only for server method 1 (HTTP); on-device TLS method uses local manifest. Initial audit suspicion of universal external resolution disproved by call-site tracing. No code changed in local CA/install routes. User must install/trust CA; offline manifest capability does not guarantee offline Apple/iOS verification. |
| .deb zstd / xz / raw lzma | [ALREADY COMPLETE] | Existing TweakManager payload list → extraction → magic-detected Decompression → Zstandard/Apple-or-SWCompression XZ/LZMA plus archive traversal protection. Existing decoders and membership untouched. No runtime fixture success claimed. |
| Hook import rewiring | [ADDED / COMPLETED] | Existing TweakHandler dylib/framework entry points now share checked common rootful/rootless path rewiring. Substrate paths use existing CydiaSubstrate-compatible runtime; Substitute/libhooker need the corresponding library in Frameworks, otherwise block with actionable error. No unsafe cross-ABI substitution or SayoHook transplant. MachOReader currently inspects arm64 load commands; this is not all-architecture arbitrary-symbol compatibility. |
| URL-scheme stripping | [ALREADY COMPLETE] | Existing removeURLScheme signing option is wired to shared CFBundleURLTypes removal. Untouched. |
| Reduce Motion | [ADDED / COMPLETED] | Existing SigningView state transitions and InstallProgressView pulsing/progress/completion animations consult accessibilityReduceMotion, including live preference changes for pulse. Not a claim that every historical animation throughout the app was audited. |

### Exact modified-file wiring

- `RyukSign/Backend/Observable/OptionsManager.swift`: optional managedAppGroups with tolerant decode; nil default preserves old settings and synthesized encode/equality.
- `RyukSign/Views/Modular/IPAInspectorReportView.swift`: native profile-grant toggles/custom exact-ID validation, truthful extension limitation text, review key invalidation and effective main-group audit. Sign Without App Groups clears managed override for that run.
- `RyukSign/Utilities/Handlers/SigningHandler.swift`: shared exact authorization/nested override guards before mutation/engine, root entitlement materialization through existing file path; ordinary existing engine selection retained.
- `RyukSign/Backend/AppleID/ODAnisette.swift`: known Mac-first order; health requires both safe server identity strings. Existing settings Check action consumes this method unchanged.
- `SideSign/Sources/Anisette/AnisetteDataManager.swift`: targeted existing remote consumer fetches server v3 identity and supplies request-header overrides; local ODA path untouched. Local package source already registered by SwiftPM; no new dependency or public API.
- `RyukSign/Backend/AppleID/ODAppleIDManager.swift`: applies returned identity User-Agent to existing portal configuration at login and refreshed session calls.
- `RyukSign/Utilities/Handlers/TweakHandler.swift`: shared checked rewiring for injected dylibs/frameworks, including rootless imports and explicit missing-provider failures. Existing bundled runtime/injection flows retained.
- `RyukSign/Views/Signing/SigningView.swift`: system Reduce Motion controls existing signing-state transition.
- `RyukSign/Views/Library/Install/InstallProgressView.swift`: reduced-motion-aware pulse and completion/progress with live pulse reset.
- `RyukSignTests/NativeRuntimeTests.swift`: authored optional-group encode/decode/legacy compatibility XCTest, not executed locally.
- `tests/test_native_store_polish.py`: consumer guards for UI/shared authorization, identity propagation, both injection entry points, Reduce Motion and local-CA route tracing.
- `README.md` and `SOURCE_AUDIT_TRACKER.md`: usage, provenance, exact completeness boundaries and verification record.

Local checks: 118 Python tests and 15 CI-helper tests pass; PBX parsing/ID uniqueness and changed Swift differential grammar checks pass. All 365 baseline paths retained; no added/deleted files, new frameworks, Swift memberships or project changes. Engines, prebuilt IDeviceKitten slices and workflows unchanged. Temporary shallow clone removed before direct [skip ci] current-branch commit/push. Pre-existing untracked Docs/integrity excluded; no CI dispatch/wait.

No Xcode/native compilation, XCTest or device validation. Remaining: real v3 provisioning/2FA/refresh with server identities (including short-lived cache and header interactions), hook ABI/export/rpath tests and fat-slice coverage, malicious/custom entitlement types, per-extension profile selection and recursive engine support, dynamic-type/iPad visuals and actual local-CA offline install. Multi-profile extension preservation is explicitly **not completed** under the approved conservative scope. Native parsing/source tests are not Apple acceptance, trust or runtime certification.

## Certificates experience audit and targeted polish — 2026-12-04

User first chose audit-only, then explicitly changed to **Implement targeted polish** after confirmation. Only confirmed gaps in existing certificate screens were edited; complete backend/engine flows remain. Fresh shallow reference: [SwiftIPA](https://github.com/xsxs18-dev/SwiftIPA), revision `7b2ccbdd42fd23da1ae20f4316a300fecc505d89`, all 88 regular-file hashes match existing inventory. Inspected AddCertificateSheet/CertificatesView and existing local consumers; other reference attributions below use previously pinned audits in this tracker, not a claim of fresh re-cloning all seven. Independent native adaptation, no reference source copied. Existing GPL/provenance remains.

| Capability | Decision | Full source attribution / evidence |
| --- | --- | --- |
| Health summary / countdowns / check all | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS), [NexStore](https://github.com/NexSideloading/NexStore): hub native Section uses NBPillView, stored profile expiry minute timeline, <30-day amber/expired red, fresh-OCSP active/revoked counts and explicitly overlapping expiry counts; Check All invokes existing forced local store. Unknown stays Unknown. No decorative ring implying verified validity. |
| Default / per-app continuity | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [Ksign](https://github.com/Nyasami/Ksign): hub shows actual selected UUID as Default; details provide Use as Default. Existing automatic update certificate continuity stays unchanged, with explicit explanation that changing default does not migrate pins. No new competing per-app pin store. |
| p12/profile / ZIP quick import | [ADDED / POLISHED] | [Ksign](https://github.com/Nyasami/Ksign), [SayoSign](https://github.com/murk-sus/SayoSign): existing hub import sheet adds ZIP picker; exactly one p12/pfx and mobileprovision, nested paths accepted but never used as extraction destinations. 2048-entry/5-MB-per-selected-file limits, regular files only, CRC checks, protected temporary output and cleanup. Ambiguous multi-identity packs rejected instead of guessing. Password text is not silently consumed. Individual file pickers now permit correction/replacement and pfx. |
| URL-scheme import | [ALREADY COMPLETE] | [SayoSign](https://github.com/murk-sus/SayoSign), [Ksign](https://github.com/Nyasami/Ksign): RyukSignApp's existing feather import-certificate route retained. Import sheet documents the existing route and embedded-secret risks; no duplicate URL handler. |
| Immediate password / pair / device evidence | [ADDED / POLISHED] | [SwiftIPA](https://github.com/xsxs18-dev/SwiftIPA), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): debounced cancellable UI review, off-main bounded key unlock, existing exact DER membership helper and configured-UDID coverage; stale review results discarded. Save rechecks current pair before using existing FR persistence. No profile mutation for password checking. Exact certificate membership is stronger/narrower than bare shared-key comparison; CMS trust and device eligibility are not asserted. |
| Delete certificate/profile confirmation | [ALREADY COMPLETE] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): CertificatesView destructive confirmation precedes paired-key/profile deletion. No separate provisioning-profile deletion action exists to bypass confirmation. Unchanged. |
| Rich identity / entitlement details | [ADDED / POLISHED] | [SayoSign](https://github.com/murk-sus/SayoSign), [Quill](https://github.com/NuzProjects/Quill): existing entitlements/UDID/team disclosures retained; explicit Team ID, leaf certificate subject/organization, profile-derived type and separate profile/leaf expiry timestamps plus minute countdown added. DER organization parsing returns Unknown if unsupported. Type is profile-grant inference, not X.509-policy certification. Authorized App Groups listed directly. |
| Bound apps / quick recovery | [ADDED / POLISHED] | [Quill](https://github.com/NuzProjects/Quill), [BatSign](https://github.com/8yy/BatSign): details fetch all current Signed entities referencing certificate objectID, show identifier and Review & Re-sign into existing SigningView. Self-Heal/continuity link reuses existing BatSignPolicySection and opt-in engine, no silent repair/install. Imported entities do not have certificate relationships; orphaned/deleted historical relationships cannot be reconstructed. |
| Local OCSP / alerts | [ALREADY COMPLETE] | [NexStore](https://github.com/NexSideloading/NexStore), [Quill](https://github.com/NuzProjects/Quill): existing CertificateOCSPSection/store signature/freshness evidence and notification scheduling retained. Added header consumes existing APIs only. Requests originate on device; responder receives normal OCSP identifiers, never p12/password. DNS failure cannot imply validity. |
| NovaDNS / Apple ID / anisette diagnostics | [ALREADY COMPLETE] | [NexStore](https://github.com/NexSideloading/NexStore), [SayoSign](https://github.com/murk-sus/SayoSign), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): hub's DNSProtectionBanner Configure and CertificateReadinessSection Check Server Health/account/setup links already wired. Existing v3 server identity work retained; no duplicate controls or external credential service. |

### Exact file execution log

- `RyukSign/Views/Settings/Certificates/CertificatesHubView.swift`: appends native SofuCertificateHealthSection using existing local status store, selected preference, timeline pills/detail sheet. Existing OCSP detail Section untouched.
- `RyukSign/Views/Modular/HomeDashboardView.swift`: one-line insertion of health Section into existing CertificatesHubView; other modular destinations remain.
- `RyukSign/Views/Settings/Certificates/CertificatesAddView.swift`: immediate local password/pair/device evidence, save gating/recheck, bounded ZIP import, replaceable file selection and truthful URL-scheme/privacy help; existing FR store used. Optional temp output discarded after sheet exit.
- `RyukSign/Views/Settings/Certificates/Info/CertificatesInfoView.swift`: explicit leaf/profile facts, App Groups, default selection, bound Signed app fetch and normal SigningView plus existing Self-Heal policy links. Existing OCSP, entitlements and UDID disclosures retained.
- `tests/test_native_store_polish.py`: source regression asserts hub action/store calls, import limits/review consumers and bound-app/re-sign wiring.
- `SOURCE_AUDIT_TRACKER.md`: this evidence/attribution/decision log.

Local: 119 Python tests and 15 helper tests pass; pbxproj parse/explicit ID uniqueness, changed-Swift differential grammar, all 365 baseline paths and diff checks pass. No added/deleted files or new Swift/framework registrations; project, signing engines, native dependency slices and workflows unchanged. Temporary `/tmp/certs_polish_verify` removed before [skip ci] commit/push to current branch; no CI dispatch/wait. Pre-existing untracked Docs/integrity remains excluded.

Native build/XCTest/device testing not available. Requires native validation: SwiftUI typechecking, external-provider security scopes, password typing/cancellation/save timing, malformed/encrypted/ambiguous ZIP behavior, sheet lifecycle/temp cleanup, actual default/pin semantics, all current bound-app relationships, OCSP/DNS interaction, dynamic type/VoiceOver/iPad layout. Metadata review is not CMS/trust/installation certification; refresh is deliberate network activity. Re-sign/Self-Heal never promises app-data survival, fresh identity creation or revocation repair. Complete prior pathways remain unless a targeted correction is explicitly listed.

## Home dashboard targeted audit / polish — 2026-12-04

User authorized targeted existing Home/search edits; no baseline source files edited. References below are design/capability attribution using prior pinned inventories in this tracker, not fresh clone/runtime parity claims; no external implementation copied.

| Capability | Decision | Full reference attribution / main-app wiring |
| --- | --- | --- |
| Global source/Library search | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [SignOs](https://github.com/ihateios/SignOs): Home top search control presents existing GlobalSearchSheet. Catalog search/Library results and detail consumers unchanged. New explicit-submit recent queries persist locally, max 10 × 200 chars, deduplicated, clearable. Existing source visibility/load policy remains; failed/unloaded sources cannot supply searchable apps. |
| Active identity/OCSP entry | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [NexStore](https://github.com/NexSideloading/NexStore): tappable native NBPillView uses local OCSP freshness and opens Certificates hub. Identifies Library default and explicitly notes Store identity may differ. Unknown/stale is not Valid; existing detailed health/identity cards unchanged. |
| Clipboard IPA banner | [ADDED / POLISHED — deliberate-paste variant] | [Quill](https://github.com/NuzProjects/Quill): native Paste control reads only on deliberate tap; validates HTTP(S), host, no embedded credentials and .ipa path. Valid input produces dismissible host banner and full-URL confirmation before existing DownloadManager. Locked app cannot initiate import. No automatic clipboard polling; therefore no claim of automatic valid-link detection before consent. Dismissal lasts this Home view lifetime. |
| In-app release banner | [ADDED / POLISHED] | [Quill](https://github.com/NuzProjects/Quill): existing SofuTest SelfUpdateManager.available (newer semantic version/channel/ignore policy) conditionally links to existing update settings. Existing install flow untouched; no automatic install. |
| Storage/retained-original entry | [ADDED / POLISHED] | [KorSign](https://github.com/korboybeats/KorSign), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): volume-available-capacity pill and direct existing StorageView / retained-original controls. No recursive Home scan or automatic deletion. Storage snapshot recomputes when rendered; not a continuous disk monitor. |
| NovaDNS protection pill/entry | [ADDED / POLISHED] | [NexStore](https://github.com/NexSideloading/NexStore): compact explicit protection-not-verified entry opens existing native DNS controls. Never infers DNS filtering from VPN or HTTP response. |
| Account expiry/refresh | [ALREADY COMPLETE] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): existing SofuExpiryRefreshCard already handles active-account-owned profiles and queued refresh. Left untouched. |
| Imported signed apps <48h | [ADDED / POLISHED] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): separate minute-timeline row counts current Signed certificate relationship's stored expiry strictly between now and 48h. Links Library, clearly labels profile evidence; unknown/detached relationships not guessed. |
| Pending updates / Update All | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [SignOs](https://github.com/ihateios/SignOs): existing checker supplies five-row preview/count; Update All presents existing UpdateAllView with candidate/action review. No direct silent update loop. |
| Recently Updated | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign): only completed install-ledger entries with baseline version and expected build/team, sorted by completion. Imports/signing timestamps excluded; unknown/missing historical evidence omitted. Existing ledger/store untouched. |
| Existing quick import/setup/backup | [ALREADY COMPLETE] | [Odysseus](https://github.com/mirazbakis/Odysseus): original native cards/routes retained. |
| Additional quick grid | [ADDED / POLISHED] | [Odysseus](https://github.com/mirazbakis/Odysseus), [SignOs](https://github.com/ihateios/SignOs), [KorSign](https://github.com/korboybeats/KorSign): adaptive grid links existing Tweak Vault, Certificates, DNS and Settings, with existing AppHaptics. No duplicate tools/stores. |
| Guest shelf | [ADDED / POLISHED] | [SideKick](https://github.com/huzaifah1530-bot/SideKick): existing launch/pin shelf retained inside initially collapsed DisclosureGroup only when a folder is linked. Existing configuration remains via Library/Tools. Scans linked folder on Home appearance/refresh. |
| Featured/combined news | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign), [Odysseus](https://github.com/mirazbakis/Odysseus): six featured entries link existing ODAppPageView; up to ten deduplicated/newest combined news items use SourceNewsView and existing combined-news preference. No second feed model. |
| Foreground/tab reload, pull refresh, iPad | [ADDED / POLISHED] | [SideKick](https://github.com/huzaifah1530-bot/SideKick), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): Home appearance loads existing catalog/checker/self-update policy and guest scan. Pull refresh reloads sources, recomputes updates, requests local OCSP/self-update checks, scans guests. Expiry rows use current-time timeline. Centered 1000-point readable width; existing SofuGlassCard/material/theme remains rather than importing foreign Liquid Glass code. No simulator/pixel certification. |

### Exact modified files / validation

- `RyukSign/Views/Modular/HomeDashboardView.swift`: existing Home only gains search/status/update/featured/news consumers, adaptive shortcuts, linked/collapsed shelf, lifecycle/refresh and readable width. Appended private Home status/identity components reuse stores; existing Certificates hub/account components below remain unchanged.
- `RyukSign/Views/Modular/GlobalSearchSheet.swift`: bounded explicit-submit recent-search persistence/clear UI; existing result routing and visibility semantics unchanged.
- `tests/test_native_store_polish.py`: source guards for Home's actual search/update/refresh/guest/storage/paste/news consumers and recent limits.
- `SOURCE_AUDIT_TRACKER.md`: this full source-attributed decision log and honest behavioral boundaries.

120 Python tests and 15 helper tests pass. PBX parsing/unique object IDs and changed Swift differential grammar checks pass; all 365 baseline paths retained byte-unchanged this pass. No new/deleted files, project/membership/framework changes, native engine/slice or workflow edits. Current branch commit/push uses [skip ci], no CI dispatch/wait. No temporary reference clones created this pass. Pre-existing untracked Docs/integrity remains excluded.

Native compiler/XCTest/device tests not available. Needs native typecheck/performance/accessibility/iPad/iOS26 material QA, real catalog failures/cancellation, update-all candidate review, ledger evidence, clipboard consent/dismissal, sheet routing and storage measurements. Auto-detection of clipboard contents without a deliberate paste was intentionally not added; history is limited to available completed-update evidence. Home refresh obeys consumers' existing availability/security limits and is not proof that every endpoint succeeded. No data-survival, silent-install or DNS protection guarantee.

## Discover / Store audit and targeted wiring — 2026-12-04

User approved targeted edits to existing Store/detail/source helpers after gap review. Reference attribution below uses previously pinned inventories and code reviews, not freshly cloned repositories or universal parity claims. No foreign source/theme was copied and no signing engine replaced.

| Capability | Decision | Full source attribution / verified consumer |
| --- | --- | --- |
| Featured storefront / search / recents | [ALREADY COMPLETE] | [BatSign](https://github.com/8yy/BatSign), [SignOs](https://github.com/ihateios/SignOs): AppStoreDiscoverView already composes catalog.featured, cross-source search, bounded recent chips and catalog-derived charts. Existing implementation untouched except adjacent missing news/layout integration. Featured labels remain source-derived, not editorial/security endorsement. |
| Combined news on primary Store | [ADDED / POLISHED] | [RyukSign](https://github.com/faroukbmiled/RyukSign): use existing SourceNewsView with up to 15 deduplicated/newest loaded source items, respecting existing combined-news preference. Existing deeper combined-news views unchanged. |
| Favorites / sorting / refresh health / counts | [ALREADY COMPLETE] | [RyukSign](https://github.com/faroukbmiled/RyukSign), [Ksign](https://github.com/Nyasami/Ksign): existing SourcesView sort/favorites and SourcesCellView app-count/failure evidence retained. Pull-to-refresh already refreshes all sources. Added snapshot timestamp/insecure metadata indicator only. |
| Saved snapshot timestamp | [ADDED / POLISHED] | [Ksign](https://github.com/Nyasami/Ksign), [RyukSign](https://github.com/faroukbmiled/RyukSign): cell displays filesystem snapshot saved time using metadata-only helper; does not read/parse full cached JSON during rendering or mislabel saved time as publisher update date. |
| Screenshots / notes / size / minimum OS | [ALREADY COMPLETE] | [BatSign](https://github.com/8yy/BatSign), [SignOs](https://github.com/ihateios/SignOs), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): existing ODAppPageView gallery, What's New and information sections retained. |
| Declared permissions | [ADDED / POLISHED] | [SayoSign](https://github.com/murk-sus/SayoSign): detail now surfaces model's legacy permissions and appPermissions entitlements/privacy declarations. These are publisher metadata, not inspected binary authorization or a malware verdict. |
| Version history / older version download | [ALREADY COMPLETE] | [BatSign](https://github.com/8yy/BatSign), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): existing history/version download consumers retained. Downgrades remain subject to signing/iOS compatibility, not guaranteed installs. |
| Download Only / Copy IPA URL | [ALREADY COMPLETE] | [BatSign](https://github.com/8yy/BatSign): existing toolbar actions use DownloadManager and clipboard. No duplicate pipeline. |
| Share actual IPA URL | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign): explicit ShareLink(item: URL) supplements existing app/website sharing. |
| Get → Sign/Install → Open | [ALREADY COMPLETE] | [BatSign](https://github.com/8yy/BatSign): existing ODGetButton/ODSignPipeline and installed registry retained. Open depends on installed evidence, not just signing success. |
| OneView speed / ETA | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign): detail binds existing DownloadProgressModel to selected app's download, samples byte deltas rather than aggregate download speed, shows native phase/progress/approximate ETA; unknown totals/rate stay Unknown. No fabricated import/sign/install ETA. |
| Per-app/source automatic-action controls | [ADDED / POLISHED] | [BatSign](https://github.com/8yy/BatSign): detail toggles persist opt-outs and shared installPendingUpdates action consumes both before starting an automatic download. Defaults preserve existing behavior. These controls do not create an iOS background scheduler; manual Get/Update All remain explicit actions. |
| Multi-format parser | [ALREADY COMPLETE] | [Ksign](https://github.com/Nyasami/Ksign): existing AltSourceKit tolerant AltStore/ESign/Scarlet forms/bare lists retained. Source import help corrected from outdated AltStore-only wording. Not every undocumented vendor schema is guaranteed. |
| Offline source snapshots / icons | [ALREADY COMPLETE] | [RyukSign](https://github.com/faroukbmiled/RyukSign), [Ksign](https://github.com/Nyasami/Ksign), [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): existing SourceCache preload/stale fallback and bounded/downsampled AppImageCache consumers retained; cache preference still applies. |
| GitHub Releases URL / direct IPA import | [ADDED / POLISHED — direct asset import] | [SideKick](https://github.com/huzaifah1530-bot/SideKick), [Quill](https://github.com/NuzProjects/Quill): Sources Add now links existing native Releases/direct-import UI, which accepts HTTPS github.com repo/Releases URLs or owner/repo. Shared slug parser rejects lookalike hosts, credentials, query/fragment and invalid slug components. Existing review/confirmation/DownloadManager retained. This does not add a persistent GitHub repository source adapter. |
| Persistent Releases/Actions artifact source | **UNRESOLVED** | [SideKick](https://github.com/huzaifah1530-bot/SideKick), [Quill](https://github.com/NuzProjects/Quill): no existing complete Actions source consumer found. Authenticated/expiring artifact ZIPs require distinct token/redirect/extraction/persistence policy. Not represented as implemented or silently fetched; UI states limitation. |
| source?url= / QR / batch clipboard import | [ALREADY COMPLETE] | [Quill](https://github.com/NuzProjects/Quill), [BatSign](https://github.com/8yy/BatSign), [SayoSign](https://github.com/murk-sus/SayoSign): existing SofuTestURLHandler source query route, Sources Add QR and batch clipboard handlers, source link/QR share retained. No automatic clipboard polling added. |
| Insecure source warning | [ADDED / POLISHED] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): source row highlights non-HTTPS and add UI explains transit modification. Does not silently upgrade/break existing HTTP sources or assert TLS proves source trust. |
| Wi-Fi-only policy | [ALREADY COMPLETE] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): DownloadManager checks current path/policy and sets expensive/constrained request flags. Unchanged. |
| Bounded disk-backed transfers | [ADDED / POLISHED] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS): existing URLSessionDownloadTask disk streaming retained; new 2-GiB expected/observed-byte cancellation and final-file guard before verification/import. Deliberately rejected transfers do not save resume recovery. Callback delivery can overshoot by a chunk; no absolute network-bandwidth/OS-temp quota claim. |
| Readable width / native layout | [ADDED / POLISHED] | [ForgeSign](https://github.com/Mesutcydev/ForgeSign-iOS), [SignOs](https://github.com/ihateios/SignOs): primary Store max 1100 points, app page 1000 centered. Existing native/theme cards and semantic layout retained; new strings use native text layout, not a claim of complete locale translations or iOS26 visual certification. |

### Exact file-by-file execution log

- `RyukSign/Views/Sources/AppStoreDiscoverView.swift`: combines existing news consumer with loaded catalog; readable width; refresh also awaits existing update checker.
- `RyukSign/Views/Odysseus/Discover/ODAppPageView.swift`: selected-download native phase/rate/ETA, publisher permission disclosures, per-app/source opt-outs, IPA URL ShareLink, readable width. Existing Get/history/screenshots/notes preserved.
- `RyukSign/Backend/Observable/AppUpdateChecker.swift`: small shared opt-out preference helper; automatic pending-update consumer checks app and source. Manual selection/candidate algorithms unchanged.
- `RyukSign/Backend/Observable/SourceCache.swift`: metadata-only savedAt URL helper; existing cache format/eviction untouched.
- `RyukSign/Views/Sources/SourcesCellView.swift`: snapshot saved timestamp and insecure source warning alongside existing count/refresh-failure evidence.
- `RyukSign/Views/Sources/SourcesAddView.swift`: correct format help, trust warning and link to existing Releases/direct IPA importer; explicit Actions limitation.
- `RyukSign/Views/Modular/SofuDownloadImportView.swift`: accepts validated repo/Releases URL in existing GitHub field, preserving asset confirmation.
- `RyukSign/Backend/GitHub/GitHubReleaseService.swift`: exact HTTPS GitHub host/credential/query/slug checks, replacing insecure host-substring acceptance.
- `RyukSign/Backend/Observable/DownloadManager+Delegates.swift`: expected/observed/final 2-GiB checks; deliberate cancellation bypasses resume recovery; ordinary streamed transfer/import behavior remains.
- `RyukSignTests/NativeRuntimeTests.swift`: authored GitHub host rejection and byte-ceiling XCTest cases (not executed locally).
- `tests/test_native_store_polish.py`: wiring/guardrail source regression, including final-file limit; first run caught missing insertion, corrected before final passing suite.
- `SOURCE_AUDIT_TRACKER.md`: full attribution, completeness boundaries and execution evidence.

Verification: 121 Python tests and 15 helper tests pass; PBX parse/unique IDs, edited Swift differential grammar, all 365 baseline paths retained and diff checks pass. No new/deleted files, Swift registration/framework/project/engine/slice/workflow changes. Existing baseline-derived consumers were edited only under targeted approval, not claimed byte-identical. No temporary reference clones created. Commit/push current branch with [skip ci]; no CI dispatch/wait. Pre-existing Docs/integrity remains excluded.

No Swift/Xcode compiler/native XCTest/device tests available. Requires native typecheck, rate/ETA stalls/pause/cancellation, oversized/resumed/background transfers, preferences across competing offers, source parser fixture/runtime tests, expired GitHub auth/assets, accessibility/RTL/iPad/iOS26 layout testing. Persistent GitHub Releases/Actions source adapters remain explicitly unresolved. New automatic opt-outs govern existing automatic pending action, not an invented continuous updater. No source-trust, install-success, downgrade or data-continuity guarantee.

## Library targeted audit — 2026-12-04

Scope: existing Library UI and its storage/signing/import consumers; approval `library-targeted-polish=allow`. Existing native tokens, menus, sheets and signing engine retained. No reference clones or copied code this pass; provenance below reuses earlier pinned audits. Neither reference parity nor runtime certification is implied.

| Reference (full URL) | Decision and Library outcome |
| --- | --- |
| https://github.com/korboybeats/KorSign | [ALREADY COMPLETE] Existing scoped search, preferred-plus Files/URL import, installation settings and update discovery retained. [ADDED / POLISHED] Explicit system PasteButton in import menu and Browser/WebDAV transfer settings entry. |
| https://github.com/Mesutcydev/ForgeSign-iOS | [ALREADY COMPLETE] Batch sign, queued installation and re-sign review. [ADDED / POLISHED] Certificate reassignment and conditional self-heal review entries reuse signing UI; no silent identity substitution. |
| https://github.com/8yy/BatSign | [ALREADY COMPLETE] Undoable trash and batch selection. [ADDED / POLISHED] All three Library delete entry points require confirmation and atomic active-work lease checks. |
| https://github.com/xsxs18-dev/SwiftIPA | [ADDED / POLISHED] Selected Library bundle inspection uses existing bounded binary audit rather than opening an unrelated explorer; on-disk size visible independent of sort selection. |
| https://github.com/huzaifah1530-bot/SideKick | [ADDED / POLISHED] Embedded-profile countdown and 48-hour Library summary, missing/expired profile action-needed state. No source copied. |
| https://github.com/lungustefan/MultiStore | [ALREADY COMPLETE] Source candidate matching and update actions. [ADDED / POLISHED] Explicit source/import destinations explain manual GitHub import versus persistent update binding. |
| https://github.com/LiveContainer/LiveContainer | [ALREADY COMPLETE] Existing container handoff retained; device/container integration unverified. |
| https://github.com/faroukbmiled/RyukSign | [ALREADY COMPLETE] Existing install/reinstall, bounded-name export and native Library navigation retained. [ADDED / POLISHED] Date menu clarifies that each scope sorts its stored added/signed date; certificate expiry sort explicitly labeled. |
| https://github.com/NuzProjects/Quill | [ADDED / POLISHED] Selected-app retained-original refresh route checks original bundle ID before import, then uses selected signed entry's usable certificate/exact identifier via existing continuity pipeline. Reassignment/self-heal remain explicit review, not guaranteed data continuity. |

### Execution / file log
- Read baseline manifest, tracker and existing Library/cell/menu/info, installer/server, retention/inspection, storage leases/trash, archive and WebManager consumers. No edits to complete engine/install/export/container infrastructure.
- `LibraryView.swift`: Clipboard and wireless settings entry; bounded detached embedded-profile scan for 48h count; explicit certificate/date sort labels; batch delete confirmation/lease guard.
- `LibraryCellView.swift`: asynchronous disk usage badge, embedded-profile display even without certificate association, swipe delete shared guard.
- `LibraryAppMenu.swift`: selected-bundle read-only inspector; targeted retained-original refresh; existing signing review for reassign/self-heal; honest GitHub/source navigation; guarded context delete helper.
- `IPAInspectorReportView.swift`: optional refresh target with original-ID guard, exact existing signing identity; embedded countdown/action-needed/profile-current labels.
- `tests/test_native_store_polish.py`: two source-wiring regressions covering import/inspection/delete/refresh/expiry (123 total tests pass).
- QA: four edited Swift files parse with zero tree-sitter errors (HEAD also zero); PBX parses, 127 top-level IDs unique; all 365 manifest paths remain. Initial overly broad ID regex counted nested reference dictionaries as definitions; corrected anchored top-level definition check passes. No Swift compiler/Xcode/device available. `git diff --check` passes. No new Swift/project/framework/engine/workflow files. Pre-existing untracked integrity directory excluded from commit. No CI dispatch/wait.

### Explicit incomplete / unverified requirements
- LAN **installation** QR is not implemented: existing WebManager QR is upload/download transfer only, localhost-oriented installer cannot safely be advertised as a working nearby-device install service. HTTPS/manifest/network validation remains needed.
- No persistent per-app GitHub Releases/Actions binding or new download-queue matching adapter. Existing source candidates/manual GitHub import only.
- No history-preserving “clear signed copy”: existing CoreData deletion removes its entry; needs deliberate tombstone/history schema rather than silently losing history.
- Readiness is deliberately `Profile Current`/`Refresh Due`/`Action Needed`, not unverified `Refresh Ready`: retention identity/credential/installation readiness is not atomically proven by a profile's date. Expiry count refreshes on Library signed UUID changes/appearance, not a continuous scheduler. Unknown/expired profiles are not counted as future expirations.
- One stored date per entry is sorted (Added for imports / Signed for signed copies), not two independently persisted chronology fields. No new pending-sign tray was introduced. Size badge is allocated on-disk footprint, not exported IPA compressed bytes.
- Self-heal/reassignment review does not add account provisioning machinery. Selected refresh checks bundle identity but cannot prove original provenance; users choose the correct retained artifact. Inspector reports stored bundle metadata, not original ZIP validation or malware/trust verdict.
- Native typecheck, iOS26/iPad/readability/RTL/accessibility, cancellation and busy-state races, refresh install/data survival and nearby-device networking remain unverified. Work leases only guard participating operations; Library guards do not claim all backend deletion callers are newly covered.

## Settings hub / sub-screen audit — 2026-12-04

Target: `arena/8538cf29-sofutest`, starting at `e705faadcc499d0d1a3cbe639f3e2dd53f59c6a7`. Settings-only user-facing changes plus the existing backup/log consumers and regression tests. Used the 365-path integrity manifest and earlier tracker provenance; no fresh reference clones or source copies. Prior completed consumers stay intact unless a confirmed gap below required a targeted edit.

### Settings Tab Audit Table / full source attribution
| Full reference URL | Decision and execution |
| --- | --- |
| https://github.com/mirazbakis/Odysseus | [ALREADY COMPLETE] Custom color conversion resolves UIColor into sRGB and clamps hex bytes; existing picker retained. [ADDED / POLISHED] Exposed existing local OCSP frequency/change notifications/revocation policy; preference-only reset now avoids whole-domain removal and reset UI rejects active work. |
| https://github.com/korboybeats/KorSign | [ALREADY COMPLETE] Granular AppHaptics categories, launch/reopen/post-install picker, auto-close/minimize consumers, storage leases, Activity Logs Share and revision-aware updater. [ADDED / POLISHED] Search aliases and direct routes; redaction now handles bearer credentials, quoted space-containing secrets and complete signed URLs that the previous single-token regex could leak. Preview warns redaction is best effort. |
| https://github.com/NexSideloading/NexStore | [ALREADY COMPLETE] NovaDNS config/profile export/provider diagnostics and local OCSP verifier. [ADDED / POLISHED] Searchable Network & Certificate Policy entry reuses DNSProtectionBannerView and exposes existing OCSP keys/consumer. DNS routing/protection is not asserted. |
| https://github.com/murk-sus/SayoSign | [ALREADY COMPLETE] Anisette v3 failover/health and offline local-CA profile generation/trust setup in Server settings. [ADDED / POLISHED] Direct Anisette diagnostics route; no signing-engine replacement. |
| https://github.com/8yy/BatSign | [ALREADY COMPLETE] Device-owner authentication lock, default launch tab, tab customization, continuity/self-heal/badge/install ledger, network/window policies. [ADDED / POLISHED] Searchable App Lock page using observed existing lock manager; consolidated recovery destination; notification authorization refresh and system Settings jump. |
| https://github.com/ihateios/SignOs | [ALREADY COMPLETE] Native icon badges, split-view navigation and existing native Forms. [ADDED / POLISHED] New routes use NBIconBadge; certificate/updater live subtitles and 960-point regular-width root detail cap without changing shared app-wide components. |
| https://github.com/Mesutcydev/ForgeSign-iOS | [ALREADY COMPLETE] Original retention opt-in and bounded budget/restore helper. [ADDED / POLISHED] Searchable Keep Originals destination directly from Settings; root detail readable width. Existing retention semantics unchanged. |
| https://github.com/huzaifah1530-bot/SideKick | [ALREADY COMPLETE] GitHub token manager/Keychain and existing token management UI. [ADDED / POLISHED] Token page becomes a searchable Settings route, without copying or exposing secrets. |
| https://github.com/xsxs18-dev/SwiftIPA | [ALREADY COMPLETE] Install packaging already uses no compression; archive export compression is configurable. [ADDED / POLISHED] Fast Packaging (Exports) toggle binds that same compression key, not a no-op parallel preference; Installation links to the existing compression page. |
| https://github.com/NuzProjects/Quill | [ALREADY COMPLETE] Tweak Vault and existing signing options; source/preference backup/restore. [ADDED / POLISHED] Reviewed exact portable preference keys extend backup to newer haptic, appearance, retention, automation and OCSP controls without admitting broad private-state namespaces. |
| https://github.com/dylldev/wax-signer | [ALREADY COMPLETE] Validated custom HTTPS manifest fallback is consumed after default providers fail. [ADDED / POLISHED] Existing prefilled feedback issue now includes build number and revision-aware installed release alongside app/iOS versions; no account/token/UDID values added. |

### File-by-file execution log
- `Views/Settings/SettingsPage.swift`: six real destinations (haptics, network policy, tokens, originals, recovery, security); keyword aliases route to whole pages rather than inventing scroll anchors. Certificates points to the existing unified hub, which retains .p12 management.
- `Views/Settings/SettingsView.swift`: aliases participate in existing `.searchable`; new native badge links, live certificate/updater subtitles, root detail width cap, and prefilled issue build metadata. Existing direct automation switches and account/files/tools routes preserved.
- `Views/Settings/Certificates/AnisetteHealthSection.swift`: added network-policy Form composition using existing NovaDNS/Anisette/OCSP consumers; manual OCSP recheck busy state.
- `Views/Settings/HapticsSettingsView.swift`: existing haptics controls untouched; appended observed App Lock Form using the existing device authentication manager and Lock Now.
- `Views/Settings/Notifications/ToastSettingsView.swift`: system authorization status and iOS notification Settings jump, refreshed on appearance/foreground; toast preferences remain intact.
- `Views/Settings/Files & Compression/FilesCompressionView.swift`: Fast Packaging (Exports) maps to no compression; turning off selects Default. Existing compression picker remains the single source of truth. Local installs already package fast.
- `Views/Settings/Installation/InstallationView.swift`: shortcut to existing packaging settings; CA, manifest fallback and picker/install automation untouched.
- `Views/Settings/Reset/ResetView.swift`: confirmed reset actions atomically refuse work while leases are held; preferences-only action clears only backup-eligible persistent preferences, preserving certificate selection, CoreData/files, Keychain and App Lock. Explicit Reset All remains separately destructive; no automatic relaunch when blocked.
- `Backend/Observable/BackupManager.swift`: 24 exact portable preference keys added; no broad SofuTest/SufoStore/Odysseus namespace export. Existing source/certificate/tweak archive workflows unchanged. Lock, token/session state, pending install UUIDs and tab registry/migration records not added to portability boundary.
- `Backend/Observable/DiagnosticLogManager.swift`: confirmed redaction gaps fixed; existing copy/share and Activity Log consumers use the stronger same helper. Added review warning; no claim all free-form personal information can be removed.
- `RyukSignTests/NativeRuntimeTests.swift`: authored native backup-boundary and bearer/quoted-secret/signed-URL redaction tests; not executed without Xcode.
- `tests/test_native_store_polish.py`: four Settings regression tests for keyword routes/consumers, notification/packaging wiring, safe reset/backup boundary and actual extracted redaction patterns. Regex fixture execution in Python supplements, not replaces, Foundation runtime tests.
- `SOURCE_AUDIT_TRACKER.md`: this audit, provenance, execution and limitations.

### Check-first evidence and boundaries
Read relevant hub/search routes, appearance/tint conversion, alternate-icon callback, tabs/launch resolver, haptic policy, certificate hub/readiness/Anisette/DNS, OCSP store/revocation policy, installation/server/CA/manifest configuration, archive compression, update policies/coordinator/download network gating, App Lock lifecycle, backup/settings archive and restore restart, Activity Logs/diagnostics, self-update revision comparison and storage deletion/cleanup leases. Inventoried all 58 Settings Swift files, leaving unrelated complete sub-screens untouched.

No CI dispatch/wait. Local Python suite: 127 passing tests. Edited Swift files checked against HEAD grammar; PBX parse/unique top-level IDs, all 365 baseline paths and no source additions/deletions checked before commit. No new Swift file, PBX/framework/engine/slice/workflow edits; no duplicate folders. Pre-existing untracked `Docs/integrity/` remains outside commit. Build/device evidence is not implied by Python source checks.

Limits: no Swift/Xcode typecheck or native XCTest run; iOS26/iPad/RTL/Dynamic Type/VoiceOver layouts, notification settings return, CA trust/installation, offline behavior, reset relaunch, archive roundtrip and credential/keychain persistence need native validation. Root Settings details are width-bounded; nested native Forms keep their platform-adaptive layout, not a device-certified pixel layout. Foreground update/window controls are not an iOS background scheduling guarantee. Fast Packaging changes export compression, not signing cryptography. Reset Preferences uses the reviewed portable boundary, not all private/operational defaults; legacy explicit Reset All is still destructive. Backup includes selected components (certificate exports only when explicitly selected); newer exact preference additions do not export app lock or token sessions. Redaction is best effort and users must review logs before sharing. Custom manifest fallback sends documented app/payload metadata to the configured trusted host; it is not an IPA hosting service or a fix for inaccessible localhost payloads. Source attribution is behavioral provenance from prior audits, not proof of full reference parity or source licensing transplantation.

## Modular Tools / cross-tab audit — 2026-12-04

Starting HEAD `cd10f955d7860dcb95c537eeec4ba0e98b12d55b`, branch `arena/8538cf29-sofutest`. Read the integrity manifest (365 paths retained), prior audit provenance, shell/tab configurators, hub/global search, catalog categories, clone/signing consumers, Files/inspector, tweak picker/manager/decompression/ElleKit, download models/cards/history/rescue and updates/container routes. No fresh reference clones or copied source. Prior complete consumers preserved; targeted UI wiring below is independently authored.

### Modular Tools & Tabs Audit Table / full attribution
| Full source URL | Decision / evidence |
| --- | --- |
| https://github.com/faroukbmiled/RyukSign | [ALREADY COMPLETE] Separate persistent tab layouts, native shell, Tweak Manager, Browser/WebDAV and background overlay. [ADDED / POLISHED] Optional Downloads tab, default-hidden migration, one-tap hub routes for configurator/search/games/sources/updates/downloads/files/wireless/tweaks/container; original utilities retained. |
| https://github.com/mirazbakis/Odysseus | [ALREADY COMPLETE] Catalog/search/update and native customization consumers. [ADDED / POLISHED] Tools links reuse those consumers, not new independent stores. |
| https://github.com/8yy/BatSign | [ALREADY COMPLETE] Games/Apps and recent cross-source searches; version skip/hold backend and Tweak Vault. [ADDED / POLISHED] Tweaked category, case-insensitive game matching, actual update rows with source review/Update All and existing skip/hold context menu. |
| https://github.com/ihateios/SignOs | [ALREADY COMPLETE] Existing clone signing/customization and native update row components. [ADDED / POLISHED] Replaced message-only clone consumer and discarded Library clone callback with real signing review seeded with a distinct bundle ID; existing editor supplies name/version/custom icon. |
| https://github.com/korboybeats/KorSign | [ALREADY COMPLETE] Cooperative extraction pause/cancel, transfer pause/resume/cancel, embedded icon and post-relaunch rescue records. [ADDED / POLISHED] Downloads page reuses cards/history; per-transfer rate/ETA from byte deltas, stale-rate suppression; file-browser destructive confirmation and lease/protected-root checks. |
| https://github.com/huzaifah1530-bot/SideKick | [ALREADY COMPLETE] Bookmarked guest directory, metadata scan and guest launch validation. [ADDED / POLISHED] Direct Container Guest Library hub route; no new guest runtime. |
| https://github.com/LiveContainer/LiveContainer | [ALREADY COMPLETE] `livecontainer://livecontainer-launch` and existing slot export/install handoff. Runtime compatibility/device eligibility remain separate and unverified. |
| https://github.com/cc158999/EnSign | [ALREADY COMPLETE] Bounded ZIP/IPA explorer and read-only archive metadata/report helpers. [ADDED / POLISHED] Files rows open selected IPA/ZIP or bounded text/binary/plist preview; imported/signed folders and wireless settings directly reachable. |
| https://github.com/xsxs18-dev/SwiftIPA | [ALREADY COMPLETE] Magic-detected zstd/xz/gzip .deb decode path and ElleKit dependency rewiring/injection. [ADDED / POLISHED] Framework/bundle directory selection now reaches existing TweakManager instead of a dylib/deb-only picker. |
| https://github.com/murk-sus/SayoSign | [ALREADY COMPLETE] Existing native signing customization and managed tweak injection semantics retained; no C-core transplant. [ADDED / POLISHED] Shared clone seed reaches existing customization/signing review without changing global options. |

### File-by-file execution log
- `Backend/Modular/TabCustomizationManager.swift`: appended Downloads case/icon, retained every existing case/layout; cases absent from stored order default hidden. Existing four-primary policy intentionally unchanged.
- `Views/Modular/SofuToolsHubView.swift`: native NBIconBadge links to required cross-tab surfaces and Global Search sheet; no additional default bottom-bar items.
- `Views/Modular/SofuModularRootView.swift`: Downloads destination; Updates now renders live AppUpdateRow, existing UpdateMenuItems (Skip This Version/Hold Updates), UpdatePickerView and UpdateAllView. Global Hold distinguishes automatic from manual work.
- `Views/Modular/GlobalSearchSheet.swift`: Settings keyword aliases participate in cross-tab search; existing bounded recent-search persistence retained.
- `Views/Sources/AppStoreDiscoverView.swift`: added metadata-based Tweaked filter and case-insensitive Games match. Existing source search/recent chips retained; no fabricated category inference from app names.
- `Views/Modular/SofuMultiCloneWizard.swift`: replaced message-only single-clone editor link with real signing review; shared seed chooses an unoccupied suffix, disables PPQ/dynamic identity rewriting and automatic install/source deletion. Numbered multi-clone pipeline remains unchanged.
- `Views/Library/LibraryAppMenu.swift`: Clone App opens seeded signing review rather than discarding returned configuration. Other Library actions untouched.
- `Views/Signing/SigningView.swift`: backward-compatible optional initialOptions initializer; ordinary callers retain the exact prior per-app default resolution. Existing icon/name/version/identifier editor and review remain authoritative.
- `Views/Settings/Files & Compression/InAppFileManagerView.swift`: selected-file preview; managed folder/wireless shortcuts; bounded read-only plist/text/hex preview; confirmation plus lease checks for raw deletion/create; canonical managed app/certificate/tweak/entitlement/database roots protected from raw deletion.
- `Views/Download/DownloadOverlayView.swift`: appended persistent Downloads page sharing existing cards/recent retry/remove controls and import/preferences routes; overlay unchanged.
- `Views/Download/DownloadProgressModel.swift`: per-transfer rate sampling, byte-reset/phase handling; no aggregate speed reused for individual ETA.
- `Views/Download/DownloadItemCardView.swift`: timeline rate/ETA display; stale samples hidden after five seconds, unknown totals never get a guessed remaining time. Existing phase pause/resume/cancel controls retained.
- `Views/Tweaks/TweaksView.swift`: framework/bundle/folder picker types plus explicit supported-extension admission to existing component-copy manager; existing signing library picker/injection/decompression unchanged.
- `RyukSignTests/SofuModularTests.swift`: counts now use allCases; authored Downloads old-layout/default-hidden/persistence and protected-file tests. Native XCTest not run locally.
- `tests/test_modular_additions.py`: historical preference-owner guard now explicitly permits only the existing holdAll key used by new Updates UI. First regression run caught that new binding; permission list updated, not removed.
- `tests/test_native_store_polish.py`: four new regressions cover direct hub/tab/update routes, non-discarded clone review, bounded/protected Files and tweak admission, shared cards/per-transfer rate wiring.
- `SOURCE_AUDIT_TRACKER.md`: this provenance, execution evidence and honest completeness boundaries.

### Verification / limits
131 local Python tests pass. All 14 edited Swift files parse with zero tree-sitter grammar errors; PBX parses with 127 unique top-level definitions; all 365 baseline paths retained; no new/deleted files, duplicate folders, engine/framework/project/workflow/prebuilt changes; diff whitespace check passes. No CI dispatch/wait; commit uses [skip ci] and push is only to the current branch. Pre-existing untracked `Docs/integrity/` excluded.

No Swift compiler/Xcode/native XCTest or device tests available. Requires native typecheck, iOS26/iPad/RTL/accessibility, archive-directory picker, recovery across real OS termination, partial/stalled/ranged transfers, concurrent file activity, clone provisioning/installed-data survival and container handoff validation. Profile/identity incompatibility can stop clones. Explicit user changes/presets in signing review can override seeded options; review is not a clone install guarantee or atomic reservation against other signers. Files previews are read-only, bounded to 2 MB (binary output 4 KiB), not a full editable filesystem/plist IDE or malware verdict. Existing managed storage/Library screens remain authoritative for deletion. Underlying filesystem errors are not a new transactional filesystem guarantee. Tweaked relies on source category metadata; opt-in legacy Discover retains its existing category system. Existing four-primary layouts remain protected rather than enabling arbitrary removal/swapping of every primary tab; optional tabs can be enabled/reordered and layouts persist separately. Search and Tweak Vault are hub surfaces, not additional default tabs. Foreground/background activity is governed by iOS; no always-running or universally resumable extraction is promised. Attribution denotes behavioral audit/reference lineage, not complete reference parity or copied implementation.
