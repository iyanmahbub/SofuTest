# RyukSign

[![GitHub Release](https://img.shields.io/github/v/release/faroukbmiled/RyukSign?include_prereleases)](https://github.com/faroukbmiled/RyukSign/releases)
[![GitHub Downloads (all assets, all releases)](https://img.shields.io/github/downloads/faroukbmiled/RyukSign/total)](https://github.com/faroukbmiled/RyukSign/releases)
[![GitHub License](https://img.shields.io/github/license/faroukbmiled/RyukSign?color=%23C96FAD)](https://github.com/faroukbmiled/RyukSign/blob/main/LICENSE)

RyukSign signs and installs iOS apps on device using your own certificate. It is a fork of [Feather](https://github.com/claration/Feather) by [claration](https://github.com/claration), with a Tweak Manager, a file transfer server, a better download manager and curated repositories added on top. Upstream attribution is kept, see [Acknowledgements](#acknowledgements).

<p align="center"><picture><source media="(prefers-color-scheme: dark)" srcset=".github/images/Image-dark.png"><source media="(prefers-color-scheme: light)" srcset=".github/images/Image-light.png"><img alt="RyukSign" src=".github/images/Image-light.png"></picture></p>

## Features

From Feather:

- Sign and install apps with a `.p12` and `.mobileprovision` pair (Zsign)
- [AltStore](https://faq.altstore.io/distribute-your-apps/make-a-source#apps) repository support
- Detailed app and certificate info
- Signing options for appearance, Files app support, compatibility patching and Liquid Glass
- No tracking or analytics

Added in RyukSign:

- **Tweak Manager:** import, organize and inject `.dylib`, `.deb`, `.framework`, `.bundle` and `.appex` files, with per file settings and a dependency inspector
- **Downloads:** background downloads with Live Activities, Dynamic Island and an in-app overlay
- **File Transfer:** upload IPAs and tweaks from a browser or mount over WebDAV, with optional password
- **Updates:** see which Library apps have a newer version in your sources, pick or pin the source, or ignore an app
- **Sources:** offline copies that open instantly, favorites, sorting and combined news
- Curated repositories and a configurable tab bar

## SofuTest

SofuTest builds on **RyukSign** (`faroukbmiled/RyukSign`) by integrating core signing, verification, automation, and UI features from **Odysseus** (`mirazbakis/Odysseus`) and **BatSign** (`8yy/BatSign`):

- **Free Apple ID Signing (`SideSign`) & `.p12` Export:**
  - Apple ID authentication with 2FA verification, Keychain credential storage, and 7-day `.mobileprovision` generation
  - Automatic App Extension / PlugIn removal (`PlugIns`, `Extensions`, `Watch`) for Free Apple IDs to preserve 3-app and 10-App-ID quotas
  - Configurable Anisette server URL and Face ID / Touch ID + password-protected `.p12` export
- **Live OCSP Certificate Revocation Checker:**
  - Real-time OCSP status badges (`Valid`, `Revoked`, `Expired`, `Checking...`) in the certificate list and pre-signing OCSP validation before `Zsign`
- **Zero-Tap Auto-Updates, Self-Heal & Power Tools:**
  - Background update scheduler, **Keep Apps Signed** (7-day auto-renewal), **Self-Heal** (auto-re-signing revoked apps), and Certificate Continuity
  - **Serial Background Signing Queue**, **Bulk Sign**, **Download Rescue** (byte-offset resume), **Activity Timeline**, **App Lock**, and **OneView** App Detail pages
- **Discover & Global Search:**
  - App Store-style `Discover` tab with featured carousels, deduplicated source listings, and one-tap `GET`
  - Dedicated Global Search tab
- **iOS 26 Liquid Glass Floating Tab Bar & Toolbar:**
  - Native `Tab` / `Tab(role: .search)` layout with detached floating Search button and `.tabBarMinimizeBehavior(.onScrollDown)`
  - Top-right App Store-style Account & Updates floating toolbar buttons

### Ecosystem Mapping & Compatibility / Security Notes

SofuTest was designed and audited against the broader iOS sideloading ecosystem (including `lgg/awesome-ios-sideloading` — `README.md`, `COMPATIBILITY.md`, `RESEARCH_NOTES.md`, `CONTRIBUTING.md`):

- **Base & Core On-Device Signing (`faroukbmiled/RyukSign`, `claration/feather`, `Nyasami/Ksign`):** Preserves RyukSign's native `.p12` + `.mobileprovision` Zsign pipeline, Tweak Manager (`.dylib`, `.deb`, `.framework`, `.bundle`, `.appex`), WebDAV/Browser File Transfer, Offline Sources, and Live Activities.
- **Free Apple ID & Self-Signing (`mirazbakis/Odysseus`, `SideStore/SideStore`, `FrizzleM/SideInstaller`, `lungustefan/MultiStore`, `huzaifah1530-bot/SideKick`, `altstoreio/AltStore`, `mirazbakis/AltLoad`):** Integrates `SideSign` (`CodeSignKit`, `GSACryptoKit`, `AnisetteKit`) with 2FA, Keychain storage, 7-day `.mobileprovision` generation, and automatic App Extension removal to respect Apple's **3 active apps** and **10 App IDs / 7 days** free-account limits.
- **Emerging Signers & UX (`8yy/BatSign`, `korboybeats/KorSign`, `ihateios/SignOs`, `NuzProjects/Quill`, `cc158999/EnSign`, `Mesutcydev/ForgeSign-iOS`, `xsxs18-dev/SwiftIPA`, `dylldev/wax-signer`, `Ventspew/DefianceSign`, `murk-sus/SayoSign`, `NexSideloading/NexStore`, `barismd/BariStore`, `illixion/Apparition`, `AhmedBafkir/DLiPA`, `LiveContainer/LiveContainer`):** Adds Live OCSP revocation checking, App Store-style `Discover` & `Search`, iOS 26 Liquid Glass floating tab bar, top-right Account & Updates toolbar, `AppHaptics` / `NavigationHaptics`, and `Tweaks/FilePickerFix`.
- **Security & Trust Boundaries (vs. Hosted Front Ends `yodaluca23/Feather-Installer`, `username252510/Purple-Installer`):** All `.p12` private keys, Apple ID credentials, and signing operations remain **100% local on-device**; no certificates or credentials are ever uploaded to third-party signing servers.

## How it works

Apps are signed on device with Zsign using your certificate pair, then installed one of two ways.

**Local server.** RyukSign hosts the IPA on a local HTTPS server (certificates from [backloop.dev](https://backloop.dev/)) and opens `itms-services://?action=download-manifest&url=<PLIST_URL>`. On iOS 18 this needs the `Associated Domains`, `Custom Network Protocol`, `MDM Managed Associated Domains` and `Network Extensions` entitlements. Without them, the manifest can be served by an external server such as [plistserver](https://github.com/nekohaxx/plistserver) while the IPA stays local.

**Pairing.** With a [pairing file](https://github.com/jkcoxson/idevice_pair) and a VPN, RyukSign connects to `10.7.0.1` over AFC, uploads the IPA to `/PublicStaging/` and installs it directly, like `ideviceinstaller` but on device. A computer is needed once to create the pairing file.

## Download

Get the latest `.ipa` from [Releases](https://github.com/faroukbmiled/RyukSign/releases).

## Building

Requires Xcode 27. See [CONTRIBUTING.md](.github/CONTRIBUTING.md) for details.

```bash
git clone --recursive https://github.com/faroukbmiled/RyukSign.git
cd RyukSign
make deps
open RyukSign.xcworkspace
```

`make deps` fetches the SSL pack for the local install server. Set your own team in Xcode to sign.

## Contributing

Read the [contribution guide](.github/CONTRIBUTING.md).

## Acknowledgements

- [claration](https://github.com/claration), author of [Feather](https://github.com/claration/Feather)
- [idevice](https://github.com/jkcoxson/idevice), used to talk to `installd`
- [backloop.dev](https://backloop.dev/), localhost with a public SSL certificate
- [Vapor](https://github.com/vapor/vapor), HTTP server
- [Zsign](https://github.com/zhlynn/zsign), on-device signing
- [ElleKit](https://github.com/tealbathingsuit/ellekit), tweak injection
- [LiveContainer](https://github.com/LiveContainer/LiveContainer), fixes and help
- [Nuke](https://github.com/kean/Nuke), image caching
- [Asspp](https://github.com/Lakr233/Asspp), HTTP server reference
- [plistserver](https://github.com/nekohaxx/plistserver), hosted at https://api.palera.in

## License

[GPL-3.0](./LICENSE), the same license as Feather. The full source for every release is this repository. Contributions are licensed under GPL-3.0.

## Disclaimer

RyukSign is only distributed on this GitHub page. Copies hosted elsewhere may be malicious.
- [korboybeats](https://github.com/korboybeats) — KorSign UX, haptic feedback, and FilePickerFix enhancements.
