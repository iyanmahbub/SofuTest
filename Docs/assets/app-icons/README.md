# Original app artwork

These source images are cached from [OmniSource](https://github.com/iyanmahbub/OmniSource) for resilient catalog and companion-card rendering. Artwork belongs to the respective app publishers.

`sources.json` records the source path and Git blob for each image. Catalog-provided HTTPS icons remain the first choice; the cached original is used if that request fails. Unknown or unavailable artwork falls back to a deterministic SVG monogram, not a fabricated app logo.

LiveContainer also has a 1024px copy from its official repository at
`Resources/Assets.xcassets/AppIcon.appiconset/AppIcon1024.png`. Its source blob is
recorded separately in `sources.json`.

Zeus first tries `https://getzeus.app/icon-192.png`, then
`https://getzeus.app/zeus-mark.svg`. The official host could not be reached from
the build sandbox, so neither asset is represented as a verified local copy.
The existing source-original Zeus cache remains its offline fallback; the shared
vector fallback still covers a missing or corrupt cache.
