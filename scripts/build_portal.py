#!/usr/bin/env python3
"""Stage the separated static portal and generate a versioned offline shell."""
import argparse
import hashlib
import json
import pathlib
import plistlib
import shutil
from datetime import datetime, timezone

ROOT = pathlib.Path(__file__).resolve().parents[1]
WEB = ROOT / 'Docs/website'
METHODS = ROOT / 'Docs/methods'

def ensure_status(path):
    try:
        status = json.loads(path.read_text())
    except (OSError, ValueError):
        status = {}
    if status.get('schemaVersion') != 2 or not isinstance(status.get('ocsp'), dict):
        status = {'schemaVersion': 2, 'status': 'unknown', 'certificate': None,
                  'updatedAt': None, 'ocsp': {'status': 'unknown', 'signatureVerified': False,
                  'checkedAt': None, 'nextUpdate': None}, 'ota': {'metadataVerified': False,
                  'releaseTag': None, 'bundleIdentifier': 'ryuk2.anoxclan.com', 'bundleVersion': None},
                  'note': 'Verification pending.'}
    status['schedule'] = {'cron': '0 */6 * * *', 'timezone': 'UTC', 'guaranteed': False}
    return status

def build(output):
    output = pathlib.Path(output).resolve()
    if output == ROOT or ROOT in output.parents and output not in (ROOT / '_site', ROOT / 'site'):
        raise ValueError('Stage outside source directories, or use _site/site.')
    if output.exists() and not (output / '.sofutest-build').is_file() and any(output.iterdir()):
        raise ValueError('Output must be empty or an existing SofuTest staging directory.')
    if (output / '.sofutest-build').is_file():
        for child in output.iterdir():
            if child.is_dir():
                shutil.rmtree(child)
            else:
                child.unlink()
    output.mkdir(parents=True, exist_ok=True)
    (output / '.sofutest-build').touch()
    overlap = {p.name for p in WEB.iterdir()} & {p.name for p in METHODS.iterdir()}
    if overlap:
        raise ValueError('Website/method filename collision: ' + ', '.join(sorted(overlap)))
    shutil.copytree(WEB, output, dirs_exist_ok=True)
    shutil.copytree(METHODS, output, dirs_exist_ok=True)
    shutil.copytree(ROOT / 'Docs/assets', output / 'assets', dirs_exist_ok=True)
    for name in ('repos.json', 'app-repo.json'):
        shutil.copy2(ROOT / name, output / name)
    (output / 'cert-status.json').write_text(json.dumps(ensure_status(output / 'cert-status.json'), indent=2)+'\n')
    for name in ('repos.json','app-repo.json','cert-status.json','manifest.webmanifest'):
        json.loads((output/name).read_text())
    for name in ('manifest.plist','NovaDNS-Dynamic.mobileconfig'):
        plistlib.loads((output/name).read_bytes())
    try:
        from configure_store import configure
    except ModuleNotFoundError:
        from scripts.configure_store import configure
    configure(output)
    files = sorted(p for p in output.rglob('*') if p.is_file() and not p.name.startswith('.'))
    offline = ['./'] + ['./'+str(p.relative_to(output)) for p in files
                       if (p.suffix in ('.html','.js','.css','.svg','.png','.webp','.woff2','.webmanifest') or p.name == 'site-config.json')
                       and p.name != 'sw.js']
    digest = hashlib.sha256(b''.join(p.read_bytes() for p in files)).hexdigest()[:16]
    sw = (WEB/'sw.js').read_text().replace('__BUILD_ID__',digest).replace('"__PRECACHE__"',json.dumps(offline))
    (output/'sw.js').write_text(sw)
    (output/'.nojekyll').touch()
    return output

if __name__ == '__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--output',default=str(ROOT/'_site'))
    parser.add_argument('--initialize-status',action='store_true')
    args=parser.parse_args()
    if args.initialize_status:
        (METHODS/'cert-status.json').write_text(json.dumps(ensure_status(METHODS/'cert-status.json'),indent=2)+'\n')
    print(build(args.output))
