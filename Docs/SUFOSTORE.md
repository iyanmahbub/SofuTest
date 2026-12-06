# SufoStore

Edit `website/site-config.json`, then run `python scripts/build_portal.py`.
The build applies the display identity, scheme, repository, bundle IDs and feed
to the published shell, tools, installer and local runtime. Release asset
filenames and publisher names remain unchanged. GitHub Pages publishes `_site`;
it does not serve the unconfigured source tree as the release.

## Local store

In a-Shell or a-Shell mini:

```sh
curl -fsSL https://iyanmahbub.github.io/SofuTest/install.sh -o "$HOME/Documents/store-install.sh"
sh "$HOME/Documents/store-install.sh" --store
sufostore
```

The pinned local store engine is in `assets/local-runtime/`, with its MIT license
and source commit. It includes its original authenticated loopback web server,
four-stage setup, real signing/install task progress, cancellation, pairing,
refresh and JIT implementation. The build brands its distributable and command,
adds the configured feed, and disables upstream self-update. Rerun the installer
to update this fork. The installer checks the archive SHA-256 and rejects unsafe
archive members. A digest fetched from the same host detects corruption, not a
compromised publisher.

The public Pages shell probes only the origin-bound `/sufo-store-health` route on
loopback port 8765. It receives readiness, not account or session data. A random,
private runtime URL is opened inside a-Shell, where the runtime owns the server
and credentials. Do not expose that endpoint to a LAN or add permissive CORS.
The public setup sheet only records user acknowledgments. Its percentages are
not fabricated signing or installation events. The animated hardware card is
explicitly labeled as a preview.

The local store itself uses no Apple ID app slot. Installed native apps still
count. Native stores do not magically preserve all three slots. Background
Shortcuts are subject to iOS execution limits, account prompts and connectivity;
check expiry rather than assuming a scheduled refresh ran.

## Bootstrap references

- BariStore: `https://github.com/barismd/BariStore`, source commit recorded beside
  the vendored engine. Daily refresh and open-JIT command workflows are adapted
  from `docs/shortcut.md`.
- SideInstaller: `https://github.com/FrizzleM/SideInstaller`, README pairing and
  siboot setup. The bootstrap track invokes the upstream siboot installer; its
  native application is not forked into this website.
- AltLoad: `https://github.com/mirazbakis/AltLoad`, README native AltServer,
  pairing and renewal workflow. The sheet links to its authoritative setup;
  its native application is not rebuilt here.
- The existing reference-based engineering workspace remains intact.
  See `ENGINEERING-WORKSPACE.md` for crypto and manifest boundaries.
- Zeus: official runtime artwork endpoints retain the local original/vector
  fallback described in `assets/app-icons/README.md`.

The source projects describe computer-free pairing on iOS 27+. On iOS
17.4–26.3, import a pairing record made once on a computer; on 26.4–26.7 use a
remote pairing record. No bootstrap support is claimed for iOS 15–17.3.

The runtime authenticates with Apple and uses configurable anisette services;
its networking code and defaults are included for review. The public portal
never asks for Apple credentials or pairing records. Keep those in the runtime,
review the runtime's account-storage choices, and never publish its data folder.

A configured `sufostore://` URL requires an installed native app that registers
that scheme. Changing a website setting cannot register a native URL scheme.
No Swift files were changed for this web-store work.
