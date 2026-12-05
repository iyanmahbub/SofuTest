#!/bin/sh
# SofuTest IPA downloader. No signing engine or pairing service is bundled.
# SPDX-License-Identifier: GPL-3.0-or-later
set -eu
umask 077
API='https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest'
OUTPUT=${SOFUTEST_OUTPUT:-SofuTest.ipa}
case "$OUTPUT" in -*) OUTPUT="./$OUTPUT" ;; esac
case "${1:-}" in
  --help|-h)
    printf '%s\n' 'Downloads the latest release IPA using curl or wget.' \
      'Supports a-Shell, a-Shell mini and iSH (Alpine).' \
      'SOFUTEST_OUTPUT chooses the output path; existing files are never overwritten.' \
      'This does not sign, install, generate pairing records, or transmit private keys.'
    exit 0 ;;
  '') ;;
  *) printf '%s\n' 'Unsupported argument. Use --help.' >&2; exit 2 ;;
esac
if [ -e "$OUTPUT" ] || [ -L "$OUTPUT" ]; then
  printf 'Refusing to overwrite %s. Move it first or set SOFUTEST_OUTPUT.\n' "$OUTPUT" >&2
  exit 1
fi
if command -v curl >/dev/null 2>&1; then
  fetch() { curl --fail --location --silent --show-error --connect-timeout 20 --max-time 600 --proto '=https' --proto-redir '=https' "$1" -o "$2"; }
elif command -v wget >/dev/null 2>&1; then
  fetch() { wget -T 60 -O "$2" "$1"; }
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
  printf '%s\n' 'No release could be downloaded (no release, rate limit, or network/TLS failure). Check GitHub Releases.' >&2
  exit 1
fi
# GitHub JSON uses a literal browser_download_url field. Only accept an exact
# repository release prefix and a restricted path alphabet; never evaluate JSON as shell.
awk -F '"' '{for(i=1;i<=NF;i++) if($i=="browser_download_url") print $(i+2)}' "$WORK/release.json" |
  grep '^https://github.com/iyanmahbub/SofuTest/releases/download/[A-Za-z0-9._~%+/-]*\.ipa$' > "$WORK/urls" || :
IPA_URL=$(grep -vi '/SofuTest-Signed\.ipa$' "$WORK/urls" | head -n 1 || :)
if [ -z "$IPA_URL" ]; then IPA_URL=$(head -n 1 "$WORK/urls"); fi
if [ -z "$IPA_URL" ]; then printf '%s\n' 'No compatible .ipa asset found in the latest release.' >&2; exit 1; fi
printf 'Downloading %s\n' "$IPA_URL"
fetch "$IPA_URL" "$WORK/download.ipa"
MAGIC=$(od -An -tx1 -N4 "$WORK/download.ipa" | tr -d ' \n')
if [ "$MAGIC" != '504b0304' ]; then printf '%s\n' 'The download is not a ZIP/IPA archive. Nothing was installed.' >&2; exit 1; fi
# A hard link is exclusive: even if another process creates OUTPUT during the
# download, it cannot be overwritten. Stage in the output filesystem first.
DEST_DIR=$(dirname "$OUTPUT")
STAGED=$(mktemp "$DEST_DIR/.sofutest-download.XXXXXX")
trap 'rm -rf "$WORK"; rm -f "$STAGED"' 0
cp "$WORK/download.ipa" "$STAGED"
if ! ln "$STAGED" "$OUTPUT"; then printf '%s\n' 'Could not create output without overwriting an existing file.' >&2; exit 1; fi
printf 'Saved %s\n' "$OUTPUT"
printf '%s\n' 'Open the IPA from your shell’s Files location in a compatible native signing tool.' \
  'Pairing must be performed/imported in the native app. Automatic pairingFile handoff is not implemented.' \
  'Certificate reuse must be explicitly approved in the app; this script never reads or transmits a private key.'
