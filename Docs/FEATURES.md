# SofuTest portal feature map

The portal is branded SofuTest by Iyan Mahbub. No native app source is changed by this expansion.

| # | Feature | Delivery / boundary |
|---|---|---|
| 1 | Separated static package | Core files in `website/`; helpers, original mark, licensed fonts and vendor code in `assets/`; authoritative feeds stay at repository root. |
| 2 | SEO and sharing | Canonical links, Open Graph, sharing image, sitemap and robots file on all product/tool pages. |
| 3 | Offline PWA | Hashed service-worker shell, tool pages and local helpers. API/certificate/OTA feeds and private relay query URLs are never cached. |
| 4 | English / বাংলা | Persisted language switch, translated tool headings, labels, navigation and status UI. Publisher metadata remains original. |
| 5 | Glass navigation and theme | Existing responsive shell, theme switch and tool quick-search entry. |
| 6 | Keyboard quick search | Cmd/Ctrl+K or `/`; tools plus matching loaded catalog apps. |
| 7 | Device guidance | Browser-reported iPhone/iPad/Safari detection; guidance only, not compatibility proof. |
| 8 | Interactive phone | Home, Store, Library, Certificates, Settings, Search and live accent swatches; explicitly designed previews. |
| 9 | Installation hub | Existing four routes preserved; OTA is gated on a matching signed build and fresh verified publisher report. |
| 10 | Certificate/status bar | Freshness-checked publisher OCSP state, browser connectivity and six-hour scheduled-check countdown. Countdown is not an execution or signing-success guarantee. |
| 11 | Multi-client source hub | SofuTest and client URL handoffs; copy fallback. LiveContainer uses copy-to-companion guidance, not an invented source-import scheme. |
| 12 | Shortcuts | Existing four guides and validated handoffs. No claim that a VPN enables JIT or that source refresh renews profiles. |
| 13 | Calendar renewal | Local `.ics` export seven days after selected signing date, with a reminder alarm. Actual provisioning expiry still governs. |
| 14 | Catalog and original icons | Source `iconURL` retained; failures show initials rather than misbranding third-party apps. Detail sheets and source-provided metadata preserved. |
| 15 | Firmware explorer | IPSW API device search, reported signed/unsigned/unknown states, signed-only filter, refresh and original HTTPS download URL. Needs a live API; no fabricated signing state. |
| 16 | Homepage firmware | Remembers the explorer’s device and fetches a new signing summary; otherwise links to device selection. |
| 17 | QR / relay | Local inline SVG QR plus HTTPS relay and encoded native handoff. No external QR service. |
| 18 | IPA metadata and signing entry | Local streaming ZIP inspection of XML/binary Info.plist, bounded inputs and native signing handoff. **Actual client-side IPA signing remains unavailable**: no browser signing engine or private-key flow is bundled. |
| 19 | Provisioning profile viewer | Local XML/binary plist and embedded XML CMS metadata; UDIDs, entitlements and expiry. CMS signature/trust verification is not implemented. |
| 20 | DNS and source builders | Downloadable removable domain-scoped DoH profile and one-app compatible JSON source; HTTPS validation and escaping. |
| 21 | Release / troubleshooting / compatibility | Live release text, issue-specific next steps, preserved compatibility matrix and offline tool status. |

## Deployment

`scripts/build_portal.py` stages the website/assets plus root feeds, initializes unknown certificate metadata if absent/legacy, validates data files and generates an offline-shell hash. `--initialize-status` also writes the source status file before commit. Pages keeps attempt-specific artifact names. Auto-sign remains scheduled/manual; its certificate writer uses `Docs/website/cert-status.json`. Neither the signer workflow nor release workflow is dispatched by this implementation.

## Verification

50 Python tests; browser fixtures cover live API success/failure states, original-icon fallback, five phone screens, quick search, generated ICS/DNS/JSON, XML IPA and Unicode binary-plist parsing, credential URL rejection, EN/বাংলা and 320–1440px layouts. A real service worker was installed under a local HTTPS test origin and exercised offline. A physical iPhone restore, CMS trust check, signing engine and Apple Shortcuts execution were not tested or claimed.
