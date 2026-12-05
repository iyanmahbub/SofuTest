# OmniSource & zero-server VIP feeds

## Public store and updates-screen repair

OmniSource is registered on catalog load, including first launch. The primary public feed is `https://raw.githubusercontent.com/iyanmahbub/OmniSource/main/apps.json`; network, HTTP and JSON-decoding failures fall back to `https://raynmahbub.github.io/OmniSource/apps.json`. The primary is prioritized in source loading. Public caching keeps working when enabled; manual Sync bypasses normal source freshness. Existing sources and all modular-workspace features remain available.

The official JSON inspected through GitHub on 2026-12-04 contained **128 apps**, all with download/version metadata. That is an observed publisher listing count, not an independent audit or a promise that every app is compatible with every device. Network access and successful parsing are required before a first-launch Store can display the feed.

There is now only one app-target `struct UpdatesSettingsView`. `Views/Settings/Updates/UpdatesSettingsView.swift` remains the primary screen, with its existing status, automatic-check, install-method, certificate, ignored-version and version-history controls. It also composes `UpdateSchedulingControlsSections`, extracted from the secondary file, preserving all four stored controls: Wi-Fi-only downloads, night-only window, hold-all updates and pinned certificates. This resolves that specific redeclaration; it is not a claim that the entire app has been Xcode-built.

## Owner tool

Create a virtual environment outside tracked source and install the dependency:

```sh
python3 -m venv .venv
.venv/bin/pip install cryptography
.venv/bin/python scripts/generate_vip_payload.py --output /path/outside/repository/unlock.payload
```

Without flags, the tool prompts invisibly for the access code, private repository/JSON URL and PAT. It also supports the requested `--code`, `--url` and `--token` flags, but **command-line secret arguments can leak through shell history/process listings**. Prefer hidden prompts for all three. No plaintext secret file is created. Output files use exclusive creation (no overwrite) and mode 0600; stdout, if used, contains ciphertext only.

- Use a **random, high-entropy 16–256-character printable ASCII code without spaces**, not a memorable password. Generate it locally with a secure password manager.
- PAT: fine-grained, only the intended repository, **Contents: read-only**, with an appropriate expiry. The client makes GET requests only, but cannot prove the PAT was issued with no additional permissions. Do not grant write access.
- `--url` accepts a GitHub repository root (assumes `main/apps.json`), a raw GitHub JSON URL, or an exact Contents API JSON URL. Non-main or nested-ref feeds should use an explicit API URL with a single `ref` query item. GitHub Enterprise and arbitrary domains are intentionally unsupported.
- Optional `--expires-at` accepts a timezone-qualified ISO-8601 date/time, no later than year 2100.
- `--bundle-output` produces a new JSON document with `schemaVersion: 1` and an encrypted `tokens` array. An owner can deliberately put those ciphertext tokens into `RyukSign/Resources/vip-payloads.json` for code-only unlock in a later build. The checked-in resource is intentionally empty.

Deliver the encrypted `STVIP1` token and its code to the recipient through trusted channels, preferably separately. **An encrypted token alone is not a decryption key.** With no bundled token and no server, a code alone cannot discover a hidden repository. The UI explicitly requires both inputs in that case.

## Interoperable wire format

1. Key = SHA-256 of the exact printable ASCII code bytes (32-byte AES-256 key).
2. JSON plaintext: `version` (1), `feedURL`, `token`, optional `expiresAt` (Unix seconds).
3. AES-GCM: random 12-byte nonce, authenticated-data bytes `SofuTest.VIP.v1`, 16-byte authentication tag.
4. Token = `STVIP1.` followed by unpadded base64url of `nonce || ciphertext || tag` (CryptoKit's combined representation).

The helper canonicalizes `feedURL` to a GitHub Contents API target before encrypting. Swift revalidates it during decryption, Keychain restore and request construction. Invalid payloads, wrong codes, modified ciphertext, unsupported versions, expired payloads, bad URLs and malformed token headers fail closed.

**SHA-256 is a fast KDF**, as requested. Captured ciphertext permits offline guessing; weak access codes are unsafe. AES-GCM protects payload confidentiality/integrity, not billing or non-transferable membership. Anyone legitimately holding the code and payload can recover the read token and share it. Revoke/rotate the PAT at GitHub to revoke repository access; local expiry is enforced by the app but cannot stop a modified client or a recipient retaining previously decrypted credentials/data.

## On-device storage and requests

- Decrypted configuration is stored as a generic Keychain item using `kSecAttrAccessibleWhenUnlockedThisDeviceOnly`, with synchronizable explicitly false. Codes are not saved. Input fields clear on leaving/backgrounding.
- An entered payload replaces saved credentials only after successful decryption, authorized fetch, catalog decoding and Keychain write. Wrong input or transient network failure does not overwrite working access.
- Requests attach `Authorization: Bearer …` only to the validated canonical `api.github.com/repos/{owner}/{repo}/contents/{file}.json` target. No query-string token, URL credentials, cookies or credential-storage fallback is used. All redirects—including same-host redirects—are refused. A moved repository therefore needs an updated payload, not an unsafe redirect exception.
- Sessions are ephemeral with no disk URL cache. VIP never passes through `SourcesViewModel`/`SourceCache`, ordinary CoreData sources, exports or native settings backups. The catalog uses a detached, never-inserted source with a non-secret stable identifier. App metadata resides in memory; ordinary first-seen app-ID bookkeeping and already downloaded apps can survive a session.
- Catalog responses are bounded to 12 MB. PATs echoed verbatim into feed data are rejected. No error message intentionally logs credentials or private URLs.
- Private icons and IPA assets do **not** receive the feed PAT through the public image/download pipeline. Supply public asset URLs (or separately scoped pre-authorized asset URLs); private authenticated asset downloading is not implemented by this feed feature. Never embed the PAT in asset URLs or metadata.
- Lock cancels in-flight VIP work, increments a generation guard against late results, removes the Keychain item and clears VIP catalog data. Existing VIP detail pages are gated too. Expiry and foreground validation lock expired sessions. GitHub 401/403/404 on a previously active configuration clears the in-memory feed; saved credentials remain available for explicit retry because rate limits/path errors can be temporary.
- If Keychain deletion fails, the UI says so rather than pretending credentials are erased. Retry Lock after unlocking the device. Already downloaded IPAs or previously copied/public download links cannot be recalled.

## UI and compatibility

OmniSource/VIP is linked in the Store, original Discover, Sources and modular/legacy Settings. The locked third-party premium upsell in Add Source is replaced with the OmniSource membership entry. Already-active legacy premium users retain their management screen and existing repositories. No signing engine, cloner, vault, backup or other previously added feature is removed.

## Validation

- Eight offline Python crypto/protocol/security-structure tests passed using `cryptography`: round trip, random nonce uniqueness, wrong-code/tamper/AAD failure, expiry and malformed-input rejection, URL scope validation, exclusive encrypted output, integration contracts, and unique UpdatesSettingsView/control preservation.
- Eight existing modular-workspace structural regression tests passed.
- Added native XCTest cases for the Python-generated synthetic AES-GCM vector, CryptoKit decryption, tamper/wrong-code rejection, URL validation and expiry. These contain **no real VIP code, private repository or PAT**.
- Swift grammar parsing and a new-type collision scan were run. Grammar parsing is not SDK type checking.
- **No Xcode, Apple SDK, simulator or iPhone is available here.** Native tests, real Keychain behavior, mirror failover on a device and authenticated private-feed requests have not been executed. No actual private credentials were requested or used. Live verification was limited to the official public JSON via GitHub's API.
- Workflows and `docs/` are untouched. Push uses `[skip ci] [skip actions]`; no workflow is dispatched.
