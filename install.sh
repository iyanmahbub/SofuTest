#!/bin/sh
set -eu
echo "Downloading latest SofuTest IPA..."
IPA_URL=$(curl -fsSL https://api.github.com/repos/iyanmahbub/SofuTest/releases/latest | grep -o 'https://[^"]*\.ipa' | head -n 1)
if [ -z "$IPA_URL" ]; then
  echo "No IPA asset found in latest release."
  exit 1
fi
curl -fL "$IPA_URL" -o SofuTest.ipa
echo "Downloaded SofuTest.ipa. Pair with LocalDevVPN and install via on-device signer."
