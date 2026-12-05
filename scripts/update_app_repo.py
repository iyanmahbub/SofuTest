#!/usr/bin/env python3
"""Publish channel-specific feed metadata from a locally verified IPA, preserving other entries."""
import argparse
import copy
import json
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import urlsplit
from release_common import CHANNELS, identity, package_info

ROOT=Path(__file__).resolve().parents[1]


def update(root, ipa, channel, url, date=None, mirror_website=True):
    config=identity(channel);info=package_info(ipa,channel)
    target=urlsplit(url)
    if target.scheme!='https' or target.netloc!='github.com' or not target.path.startswith('/iyanmahbub/SofuTest/releases/download/') or target.query or target.fragment:
        raise ValueError('Download URL must be a SofuTest release asset')
    if Path(target.path).name != config['filename'] or Path(ipa).name != config['filename']:
        raise ValueError('Artifact filename does not match the channel')
    stamp=datetime.fromisoformat(date.replace('Z','+00:00')) if date else datetime.now(timezone.utc)
    if stamp.tzinfo is None:raise ValueError('Release date requires a timezone')
    stamp=stamp.astimezone(timezone.utc).isoformat().replace('+00:00','Z')
    path=root/'app-repo.json';feed=json.loads(path.read_text())
    if not isinstance(feed.get('apps'),list):raise ValueError('Invalid feed apps array')
    feed.update(name='SofuTest Repository',website='https://iyanmahbub.github.io/SofuTest/',
                sourceURL='https://raw.githubusercontent.com/iyanmahbub/SofuTest/main/app-repo.json',
                description='SofuTest by Iyan Mahbub. On-device signing and installation tools.',
                iconURL='https://iyanmahbub.github.io/SofuTest/assets/icon-512.png',
                headerURL='https://iyanmahbub.github.io/SofuTest/assets/release-banner.svg')
    entry=next((a for a in feed['apps'] if a.get('bundleIdentifier')==config['bundle_id']),None)
    if entry is None:entry={};feed['apps'].append(entry)
    version=dict(version=info['version'],buildVersion=info['buildVersion'],date=stamp,size=info['size'],sha256=info['sha256'],downloadURL=url)
    entry.update(name=config['display_name'],bundleIdentifier=config['bundle_id'],developerName='iyanmahbub',
                 iconURL=feed['iconURL'],subtitle='SofuTest by Iyan Mahbub',localizedDescription='On-device signing and installation tools.',
                 version=info['version'],versionDate=stamp,size=info['size'],sha256=info['sha256'],downloadURL=url,channel=channel)
    previous=entry.get('versions',[])
    entry['versions']=[version]+[copy.deepcopy(v) for v in previous if v.get('version')!=version['version']][:19]
    text=json.dumps(feed,indent=2,ensure_ascii=False)+'\n'
    # Write both snapshots only after every package and metadata check succeeded.
    destinations = [path] + ([root/'Docs/website/app-repo.json'] if mirror_website else [])
    for destination in destinations:
        destination.parent.mkdir(parents=True,exist_ok=True)
        temp=destination.with_suffix('.json.tmp');temp.write_text(text);temp.replace(destination)
    return info


if __name__=='__main__':
    p=argparse.ArgumentParser(description=__doc__)
    p.add_argument('--root',type=Path,default=ROOT);p.add_argument('--ipa',type=Path,required=True)
    p.add_argument('--channel',choices=CHANNELS,required=True);p.add_argument('--url',required=True);p.add_argument('--date');p.add_argument('--no-website',action='store_true')
    a=p.parse_args();print(json.dumps(update(a.root,a.ipa,a.channel,a.url,a.date,mirror_website=not a.no_website),indent=2))
