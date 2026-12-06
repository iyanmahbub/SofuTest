# Source audit tracker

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
