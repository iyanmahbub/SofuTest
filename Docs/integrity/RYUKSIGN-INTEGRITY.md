# RyukSign file-level integrity audit

## Verdict

**No upstream file is missing from the six requested trees. The repository is not a byte-for-byte upstream copy.** Existing customizations were not overwritten, and no application repair was necessary. File presence and static navigation traces do not certify all runtime behavior.

- Upstream: `faroukbmiled/RyukSign` at `4f4df5af8a88dd13e02b1d2b04a66b07dbe9c53f`.
- Local checkpoint: `ff1be92d4c4458d6ed6fcac583dba5e72aa89c2a`.
- Machine-readable evidence: [ryuksign-file-audit.json](ryuksign-file-audit.json), including per-file SHA-256 values and project-ID equivalences.

## File coverage

| Check | Result |
| --- | --- |
| Requested trees: RyukSign, RyukSignWidgetExtension, Tweaks, AltSourceKit, NimbleKit, scripts | 365 tracked files checked |
| Byte-identical files in those trees | 295 |
| Present but modified files | 70 |
| Missing files / restored files in those trees | 0 / 0 |
| Pinned submodules | Zsign and IDeviceKitten both match upstream gitlinks and checked-out HEADs |
| Files inside initialized submodules | 273 checked; all 273 byte-identical |
| Full upstream root inventory, beyond requested trees | 400 entries: 319 identical, 77 modified, 2 matching gitlinks, 2 absent original paths |

Every tracked asset-catalog leaf, plist, entitlement, source, widget and tweak input in the requested scope is present. Directory presence follows from checking each tracked leaf; generated/ignored build products are not upstream source files.

The two absent paths outside the requested trees are historical infrastructure locations, not missing app resources:

1. `.github/workflows/update_repo.yml`: superseded by `.github/workflows/update-repo.yml` and the current gated release workflow. Restoring another publisher could duplicate publication and change custom release behavior.
2. `RyukSign.xcodeproj/project.xcworkspace/xcshareddata/swiftpm/Package.resolved`: current workspace lock is `RyukSign.xcworkspace/xcshareddata/swiftpm/Package.resolved`. A second stale lock was not introduced.

Consequently, a claim that *every upstream root path is present and unchanged* would be false. These exclusions are disclosed, not silently counted as identical files.

## Xcode registration

Python `pbxproj` parsing passed. The project has 125 objects versus 107 upstream. It retains 101 original IDs; six duplicate package-product/build-file IDs have equivalent retained registrations. There are zero dangling 24-hex references and zero duplicate object-definition IDs in the checked graph.

The six equivalences are recorded in JSON. They consolidate duplicate NimbleExtensions, NimbleViews and IDeviceSwift products/build files. The app still lists those products and links them in Frameworks. Reintroducing duplicate linking entries would not restore a missing feature.

All three original native targets are present: app, widget extension and unit tests. Their original build phases, dependency IDs and synchronized groups remain attached; the UI-test target is additive. All upstream unique package-product names remain assigned to their targets. Local package/synchronized-root directories exist.

Registration is not one explicit PBXFileReference per file:

- App and widget trees use `PBXFileSystemSynchronizedRootGroup` membership.
- Widget shared activity attributes use the retained synchronized exception relationship. Widget Info.plist and entitlements are build settings, not ordinary source members.
- ElleKit's upstream target/resource-phase exception arrangement is retained. `Resources/ellekit.deb` is present and byte-identical; TweakHandler requests it from the bundle. This audit did not independently unzip the native build to verify its final resource placement.
- AltSourceKit/NimbleKit and the two native submodules are SwiftPM packages. Their internals are governed by package manifests, not individual app PBX references.
- Tweak `.m` files are inputs to the retained FilePickerFix/SandboxEscapeBlock build phases. Repository helper scripts are not app compilation units.
- The upstream host-specific MobileCoreServices SDK path is normalized to an SDKROOT-relative framework path; the framework remains linked.

**Structural project checks pass; “100% Xcode-valid” cannot be established by a Python parser alone.** The latest native device job at checkpoint `ff1be92` (run `47652630331`) passed, while simulator QA was still in progress when this report was written.

## Static feature reachability

| Feature | Traced entry and implementation | Limit |
| --- | --- | --- |
| Tweak Manager | Modular root → Settings → Tweaks → TweakLibraryList; signing advanced controls → SigningTweaksView | Injection and actual signed output require device/fixture execution |
| ElleKit | TweakHandler inserts bundled ellekit.deb for relevant dependencies | Presence and call site checked; final artifact/resource lookup not independently executed |
| Live Activities / Dynamic Island | DownloadManager+LiveActivity Activity.request/update → widget bundle DownloadLiveActivity → ActivityConfiguration | Lock Screen/Dynamic Island rendering needs a supported device |
| Browser transfer / WebDAV | Settings → Files → Web Manager → WebManagerView toggle and HTTP/WebDAV URLs → WebManager service | Network reachability, auth and file-transfer runtime not exercised here |
| Update source pinning | Library/source update candidates → PinSourceButton → AppUpdateChecker.pin; Library menu resets pins | Real repository update flow needs loaded sources |
| Offline sources | SourcesViewModel reads SourceCache before refresh and persists fetched data | Offline behavior depends on a prior valid cached response |
| Zsign | SigningHandler / ZsignHandler → imported Zsign product and native calls | Valid identities and signed-output verification required |
| Local/pairing install | Library install flow → AppInstaller → ServerInstaller or InstallationProxy; Settings → Installation → pairing section | Handoff/download is not proof of installation, launch or trust |

OmniSource, STVIP1, modular navigation, Vault and Cloner files were not edited. This pass adds evidence only; it does not claim unchanged semantics across the 70 previously modified upstream files.

## Cleanup and verification

The reference checkout was removed after evidence capture. Local Python tests, project parsing and Swift grammar results are recorded in the final response. Existing grammar diagnostics are compared with the audited checkpoint rather than misreported as compiler errors. Artifact download from the earlier successful device run was blocked by the sandbox's artifact-storage network redirect; no independent IPA inspection is claimed.

### Local results

- `tests/`: 110 tests passed.
- `.github/tests/`: 15 tests passed.
- Swift grammar: 436 files across app, widget, test, AltSourceKit and NimbleKit trees; six unchanged baseline parser diagnostics, no new diagnostic.
- `pbxproj.XcodeProject.load`: passed; graph checks found zero dangling references and no duplicate object IDs.
- `/tmp/ryuk_check`: removed.
- Existing tracked files modified/deleted by this audit: zero. Only this report and its JSON evidence are added.
