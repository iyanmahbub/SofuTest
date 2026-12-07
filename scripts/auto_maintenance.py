#!/usr/bin/env python3
"""Weekly catalog reachability and opt-in pruning of superseded channel prereleases."""
import argparse
import json
import subprocess
import urllib.request


def candidates(releases,keep=5):
    selected=[]
    for channel in ('dev','nightly'):
        rows=[r for r in releases if r.get('prerelease') and not r.get('draft') and r.get('tag_name','').startswith(channel+'-')]
        rows.sort(key=lambda r:r.get('published_at') or '',reverse=True)
        selected.extend(r['tag_name'] for r in rows[keep:])
    return selected


if __name__=='__main__':
    p=argparse.ArgumentParser();p.add_argument('--apply',action='store_true');a=p.parse_args()
    url='https://api.github.com/repos/iyanmahbub/OmniSource/contents/apps.json'
    with urllib.request.urlopen(urllib.request.Request(url,headers={'Accept':'application/vnd.github.raw+json'}),timeout=30) as response:
        catalog=json.loads(response.read(10000000))
    if not isinstance(catalog.get('apps'),list) or not catalog['apps']:raise SystemExit('OmniSource catalog unavailable or empty; no releases pruned')
    pages=json.loads(subprocess.check_output(['gh','api','--paginate','--slurp','repos/iyanmahbub/SofuTest/releases?per_page=100'],text=True))
    tags=candidates([r for page in pages for r in page])
    for tag in tags:
        print(('Pruning ' if a.apply else 'Would prune ')+tag)
        if a.apply:subprocess.run(['gh','release','delete',tag,'--repo','iyanmahbub/SofuTest','--yes'],check=True)
