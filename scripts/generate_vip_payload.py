#!/usr/bin/env python3
"""Create interoperable SofuTest STVIP1 AES-256-GCM payloads locally.

Install dependency in a virtualenv: pip install cryptography
Prefer interactive secret prompts: --code/--url/--token arguments may be visible in
shell history and process listings. Never commit plaintext inputs. Output is
ciphertext, but still choose a high-entropy code to resist offline guessing.
"""
from __future__ import annotations
import argparse
import base64
import getpass
import hashlib
import json
import os
import re
import sys
import time
from datetime import datetime
from pathlib import Path
from urllib.parse import parse_qsl, quote, unquote, urlencode, urlsplit, urlunsplit
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

PREFIX = 'STVIP1.'
AAD = b'SofuTest.VIP.v1'


def canonical_feed_url(raw: str) -> str:
    url = urlsplit(raw)
    try:
        port = url.port
    except ValueError:
        raise ValueError('Invalid GitHub URL') from None
    if (url.scheme != 'https' or url.username is not None or url.password is not None
            or port is not None or url.fragment or url.netloc != url.hostname):
        raise ValueError('Use a credential-free HTTPS GitHub repository URL')
    decoded = unquote(url.path)
    parts = decoded.split('/')[1:]
    if '%' in decoded or '\\' in decoded or any(p in ('', '.', '..') for p in parts):
        raise ValueError('Unsafe repository path')
    if url.hostname == 'github.com' and len(parts) == 2 and not url.query:
        owner, repo = parts
        file, ref = ['apps.json'], 'main'
    elif url.hostname == 'raw.githubusercontent.com' and len(parts) >= 4 and not url.query:
        owner, repo, ref, *file = parts
    elif url.hostname == 'api.github.com' and len(parts) >= 5 and parts[0] == 'repos' and parts[3] == 'contents':
        query = parse_qsl(url.query, keep_blank_values=True, strict_parsing=True)
        if len(query) > 1 or any(k != 'ref' or not v for k, v in query):
            raise ValueError('Only a single ref query parameter is allowed')
        owner, repo = parts[1:3]
        file = parts[4:]
        ref = query[0][1] if query else None
    else:
        raise ValueError('Use a GitHub repository root, raw JSON URL, or Contents API JSON URL')
    if (not all(re.fullmatch(r'[A-Za-z0-9_.-]+', p) for p in [owner, repo, *file])
            or not file[-1].lower().endswith('.json')
            or (ref is not None and (len(ref) > 200 or '..' in ref or not re.fullmatch(r'[A-Za-z0-9_./-]+', ref)))):
        raise ValueError('Unsupported repository path or ref')
    query = urlencode({'ref': ref}, quote_via=quote) if ref is not None else ''
    # Preserve branch slashes in the query, matching URLComponents queryItems.
    query = query.replace('%2F', '/')
    return urlunsplit(('https', 'api.github.com', f'/repos/{owner}/{repo}/contents/{"/".join(file)}', query, ''))


def generate_payload(code: str, url: str, token: str, expires_at: int | None = None, *, nonce: bytes | None = None) -> str:
    if not 16 <= len(code) <= 256 or not all(33 <= ord(c) <= 126 for c in code):
        raise ValueError('Use a high-entropy access code of 16–256 printable ASCII characters without spaces')
    if not 16 <= len(token) <= 512 or not all(33 <= ord(c) <= 126 for c in token):
        raise ValueError('PAT must contain 16–512 printable ASCII characters without spaces')
    if expires_at is not None and not time.time() < expires_at <= 4102444800:
        raise ValueError('Expiry must be in the future, no later than year 2100')
    configuration = {'version': 1, 'feedURL': canonical_feed_url(url), 'token': token}
    if expires_at is not None:
        configuration['expiresAt'] = expires_at
    plaintext = json.dumps(configuration, separators=(',', ':'), ensure_ascii=True).encode('utf-8')
    if len(plaintext) + 28 > 16384:
        raise ValueError('Configuration exceeds the supported payload size')
    iv = os.urandom(12) if nonce is None else nonce  # Injectable only for deterministic offline tests.
    if len(iv) != 12:
        raise ValueError('AES-GCM requires a 12-byte nonce for this format')
    encrypted = AESGCM(hashlib.sha256(code.encode('utf-8')).digest()).encrypt(iv, plaintext, AAD)
    return PREFIX + base64.urlsafe_b64encode(iv + encrypted).decode('ascii').rstrip('=')


def write_exclusive(path: Path, content: str) -> None:
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(descriptor, 'w', encoding='utf-8') as stream:
        stream.write(content + '\n')


class SecretArgumentParser(argparse.ArgumentParser):
    def error(self, message: str) -> None:
        self.exit(2, 'Invalid arguments. Run --help; argument values are not echoed for privacy.\n')


def main(argv: list[str] | None = None) -> int:
    parser = SecretArgumentParser(description=__doc__)
    parser.add_argument('--code', help='High-entropy access code; omit for a hidden prompt (safer)')
    parser.add_argument('--url', help='Private GitHub repo root (main/apps.json), raw JSON URL, or Contents API JSON URL')
    parser.add_argument('--token', help='Fine-grained PAT, intended repository only, Contents: read-only; omit for hidden prompt')
    parser.add_argument('--expires-at', help='Optional UTC expiry, e.g. an ISO-8601 date/time ending in Z')
    output = parser.add_mutually_exclusive_group()
    output.add_argument('--output', type=Path, help='Write encrypted token to a NEW file, mode 0600')
    output.add_argument('--bundle-output', type=Path, help='Write a NEW schemaVersion/tokens JSON resource for code-only unlock')
    args = parser.parse_args(argv)
    try:
        code = args.code if args.code is not None else getpass.getpass('VIP access code (16–256 random printable ASCII characters): ')
        token = args.token if args.token is not None else getpass.getpass('Read-only fine-grained GitHub PAT: ')
        url = args.url if args.url is not None else getpass.getpass('Private GitHub repository / JSON URL: ')
        expiry = None
        if args.expires_at:
            date = datetime.fromisoformat(args.expires_at.replace('Z', '+00:00'))
            if date.tzinfo is None:
                raise ValueError('Expiry must specify its timezone')
            expiry = int(date.timestamp())
        encrypted = generate_payload(code, url, token, expiry)
        if args.bundle_output:
            write_exclusive(args.bundle_output, json.dumps({'schemaVersion': 1, 'tokens': [encrypted]}, indent=2))
        elif args.output:
            write_exclusive(args.output, encrypted)
        else:
            print(encrypted)
        return 0
    except (ValueError, OSError, EOFError):
        # Do not print exception strings: some parsers include their secret inputs.
        print('Payload generation failed. Check input format, expiry and that the output file does not exist. No plaintext was written.', file=sys.stderr)
        return 1


if __name__ == '__main__':
    raise SystemExit(main())
