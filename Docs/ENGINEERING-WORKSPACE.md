# Engineering workspace

`website/engineering.html` ports the local identity, device-profile and repository
surfaces from `iyanmahbub/IyanZign`, `Docs/website/`, reference commit
`cc9f39a4e054ce0badda70b151ad290947a979a0`. The reference’s layout primitives and
browser parsers are adapted in `assets/css/engineering.css` and
`assets/js/engineering.js`. Existing pages and their hooks remain available.
The landing page links to this workspace; the seven-step install wizard links
directly to its identity inspector at the verification step.

## Boundaries

- The browser checks a PKCS12 password/MAC, decrypts the private key, and checks an
  RSA key/certificate pair with an ephemeral Web Crypto challenge. Unsupported
  identities fail rather than receiving an unverified success state.
- Certificate dates, profile dates, listed developer certificates and bundle
  coverage are checked. CMS signatures, Apple certificate chains and revocation
  are **not** validated here. Parsed profile fields are not an Apple attestation.
- IPA metadata and SHA-256 are read locally. The workspace does not rewrite
  Mach-O signatures, embed profiles, or produce a newly signed IPA.
- A manifest describes an already signed package. Its HTTPS URLs are supplied by
  the operator; hosted content is not verified. The OTA link requires a separate
  acknowledgment and is invalidated when its inputs change.
- Device enrollment requires an explicitly selected HTTPS collector and consent.
  Installing the downloaded profile causes iOS—not this page—to send device
  attributes to that collector. Safari cannot directly expose a UDID.
- Private files stay in tab memory. Clear local session removes file selections,
  password and outputs; JavaScript cannot promise secure erasure from browser
  memory. Identity/profile files are limited to 8 MB and IPAs to 512 MB. ZIP
  metadata expansion and PKCS12 iteration counts are bounded.
- The repository editor supports multiple applications and versions, decoding,
  schema checks, loading, copying and exporting `apps.json`. The public native
  feed remains `app-repo.json`; these are distinct purposes.

All existing Auto/Light/OLED preferences, six-language selection, Arabic RTL,
command palette, local vault, native handoffs and standalone tools remain owned
by the original shared modules. The port does not add another shortcut handler,
release resolver, theme owner, or service worker. The build includes the new
page and assets in the existing offline shell.
