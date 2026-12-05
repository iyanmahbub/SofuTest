# QA checklist

## Build and tests

```sh
python3 -m unittest discover -s tests -q
python3 scripts/build_portal.py --output _site
```

- [ ] Tests pass and the staged site has no broken local links or duplicate element IDs.
- [ ] JSON, plist, JavaScript and shell files parse correctly.
- [ ] Install payloads from `Docs/methods/` retain their public root URLs.

## Layout and navigation

- [ ] Check English, বাংলা, Español, العربية, 日本語 and Français at 320, 390, 768 and 1440 px.
- [ ] Confirm language and theme preferences survive reloads and page navigation.
- [ ] Test keyboard navigation, focus indicators, Escape and dialog focus restoration.
- [ ] Open quick jump with ⌘K, Ctrl+K and `/`; use arrow keys to jump to a tour step or hash verifier.
- [ ] Check Arabic RTL mirroring, readable commands and English restoration.
- [ ] Check Auto, Light and OLED True Dark appearance modes.
- [ ] Check Tools, Settings, expandable panels and all four installation tabs.
- [ ] Open Install and check all seven steps in both guided tracks, Next/Back, channel sync, safe handoffs and Escape restoration.
- [ ] Confirm pairing files stay in native tools and local identity inspection makes no upload or fabricated device claim.
- [ ] Check all five native-app steps and four terminal steps in all six languages.
- [ ] Test walkthrough controls, native preview tabs, search and accent swatches.
- [ ] Check tilt stays within ±4° and resets on touch, scrolling and reduced motion.
- [ ] Confirm autoplay pauses offscreen, in the background and during interaction; reduced motion disables autoplay.

## Releases and installation

- [ ] Check Stable, Nightly and Dev selection, persistence and unpublished-channel states.
- [ ] Verify version, size, checksum and download URL against the selected release.
- [ ] Test unavailable feeds and ensure stale download or signing actions are cleared.
- [ ] Copy each terminal command and run it in a-Shell, a-Shell mini and iSH.
- [ ] Check Documents output, existing-file protection, signed fallback and corrupt-download rejection.
- [ ] Confirm pairing handoff requires consent and preserves the encoded record.
- [ ] Confirm Direct Install requires matching package metadata and a fresh verified certificate report.
- [ ] Complete an install on a compatible iPhone and check the resulting app and trust prompts.

## Catalog, sharing and tools

- [ ] Test catalog search, filters, pagination, original icons and deterministic SVG fallbacks.
- [ ] Check cached source icons and companion logos offline; confirm their provenance in `assets/app-icons/sources.json`.
- [ ] Check app details with complete, missing and long metadata.
- [ ] Scan QR links on an iPhone; verify channel selection and Unicode/query-string round trips.
- [ ] Test native sharing, copy fallback and source-client handoffs.
- [ ] Check companion Stable/Nightly assets, API failures, retry and Zeus links.
- [ ] Test firmware filters, unknown signing states and download URLs.
- [ ] Check IPA/profile inspection, malformed files, DNS/source downloads and iTunes lookup.
- [ ] Verify Shortcuts setup, seven-day calendar reminders, troubleshooting and release notes.

## Offline and data handling

- [ ] Install the PWA over HTTPS, then check offline navigation and local tools.
- [ ] Confirm certificate reports, OTA metadata, catalog feeds and private query links are not cached.
- [ ] Confirm local file inspection makes no upload requests and source text renders as text.
- [ ] Compare a known SHA-256, then test mismatch, malformed digest, drop, replacement and file-size rejection.
- [ ] Confirm Offline Ready appears only after service-worker activation; distinguish it from live-data availability.
- [ ] Keep preview labels and signing, renewal and certificate-status descriptions accurate.

See [FEATURES.md](FEATURES.md) for the feature map and [RELEASE_TRAIN.md](RELEASE_TRAIN.md) for release checks.

## Browser regression

With Playwright available and a staged portal served locally:

```sh
SOFUTEST_BASE_URL=http://127.0.0.1:4174/ node tests/browser/engineering.cjs
```

The suite checks six-language layouts, all nine tour scenes, RTL persistence, quick jumps, local SHA-256 results and OLED appearance. Set `SOFUTEST_BROWSER_EXECUTABLE` when using a separately installed Chromium binary.

```sh
node tests/browser/wizard.cjs
node tests/browser/handoff.cjs
node tests/browser/icons.cjs
```

These suites cover both setup tracks, handoff eligibility, restoration of the shared preview and verifier, cached original artwork, and safe SVG fallbacks. They use the same base URL and Chromium options as the engineering suite.


## Engineering workspace

```sh
node tests/browser/workspace.cjs
```

This suite generates a temporary RSA identity with OpenSSL. It exercises the
PKCS12 password and key check, binary IPA metadata, manifest acknowledgment,
input invalidation, session clearing, multi-app decoding, malformed feed safety,
UDID collector consent and zero-upload behavior. It also checks six-language
layouts from 320 to 1440px. Temporary private fixtures are removed after the run.
The tool’s supported formats and trust boundaries are recorded in
[ENGINEERING-WORKSPACE.md](ENGINEERING-WORKSPACE.md).

## SufoStore shell and local runtime

```sh
python -m unittest discover -s tests -q
python scripts/build_portal.py
node tests/browser/store.cjs
python -m unittest discover -s tests/local_runtime -q
```

The runtime tests require `cryptography`, Pillow and OpenSSL. They use scratch
homes, local mock Apple/device services and generated signing fixtures. Optional
Rust/smoltcp differential tests need their separate oracle binaries. Three
Python SSL-PSK server tests require Python 3.13; the custom TLS client is also
tested against OpenSSL on older Python versions.

The shell suite checks the two-icon header, settings-only languages, responsive
three-track sheet, acknowledged setup progress, Cancel, search and trust strip.
The detailed guide, engineering tools and icon suites remain separate. No
browser test can certify on-device pairing, account login, app installation,
background execution or JIT on physical iOS hardware. Verify those on an iPhone
in a-Shell before advertising a supported device/OS combination.

See [SUFOSTORE.md](SUFOSTORE.md) for configuration, source provenance, app-slot
limits, scheme registration and the public-page/local-runtime boundary.

To test the configured distributable rather than just the pinned source:

```sh
python scripts/build_portal.py
python scripts/test_packaged_runtime.py
```

The imported runtime fixtures can emit Python ResourceWarnings for mock sockets
and a shared test log at interpreter shutdown. They are not deployment or
browser warnings. Optional oracle/SSL-server skips and physical-device testing
remain visible rather than being treated as proof of device support.
