# SufoStore release train

## Relay

```mermaid
flowchart TD
    C[iOS Build & Simulator QA] --> P[Preflight]
    P --> D[Device IPA]
    P --> Q[Simulator QA]
    D --> S[Build dashboard]
    Q --> S
    S -->|main push, successful CI| R[Release Train]
    T[Tag, nightly schedule, manual run] --> R
    H[Verified release recovery] --> R
    R --> G[Device and simulator gates]
    G --> B[Channel Release build]
    B --> N[Release notes and visual gallery]
    N --> O[Optional signed OTA package]
    O --> F[Catalog and RELEASE_NOTES.md]
    F --> W[Pages at the exact metadata commit]
```

`update-repo.yml` is the catalog relay; workflow filenames use kebab-case.

`ci-test-build.yml` validates feeds, site assets and build metadata on Linux before
starting the two macOS jobs. Documentation-only changes skip heavy CI. Same-repo
PR builds reuse the branch push checks rather than compiling twice; fork PRs
build without secrets. The always-run dashboard reports stage results, real IPA
metadata, SHA-256, test execution counts and visual-artifact availability. Failed or skipped stages are
not presented as successful builds.

A successful push build on `main` starts `release.yml`. It checks that the tested
SHA is still the current source commit; an advanced branch fails closed. Release
and recovery runs perform their own device/simulator gates before building the
channel-specific Release package. No public release is created by feature-branch
pushes. Recovery is explicit, not an unbounded automatic source-repair loop.

| Channel | Trigger | Package | Release type |
| --- | --- | --- | --- |
| dev | Green main CI or manual | `SofuTest-Dev.ipa` | Prerelease |
| nightly | Daily at 02:23 UTC or manual | `SofuTest-Nightly.ipa` | Prerelease |
| beta | `beta-1.2.3-4`, `v1.2.3-beta.1`, or manual | `SofuTest-Beta.ipa` | Prerelease |
| stable | `v1.2.3` or manual | `SofuTest.ipa` | Public release |
| test-only | Manual recovery workflow | Dev identity, unsigned artifact | No publication |

## Visual QA

`native-simulator.yml` runs `build-for-testing` once. `simulator_qa.py` selects an
available SE/mini/e-size phone and a standard Pro (or standard phone fallback),
then runs the compiled unit and UI tests in Light and Dark appearances. Simulator
availability, not an assumed model name, determines the exact pair. Four result
bundles retain screenshots and accessibility hierarchies for tab navigation,
Settings-sheet reachability, navigation bounds and duplicate settings labels.
These are smoke/layout checks, not pixel-perfect visual regression or proof that
every possible localized text string fits.

The standard phone also runs a dedicated tab-and-Settings walkthrough under
`simctl recordVideo`. FFmpeg makes a six-second, looping, 320-pixel-wide GIF.
`simctl screenshot` produces named `light.png` and `dark.png` Home previews.
`ui-screenshots` contains those three gallery assets plus the XCTest attachments;
diagnostics retain result bundles separately. Missing gallery files stop
publication. Never substitute mock screenshots for a failed simulator run.

## Publication and integrity

`publish-release.yml` verifies checksums and publishes the IPA, `SHA256SUMS`, GIF,
and Light/Dark previews through `softprops/action-gh-release@v2`. Existing assets
are not overwritten; a rerun with different bytes fails the checksum comparison.
A logo hero includes the SufoStore version, channel and UTC release date above
the categorized notes. Hero and gallery markup stay out of in-app text.
Notes classify non-bot, user-facing commits since the previous tag into
Highlights, System & Signing, Design & Interface, and Fixes & Stability. Package
Verification records the channel, filename, actual MB and SHA-256. Release notes
embed release-asset URLs for the animated walkthrough and paired screenshots.

Downstream stages are reusable-workflow calls, not release/push events generated
by `GITHUB_TOKEN`: signing → catalog sync → Pages is an explicit `needs` chain.
The signer is optional when configuration is absent. If configured signing
fails, catalog and deployment do not advance. Unsigned releases never imply a
working OTA install. Signing does not prove OCSP trust or profile eligibility.

Catalog sync downloads the exact channel asset and verifies its checksum and tag
source. It updates the root `app-repo.json` entry and current version's
`versionDescription`, plus root `RELEASE_NOTES.md`, from the same clean changelog.
It preserves unrelated apps and older version descriptions. Gallery Markdown
stays out of the in-app description. Pages checks out the resulting metadata
commit explicitly, even though the bot commit suppresses redundant CI. The
website feed is materialized from the authoritative root feed by the builder.
A branch that advanced after the tested source prevents the metadata push.

## Setup and maintenance

- Enable Actions and GitHub Pages with the `github-pages` environment permitted.
  Branch protection must allow the intended bot metadata updates; workflows do
  not bypass it.
- Optional OTA signing needs `PUBLIC_CERT_P12_BASE64`, `PUBLIC_CERT_PROV_BASE64`,
  `PUBLIC_CERT_PASSWORD`, and a reviewed 40-character `ZSIGN_COMMIT` variable.
  No signing credentials are needed for native QA or unsigned releases.
- Dependabot runs weekly for Actions, git submodules and pip. Only classified
  minor/patch Actions and pip changes qualify for automated approval and squash
  merge. Submodule updates require review. The tested head SHA, successful native
  jobs, dependency-policy check and all other checks must agree. No PR code is
  executed by the privileged merge workflow. Repository policy must permit bot
  approvals and merges; otherwise it fails closed. Merges are immediate after
  verification, not queued with `--auto`.
- Health Guard runs daily and on relevant changes: feed/config schema, staged
  local assets, actionlint and helper unit tests. Weekly cleanup deletes workflow
  artifacts older than 14 days. Retention reduces storage use but cannot guarantee
  a quota will never fill during a busy week.
- Workflow concurrency cancels superseded native CI. Publication, signing,
  catalog and deployment have separate locks to avoid nested-workflow deadlocks.
  GitHub concurrency is not a durable FIFO; it may replace pending runs.
- Official checkout/cache/artifact/deployment actions use the requested v4
  interfaces. Native caches include runner architecture, Xcode, package locks
  and submodule revisions. The 5–7 minute device-build goal depends on cache
  hits and runner capacity; it is not a guaranteed duration.

## Verification

```sh
python3 -m pip install -r .github/requirements.txt
python3 -m unittest discover -s .github/tests -v
python3 -m unittest discover -s tests
python3 .github/scripts/health_guard.py
python3 scripts/preflight_audit.py
```

Actionlint runs in Health Guard; Xcode unit/UI execution is authoritative on the
macOS runners. A green native run validates builds and simulator tests, not a
live signed install or production release. Release, signing and deployment
require their own successful runs before claiming end-to-end publication.
`README.md` is not changed by this pipeline work.

## Native signing and readiness

The Certificates hub uses native NimbleViews sections and pills for anisette
health, server choice, route status, pairing import, Apple ID sign-in and identity
import. A socket check is not an authenticated pairing result. Account cards show
tracked library profiles separately from unverified installed-app slot usage;
the app does not invent a live “X of 3” count from cached archives.

Zsign is the default engine. Native Light is an independent, opt-in native C core
with a Swift/Security.framework bridge, not a pure-Swift signer. Its GPL source,
license and revision are vendored under `NimbleKit/Sources/CNativeSigning`.
Engine fallback uses an untouched per-attempt workspace and never retries a
cancelled operation. No paid-only extension target is added to unsigned CI builds.


### Identity and portal checks

Certificates includes a custom HTTPS anisette field, an explicit health refresh,
and Free Apple ID / imported-identity route guidance before login. Server health
is a v3 client-info probe, not an Apple authentication guarantee. Account cards
can fetch live Developer Portal App IDs and certificate records, scoped to the
selected account and team; failures discard the displayed snapshot. Registered
IDs (including extension IDs) are not the three installed free-app slots.
MultiStore itself counts active installed apps separately from portal App IDs.
A trustworthy “X of 3” device count still requires authenticated device inventory
and provisioning ownership; it is deliberately not inferred from portal records.

Release categories are Highlights, System & Signing, Design & Interface, Fixes,
and SHA-256. Release recovery and manual catalog sync expose dev/nightly/beta/
stable choices; manual catalog sync reruns both native gates before updating
notes. Weekly dependency review and 14-day artifact pruning remain enabled.
