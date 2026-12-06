#!/usr/bin/env python3
"""Fingerprint a pinned reference checkout without copying its implementation."""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import subprocess


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args])


def inventory(source, target, app_directory=None):
    entries = []
    for record in git(source, 'ls-files', '--stage', '-z').split(b'\0'):
        if not record:
            continue
        metadata, raw_path = record.split(b'\t', 1)
        mode, object_id, _ = metadata.decode().split()
        path = raw_path.decode()
        mapped = path
        if app_directory and (path == app_directory or path.startswith(app_directory + '/')):
            mapped = 'RyukSign' + path[len(app_directory):]
        entry = dict(path=path, target=mapped, mode=mode, git_object=object_id)
        if mode == '160000':
            entry['comparison'] = 'submodule'
        else:
            content = git(source, 'cat-file', 'blob', object_id)
            entry.update(bytes=len(content), sha256=hashlib.sha256(content).hexdigest())
            destination = target / mapped
            if not destination.is_file():
                entry['comparison'] = 'not-present-at-mapped-path'
            elif hashlib.sha256(destination.read_bytes()).hexdigest() == entry['sha256']:
                entry['comparison'] = 'identical'
            else:
                entry['comparison'] = 'different'
            try:
                text = content.decode('utf-8')
            except UnicodeDecodeError:
                entry['encoding'] = 'binary'
            else:
                entry.update(encoding='utf-8', lines=len(text.splitlines()))
                if path.endswith(('.swift', '.m', '.h')):
                    entry['declarations'] = re.findall(r'^\s*(?:(?:public|private|final|internal|open|indirect)\s+)*(?:struct|class|enum|protocol|actor)\s+(\w+)', text, re.M)
        entries.append(entry)
    return dict(
        revision=git(source, 'rev-parse', 'HEAD').decode().strip(),
        compared_revision=git(target, 'rev-parse', 'HEAD').decode().strip(),
        scope='Every tracked blob fingerprinted and UTF-8 files inventoried; this is not semantic or runtime certification.',
        counts=dict(Counter(entry['comparison'] for entry in entries)),
        files=entries,
    )


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('source', type=Path)
    parser.add_argument('--target', type=Path, default=Path(__file__).resolve().parents[1])
    parser.add_argument('--app-directory')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    result = inventory(args.source, args.target, args.app_directory)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(result, indent=2) + '\n')
    print(json.dumps({key: value for key, value in result.items() if key != 'files'}, indent=2))
