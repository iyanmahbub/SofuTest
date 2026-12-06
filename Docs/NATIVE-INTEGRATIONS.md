# Native integrations

SufoStore keeps migration keys, URL schemes and framework module names stable.
Those are not display branding. Copyright and license notices remain intact.

## Source review

The source revisions below were fetched directly from GitHub for this change.
The navigation uses the `Tab(value:role: .search)` declaration from the referenced
root views, adapted to Home, Store, Library and Certificates. iOS owns its glass
rendering and search expansion; older versions use system material capsules.
Library expiry sorting follows the reference's nil-last ordering.

- https://github.com/mirazbakis/AltLoad/tree/630edf116ea966586c935db2e08ad325da39822f
- https://github.com/barismd/BariStore/tree/aa1092c8ff348b31e49112a18460ae20c845766f
- https://github.com/8yy/BatSign/tree/d60dbee57228e74d4502c24ff825f154fa33c45b
- https://github.com/AhmedBafkir/DLiPA/tree/8bc61ee9d4642f2706b99e9012425c58077015b7
- https://github.com/korboybeats/KorSign/tree/f20892f43177476ef769b2ac76fc038f87d963ec
- https://github.com/Nyasami/Ksign/tree/c14dedc0c9dadb669021cce83435b14f781b8412
- https://github.com/LiveContainer/LiveContainer/tree/5e25b29094b47cce3112de078d5cf63ac363bb8d
- https://github.com/lungustefan/MultiStore/tree/209df7374ce50fe26a675b77d1454f16fb0b5138
- https://github.com/NexSideloading/NexStore/tree/d4c7fc15cf187de1f0704ed6d23b36236e614a16
- https://github.com/mirazbakis/Odysseus/tree/6ec6d6062ed6ccc3460fdb6b16323c03dbcc4cbd
- https://github.com/NuzProjects/Quill/tree/69c0e66cbafa9ac5cb409d89364266c365966c0e
- https://github.com/faroukbmiled/RyukSign/tree/4f4df5af8a88dd13e02b1d2b04a66b07dbe9c53f
- https://github.com/FrizzleM/SideInstaller/tree/5fb683b7c79a7351bd1b0de85464c24230d7189f
- https://github.com/huzaifah1530-bot/SideKick/tree/306e922f54c13d8d3a8bb676b6970a6464f1deac

## What changed

- Search-role navigation replaces the extra bottom Settings button. The account
  avatar opens Settings directly; no Profile tab or renamed Settings screen.
- Store keeps Sources at left and Updates beside the account button. Categories
  and existing editorial cards/details use the shared catalog and GET pipeline.
- Library exposes Import, Presets, Select and Sort & Files. Batch signing and
  deletion retain the existing engines. Container opens the guest-app browser.
- Apple ID switching restores the matching keychain session, signing material
  and anisette endpoint, rather than changing only the displayed account.
- Signing checks profile expiry, certificate membership, identifier eligibility
  and storage. Temporary Apple ID signing files are removed on failure as well
  as success. These checks do not establish the profile CMS trust chain.
- The app-level privacy manifest was removed for the requested direct-IPA build.
  Future builds check its absence and still lint signing entitlements. This does
  not remove third-party manifests or waive applicable privacy requirements.
- GET keeps signing, installing and installer-reported completion separate. Queue
  failures offer retry; skipping or clearing the queue releases pending GET state.
- New Apple ID signing records retain the account owner. Refresh candidate queries
  require both account and team, excluding legacy records with unknown ownership.
  Foreground account refresh and re-assignment re-sign retained archives using
  the selected authenticated account, then enqueue the existing native installer.
  They restore the prior active account and never remove an installed app.

## Remaining boundaries

This is not a wholesale port of every listed project. File management, permissions,
cloning, locking, local runtime and batch signing reuse existing integrations.
No new third-party binary is silently installed. Background native re-sign/install, automatic revocation repair and full reference
layout parity still need implementation and device validation. Replacing an exported
profile file is not renewal of an installed app.

Automation exposes existing policies plus foreground catalog check intervals.
Imported apps sign serially; the arrival collection policy retains ordinary imports
in a persisted inbox with review through the existing BatchJobRunner workflow.
Explicit Store GET actions bypass collection.
The interval loop is cancelled with its view and is not an iOS background scheduler.
GET advanced actions reuse the import/sign/container routes. Mandatory native
installation consent remains; no silent installation or checksum guarantee is made
when a source supplies no trusted digest.

`S3BucketInstallService` and `VIPAccessManager` are referenced by existing settings,
installation, and store flows, so deleting them as “unused” would break those paths.

## Signing and discovery fixes

Source-provided `sha256` fields are decoded per app/version and verified with a
streamed digest before importing the downloaded archive. No digest means no
integrity claim; a checksum served by the same source is not publisher trust.
Version-only catalog entries now have stable download IDs.

Apple ID signing material is explicitly passed through the package signer to
zsign, including the profile entitlements. A signer failure is checked before
moving the result or adding a Signed database row. Container launches use the
upstream `bundle-name` folder parameter with URLComponents encoding. Stale scans
clear cached guests, and duplicate bundle identifiers retain distinct folder IDs.

The app lock does not unlock when authentication is unavailable or when an
in-flight authentication returns after the app locked again. New folder names
cannot contain path traversal. Relaunch no longer marks pending installations
completed without evidence. Installation-server health checks retry transient
transport failures only, never certificate trust failures or cancellation.

Import completion now calls the GET pipeline directly; it no longer waits for an
unposted import notification. Signed GET results enter the existing native install
queue instead of posting an install notification with no listener. Download/import
failures clear pending actions, and unrelated imports keep their own automation.

GET starts the install queue without automatically opening its custom progress
sheet. The existing progress pill can reopen details; failures still surface.
The native installation consent prompt is not suppressed.

## Native consolidation follow-up

Settings now uses Account, About, General, Automation, Certificates, Signing &
Runtime, Sources & Updates, Files and Data. Duplicate appearance/storage and
revocation groups were removed. The shell reads the foundation's tint and system
appearance preferences instead of overriding them with a separate theme. Core-tab
ordering and default launch now share the active shell's preferences. The legacy
source/download URL schemes and signing engines are retained.

Permissions review reads usage descriptions and embedded Mach-O entitlements,
including local-network and background-location descriptions. A deterministic
comparison with the configured custom entitlement file shows added, removed and
unchanged values; it deliberately does not predict profile-driven signer changes.
The slimmer exposes existing language/Watch-bundle removal only, not architecture
stripping. The widget uses SufoStore display text without changing its app group or
snapshot keys. Removing an app-level privacy manifest does not waive platform or
third-party disclosure requirements.

Additional source checkouts inspected for this request:

| Reference | Revision | Verified boundary |
| --- | --- | --- |
| yodaluca23/Feather-Installer | 31a2a8dd2748cb2773f39b65bb4690fab9945903 | Web installer; no Swift permissions viewer to directly port |
| SideStore/SideStore | 2436049516ee527afaed8fbd5f20711838a34c15 | Authenticated refresh operation groups require their own context/runtime |
| altstoreio/AltStore | 56854e66fef2eac32dad88dcbad1dc131d430e60 | Not linked as an alternate signing engine |
| xsxs18-dev/SwiftIPA | 7b2ccbdd42fd23da1ae20f4316a300fecc505d89 | Mach-O architecture inspection is not a safe stripping implementation |
| Mesutcydev/ForgeSign-iOS | a2d3913d4a22e85051956dbbe1904436a42d3478 | C++ entitlement implementation is not a SwiftUI tweak-card port |
| illixion/Apparition | 85cd669d8b8563bcb2ada927f6950f4737df1460 | Share-sheet presentation is UIActivityViewController-based; document import is separate |

AltLoad's AutoRefresh schedules opportunistic background tasks and checks identity
certificates before renewal. This build does not claim that its foreground catalog
monitor reproduces that runtime. Live installed-slot enumeration, unattended renewal,
automatic revocation repair, native JIT transport, binary architecture stripping,
and exact device visual parity remain open. Required upstream credits remain in
Licenses & Capabilities even though primary navigation is white-labelled.

Renewal selects the newest profile per account/team/bundle, so stale historical
records cannot repeatedly renew an already refreshed app. Same-account renewal
preserves the bundle identifier rather than reapplying global prefix/suffix rules.
Re-assignment follows the target account's normal signing rules; it can create a
different bundle ID and cannot promise an in-place update or data transfer.

### Runtime hardening

Zstandard decoding uses the official v1.5.7 decoder from facebook/zstd,
revision `f8745da6ff1ad1e7bab384bd1f9d742439278e99`. The decoder-only amalgamation
was produced with `build/single_file_libs/create_single_file_decoder.sh` and is
vendored in `NimbleKit/Sources/CNativeZstd`, with its upstream license. The Swift
adapter caps output at 256 MiB and decoder windows at 256 MiB. Existing gzip,
xz, lzma and bzip2 extraction remains in place. Archive paths are checked before
writing; symlink archive entries are not materialized.

The optional Native Light Signer uses SayoSign's independent C signing core,
revision `69fb936b56992dc6d287c0fce56408de76374344`, with its GPL license and
provenance in `NimbleKit/Sources/CNativeSigning`. The Swift bridge imports PKCS#12
and performs RSA signatures through Security.framework. Mach-O, resource hashing,
DER/CMS and bundle traversal are native C, not a pure-Swift reimplementation.
The upstream custom zstd, Debian extractor, login crypto and PKCS#12 parser are
not linked. Zsign remains the default. Native Light is opt-in and may reject
PKCS#12 formats or nested profiles supported by Zsign. Fallback is opt-in and
retries a fresh copy; failed engines cannot commit partial signatures. Neither
engine's unit tests establish acceptance by iOS on a real signed device.

Keychain updates retain existing sessions when an update fails. Custom anisette
ports and base paths have separate identity scopes; default HTTPS root endpoints
retain their legacy keys. No cached anisette headers are replayed as fresh Apple
authentication, and no offline provisioning or guaranteed background renewal is
claimed. The Certificates hub reports client-info health and socket reachability
separately from authenticated pairing. No paid extension target is added.

Offline Apple ID signing reuses only a previously downloaded, unexpired profile
bound to the account, team, bundle identifier, UDID and PKCS#12 fingerprint. The
profile is stored in the device-only Keychain. Transport failures can use this
cache; authentication/2FA errors, expired certificates and known revocations
cannot. Re-signing offline does not extend the cached profile's expiration.


The container scanner was reviewed against SideKick revision
`306e922f54c13d8d3a8bb676b6970a6464f1deac`. That checkout has no root license
and its notices describe an incomplete licensing audit, so its scanner was not
copied. The local implementation independently reads the selected Applications
folder, renews stale security-scoped bookmarks, rejects symlinks and oversized
metadata, skips temporary signing metadata and understands the documented
`LCOrignalBundleIdentifier` spelling in `LCAppInfo.plist`. It never writes guest
bundles. Pins are local preferences; launching submits a URL request and does
not assert that the guest started or consumed an Apple provisioning slot.

The capsule and detached Search control now use the same shell on supported
OS versions. Legacy root opt-out defaults no longer select a second navigation
system. Optional tabs are editable; the four primary destinations remain
available. An accepted native install URL dismisses the progress sheet without
marking the installation successful, and a ten-minute watchdog bounds stalled
jobs. Runtime installation still requires a compatible device and identity.


Source comparison for the Certificates follow-up:

- SideStore `2436049516ee527afaed8fbd5f20711838a34c15`,
  `SideStore/Core/Anisette/AnisetteProvider.swift`, calls SideSign's remote v3
  provider. This app retains the same provider boundary with per-server
  Keychain provisioning blobs and an injected failover seam for mock tests.
  Existing Apple sessions remain pinned; cached headers are not fresh login.
- SayoSign `69fb936b56992dc6d287c0fce56408de76374344`,
  `app/Sources/AppleID.swift`, independently implements remote v3 and per-server
  Keychain state. Its entire login stack is not copied over the existing
  SRP/2FA implementation. Its licensed signing core and Security bridge remain
  the actual vendored port, not a pure-Swift signing claim.
- MultiStore `209df7374ce50fe26a675b77d1454f16fb0b5138`,
  `AltStoreCore/Managers/AccountManager.swift` and
  `AltStoreCore/Model/InstalledApp.swift`, isolates credentials and computes
  active slots from installed apps, optionally including extensions. It does
  not derive installed occupancy from portal App IDs or certificate counts.
  The local account switching, refresh/reassignment and portal snapshots are
  adaptations to the existing storage model, not a wholesale CoreData port.
- NexStore `d4c7fc15cf187de1f0704ed6d23b36236e614a16`, SideInstaller
  `5fb683b7c79a7351bd1b0de85464c24230d7189f` and ForgeSign
  `a2d3913d4a22e85051956dbbe1904436a42d3478` remain UI/workflow references.
  The native readiness sections are local implementations. No license was
  found at ForgeSign's root; no source from that checkout is copied here.
- KorSign `f20892f43177476ef769b2ac76fc038f87d963ec` remains an injection
  workflow reference. Debian decoding uses the existing local archive layer
  and licensed official zstd decoder; it is not attributed as a copied KorSign
  decompressor. Ambiguous archives with multiple data payloads fail closed.

Navigation follow-up uses Odysseus's availability-gated glass treatment
(`Feather/Views/Odysseus/Design/ODTheme.swift`) as a reference. Its automatic
minimization modifier applies to a native TabView, not a custom capsule; this
shell instead uses a local vertical-gesture fallback. Store and Library searches
stay on their destination and share the expanded bottom search field. Global
Search offers Store, Library and All scopes. These adaptations still need native
visual and accessibility execution, particularly compact toolbars and keyboard
clearance.

DefianceSign `f56aae30baab1cf32e8d78e29446af5212aa9668` was inspected. No matching
IPA ZIP-magic implementation was found in its Swift import path; the new local
preflight is not misattributed as copied source. It checks magic, central-directory
parsing, bounded paths/sizes and one main Info.plist before the existing extractor.
It is not a signature or malware check. Diagnostics omit URL credentials/query
parameters and redact common secret fields; users should review reports before
sharing them.

SideInstaller's inspected `ios-app/PairingController.swift` uses a Live Activity
or notification via `PairingCodeSurface`, not AVPictureInPictureController.
A native PiP implementation is described in the follow-up below. The four-step setup routes to the
existing native pairing/sign-in/import services and does not invent pairing
success based on the OS version or server health.

### Pairing and navigation polish

The pairing video overlay is an independent AVKit implementation: a temporary
H.264 loop, visible player layer, native PiP controller and existing Live Activity
fallback. SideInstaller `5fb683b` supplies the reference lifecycle, not PiP code.
The video is deleted on completion/cancellation and stale files are removed at
startup. iOS still decides PiP availability; physical Settings handoff needs a
real-device check.

Odysseus `6ec6d60`, `ODRootView.swift`, is the reference for native search-role
Tab and availability-gated `.tabBarMinimizeBehavior(.onScrollDown)`. The floating
style now uses those APIs on iOS 26. Earlier systems and the docked preference
retain the locally drawn capsule. Tab ordering uses the existing persisted
model; the optional Settings item opens a sheet rather than a fifth core tab.

DLiPA `8bc61ee` and AltStore `56854e6` were inspected for install lifecycle.
Their installation environments are not interchangeable with OTA sideloading.
Local cards use the RyukSign queue, cancellation tokens and fresh installed-app
queries. Opening an installation URL only dismisses presentation; it never
counts as installation evidence. Existing signed-library identifiers are also
checked after migration, without requiring a new GET.

BatSign `d60dbee`, Ksign `c14dedc`, KorSign `f20892f`, SignOs, LiveContainer
`5e25b29`, SideKick `306e922` and AltLoad `630edf1` remain visual/workflow
references. This pass adds local NimbleViews icon badges and compact Home cards;
it does not copy unlicensed source or claim identical implementations where
none were found. Original license notices and third-party acknowledgments stay
intact; UI branding does not change provenance.

Batch 1 source inspection is recorded in `SOURCE_AUDIT_TRACKER.md` and the
fingerprint manifests in `Docs/source-audits/`. KorSign's root LICENSE at
`f20892f43177476ef769b2ac76fc038f87d963ec` is GPL-3.0. This batch adapts its
bounded export naming/collision handling and synchronous-extractor lifetime
lesson, while retaining the current compression and native dependency stack.
Odysseus `6ec6d6062ed6ccc3460fdb6b16323c03dbcc4cbd` supplies the GPL-3.0
Discover-layout control reference, adapted into the existing Sources settings.
No alternate app root, copied private-feed storage, or dependency fork is added.
