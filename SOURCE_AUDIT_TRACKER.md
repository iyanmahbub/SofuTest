# Source audit tracker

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
