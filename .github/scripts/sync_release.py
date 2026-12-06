import os
from pathlib import Path
import re
import subprocess
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))
from release_common import identity
from update_app_repo import update
from release_notes import commit_range, render, sync_notes
from verify_checksum import verify


def channel_for_tag(tag):
    if re.fullmatch(r'v\d+(?:\.\d+){0,2}', tag):
        return 'stable'
    if re.fullmatch(r'v\d+(?:\.\d+){0,2}-beta(?:[.-]\d+)?', tag):
        return 'beta'
    match = re.fullmatch(r'(dev|nightly|beta)-\d+(?:\.\d+){0,2}(?:-\d+)?', tag)
    if not match:
        raise ValueError('Unsupported release tag')
    return match[1]


if __name__ == '__main__':
    root = Path.cwd()
    tag = os.environ['TAG']
    channel = channel_for_tag(tag)
    source = subprocess.check_output(['git', 'rev-parse', tag + '^{commit}'], text=True).strip()
    if source != os.environ['GITHUB_SHA']:
        raise ValueError('Release tag does not match the tested source commit')
    if os.environ.get('REQUESTED_CHANNEL') not in ('', None, channel):
        raise ValueError('Release channel mismatch')
    filename = identity(channel)['filename']
    subprocess.run(['gh', 'release', 'download', tag, '--pattern', filename, '--pattern', 'SHA256SUMS', '--dir', 'packages'], check=True)
    ipa = root / 'packages' / filename
    verify(ipa, root / 'packages/SHA256SUMS')
    info = update(root, ipa, channel, f'https://github.com/{os.environ["GITHUB_REPOSITORY"]}/releases/download/{tag}/{filename}', mirror_website=False)
    lines = subprocess.check_output(['git', 'log', *commit_range(), '--no-merges', '--format=%an%x09%s'], text=True).splitlines()
    commits = [line.split('\t', 1) for line in lines if '\t' in line]
    sync_notes(root, channel, render(channel, info, commits, tag))
