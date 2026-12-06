import argparse
import json
from pathlib import Path
from datetime import datetime, timezone
import re
import subprocess
import sys
from urllib.parse import quote

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / 'scripts'))
from release_common import CHANNELS, identity, package_info


NOISE = re.compile(r'^(?:chore|ci|build|docs|test|style|refactor|deps)(?:\([^)]*\))?[!: ]|^Merge |^Bump |^Update .*integrity metadata', re.I)


def categorize(commits):
    groups = {name: [] for name in ['System & Signing', 'Design & Interface', 'Fixes & Stability']}
    highlights = []
    for author, subject in commits:
        if '[bot]' in author or NOISE.search(subject):
            continue
        text = re.sub(r'^(?:feat|fix|perf)(?:\([^)]*\))?!?:\s*', '', subject, flags=re.I)
        text = re.sub(r'[<>`|\r\n]', '', text).strip()
        text = ''.join(c for c in text if not (0x1F000 <= ord(c) <= 0x1FAFF or 0x2600 <= ord(c) <= 0x27BF or ord(c) in (0xFE0F, 0x200D)))
        if not text:
            continue
        if re.search(r'^fix|^perf|\b(fix|crash|stability|performance|leak)\b', subject, re.I):
            group = 'Fixes & Stability'
        elif re.search(r'\b(ui|design|interface|navigation|tab|layout|theme|settings)\b', subject, re.I):
            group = 'Design & Interface'
        else:
            group = 'System & Signing'
        if text not in groups[group]:
            groups[group].append(text)
        if group != 'Fixes & Stability' and text not in highlights:
            highlights.append(text)
    return highlights[:3], groups


def render(channel, info, commits, title):
    highlights, groups = categorize(commits)
    sections = {'Highlights': highlights, **groups}
    text = f'<!-- sofutest-release-train -->\n# SufoStore · {title}\n\n'
    for heading, entries in sections.items():
        body = '\n'.join('- ' + entry for entry in entries) if entries else 'No user-facing changes in this category.'
        text += f'## {heading}\n\n{body}'
        text += '\n\n'
    text += ('## Package Verification\n\n| Channel | Package | Size (MB) | SHA-256 |\n'
             '| --- | --- | ---: | --- |\n'
             f'| {channel} | {info["filename"]} | {info["size"] / 1_000_000:.2f} | `{info["sha256"]}` |\n\n'
             'Unsigned packages require a valid signing identity. SHA-256 verifies package bytes, not certificate trust.\n')
    return text


def hero(repository, revision, channel, version, date=None):
    date = date or datetime.now(timezone.utc).date().isoformat()
    banner = f'https://raw.githubusercontent.com/{repository}/{revision}/Docs/assets/release-banner.svg'
    return (f'<!-- sofutest-release-train -->\n<p align="center"><img src="{banner}" alt="SufoStore" width="960"></p>\n\n'
            f'<p align="center"><kbd>SufoStore {version}</kbd> · {channel.title()} · {date}</p>\n\n')


def gallery(repository, tag, directory):
    required = {'ui-walkthrough.gif': b'GIF8', 'light.png': b'\x89PNG\r\n\x1a\n', 'dark.png': b'\x89PNG\r\n\x1a\n'}
    for name, magic in required.items():
        with (directory / name).open('rb') as image:
            if image.read(len(magic)) != magic:
                raise ValueError('Invalid visual artifact: ' + name)
    base = f'https://github.com/{repository}/releases/download/{quote(tag, safe="")}'
    return ('\n## UI Preview\n\n| Animated Walkthrough | Light Mode | Dark Mode |\n| --- | --- | --- |\n'
            f'| ![UI walkthrough]({base}/ui-walkthrough.gif) | ![Light mode]({base}/light.png) | ![Dark mode]({base}/dark.png) |\n')


def sync_notes(root, channel, text):
    path = root / 'app-repo.json'
    feed = json.loads(path.read_text())
    entry = next(app for app in feed['apps'] if app['bundleIdentifier'] == identity(channel)['bundle_id'])
    entry['versionDescription'] = text
    if entry.get('versions'):
        entry['versions'][0]['versionDescription'] = text
    path.write_text(json.dumps(feed, indent=2, ensure_ascii=False) + '\n')
    (root / 'RELEASE_NOTES.md').write_text(text)


def commit_range():
    previous = subprocess.run(['git', 'describe', '--tags', '--abbrev=0', 'HEAD^'], capture_output=True, text=True)
    return [previous.stdout.strip() + '..HEAD'] if previous.returncode == 0 else ['HEAD', '--max-count=100']


if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--channel', choices=CHANNELS, required=True)
    parser.add_argument('--ipa', type=Path, required=True)
    parser.add_argument('--tag', required=True)
    parser.add_argument('--repository', required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--gallery', type=Path)
    parser.add_argument('--sync-root', type=Path)
    args = parser.parse_args()
    lines = subprocess.check_output(['git', 'log', *commit_range(), '--no-merges', '--format=%an%x09%s'], text=True).splitlines()
    commits = [line.split('\t', 1) for line in lines if '\t' in line]
    info = package_info(args.ipa, args.channel)
    text = render(args.channel, info, commits, args.tag)
    revision = subprocess.check_output(['git', 'rev-parse', 'HEAD'], text=True).strip()
    args.output.write_text(hero(args.repository, revision, args.channel, info['version']) + text.replace('<!-- sofutest-release-train -->\n', '', 1) + (gallery(args.repository, args.tag, args.gallery) if args.gallery else ''))
    if args.sync_root:
        sync_notes(args.sync_root, args.channel, text)
