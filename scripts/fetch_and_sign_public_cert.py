#!/usr/bin/env python3
"""Publish discovery metadata; a mirror listing is not verified OCSP evidence."""

import json
import os
import sys
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

MIRRORS = [
    "https://raw.githubusercontent.com/NexSideloading/certificates/main/certs.json",
    "https://raw.githubusercontent.com/loyahdev/certificates/main/certs.json",
    "https://surrel14.github.io/dnsmethod.github.io/certs.json",
]


def main() -> int:
    output = Path(os.environ.get("CERT_STATUS_PATH", "Docs/methods/cert-status.json"))
    if not output.is_absolute():
        output = Path(__file__).resolve().parents[1] / output
    output.parent.mkdir(parents=True, exist_ok=True)
    custom_feed = os.environ.get("CERT_FEED_URL", "").strip()
    feeds = ([custom_feed] if custom_feed else []) + MIRRORS

    for feed in feeds:
        try:
            with urllib.request.urlopen(feed, timeout=10) as resp:
                data = json.loads(resp.read().decode("utf-8"))
                if isinstance(data, list) and data:
                    status = {
                        "schemaVersion": 2,
                        "status": "unknown",
                        "certificate": data[0].get("name", "Public Certificate"),
                        "updatedAt": datetime.now(timezone.utc).isoformat(),
                        "ocsp": {"status": "unknown", "signatureVerified": False,
                                 "checkedAt": None, "nextUpdate": None},
                        "ota": {"metadataVerified": False, "releaseTag": None,
                                "bundleIdentifier": "ryuk2.anoxclan.com", "bundleVersion": None},
                        "note": "Certificate discovered. Verification pending.",
                    }
                    output.write_text(json.dumps(status, indent=2) + "\n")
                    print(f"Updated certificate status: {output.name}")
                    return 0
        except Exception as exc:
            print(f"Mirror {feed} skipped: {exc}", file=sys.stderr)

    print("No reachable public certificate feed; keeping existing certificate status.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
