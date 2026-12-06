#!/usr/bin/env python3
"""Generate clean, categorized release notes from commits and real package bytes."""
import argparse
import re
import subprocess
from pathlib import Path
from release_common import CHANNELS, package_info

BANNER='https://raw.githubusercontent.com/iyanmahbub/SofuTest/main/Docs/assets/release-banner.svg'
PORTAL='https://iyanmahbub.github.io/SofuTest/'


def clean(text):
    # Only typographic text; discard symbol/pictograph code points and markdown controls.
    return ''.join(c for c in text if ord(c)<0x2000 or c in '\u2013\u2014\u2018\u2019\u201c\u201d').replace('|','/').replace('<','').replace('>','').replace('`','').strip()


def generate(channel, packages, commits, title):
    groups={name:[] for name in ['Highlights & New Features','Signing Engine & Performance','Security, OCSP & Bug Fixes']}
    for commit in commits:
        commit=clean(commit)
        if not commit:continue
        heading=list(groups)[2] if re.search(r'fix|security|ocsp|cert|crash|heal',commit,re.I) else list(groups)[1] if re.search(r'sign|perf|speed|build|engine',commit,re.I) else list(groups)[0]
        groups[heading].append('- '+commit)
    text=f'<!-- sofutest-release-train -->\n<p align="center"><img src="{BANNER}" alt="SofuTest by Iyan Mahbub" width="960"></p>\n\n# SofuTest\n\n## {clean(title)}\n\nBy Iyan Mahbub · {channel.title()} channel\n\n---\n'
    for heading,entries in groups.items():text+='\n## '+heading+'\n\n'+'\n'.join(entries or ['No categorized changes in this range.'])+'\n'
    text+='\n---\n\n## Package Integrity\n\n| Filename | Channel | Exact bytes | SHA-256 | Portal |\n| --- | --- | ---: | --- | --- |\n'
    for path in packages:
        info=package_info(path,channel)
        text+=f"| {clean(info['filename'])} | `{channel.upper()}` | {info['size']} | `{info['sha256']}` | [Open portal]({PORTAL}) |\n"
    return text+'\nDownloads require a compatible device and valid signing identity. A checksum verifies bytes, not certificate trust.\n'


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--channel',choices=CHANNELS,required=True)
    parser.add_argument('--ipa',type=Path,action='append',required=True)
    parser.add_argument('--since')
    parser.add_argument('--title',default='Release overview')
    parser.add_argument('--output',type=Path,default=Path('RELEASE_NOTES.md'))
    args=parser.parse_args()
    revision=[args.since+'..HEAD'] if args.since else ['-30']
    commits=subprocess.check_output(['git','log',*revision,'--format=%s','--no-merges'],text=True).splitlines()
    args.output.write_text(generate(args.channel,args.ipa,commits,args.title))
