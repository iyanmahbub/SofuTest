# SofuTest website verification — 2026-12-04

## Scope

Product-site redesign in `docs/` only. Native app code, root licenses, submodule pins and workflow definitions are unchanged.

## Verified

- Chromium desktop (1440 px) and mobile (390 px): responsive layout, interactive phone tabs, four installation panels, keyboard navigation, preview dialog and theme switching.
- Catalog: 128-entry source fixture, initial 12 cards, pagination, category/search filters and local fallback. Remote data is inserted as text; links accept HTTPS without embedded credentials.
- Native handoff: valid encoded URLs accepted; credential-bearing and script URLs rejected. Opening a prepared link requires a tap.
- Certificate status: unknown reports leave OTA disabled. The existing readiness checks still require a signed asset, fresh verified report and matching manifest metadata.
- All HTML IDs, tab controls, local files and fragment links checked. JSON/plist parsing, JavaScript syntax, shell syntax and whitespace checks pass.
- Existing website suite: six pass; two legacy assertions differ from the new four-tab design and formatted preview caption. Tests outside `docs/` were not edited.

## Publication notes

`pages.yml` publishes pushes to this branch. `release.yml` is manual-only; no dispatch, tag or release is used for this update.

Pages also copies root repository JSON over the local snapshots. The fallback renderer normalizes this product’s identity to SofuTest and its own release download.

Phone screens are handcrafted HTML/CSS product previews, not device screenshots. The terminal route downloads an IPA; native signing remains in the app. The manifest identity/version is unchanged pending matching signed-release metadata. No iPhone installation or DNS filtering test was performed.
