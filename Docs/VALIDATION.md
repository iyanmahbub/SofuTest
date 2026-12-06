# SufoStore checks

## Automated checks

Run from the repository root:

```sh
python -m unittest discover -s tests -q
python -m unittest discover -s tests/local_runtime -q
python scripts/build_portal.py --output _site
node --check Docs/assets/js/store-experience.js
sh -n Docs/methods/install.sh
```

The runtime suite needs cryptography, Pillow and OpenSSL. Optional differential
tests need their Rust binaries; three SSL-PSK server tests need Python 3.13.
Skipped optional tests are not device-install verification.

Serve `_site`, then run each suite with Playwright and Chromium:

```sh
SOFUTEST_BASE_URL=http://127.0.0.1:4175/ node tests/browser/polish.cjs
node tests/browser/store.cjs
node tests/browser/engineering.cjs
node tests/browser/handoff.cjs
node tests/browser/icons.cjs
node tests/browser/wizard.cjs
node tests/browser/workspace.cjs
```

Export `SOFUTEST_BASE_URL` for the remaining commands. A separate Chromium install
can be selected with `SOFUTEST_BROWSER_EXECUTABLE` and `SOFUTEST_CHROMIUM_ARGS`.
The suites cover English, বাংলা, Español, العربية, 日本語 and Français from
320 to 1440px, including RTL, keyboard navigation, dialog focus, device advice,
local artwork, queue persistence, expiry dates and local file inspection.

## Installation and privacy

- The public page checks only `http://127.0.0.1:8765/sufo-store-health`.
  It does not scan ports, discover session keys or read account information.
  The local service accepts the configured site origin and an exact loopback Host.
- Browser policy or a suspended a-Shell session may prevent detection. The app
  handoff remains available; a failed probe does not mean installation failed.
- The local store uses no free Apple ID app slot. Native apps and optional native
  helpers still count toward Apple's limits.
- Setup acknowledgments are not installation progress. Downloading, signing,
  installing, cancellation and completion are reported by the local store itself.
  This site never marks an app installed merely because a link opened.
- My Apps is a local list, not a device inventory. Expiry countdowns use the date
  entered from the provisioning profile; no seven-day expiry is invented.
- The Shortcuts guide explains daily refresh and JIT handoffs. iOS may require
  foreground time or confirmation. Scheduling is not a renewal guarantee.

## Deployment

`site-config.json` controls branding, catalog selection, handoffs and labels.
Icons come from `assets/app-icons/`; missing artwork uses a local SVG monogram.
License and artwork provenance files remain intact.

Every built page has a CSP meta policy with hashes for inline scripts. A portable
`_headers` file adds CSP, framing and content-type protections on hosts that
support it. GitHub Pages ignores `_headers`; it cannot set custom response
headers. The page-level CSP is enforced there, but `frame-ancestors` needs a
header-capable host.

The build writes `.well-known/apple-app-site-association`. Its app list stays
empty until `universalLinks.teamID` is set to the verified Apple signing team.
The associated domain must serve this file at its root with JSON content type,
without redirects, and the app needs a matching entitlement. Project Pages under
`/SofuTest/` alone cannot activate Universal Links for the domain root.

Before announcing device support, test pairing, signing, installation, expiry,
refresh and JIT on the target iOS versions. Browser fixtures and mock-device tests
do not replace those checks.

## Latest local results

- Portal and native structural checks: 99 tests passed.
- Local runtime: 144 tests run, nine optional tests skipped; all others passed.
  Test fixtures emit non-fatal socket/log ResourceWarnings on teardown.
- Seven browser suites passed: store, polish, engineering, handoff, icons,
  wizard and workspace. The offline artwork check loaded 125 cached icons with
  upstream requests blocked.
- All portal JavaScript and browser scripts passed syntax checks. The installer
  passed `sh -n`; `_site` built successfully; `git diff --check` was clean.
- Native build remains covered by successful run `47562086388`. This polish
  does not change Swift or native build workflows.

## Native navigation follow-up

The search-role tabs and Library toolbar update add native identifier-match tests.
See `NATIVE-INTEGRATIONS.md` for reviewed source revisions, ported sections and
remaining engine work. Local structural checks are not a substitute for Xcode
compilation or simulator tests; the macOS CI run is the native build authority.

The native navigation change passed run `47611496006`: simulator and device
compilation, bundled privacy manifest, IPA packaging and RyukSignTests. Later
signing/integrity and GET wiring changes are tracked separately in PR #1 so a
prior successful run is not presented as validation of newer code.
