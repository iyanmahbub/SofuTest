# SofuTest portal verification — 2026-12-04

## Architecture

`Docs/website/` is the single portal source; `Docs/assets/` holds the vector mark, PWA icons and Bengali font. Pages stages these at the site root and `assets/`, then overlays the root repository JSON. The public installation URLs are unchanged. The old lowercase directory has been migrated, not maintained as a second site.

## Checks

- All 42 Python tests pass, including six migration, PWA, Shortcuts and certificate-writer checks. Website assertions now match the four current installation tabs and the new asset layout. The original modular milestone’s historical scope guard is pinned to that milestone rather than later authorized portal work.
- Chromium: English and Bengali layouts checked from 320–1440 px. Language persists across reloads and supporting pages; live status, catalog controls, preview screens and all four Shortcuts sheets translate without reloading. EN restoration, keyboard tabs, dialogs, themes and reduced motion checked.
- Existing interactions preserved: catalog search/filter/pagination, live-source fixture and local/offline states, workspace checklist, encoded IPA/source handoffs and unverified-OTA gating.
- Shortcuts setup produces encoded install or validated bundle-ID URLs and opens the system Shortcuts editor. It does not distribute an unsigned file disguised as an importable signed shortcut.
- HTML IDs, tab controls, local links, JavaScript/shell syntax, JSON, plist payloads and PWA asset paths checked in a Pages-equivalent staging directory.
- Certificate-writer tests mock mirror discovery and total network failure; discovery never becomes verified OCSP or OTA metadata. Both the script and scheduled workflow target `Docs/methods/cert-status.json`.

## Boundaries

No native app files or release-workflow definitions changed. The auto-sign workflow was updated on disk, not dispatched. Pages alone is expected to run on push.

The signing page preserves the native handoff; it is not a browser signing engine. The refresh URL checks source updates, not signing-profile renewal. No native JIT adapter is linked. Phone screens are designed previews, not device captures. Real iPhone installation, Siri execution, DNS filtering and signed Shortcut import were not device-tested.

The bundled Bengali font retains its license in `Docs/assets/fonts/OFL.txt`. Repository licenses and credits outside the product UI remain intact.

## Catalog details and cross-device handoff

Catalog titles open accessible detail sheets with optional source-provided description, release notes, publisher, minimum iOS and download size. Source text remains literal; absent metadata is omitted rather than inferred. Existing Get and Download IPA links remain available on every card.

QR codes are generated locally using the bundled MIT-licensed encoder. They contain an HTTPS link to the public SofuTest relay, never a sandbox address. Browser checks decode the actual canvas and verify exact Unicode/query-string roundtrips into the native install URL. Long links or unavailable canvas/encoder fall back to a selectable, copyable relay link. English/Bengali controls, Escape/focus restoration, stale-metadata reset and 320–1440px dialog layouts were checked. No physical iPhone camera scan was performed.

## Expanded tool portal

See `FEATURES.md` for the 21-feature matrix and explicit native/browser boundaries. The build now lives in `scripts/build_portal.py`; source snapshots and helper/vendor scripts no longer live in `Docs/website/`. The certificate source was initialized using `--initialize-status`; its health remains unknown and the schedule is marked non-guaranteed.

50 offline Python checks pass. New browser fixtures exercise firmware signed/unsigned/unknown states with safe download URLs, filtering, original-icon fallback, ICS dates, local CMS/XML/binary plist and IPA inspection, escaped DNS profile output and source JSON output. An actual locally hosted HTTPS service worker was installed and tested with the browser offline; private query links, OCSP and OTA data are not cached. Live remote firmware availability and physical device behavior remain unverified in the restricted workspace.

## Focused homepage and companion checks

- Full Python suite: 58 tests including strict methods separation, deterministic builds, combined-only release fixtures, installer API/download failure fallback, corrupt ZIP rejection, exclusive output and synthetic pairing consent/Base64 round-trip through a POSIX pseudo-terminal.
- Browser fixtures: stable/nightly tags and exact assets, missing combined asset, API failure/retry, disabled stale actions, canonical relay and inline QR, Zeus catalog integration, 12-tab Settings, Tools expansion, header/footer bilingual switches, 320–1440px layouts and public iTunes lookup metadata.
- Existing browser regression suites run with retained panels expanded: install tabs, phone tabs/search/accents, shortcuts, original catalog icons/details, Unicode QR decoding, file inspectors, DNS/source downloads and offline service-worker behavior.
- Two changed Swift files parsed without syntax errors. No Xcode build, simulator, signing operation, release workflow or physical-device test was run.

## Hybrid landing and terminal portability

- Stable/Nightly/Dev selector reads the authoritative published `app-repo.json`, preserves original publisher version/size/digest data, and rejects foreign repositories or another channel's package name. Stable may use the existing latest-release API fallback; empty channels link to Releases rather than inventing an IPA.
- Primary release UI has immediate non-loading fallback copy. Terminal command always downloads Stable and says so explicitly. Source, share/QR, checksum and original terminal commands remain available in drawers; existing copy handlers normalize only the three known one-line shell commands.
- Interactive CSS/vector walkthrough has three selectable scenes, autoplay/pause, offscreen/background/hover/focus pausing and reduced-motion support. Native preview tabs, Settings, search and accent swatches still work. It processes no files and performs no signing or installation.
- Installer now compares `head -c 4` with the literal ZIP magic instead of using `od`. Synthetic a-Shell mini tests run with an intentionally failing `od`, create a writable Documents folder and verify the downloaded bytes. Existing signed fallback, corrupt-download rejection, exclusive output and pairing-consent tests remain intact.
- Browser fixtures verify channel persistence and empty/offline states, metadata/digest hydration, copy round-trip, local SVG QR, walkthrough/native-mode switching, bilingual controls and 320–1440px layouts. Existing catalog/QR, companion, install, shortcuts, tool and actual service-worker offline suites also pass.
- These are local browser and shell-fixture checks, not a physical iPhone/a-Shell certification or a measured 60fps / numeric design score.
