#!/usr/bin/env python3
"""Full native source inventory and structural validation; Xcode remains the type checker."""
import argparse
import json
import plistlib
import re
import shutil
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def audit(root, require_submodules=False, compiler_parse=False):
    counts = {ext:0 for ext in ('.swift','.m','.h','.plist','.pbxproj')}
    problems = []
    warnings = []
    files = sorted(p for folder in ('RyukSign','RyukSignWidgetExtension','RyukSign.xcodeproj')
                   for p in (root/folder).rglob('*') if p.is_file() and p.suffix in counts)
    for path in files:
        counts[path.suffix] += 1
        if path.suffix == '.plist':
            try: plistlib.loads(path.read_bytes())
            except Exception: problems.append(str(path.relative_to(root))+': invalid plist')
        if path.suffix == '.pbxproj' and shutil.which('plutil') and __import__('sys').platform == 'darwin':
            if subprocess.run(['plutil','-lint',str(path)],capture_output=True).returncode:
                problems.append(str(path.relative_to(root))+': invalid project syntax')
        if compiler_parse and path.suffix == '.swift':
            command = ['xcrun','swiftc','-frontend','-parse',str(path)]
            result = subprocess.run(command, capture_output=True, text=True)
            if result.returncode: problems.append(result.stderr[-4000:])
    project = (root/'RyukSign.xcodeproj/project.pbxproj').read_text()
    for package in re.findall(r'relativePath = "?([^;"\n]+)"?;', project):
        if not (root/package/'Package.swift').is_file():
            message = 'Uninitialized or missing local package: '+package
            if require_submodules or package not in ('Zsign','IDeviceKitten'): problems.append(message)
            else: warnings.append(message)
    return dict(files=counts, errors=problems, warnings=warnings, compiler_parse=compiler_parse,
                note='Structural audit only. Imports, access control and type/signature compatibility require the Xcode build stage.')


if __name__ == '__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root',type=Path,default=ROOT)
    parser.add_argument('--require-submodules',action='store_true')
    parser.add_argument('--compiler-parse',action='store_true')
    parser.add_argument('--output',type=Path)
    args=parser.parse_args()
    result=audit(args.root,args.require_submodules,args.compiler_parse)
    text=json.dumps(result,indent=2)
    if args.output:args.output.write_text(text+'\n')
    print(text)
    raise SystemExit(bool(result['errors']))
