# Portal validation — 2026-12-04

Scope: `docs/` and `.github/workflows/pages.yml` only. No native sources, signing scripts or release workflows changed.

## Checks completed

- `node --check` for app.js, portal-core.js, open.js, signer.js and language.js; `sh -n docs/install.sh`; `git diff --check`.
- jsdom 26 runtime smoke checks (temporary tooling outside the repository): online and offline landing-page startup; four installation tabs; six-step checklist saving/reset; directory rendering/search; Bengali selection; signer personal-mode controls; retained workspace initialization; HTTPS credential/scheme rejection; legacy and stale certificate report rejection.
- Mocked curl bootstrap checks: successful archive download, refusal to overwrite, invalid ZIP header rejection, and leading-dash output filename handling.
- Parsed published JSON and both plists; checked 13 DNS domain routes, duplicate HTML IDs and local resource links.
- Existing `python -m unittest discover -s tests -p 'test_website.py'`: 6 passed, 2 failed. These assertions require the superseded pc/direct/ashell/ish tabs and prohibit all signer file inputs. The requested design instead uses direct/terminal/pc/dns tabs and explicit local-only file review. Tests outside the authorized scope were not edited.

## Limits and deployment prerequisites

- DOM smoke tests are not Safari/iPhone visual or device installation tests. No real signing, tunnel connection, DNS resolver filtering, Apple trust, or native share destination was verified.
- The signer reviews files locally; it has no signing engine and creates no signed output. The password/private key is not decrypted or uploaded.
- Initial certificate status is unknown. Legacy scheduled reports are not cryptographic OCSP evidence and are rejected as ready by the frontend. The out-of-scope scheduled writer needs a real verifier before it can produce trustworthy health reports.
- Direct Install remains unavailable until a signed release asset, fresh structured publisher OCSP report, and matching verified manifest/package metadata exist. The manifest version is a placeholder, not a verified package version.
- The download script does not bootstrap pairing, install an app, silently install packages, or sign anything. Hard-link output creation needs a supporting filesystem; failure is explicit and non-destructive.
- DNS routes are configuration, not proof of blocking or protection against revocation.
- Unsupported automatic pairing, pairing PiP, universal unlimited slots and 0 MB renewal are not advertised as working.
- Pages copies root repos.json and app-repo.json over the checked-in docs snapshots. The root files remain authoritative. No release/Xcode workflow is dispatched by the portal workflow.
