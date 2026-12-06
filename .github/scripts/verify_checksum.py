import hashlib
from pathlib import Path
import re
import sys


def verify(package, manifest):
    matches = []
    for line in manifest.read_text().splitlines():
        match = re.fullmatch(r'([0-9a-fA-F]{64})\s+\*?([^/\\]+)', line)
        if match and match[2] == package.name:
            matches.append(match[1].lower())
    if len(matches) != 1:
        raise ValueError('Expected one checksum for the release package')
    with package.open('rb') as source:
        checksum = hashlib.sha256()
        for chunk in iter(lambda: source.read(1024 * 1024), b''):
            checksum.update(chunk)
        digest = checksum.hexdigest()
    if digest != matches[0]:
        raise ValueError('Release package checksum mismatch')


if __name__ == '__main__':
    verify(Path(sys.argv[1]), Path(sys.argv[2]))
