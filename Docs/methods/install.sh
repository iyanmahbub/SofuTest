#!/bin/sh
# SofuTest · portable download and explicit local handoff by iyanmahbub.
# Independently implemented: shell detection, pairing handoff, signed fallback.
# Does not run upstream bootstrap binaries or promise Apple ID signing/JIT.
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
umask 077
API='https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest'
HOME=${HOME:-.}
DOCS=$HOME/Documents
case "${TERM_PROGRAM:-}" in
  'a-Shell'|'a-Shell mini')
    mkdir -p "$DOCS" || { printf '%s\n' 'Could not create shared Documents.' >&2; exit 1; }
    [ -w "$DOCS" ] || { printf '%s\n' 'Shared Documents is not writable.' >&2; exit 1; } ;;
esac
if [ -d "$DOCS" ] && [ -w "$DOCS" ]; then DEFAULT_OUTPUT="$DOCS/SofuTest.ipa"; else DEFAULT_OUTPUT=./SofuTest.ipa; fi
OUTPUT=${SOFUTEST_OUTPUT:-$DEFAULT_OUTPUT}
case "$OUTPUT" in -*) OUTPUT="./$OUTPUT" ;; esac
PAIRING=0
HANDOFF=0
if { [ "${TERM_PROGRAM:-}" = 'a-Shell' ] || [ "${TERM_PROGRAM:-}" = 'a-Shell mini' ]; } || command -v openurl >/dev/null 2>&1; then HANDOFF=1; fi
case "${1:-}" in
  --help|-h)
    printf '%s\n' 'Downloads the latest release IPA using curl or wget.' \
      'Supports a-Shell, a-Shell mini and iSH (Alpine).' \
      'SOFUTEST_OUTPUT chooses the output path; existing files are never overwritten.' \
      'Downloads to Documents when writable. Complete signing in SofuTest.' \
      '--download-only saves without opening another app.' \
      '--handoff opens the downloaded release URL in SofuTest after saving.' \
      '--pairing also asks before handing a local pairing record to SofuTest.' \
      'SOFUTEST_PAIRING_FILE selects a local record. No records are uploaded.'
    exit 0 ;;
  --handoff) HANDOFF=1 ;;
  --download-only) HANDOFF=0 ;;
  --pairing) PAIRING=1; HANDOFF=1 ;;
  '') ;;
  *) printf '%s\n' 'Unsupported argument. Use --help.' >&2; exit 2 ;;
esac
if [ -e "$OUTPUT" ] || [ -L "$OUTPUT" ]; then
  printf 'Refusing to overwrite %s. Move it first or set SOFUTEST_OUTPUT.\n' "$OUTPUT" >&2
  exit 1
fi
# iSH / Alpine can bootstrap its HTTPS tools. No sudo or remote binary execution.
if command -v apk >/dev/null 2>&1 && ! command -v curl >/dev/null 2>&1; then
  printf '%s\n' 'iSH/Alpine detected. Installing curl, wget and CA certificates…'
  apk add --no-cache curl wget ca-certificates || { printf '%s\n' 'Package setup failed. Install curl in iSH, then retry.' >&2; exit 1; }
fi
if command -v curl >/dev/null 2>&1; then
  fetch() { curl --fail --location --silent --show-error --connect-timeout 20 --max-time 600 --retry 2 --retry-delay 1 --proto '=https' --proto-redir '=https' "$1" -o "$2"; }
elif command -v wget >/dev/null 2>&1; then
  # Fail closed on redirects without curl: portable wget lacks a TLS-only redirect policy.
  fetch() { wget --max-redirect=0 -T 60 -O "$2" "$1"; }
else
  printf '%s\n' 'No HTTPS downloader found.' >&2
  if command -v apk >/dev/null 2>&1; then
    printf '%s\n' 'In iSH, review and run: apk add --no-cache wget ca-certificates' >&2
  else printf '%s\n' 'Open a-Shell / a-Shell mini with curl available.' >&2; fi
  exit 1
fi
WORK=$(mktemp -d "${TMPDIR:-/tmp}/sofutest.XXXXXX")
trap 'rm -rf "$WORK"' 0
trap 'exit 129' HUP
trap 'exit 130' INT
trap 'exit 143' TERM
printf '%s\n' 'Checking the latest public release…'
if ! fetch "$API" "$WORK/release.json"; then
  printf '%s\n' 'Release API unavailable. Trying the official signed-asset URL; validity is not established.' >&2
  printf '%s\n' '{"browser_download_url":"https://github.com/iyanmahbub/SofuTest/releases/latest/download/SofuTest-Signed.ipa"}' > "$WORK/release.json"
fi
# GitHub JSON uses a literal browser_download_url field. Only accept an exact
# repository release prefix and a restricted path alphabet; never evaluate JSON as shell.
awk -F '"' '{for(i=1;i<=NF;i++) if($i=="browser_download_url") print $(i+2)}' "$WORK/release.json" |
  grep -E '^https://github.com/iyanmahbub/SofuTest/releases/(download/[A-Za-z0-9._~%+/-]+|latest/download)/[A-Za-z0-9._~%+-]+\.ipa$' > "$WORK/urls" || :
IPA_URL=$(grep -vi '/SofuTest-Signed\.ipa$' "$WORK/urls" | head -n 1 || :)
if [ -z "$IPA_URL" ]; then IPA_URL=$(head -n 1 "$WORK/urls"); fi
if [ -z "$IPA_URL" ]; then printf '%s\n' 'No compatible .ipa asset found in the latest release.' >&2; exit 1; fi
printf 'Downloading %s\n' "$IPA_URL"
if ! fetch "$IPA_URL" "$WORK/download.ipa"; then
  SIGNED_URL=$(grep '/SofuTest-Signed\.ipa$' "$WORK/urls" | head -n 1 || :)
  if [ -z "$SIGNED_URL" ] || [ "$SIGNED_URL" = "$IPA_URL" ]; then
    printf '%s\n' 'IPA download failed; no separate signed fallback is published.' >&2; exit 1
  fi
  printf '%s\n' 'Trying the published SofuTest-Signed.ipa fallback (trust not established).'
  IPA_URL=$SIGNED_URL
  fetch "$IPA_URL" "$WORK/download.ipa"
fi
MAGIC=$(head -c 4 "$WORK/download.ipa" 2>/dev/null || :)
EXPECTED_MAGIC=$(printf 'PK\003\004')
if [ "$MAGIC" != "$EXPECTED_MAGIC" ]; then printf '%s\n' 'The download is not a ZIP/IPA archive. Nothing was installed.' >&2; exit 1; fi
# A hard link is exclusive: even if another process creates OUTPUT during the
# download, it cannot be overwritten. Stage in the output filesystem first.
DEST_DIR=$(dirname "$OUTPUT")
STAGED=$(mktemp "$DEST_DIR/.sofutest-download.XXXXXX")
trap 'rm -rf "$WORK"; rm -f "$STAGED"' 0
cp "$WORK/download.ipa" "$STAGED"
if ! ln "$STAGED" "$OUTPUT"; then printf '%s\n' 'Could not create output without overwriting an existing file.' >&2; exit 1; fi
printf 'Saved %s\n' "$OUTPUT"
printf '%s\n' 'Your IPA is ready in Files. Open it in your signing app to continue.'

printf '%s\n' 'If on-device pairing requires a tunnel, connect LocalDevVPN first. A tunnel does not sign apps or enable JIT by itself.'
# Automatic discovery is bounded to known local folders. Never crawl unrelated files.
PAIRING_FILE=${SOFUTEST_PAIRING_FILE:-}
if [ -z "$PAIRING_FILE" ]; then
  for candidate in "$DOCS/pairingFile.plist" "$DOCS/RPPairing.plist" "$DOCS/idevice_pair.plist" "$DOCS/"*.mobiledevicepairing "$DOCS/"*.idevicepairing "$DOCS/"*.rppairing "$HOME/.config/idevice_pair/"*.plist "$DOCS/RPPairing/"*.plist; do
    if [ -f "$candidate" ] && [ ! -L "$candidate" ]; then PAIRING_FILE=$candidate; break; fi
  done
fi
if [ -n "$PAIRING_FILE" ]; then
  printf '%s\n' 'A local pairing record was found. Re-run with --pairing to approve a private local handoff.'
fi
open_local() {
  if { [ "${TERM_PROGRAM:-}" = 'a-Shell' ] || [ "${TERM_PROGRAM:-}" = 'a-Shell mini' ]; } && command -v open >/dev/null 2>&1; then open "$1"
  elif command -v openurl >/dev/null 2>&1; then openurl "$1"
  else printf '%s\n' 'No supported iOS URL opener. Use Files to import the IPA / pairing file in SofuTest.' >&2; return 1; fi
}
if [ "$PAIRING" = 1 ] && [ -n "$PAIRING_FILE" ]; then
  if [ ! -f "$PAIRING_FILE" ] || [ -L "$PAIRING_FILE" ]; then printf '%s\n' 'Pairing file must be a regular non-symlink file.' >&2; exit 1; fi
  SIZE=$(wc -c < "$PAIRING_FILE" | tr -d ' ')
  if [ "$SIZE" -gt 131072 ]; then printf '%s\n' 'Pairing file too large for a URL handoff. Import it using Files.' >&2; exit 1; fi
  if ! ( : < /dev/tty ) 2>/dev/null; then printf '%s\n' 'No interactive terminal for consent. Pairing record was not shared.' >&2; exit 1; fi
  printf '%s' 'Pairing records contain private keys. Send only to the local SofuTest app? Type YES: ' > /dev/tty
  REPLY=''; read -r REPLY < /dev/tty || :
  if [ "$REPLY" = YES ]; then
    command -v base64 >/dev/null 2>&1 || { printf '%s\n' 'base64 is unavailable; import using Files.' >&2; exit 1; }
    # Percent-encode every Base64 reserved character; never log or persist the URL.
    DATA=$(base64 < "$PAIRING_FILE" | tr -d '\r\n' | sed 's/+/%2B/g;s,/, %2F,g;s/=/%3D/g' | tr -d ' ')
    open_local "sofutest://pairingFile?data=$DATA" || :
    unset DATA
  fi
fi
if [ "$HANDOFF" = 1 ]; then
  # IPA_URL already passed the strict repository/path allowlist above.
  ENCODED=$(printf '%s' "$IPA_URL" | sed 's/%/%25/g;s/:/%3A/g;s,/, %2F,g;s/+/%2B/g' | tr -d ' ')
  open_local "sofutest://install?url=$ENCODED" || :
fi
